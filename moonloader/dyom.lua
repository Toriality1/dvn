local memory = require("memory")

-- --- Base Address and Constants ---
local GTA_SA_BASE_ADDR = getModuleHandle("gta_sa.exe")
local ONMISSION_ADDR = 0xA49FC4
local SD_DIR_PTR = 0x6533dc
local MISSION_NAME = 0x65C244
local MISSION_NAME_LENGTH = 50
local MISSION_AUTHOR = 0x65C28D
local MISSION_AUTHOR_LENGTH = 50
local MISSION_TIME = 0x654c38
local MISSION_WEATHER = 0x654414
local MISSION_FLAGS = 0x65440c
local MISSION_INDEX = 0x6543e8
local MISSION_PLAYER_DIR = 0x654c48
local MISSION_PLAYER_POS_X = 0x654c3c
local MISSION_PLAYER_POS_Y = 0x654c40
local MISSION_PLAYER_POS_Z = 0x654c44
local MISSION_TIMELIMIT = 0x654c34
local MISSION_WANTED_MAX = 0x65441c
local MISSION_WANTED_MIN = 0x654418
local MISSION_PUBLISHED = 0x6543ec
local PLAYER_SKIN = 0x654c50
local PLAYER_WEAOPN = 0x654C54
local PLAYER_AMMO = 0x654C58
local PLAYER_HEALTH = 0x654C5E
local PLAYER_INTERIOR = 0x654c4c
local ACTORS_MAX_COUNT = 100
local ACTORS_HANDLE = 0x6591ec
local ACTORS_HEALTH = 0x656d5c
local ACTOR_SPAWN = 0x65707c
local ACTOR_DESPAWN = 0x65720c
local ACTOR_ACCURACY = 0x656eec
local ACTOR_AMMO = 0x656a3c
local ACTOR_ANIMATION_ID = 0x65752c
local ACTOR_ANIMATION_ARG = 0x6576bc
local ACTOR_COUNT = 0x654420
local ACTOR_DIR = 0x65658c
local ACTOR_FLAGS = 0x656bcc
local ACTOR_GANG = 0x655f4c
local ACTOR_INTERIOR = 0x65671c
local ACTOR_MUST_SURVIVE = 0x65739c
local ACTOR_POS_X = 0x6560dc
local ACTOR_POS_Y = 0x65626c
local ACTOR_POS_Z = 0x6563fc
local ACTOR_SKIN = 0x655dbc
local ACTOR_WEAPON = 0x6568ac
local CARS_MAX_COUNT = 50
local CAR_COLOR_1 = 0x65784c
local CAR_COLOR_2 = 0x657914
local CAR_COUNT = 0x6534b4
local CAR_DESPAWN = 0x653580
local CAR_DIR = 0x6579dc
local CAR_FLAGS = 0x657c34
local CAR_HANDLE = 0x6538a4
local CAR_HEALTH = 0x657b6c
local CAR_ID = 0x653970
local CAR_INTERIOR = 0x657aa4
local CAR_MUST_SURVIVE = 0x657cfc
local CAR_POS_X = 0x653648
local CAR_POS_Y = 0x653710
local CAR_POS_Z = 0x6537d8
local CAR_SPAWN = 0x6534b8
local CUTSCENE_IN_PROGRESS = 0x6595d0
local CUTSCENE_SKIPPING = 0x6595b4
local INTRO_TEXTS_MAX_COUNT = 3
local INTRO_TEXTS_PTR = 0x6533c8
local OBJECTS_MAX_COUNT = 100
local OBJECT_COUNT = 0x654428
local OBJECT_DESPAWN = 0x658bd4
local OBJECT_HANDLE = 0x654a8c
local OBJECT_ID = 0x65444c
local OBJECT_INTERIOR = 0x6588b4
local OBJECT_POS_X = 0x6545dc
local OBJECT_POS_Y = 0x65476c
local OBJECT_POS_Z = 0x6548fc
local OBJECT_ROT_X = 0x658594
local OBJECT_ROT_Y = 0x658404
local OBJECT_ROT_Z = 0x658724
local OBJECT_SPAWN = 0x658a44
local OBJECTIVE_MAX_COUNT = 100
local OBJECTIVE_INDEX = 0x65341c
local OBJECTIVE_COUNT = 0x6543f0
local OBJECTIVE_DIR = 0x654c60
local OBJECTIVE_HANDLE = 0x65408c
local OBJECTIVE_INTERIOR = 0x654df4
local OBJECTIVE_POS_X = 0x653bcc
local OBJECTIVE_POS_Y = 0x653d64
local OBJECTIVE_POS_Z = 0x653ef8
local OBJECTIVE_PROPS = {
  [1] = 0x654220,
  [2] = 0x654f88,
  [3] = 0x65511c,
  [4] = 0x6552b0,
  [5] = 0x655444,
  [6] = 0x6555d8,
  [7] = 0x65576c,
  [8] = 0x655900,
  [9] = 0x655a94,
  [10] = 0x655c28,
}
local OBJECTIVE_TEXTS_PTR = 0x6533cc
local OBJECTIVE_TYPE = 0x653a38
local PICKUPS_MAX_COUNT = 50
local PICKUP_AMMO = 0x657e8c
local PICKUP_BEHAVIOUR = 0x657f54
local PICKUP_COUNT = 0x654424
local PICKUP_DESPAWN = 0x65833c
local PICKUP_HANDLE = 0x659414
local PICKUP_ID = 0x657dc4
local PICKUP_POS_X = 0x65801c
local PICKUP_POS_Y = 0x6580e4
local PICKUP_POS_Z = 0x6581ac
local PICKUP_SPAWN = 0x658274
local ROUTE_NEXT_ID = 0x651ab4
local ROUTE_X = 0x6520f4
local ROUTE_Y = 0x652734
local ROUTE_Z = 0x652d74

