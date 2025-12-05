#include "framework.h"
#include <d3d9.h>
#include <d3dx9.h>
#include "vtable.h"
#include <cmath>

#pragma comment(lib, "d3d9.lib")
#pragma comment(lib, "d3dx9.lib")

#define EXPORT __declspec(dllexport)

struct ShaderConfig {
    float brightness;      // Default: 1.0
    float contrast;        // Default: 1.0
    float saturation;      // Default: 1.0
    float tint;            // Default: 0.0 (Temp)
    float hue;             // Default: 1.0 (Rotation)
    int   oneColor;        // 0=Off, 1=Red, 2=Green, 3=Blue
    float vignetteRound;   // 0.5 (Shape power)
    float vignetteStart;   // 2.0 (Distance)
    float vignetteWidth;   // 3.0 (Gradient feather)
    float vignetteAspect;  // 1.0 (Ratio)
    float vignetteRed;     // 0.0
    float vignetteGreen;   // 0.0
    float vignetteBlue;    // 0.0
    float vignetteAlpha;   // 1.0
    int   vignetteMixing;  // 0=Norm, 1=Mult, 2=InvNorm, 3=InvMult
};

ShaderConfig g_ShaderConfig = {
    1.0f, 1.0f, 1.0f, 0.0f, 1.0f, // Color
    0,                            // OneColor
    0.5f, 2.0f, 3.0f, 1.0f,       // Vig Geo
    0.0f, 0.0f, 0.0f, 1.0f,       // Vig Color
    0                             // Vig Mix
};

// --- 2. THE SHADER CODE (HLSL PS 3.0) ---
const char* shaderCode = R"(
    // Pack data into float4s to optimize register usage
    float4 params1 : register(c0); // x:Bright, y:Contrast, z:Sat, w:Hue
    float4 params2 : register(c1); // x:Tint, y:OneColor, z:Unused, w:Unused
    float4 vigGeo  : register(c2); // x:Round, y:Start, z:Width, w:Aspect
    float4 vigCol  : register(c3); // rgba
    float4 vigMisc : register(c4); // x:MixingMode, yzw:Unused

    sampler2D Tex0;

    // Helper: RGB to Grayscale
    float GetGray(float3 c) {
        return dot(c, float3(0.299, 0.587, 0.114));
    }

    // Helper: Hue Rotate
    float3 HueShift(float3 color, float shift) {
        float3 P = float3(0.55735, 0.55735, 0.55735) * dot(float3(0.55735, 0.55735, 0.55735), color);
        float3 U = color - P;
        float3 V = cross(float3(0.55735, 0.55735, 0.55735), U);
        float a = shift * 6.28318; // Map 0-1 to radians approx
        return U * cos(a) + V * sin(a) + P;
    }

    float4 main(float2 uv : TEXCOORD) : COLOR {
        float4 raw = tex2D(Tex0, uv);
        float3 c = raw.rgb;

        // Hue
        if (params1.w != 1.0) c = HueShift(c, params1.w - 1.0);

        // Tint (Simple Warm/Cool shift)
        c.r += params2.x * 0.1;
        c.b -= params2.x * 0.1;

        // Contrast
        c = (c - 0.5) * params1.y + 0.5;

        // Brightness
        c *= params1.x;

        // Saturation
        float gray = GetGray(c);
        c = lerp(float3(gray, gray, gray), c, params1.z);

        // One color
        int mode = (int)params2.y;
        if (mode > 0) {
            float keepFactor = 0.0;
            // Calculate how close the pixel is to the target color
            if (mode == 1) keepFactor = c.r - max(c.g, c.b); // Red dominance
            if (mode == 2) keepFactor = c.g - max(c.r, c.b); // Green dominance
            if (mode == 3) keepFactor = c.b - max(c.r, c.g); // Blue dominance

            // If dominance is low, force grayscale. If high, keep color.
            c = lerp(float3(gray, gray, gray), c, saturate(keepFactor * 5.0));
        }

        // Vignette
        // UV centered at 0,0
        float2 vUV = uv - 0.5;

        // Correct Aspect Ratio
        vUV.x *= vigGeo.w;

        float p = 1.0 / max(0.01, vigGeo.x);
        float dist = pow(pow(abs(vUV.x), p) + pow(abs(vUV.y), p), 1.0/p);

        // Soft Edge
        float vMask = smoothstep(vigGeo.y * 0.5, (vigGeo.y * 0.5) - (vigGeo.z * 0.1), dist);

        float3 vColor = vigCol.rgb;
        float vAlpha  = vigCol.a;
        int vMix      = (int)vigMisc.x;

        float3 vignetteResult = c;

        // Mixing Modes
        if (vMix == 0) { // Normal (Overlay logic)
            vignetteResult = lerp(c, vColor, (1.0 - vMask) * vAlpha);
        }
        else if (vMix == 1) { // Multiply
             float3 mult = lerp(float3(1,1,1), vColor, (1.0 - vMask) * vAlpha);
             vignetteResult = c * mult;
        }
        else if (vMix == 2) { // Inverted Normal (Center is colored, edges original)
            vignetteResult = lerp(vColor, c, (1.0 - vMask) * vAlpha);
        }
        else if (vMix == 3) { // Inverted Multiply (Center dark, edges light)
             float3 mult = lerp(vColor, float3(1,1,1), (1.0 - vMask) * vAlpha);
             vignetteResult = c * mult;
        }

        return float4(vignetteResult, 1.0);
    }
)";