-- --- Utility Functions ---
local function addr(offset) return GTA_SA_BASE_ADDR + offset end

local lastObjectiveIndex = 0
local lastMissionState = false

-- --- Index Checkers ---
local function checkActorIndex(index)
  if index < 0 or index > ACTORS_MAX_COUNT then
    error("Invalid actor index")
  end
end

local function checkCarIndex(index)
  if index < 0 or index > CARS_MAX_COUNT then
    error("Invalid car index")
  end
end

local function checkObjectIndex(index)
  if index < 0 or index > OBJECTS_MAX_COUNT then
    error("Invalid object index")
  end
end

local function checkPickupIndex(index)
  if index < 0 or index > PICKUPS_MAX_COUNT then
    error("Invalid pickup index")
  end
end

local function checkObjectiveIndex(index)
  if index < 0 or index > OBJECTIVE_MAX_COUNT then
    error("Invalid objective index")
  end
end

-- --- Mission State Getters ---

local function getObjectiveIndex()
  return memory.getint32(addr(OBJECTIVE_INDEX))
end

local function getMissionFlags()
  return memory.getint32(addr(MISSION_FLAGS))
end

local function getMissionIndex()
  return memory.getint32(addr(MISSION_INDEX))
end

local function getMissionTimelimit()
  return memory.getint32(addr(MISSION_TIMELIMIT))
end

local function getMissionWantedMax()
  return memory.getint32(addr(MISSION_WANTED_MAX))
end

local function getMissionWantedMin()
  return memory.getint32(addr(MISSION_WANTED_MIN))
end

local function isMissionPublished()
  return memory.getint32(addr(MISSION_PUBLISHED)) ~= 0
end

local function isCutsceneInProgress()
  return memory.getint32(addr(CUTSCENE_IN_PROGRESS)) ~= 0
end

local function isCutsceneSkipping()
  return memory.getint32(addr(CUTSCENE_SKIPPING)) ~= 0
end

local function getSD()
  local dirPtr = memory.getint32(addr(SD_DIR_PTR))
  if dirPtr == 0 then
    return nil
  end
  -- Read 14 bytes (e.g., SD/ASDFG/xx.mp3)
  local dir = memory.tostring(dirPtr, 14)
  -- Use pattern matching to extract the mission folder name (ASDFG)
  return dir:match("^[^/]+/([^/]+)/")
end

local function getMissionName()
  return memory.tostring(addr(MISSION_NAME), MISSION_NAME_LENGTH)
end

local function getMissionAuthor()
  return memory.tostring(addr(MISSION_AUTHOR), MISSION_AUTHOR_LENGTH)
end

local function getMissionTime()
  return memory.getint32(addr(MISSION_TIME))
end

local function getMissionWeather()
  return memory.getint32(addr(MISSION_WEATHER))
end

-- --- Player Getters ---

local function getPlayerSkin()
  return memory.getint32(addr(PLAYER_SKIN))
end

local function getPlayerWeapon()
  return memory.getint32(addr(PLAYER_WEAOPN))
end

local function getPlayerAmmo()
  return memory.getint32(addr(PLAYER_AMMO))
end

local function getPlayerHealth()
  return memory.getint32(addr(PLAYER_HEALTH))
end

local function getPlayerInterior()
  return memory.getint32(addr(PLAYER_INTERIOR))
end

local function getMissionPlayerDir()
  return memory.getfloat(addr(MISSION_PLAYER_DIR))
end

local function getMissionPlayerCoords()
  local x = addr(MISSION_PLAYER_POS_X)
  local y = addr(MISSION_PLAYER_POS_Y)
  local z = addr(MISSION_PLAYER_POS_Z)
  return memory.getfloat(x), memory.getfloat(y), memory.getfloat(z)
end

-- --- Actor Getters ---

local function getActorCount()
  return memory.getint32(addr(ACTOR_COUNT))
end

local function getActorSpawn(index)
  checkActorIndex(index)
  local address = addr(ACTOR_SPAWN + (index * 4))
  return memory.getint32(address)
end

local function getActorDespawn(index)
  checkActorIndex(index)
  local address = addr(ACTOR_DESPAWN + (index * 4))
  return memory.getint32(address)
end

local function getSpawnedActors()
  local spawned_actors = {}
  local actor_count = getActorCount()
  local current_objective = getObjectiveIndex()

  for i = 0, actor_count - 1 do
    local actor_spawn = getActorSpawn(i)
    local actor_despawn = getActorDespawn(i)
    if
        actor_spawn <= current_objective and
        actor_despawn >= current_objective
    then
      table.insert(spawned_actors, i)
    end
  end

  return spawned_actors
end

local function getActorCoords(index)
  checkActorIndex(index)
  local x = addr(ACTOR_POS_X + (index * 4))
  local y = addr(ACTOR_POS_Y + (index * 4))
  local z = addr(ACTOR_POS_Z + (index * 4))
  return memory.getfloat(x), memory.getfloat(y), memory.getfloat(z)
end

local function getNearestActorFromActor(index)
  checkActorIndex(index)
  local spawned_actors = getSpawnedActors()

  local nearestActorIndex = nil
  local shortestDistance = math.huge

  local actorX, actorY, actorZ = getActorCoords(index)

  for _, otherIndex in ipairs(spawned_actors) do
    if otherIndex ~= index then
      local otherX, otherY, otherZ = getActorCoords(otherIndex)
      local distance = getDistanceBetweenCoords3d(
        actorX, actorY, actorZ, otherX, otherY, otherZ
      )
      if distance < shortestDistance then
        shortestDistance = distance
        nearestActorIndex = otherIndex
      end
    end
  end

  return nearestActorIndex
end

local function getActorHandle(index)
  checkActorIndex(index)
  local address = addr(ACTORS_HANDLE + (index * 4))
  return memory.getint32(address)
end

local function getActorHealth(index)
  checkActorIndex(index)
  local address = addr(ACTORS_HEALTH + (index * 4))
  return memory.getint32(address)