// --- HOOKS & GLOBALS ---
typedef HRESULT(__stdcall* _EndScene)(IDirect3DDevice9* pDevice);
typedef HRESULT(__stdcall* _Reset)(IDirect3DDevice9* pDevice, D3DPRESENT_PARAMETERS* pParams);

_EndScene oEndScene;
_Reset oReset;

IDirect3DPixelShader9* pShader = nullptr;
IDirect3DTexture9* pScreenTexture = nullptr;
IDirect3DStateBlock9* pStateBlock = nullptr;
D3DVIEWPORT9 g_Viewport;

struct D3DVertex {
    float x, y, z, rhw;
    float u, v;
};

// --- EXPORTED LUA API ---
extern "C" EXPORT ShaderConfig* GetShaderConfigPtr() { return &g_ShaderConfig; }

// --- RESET HOOK ---
HRESULT __stdcall hkReset(IDirect3DDevice9* pDevice, D3DPRESENT_PARAMETERS* pParams)
{
    if (pScreenTexture) { pScreenTexture->Release(); pScreenTexture = nullptr; }
    if (pStateBlock) { pStateBlock->Release(); pStateBlock = nullptr; }
    if (pShader) { pShader->Release(); pShader = nullptr; } // Recompile on reset is safer
    return oReset(pDevice, pParams);
}