end

local function getActorAccuracy(index)
  checkActorIndex(index)
  local address = addr(ACTOR_ACCURACY + (index * 4))
  return memory.getint32(address)
end

local function getActorAmmo(index)
  checkActorIndex(index)
  local address = addr(ACTOR_AMMO + (index * 4))
  return memory.getint32(address)
end

local function getActorAnimationId(index)
  checkActorIndex(index)
  local address = addr(ACTOR_ANIMATION_ID + (index * 4))
  return memory.getint32(address)
end

local function getActorAnimationArg(index)
  checkActorIndex(index)
  local address = addr(ACTOR_ANIMATION_ARG + (index * 4))
  return memory.getint32(address)
end

local function getActorDir(index)
  checkActorIndex(index)
  local address = addr(ACTOR_DIR + (index * 4))
  return memory.getfloat(address)
end

local function getActorFlags(index)
  checkActorIndex(index)
  local address = addr(ACTOR_FLAGS + (index * 4))
  return memory.getint32(address)
end

local function getActorGang(index)
  checkActorIndex(index)
  local address = addr(ACTOR_GANG + (index * 4))
  return memory.getint32(address)
end

local function getActorInterior(index)
  checkActorIndex(index)
  local address = addr(ACTOR_INTERIOR + (index * 4))
  return memory.getint32(address)
end

local function getActorMustSurvive(index)
  checkActorIndex(index)
  local address = addr(ACTOR_MUST_SURVIVE + (index * 4))
  return memory.getint32(address)
end

local function getActorSkin(index)
  checkActorIndex(index)
  local address = addr(ACTOR_SKIN + (index * 4))
  return memory.getint32(address)
end

local function getActorWeapon(index)
  checkActorIndex(index)
  local address = addr(ACTOR_WEAPON + (index * 4))
  return memory.getint32(address)
end

-- --- Car Getters ---

local function getCarCount()
  return memory.getint32(addr(CAR_COUNT))
end

local function getCarHandle(index)
  checkCarIndex(index)
  local address = addr(CAR_HANDLE + (index * 4))
  return memory.getint32(address)
end

local function getCarColors(index)
  checkCarIndex(index)
  local color_1_addr = addr(CAR_COLOR_1 + (index * 4))
  local color_2_addr = addr(CAR_COLOR_2 + (index * 4))
  return memory.getint32(color_1_addr), memory.getint32(color_2_addr)
end

local function getCarDespawn(index)
  checkCarIndex(index)
  local address = addr(CAR_DESPAWN + (index * 4))
  return memory.getint32(address)
end

local function getCarSpawn(index)
  checkCarIndex(index)
  local address = addr(CAR_SPAWN + (index * 4))
  return memory.getint32(address)
end

local function getCarHealth(index)
  checkCarIndex(index)
  local address = addr(CAR_HEALTH + (index * 4))
  return memory.getint32(address)
end

local function getCarDir(index)
  checkCarIndex(index)
  local address = addr(CAR_DIR + (index * 4))
  return memory.getfloat(address)
end

local function getCarCoords(index)
  checkCarIndex(index)
  local x = addr(CAR_POS_X + (index * 4))
  local y = addr(CAR_POS_Y + (index * 4))
  local z = addr(CAR_POS_Z + (index * 4))
  return memory.getfloat(x), memory.getfloat(y), memory.getfloat(z)
end

local function getCarFlags(index)
  checkCarIndex(index)
  local address = addr(CAR_FLAGS + (index * 4))
  return memory.getint32(address)
end

local function getCarId(index)
  checkCarIndex(index)
  local address = addr(CAR_ID + (index * 4))
  return memory.getint32(address)
end

local function getCarInterior(index)
  checkCarIndex(index)
  local address = addr(CAR_INTERIOR + (index * 4))
  return memory.getint32(address)
end

local function getCarMustSurvive(index)
  checkCarIndex(index)
  local address = addr(CAR_MUST_SURVIVE + (index * 4))
  return memory.getint32(address)
end

-- --- Object Getters ---

local function getObjectCount()
  return memory.getint32(addr(OBJECT_COUNT))
end

local function getObjectHandle(index)
  checkObjectIndex(index)
  local address = addr(OBJECT_HANDLE + (index * 4))
  return memory.getint32(address)
end

local function getObjectDespawn(index)
  checkObjectIndex(index)
  local address = addr(OBJECT_DESPAWN + (index * 4))
  return memory.getint32(address)
end

local function getObjectSpawn(index)
  checkObjectIndex(index)
  local address = addr(OBJECT_SPAWN + (index * 4))
  return memory.getint32(address)
end

local function getObjectCoords(index)
  checkObjectIndex(index)
  local x = addr(OBJECT_POS_X + (index * 4))
  local y = addr(OBJECT_POS_Y + (index * 4))
  local z = addr(OBJECT_POS_Z + (index * 4))
  return memory.getfloat(x), memory.getfloat(y), memory.getfloat(z)
end

local function getObjectRotation(index)
  checkObjectIndex(index)
  local x = addr(OBJECT_ROT_X + (index * 4))
  local y = addr(OBJECT_ROT_Y + (index * 4))
  local z = addr(OBJECT_ROT_Z + (index * 4))
  return memory.getfloat(x), memory.getfloat(y), memory.getfloat(z)
end

local function getObjectId(index)
  checkObjectIndex(index)
  local address = addr(OBJECT_ID + (index * 4))
  return memory.getint32(address)
end

local function getObjectInterior(index)
  checkObjectIndex(index)
  local address = addr(OBJECT_INTERIOR + (index * 4))
  return memory.getint32(address)
end

-- --- Objective Getters ---

local function getObjectiveCount()
  return memory.getint32(addr(OBJECTIVE_COUNT))
end

local function getObjectiveHandle(index)
  checkObjectiveIndex(index)
  local address = addr(OBJECTIVE_HANDLE + (index * 4))
  return memory.getint32(address)
end

local function getObjectiveDir(index)
  checkObjectiveIndex(index)
  local address = addr(OBJECTIVE_DIR + (index * 4))
  return memory.getfloat(address)
end

local function getObjectiveCoords(index)
  checkObjectiveIndex(index)
  local x = addr(OBJECTIVE_POS_X + (index * 4))
  local y = addr(OBJECTIVE_POS_Y + (index * 4))
  local z = addr(OBJECTIVE_POS_Z + (index * 4))
  return memory.getfloat(x), memory.getfloat(y), memory.getfloat(z)
end

local function getObjectiveInterior(index)
  checkObjectiveIndex(index)
  local address = addr(OBJECTIVE_INTERIOR + (index * 4))
  return memory.getint32(address)
end

local function getObjectiveProperty(index, propIndex, type)
  checkObjectiveIndex(index)
  if propIndex < 1 or propIndex > 10 then
    error("Invalid objective property index")
    return nil
  end

  local baseOffset = OBJECTIVE_PROPS[propIndex]
  if baseOffset == nil then
    error("Property offset not found")
    return nil
  end

  local address = addr(baseOffset + (index * 4))

  type = type or "float"

  if type == "float" then
    return memory.getfloat(address)
  elseif type == "int" then
    return memory.getint32(address)
  else
    error("Invalid type specified. Use \"int\" or \"float\"")
    return nil
  end
end

local function getObjectiveText(index)
  checkObjectiveIndex(index)
  local ptr_address = addr(OBJECTIVE_TEXTS_PTR)
  -- Pointer to the N-th objective text pointer (100 is the max text length)
  local text_ptr = memory.getint32(ptr_address + (index * 4))

  if text_ptr == 0 then
    return nil
  end

  -- Text length max is 100
  return memory.tostring(text_ptr, 100)
end