// --- ENDSCENE HOOK ---
HRESULT __stdcall hkEndScene(IDirect3DDevice9* pDevice)
{
    // Initialize Shader
    if (!pShader) {
        ID3DXBuffer* pShaderBuf = nullptr;
        ID3DXBuffer* pErrorBuf = nullptr;

        if (FAILED(D3DXCompileShader(shaderCode, strlen(shaderCode), NULL, NULL, "main", "ps_3_0", 0, &pShaderBuf, &pErrorBuf, NULL))) {
            return oEndScene(pDevice);
        }
        pDevice->CreatePixelShader((DWORD*)pShaderBuf->GetBufferPointer(), &pShader);
        pShaderBuf->Release();
    }

    // Viewport & Texture handling
    pDevice->GetViewport(&g_Viewport);
    if (!pScreenTexture) {
        if (g_Viewport.Width > 0 && g_Viewport.Height > 0)
            pDevice->CreateTexture(g_Viewport.Width, g_Viewport.Height, 1, D3DUSAGE_RENDERTARGET, D3DFMT_A8R8G8B8, D3DPOOL_DEFAULT, &pScreenTexture, NULL);
    }
    else {
        D3DSURFACE_DESC desc;
        pScreenTexture->GetLevelDesc(0, &desc);
        if (desc.Width != g_Viewport.Width || desc.Height != g_Viewport.Height) {
            pScreenTexture->Release();
            pScreenTexture = nullptr;
            pDevice->CreateTexture(g_Viewport.Width, g_Viewport.Height, 1, D3DUSAGE_RENDERTARGET, D3DFMT_A8R8G8B8, D3DPOOL_DEFAULT, &pScreenTexture, NULL);
        }
    }

    if (!pScreenTexture) return oEndScene(pDevice);

    // Save State
    pDevice->CreateStateBlock(D3DSBT_ALL, &pStateBlock);
    pStateBlock->Capture();

    // Copy Backbuffer
    IDirect3DSurface9* pBackBuffer = nullptr;
    IDirect3DSurface9* pTextureSurface = nullptr;
    if (SUCCEEDED(pDevice->GetBackBuffer(0, 0, D3DBACKBUFFER_TYPE_MONO, &pBackBuffer))) {
        if (SUCCEEDED(pScreenTexture->GetSurfaceLevel(0, &pTextureSurface))) {
            pDevice->StretchRect(pBackBuffer, NULL, pTextureSurface, NULL, D3DTEXF_NONE);
            pTextureSurface->Release();
        }
        pBackBuffer->Release();
    }

    // Set Shader
    pDevice->SetPixelShader(pShader);

    // --- UPLOAD CONSTANTS (REGISTER PACKING) ---

    // c0: Brightness, Contrast, Saturation, Hue
    float p1[4] = { g_ShaderConfig.brightness, g_ShaderConfig.contrast, g_ShaderConfig.saturation, g_ShaderConfig.hue };
    pDevice->SetPixelShaderConstantF(0, p1, 1);

    // c1: Tint, OneColor, Unused, Unused
    float p2[4] = { g_ShaderConfig.tint, (float)g_ShaderConfig.oneColor, 0.0f, 0.0f };
    pDevice->SetPixelShaderConstantF(1, p2, 1);

    // c2: VigRound, VigStart, VigWidth, VigAspect
    float vGeo[4] = { g_ShaderConfig.vignetteRound, g_ShaderConfig.vignetteStart, g_ShaderConfig.vignetteWidth, g_ShaderConfig.vignetteAspect };
    pDevice->SetPixelShaderConstantF(2, vGeo, 1);

    // c3: VigRed, VigGreen, VigBlue, VigAlpha
    float vCol[4] = { g_ShaderConfig.vignetteRed, g_ShaderConfig.vignetteGreen, g_ShaderConfig.vignetteBlue, g_ShaderConfig.vignetteAlpha };
    pDevice->SetPixelShaderConstantF(3, vCol, 1);

    // c4: VigMixing, Unused...
    float vMisc[4] = { (float)g_ShaderConfig.vignetteMixing, 0.0f, 0.0f, 0.0f };
    pDevice->SetPixelShaderConstantF(4, vMisc, 1);

    // Draw Quad
    D3DVertex vertices[] = {
        { -0.5f, -0.5f, 0.0f, 1.0f, 0.0f, 0.0f },
        { (float)g_Viewport.Width - 0.5f, -0.5f, 0.0f, 1.0f, 1.0f, 0.0f },
        { -0.5f, (float)g_Viewport.Height - 0.5f, 0.0f, 1.0f, 0.0f, 1.0f },
        { (float)g_Viewport.Width - 0.5f, (float)g_Viewport.Height - 0.5f, 0.0f, 1.0f, 1.0f, 1.0f }
    };

    pDevice->SetTexture(0, pScreenTexture);
    pDevice->SetFVF(D3DFVF_XYZRHW | D3DFVF_TEX1);
    pDevice->SetRenderState(D3DRS_ZENABLE, FALSE);
    pDevice->SetRenderState(D3DRS_ALPHABLENDENABLE, FALSE);
    pDevice->DrawPrimitiveUP(D3DPT_TRIANGLESTRIP, 2, vertices, sizeof(D3DVertex));

    // Restore State
    pStateBlock->Apply();
    pStateBlock->Release();
    pStateBlock = nullptr;

    return oEndScene(pDevice);
}

// --- MAIN THREAD ---
DWORD APIENTRY MainThread(LPVOID lparam)
{
    Sleep(5000);
    while (!GetModuleHandleA("d3d9.dll")) Sleep(1);

    void** vTableDevice = *(void***)(*(DWORD*)0xC97C28); // GTA SA Device Addr
    VTableHookManager* vmtHooks = new VTableHookManager(vTableDevice, 119);

    oEndScene = (_EndScene)vmtHooks->Hook(42, (void*)hkEndScene);
    oReset = (_Reset)vmtHooks->Hook(16, (void*)hkReset);

    return 0;
}

BOOL APIENTRY DllMain(HMODULE hModule, DWORD ul_reason_for_call, LPVOID lpReserved)
{
    if (ul_reason_for_call == DLL_PROCESS_ATTACH)
        CreateThread(0, 0, MainThread, hModule, 0, 0);
    return TRUE;
}