local function getObjectiveType(index)
  checkObjectiveIndex(index)
  local address = addr(OBJECTIVE_TYPE + (index * 4))
  return memory.getint32(address)
end

local function getIntroTexts()
  local ptr = memory.getint32(addr(INTRO_TEXTS_PTR))

  if ptr == 0 then
    return nil
  end

  local texts = {}
  local text_length = 100

  for i = 0, INTRO_TEXTS_MAX_COUNT - 1 do
    local current_address = ptr + (text_length * i)
    local str = memory.tostring(current_address, text_length)
    texts[i + 1] = str
  end

  return texts
end

-- --- Pickup Getters ---

local function getPickupCount()
  return memory.getint32(addr(PICKUP_COUNT))
end

local function getPickupHandle(index)
  checkPickupIndex(index)
  local address = addr(PICKUP_HANDLE + (index * 4))
  return memory.getint32(address)
end

local function getPickupCoords(index)
  checkPickupIndex(index)
  local x = addr(PICKUP_POS_X + (index * 4))
  local y = addr(PICKUP_POS_Y + (index * 4))
  local z = addr(PICKUP_POS_Z + (index * 4))
  return memory.getfloat(x), memory.getfloat(y), memory.getfloat(z)
end

local function getPickupSpawn(index)
  checkPickupIndex(index)
  local address = addr(PICKUP_SPAWN + (index * 4))
  return memory.getint32(address)
end

local function getPickupDespawn(index)
  checkPickupIndex(index)
  local address = addr(PICKUP_DESPAWN + (index * 4))
  return memory.getint32(address)
end

local function getPickupAmmo(index)
  checkPickupIndex(index)
  local address = addr(PICKUP_AMMO + (index * 4))
  return memory.getint32(address)
end

local function getPickupBehaviour(index)
  checkPickupIndex(index)
  local address = addr(PICKUP_BEHAVIOUR + (index * 4))
  return memory.getint32(address)
end

local function getPickupId(index)
  checkPickupIndex(index)
  local address = addr(PICKUP_ID + (index * 4))
  return memory.getint32(address)
end



-- ----------------------------------------------------------------------
-- Mission Loop Callbacks (Default implementations)
-- ---------------------------------------------------------------------
local function onMissionStart() end
local function onMissionEnd(passed) end
local function onObjectiveStart(index) end
local function onObjectiveEnd(index) end
local function onMissionTick() end
local function onTick() end

-- ----------------------------------------------------------------------
-- Core Initialization Loop
-- ----------------------------------------------------------------------
local function init(p_onMissionStart, p_onMissionEnd, p_onObjectiveStart, p_onObjectiveEnd, p_onMissionTick, p_onTick)
  -- Wait for game to initialize
  wait(1000)

  while true do
    wait(0)

    -- 1. DETECT MISSION STATUS CHANGE
    local isOnMission = memory.getint32(ONMISSION_ADDR) ~= 0

    if isOnMission ~= lastMissionState then
      if isOnMission then
        p_onMissionStart()
      else
        -- Determine Pass/Fail
        local currentObj = memory.getint32(addr(OBJECTIVE_INDEX))
        local totalObj = memory.getint32(addr(OBJECTIVE_COUNT))
        local passed = (currentObj >= totalObj)
        p_onMissionEnd(passed)

        -- Reset tracker
        lastObjectiveIndex = -1
      end
      lastMissionState = isOnMission
    end

    -- 2. DETECT OBJECTIVE CHANGE
    if isOnMission then
      local currentObjIndex = memory.getint32(addr(OBJECTIVE_INDEX))

      -- If index changed (and we aren't in a 'wait for 0' state)
      if currentObjIndex ~= lastObjectiveIndex then
        -- End previous objective (if valid)
        if lastObjectiveIndex > -1 then
          p_onObjectiveEnd(lastObjectiveIndex)
        end

        -- Update Index and Start new
        lastObjectiveIndex = currentObjIndex
        p_onObjectiveStart(currentObjIndex)

        -- Check if mission is still running
        local totalObj = memory.getint32(addr(OBJECTIVE_COUNT))
        if currentObjIndex < totalObj then
          p_onMissionTick()
        end
      else
        -- Just a regular frame on the same objective
        p_onMissionTick()
      end
    end

    -- 3. GLOBAL TICK
    p_onTick()
  end
end

-- ----------------------------------------------------------------------
-- Exports
-- All accessors are now local functions and are exported by reference.
-- ----------------------------------------------------------------------
local exports = {
  -- Mission Loop Callbacks (placeholders to be overwritten by user)
  onMissionStart = onMissionStart,
  onMissionEnd = onMissionEnd,
  onObjectiveStart = onObjectiveStart,
  onObjectiveEnd = onObjectiveEnd,
  onMissionTick = onMissionTick,
  onTick = onTick,
  init = init,

  -- Mission Getters
  getObjectiveIndex = getObjectiveIndex,
  getSD = getSD,
  getMissionName = getMissionName,
  getMissionAuthor = getMissionAuthor,
  getMissionTime = getMissionTime,
  getMissionWeather = getMissionWeather,
  getMissionFlags = getMissionFlags,
  getMissionIndex = getMissionIndex,
  getMissionTimelimit = getMissionTimelimit,
  getMissionWantedMax = getMissionWantedMax,
  getMissionWantedMin = getMissionWantedMin,
  isMissionPublished = isMissionPublished,
  isCutsceneInProgress = isCutsceneInProgress,
  isCutsceneSkipping = isCutsceneSkipping,
  getIntroTexts = getIntroTexts,

  -- Player Getters
  getPlayerSkin = getPlayerSkin,
  getPlayerWeapon = getPlayerWeapon,
  getPlayerAmmo = getPlayerAmmo,
  getPlayerHealth = getPlayerHealth,
  getPlayerInterior = getPlayerInterior,
  getMissionPlayerDir = getMissionPlayerDir,
  getMissionPlayerCoords = getMissionPlayerCoords,

  -- Actor Getters
  getActorCount = getActorCount,
  getActorSpawn = getActorSpawn,
  getActorDespawn = getActorDespawn,
  getSpawnedActors = getSpawnedActors,
  getActorHandle = getActorHandle,
  getActorHealth = getActorHealth,
  getActorAccuracy = getActorAccuracy,
  getActorAmmo = getActorAmmo,
  getActorAnimationId = getActorAnimationId,
  getActorAnimationArg = getActorAnimationArg,
  getActorDir = getActorDir,
  getActorFlags = getActorFlags,
  getActorGang = getActorGang,
  getActorInterior = getActorInterior,
  getActorMustSurvive = getActorMustSurvive,
  getActorCoords = getActorCoords,
  getNearestActorFromActor = getNearestActorFromActor,
  getActorSkin = getActorSkin,
  getActorWeapon = getActorWeapon,

  -- Car Getters
  getCarHandle = getCarHandle,
  getCarColors = getCarColors,
  getCarCount = getCarCount,
  getCarDespawn = getCarDespawn,
  getCarSpawn = getCarSpawn,
  getCarHealth = getCarHealth,
  getCarDir = getCarDir,
  getCarCoords = getCarCoords,
  getCarFlags = getCarFlags,
  getCarId = getCarId,
  getCarInterior = getCarInterior,
  getCarMustSurvive = getCarMustSurvive,

  -- Object Getters
  getObjectCount = getObjectCount,
  getObjectHandle = getObjectHandle,
  getObjectDespawn = getObjectDespawn,
  getObjectSpawn = getObjectSpawn,
  getObjectCoords = getObjectCoords,
  getObjectRotation = getObjectRotation,
  getObjectId = getObjectId,
  getObjectInterior = getObjectInterior,

  -- Objective Getters
  getObjectiveCount = getObjectiveCount,
  getObjectiveHandle = getObjectiveHandle,
  getObjectiveDir = getObjectiveDir,
  getObjectiveCoords = getObjectiveCoords,
  getObjectiveInterior = getObjectiveInterior,
  getObjectiveProperty = getObjectiveProperty,
  getObjectiveText = getObjectiveText,
  getObjectiveType = getObjectiveType,

  -- Pickup Getters
  getPickupCount = getPickupCount,
  getPickupHandle = getPickupHandle,
  getPickupCoords = getPickupCoords,
  getPickupSpawn = getPickupSpawn,
  getPickupDespawn = getPickupDespawn,
  getPickupAmmo = getPickupAmmo,
  getPickupBehaviour = getPickupBehaviour,
  getPickupId = getPickupId,

  -- Constant Data Tables
  sunny_weathers = {
    [0] = true,
    [1] = true,
    [2] = true,
    [3] = true,
    [5] = true,
    [6] = true,
    [10] = true,
    [11] = true,
    [13] = true,
    [14] = true,
    [17] = true,
    [18] = true,
  },
  rainy_weathers = {
    [8] = true, [16] = true,
  },
  player_skins = {
    [0] = true, [1] = true, [2] = true, [3] = true, [4] = true,
  },
  big_smoke_skins = { [269] = true, [311] = true },
  ryder_skins = { [271] = true, [300] = true, [301] = true },
  cop_skins = {
    [265] = true,
    [266] = true,
    [267] = true,
    [280] = true,
    [281] = true,
    [282] = true,
    [283] = true,
    [284] = true,
    [285] = true,
    [286] = true,
    [288] = true,
    [119] = true,
    [3] = true,
    [4] = true
  },
  military_skins = {
    [312] = true, [287] = true
  },
  woman_skins = {
    [6] = true,
    [9] = true,
    [10] = true,
    [11] = true,
    [12] = true,
    [13] = true,
    [31] = true,
    [38] = true,
    [39] = true,
    [40] = true,
    [41] = true,
    [53] = true,
    [54] = true,
    [55] = true,
    [56] = true,
    [63] = true,
    [64] = true,
    [69] = true,
    [75] = true,
    [76] = true,
    [77] = true,
    [85] = true,
    [86] = true,
    [87] = true,
    [88] = true,
    [89] = true,
    [90] = true,
    [91] = true,
    [92] = true,
    [93] = true,
    [129] = true,
    [130] = true,
    [131] = true,
    [138] = true,
    [139] = true,
    [140] = true,
    [141] = true,
    [145] = true,
    [148] = true,
    [150] = true,
    [151] = true,
    [152] = true,
    [157] = true,
    [169] = true,
    [172] = true,
    [178] = true,
    [190] = true,
    [191] = true,
    [192] = true,
    [193] = true,
    [194] = true,
    [195] = true,
    [196] = true,
    [197] = true,
    [198] = true,
    [199] = true,
    [201] = true,
    [205] = true,
    [207] = true,
    [211] = true,
    [214] = true,
    [215] = true,
    [216] = true,
    [218] = true,
    [219] = true,
    [224] = true,
    [225] = true,
    [226] = true,
    [231] = true,
    [232] = true,
    [233] = true,
    [237] = true,
    [238] = true,
    [243] = true,
    [244] = true,
    [245] = true,
    [246] = true,
    [251] = true,
    [256] = true,
    [257] = true,
    [263] = true,
    [298] = true,
    [304] = true,
  },
  triads_skins = {
    [120] = true, [118] = true, [117] = true,
  },
  ballas_skins = {
    [102] = true, [103] = true, [104] = true,
  },
  grove_skins = {
    [105] = true, [106] = true, [107] = true,
  },
  vagos_skins = {
    [108] = true, [109] = true, [110] = true,
  },
  harmful_special_melee_weapons = {
    [1] = true,
    [3] = true,
    [4] = true,
    [5] = true,
    [6] = true,
    [8] = true,
    [9] = true,
    [42] = true,
    [43] = true,
    [40] = true
  }
}


return exports
