script_name("DVN")
script_author("Toriality")
script_version("2.0")
script_description("Dialogues and interactions for DYOM")

local dyom = require("dyom")
local inicfg = require "inicfg"
local ffi = require "ffi"

ffi.cdef [[
    struct ShaderConfig {
        // Basic Color Correction
        float brightness;
        float contrast;
        float saturation;
        float tint;
        float hue;

        // Color Isolation
        int   oneColor;

        // Vignette Geometry
        float vignetteRound;
        float vignetteStart;
        float vignetteWidth;
        float vignetteAspect;

        // Vignette Color
        float vignetteRed;
        float vignetteGreen;
        float vignetteBlue;
        float vignetteAlpha;

        // Vignette Mode
        int   vignetteMixing;
    };

    // The function exported by the DLL (dllmain.cpp)
    struct ShaderConfig* GetShaderConfigPtr();
]]

local ffi_lib = ffi.load("shader.asi") -- Replace your_mod_name
local cfg = ffi_lib.GetShaderConfigPtr()

-- ----------------------------------
-- Constants
-- ----------------------------------

local MAX_DIALOGUES = 100
local MAX_MENU_CHOICES = 10
local MAX_ACTORS = 100

local ACTOR_INTERACTION_MESSAGE = "Press ~y~E~w~ to interact with <name>"
local ACTOR_INTERACTION_RADIUS = 1.5
local DEFAULT_DISABLE_OUTCOME_SOUNDS = 1
local DEFAULT_AMMO = 200

local RESET_INI_CHEAT = "RESET"

local R = {
  MONEY_HIGHER_THAN = "_requires_money_higher_than",
  MONEY_LOWER_THAN = "_requires_money_lower_than",
  WEAPON_ID = "_requires_weapon_id",
  ACTOR_WEAPON_ID = "_requires_actor_weapon_id",
  NOT_HAVING_WEAPON_ID = "_requires_not_having_weapon_id",
  ACTOR_NOT_HAVING_WEAPON_ID = "_requires_actor_not_having_weapon_id",
  ARMED_ANY = "_requires_armed_any",
  ACTOR_ARMED_ANY = "_requires_actor_armed_any",
  ARMED_FIREARM = "_requires_armed_firearm",
  ACTOR_ARMED_FIREARM = "_requires_actor_armed_firearm",
  UNARMED_STRICT = "_requires_unarmed_strict",
  ACTOR_UNARMED_STRICT = "_requires_actor_unarmed_strict",
  UNARMED_REALISTIC = "_requires_unarmed_realistic",
  ACTOR_UNARMED_REALISTIC = "_requires_actor_unarmed_realistic",
  HEALTH_ABOVE = "_requires_health_above",
  ACTOR_HEALTH_ABOVE = "_requires_actor_health_above",
  HEALTH_BELOW = "_requires_health_below",
  ACTOR_HEALTH_BELOW = "_requires_actor_health_below",
  ARMOR_ABOVE = "_requires_armor_above",
  ARMOR_BELOW = "_requires_armor_below",
  WANTED_ABOVE = "_requires_wanted_level_above",
  WANTED_BELOW = "_requires_wanted_level_below",
  BE_FRIEND = "_requires_be_friend",
  BE_NEUTRAL = "_requires_be_neutral",
  BE_ENEMY = "_requires_be_enemy",
  WHOLE_GANG_UNARMED_STRICT = "_requires_whole_gang_unarmed_strict",
  WHOLE_GANG_UNARMED_REALISTIC = "_requires_whole_gang_unarmed_realistic",
  WHOLE_GANG_ARMED_ANY = "_requires_whole_gang_armed_any",
  WHOLE_GANG_ARMED_FIREARM = "_requires_whole_gang_armed_firearm",
  WHOLE_GANG_HEALTH_ABOVE = "_requires_whole_gang_health_above",
  WHOLE_GANG_HEALTH_BELOW = "_requires_whole_gang_health_below",
  GANG_SIZE_ABOVE = "_requires_gang_size_above",
  GANG_SIZE_BELOW = "_requires_gang_size_below",
  PLAYER_IN_VEHICLE = "_requires_player_in_vehicle",
  PLAYER_OWNS_VEHICLE = "_requires_player_owns_vehicle",
  PLAYER_IN_VEHICLE_ID = "_requires_player_in_vehicle_id",
  PLAYER_OWNS_VEHICLE_ID = "_requires_player_owns_vehicle_id",
  PLAYER_IN_DYOM_VEHICLE_ANY = "_requires_player_in_dyom_vehicle_any",
  PLAYER_IN_DYOM_VEHICLE_INDEX = "_requires_player_in_dyom_vehicle_index",
  PLAYER_IN_VEHICLE_SEAT = "_requires_player_in_vehicle_seat",
  PLAYER_IN_CAR = "_requires_player_in_car",
  PLAYER_OWNS_CAR = "_requires_player_owns_car",
  PLAYER_IN_BOAT = "_requires_player_in_boat",
  PLAYER_OWNS_BOAT = "_requires_player_owns_boat",
  PLAYER_IN_PLANE = "_requires_player_in_plane",
  PLAYER_OWNS_PLANE = "_requires_player_owns_plane",
  PLAYER_IN_HELICOPTER = "_requires_player_in_helicopter",
  PLAYER_OWNS_HELICOPTER = "_requires_player_owns_helicopter",
  PLAYER_IN_POLICE_VEHICLE = "_requires_player_in_police_vehicle",
  PLAYER_NOT_IN_POLICE_VEHICLE = "_requires_player_not_in_police_vehicle",
  PLAYER_IN_BIKE = "_requires_player_in_bike",
  PLAYER_OWNS_BIKE = "_requires_player_owns_bike",
  PLAYER_IN_BICYCLE = "_requires_player_in_bicycle",
  PLAYER_OWNS_BICYCLE = "_requires_player_owns_bicycle",
  NO_ENEMIES_NEARBY_RADIUS = "_requires_no_enemies_nearby_radius",
  NO_ENEMIES_ALIVE = "_requires_no_enemies_alive",
  DAYTIME = "_requires_daytime",
  NIGHTTIME = "_requires_nighttime",
  OBJECTIVE_INDEX = "_requires_objective_index",
  OBJECTIVE_INDEX_HIGHER_THAN = "_requires_objective_index_higher_than",
  OBJECTIVE_INDEX_LOWER_THAN = "_requires_objective_index_lower_than",
  SATCHEL_CHARGES_PLANTED = "_requires_satchel_charges_planted",
  SATCHEL_CHARGES_DETONATED = "_requires_satchel_charges_detonated",
  ACTOR_SKIN_ID = "_requires_actor_skin_id",
  PLAYER_SKIN_ID = "_requires_player_skin_id",
  RESPECT_PERCENT_ABOVE = "_requires_respect_percent_above",
  RESPECT_PERCENT_BELOW = "_requires_respect_percent_below",
  SKILL_PERCENT_WEAPON_ID = "_requires_skill_percent_weapon_id",
  GANGSTER_SKILL_WEAPON_ID = "_requires_gangster_skill_weapon_id",
  HITMAN_SKILL_WEAPON_ID = "_requires_hitman_skill_weapon_id",
}

local RM = {
  MONEY_HIGHER_THAN = "You don't have enough money for this.",
  MONEY_LOWER = "You have too much money for this.",
  WEAPON_ID = "You don't have the right weapon for this.",
  ACTOR_WEAPON_ID = "I need the right weapon for this.",
  NOT_HAVING_WEAPON_ID = "You already have that weapon.",
  ACTOR_NOT_HAVING_WEAPON_ID = "I already have that weapon.",
  ARMED_ANY = "You need to be armed for this. Go grab any weapon or tool.",
  ACTOR_ARMED_ANY = "I need to be armed for this. Get me an weapon or tool.",
  ARMED_FIREARM = "You need a firearm for this. Go grab an weapon.",
  ACTOR_ARMED_FIREARM = "I need a firearm for this. Get me a weapon.",
  UNARMED_STRICT = "You need to be totally unarmed for this.",
  ACTOR_UNARMED_STRICT = "I need to be totally unarmed for this.",
  UNARMED_REALISTIC = "You cannot carry a gun to do this.",
  ACTOR_UNARMED_REALISTIC = "I cannot carry a gun to do this.",
  HEALTH_ABOVE = "You're too hurt for this.",
  ACTOR_HEALTH_ABOVE = "I'm too hurt for this.",
  HEALTH_BELOW = "You're already healthy enough for this.",
  ACTOR_HEALTH_BELOW = "I'm already healthy enough for this.",
  ARMOR_ABOVE = "You're not armored enough for this.",
  ARMOR_BELOW = "You're too armored for this.",
  WANTED_ABOVE = "We need more police in our tail for this.",
  WANTED_BELOW = "We can't do this while there's too many cops around.",
  BE_FRIEND = "We are not friends.",
  BE_NEUTRAL = "I can't do this.",
  BE_ENEMY = "I can't do this.",
  WHOLE_GANG_UNARMED_STRICT = "You all gonna have to be unarmed for this.",
  WHOLE_GANG_UNARMED_REALISTIC = "You all gonna have to be unarmed for this.",
  WHOLE_GANG_ARMED_ANY = "You all gonna need to be armed for this.",
  WHOLE_GANG_ARMED_FIREARM = "You all gonna need a firearm for this.",
  WHOLE_GANG_HEALTH_ABOVE = "You all gonna need to be healthy for this.",
  WHOLE_GANG_HEALTH_BELOW = "You don't need this.",
  GANG_SIZE_ABOVE = "You gonna have to recruit more gang members for this.",
  GANG_SIZE_BELOW = "You have too many members around for this.",
  PLAYER_IN_VEHICLE = "You need a vehicle for this.",
  PLAYER_OWNS_VEHICLE = "You need a vehicle for this.",
  PLAYER_IN_VEHICLE_ID = "You need the right vehicle for this.",
  PLAYER_OWNS_VEHICLE_ID = "You need the right vehicle for this.",
  PLAYER_IN_DYOM_VEHICLE_ANY = "You need a vehicle for this.",
  PLAYER_IN_DYOM_VEHICLE_INDEX = "You need the right vehicle for this.",
  PLAYER_IN_VEHICLE_SEAT = "You need to be in the right seat for this.",
  PLAYER_IN_CAR = "You need to be in a car.",
  PLAYER_OWNS_CAR = "You need to have a car.",
  PLAYER_IN_BOAT = "You need to be in a boat.",
  PLAYER_OWNS_BOAT = "You need to own a boat.",
  PLAYER_IN_PLANE = "You need to be in a plane.",
  PLAYER_OWNS_PLANE = "You need to own a plane.",
  PLAYER_IN_HELICOPTER = "You need to be in a helicopter.",
  PLAYER_OWNS_HELICOPTER = "You need to own a helicopter.",
  PLAYER_IN_BIKE = "You need to be in a bike.",
  PLAYER_OWNS_BIKE = "You need to own a bike.",
  PLAYER_IN_BICYCLE = "You need to be in a bicycle.",
  PLAYER_OWNS_BICYCLE = "You need to own a bicycle.",
  NO_ENEMIES_NEARBY_RADIUS = "We can't do this. There are too many enemies nearby.",
  NO_ENEMIES_ALIVE = "We can't do this until there are enemies alive.",
  DAYTIME = "We can't do this during the night.",
  NIGHTTIME = "We can't do this during the day.",
  OBJECTIVE_INDEX = "I can't do this right now.",
  OBJECTIVE_INDEX_HIGHER_THAN = "I can't do this right now.",
  OBJECTIVE_INDEX_LOWER_THAN = "I can't do this right now.",
  SATCHEL_CHARGES_PLANTED = "You gotta plant more satchels.",
  SATCHEL_CHARGES_DETONATED = "You gotta detonate more satchels.",
  ACTOR_SKIN_ID = "I'm not disguised for this.",
  PLAYER_SKIN_ID = "You're not disguised for this.",
  PLAYER_IN_POLICE_VEHICLE = "You need to be in a police vehicle for this.",
  PLAYER_NOT_IN_POLICE_VEHICLE = "I can't talk to you while you are in a police vehicle."
}

local O = {
  GET_MONEY = "_outcome_get_money",
  LOSE_MONEY = "_outcome_lose_money",
  SET_MONEY = "_outcome_set_money",
  LOSE_ALL_MONEY = "_outcome_lose_all_money",
  GET_WEAPON_ID = "_outcome_get_weapon_id",
  GET_WEAPON_AMMO = "_outcome_get_weapon_ammo",
  GIVE_WEAPON_ID = "_outcome_give_weapon_id",
  GIVE_WEAPON_AMMO = "_outcome_give_weapon_ammo",
  GET_ACTOR_CURRENT_WEAPON = "_outcome_get_actor_current_weapon",
  GET_ACTOR_INVENTORY = "_outcome_get_actor_inventory",
  GIVE_CURRENT_WEAPON = "_outcome_give_current_weapon",
  GIVE_INVENTORY = "_outcome_give_inventory",
  KILL_PLAYER = "_outcome_kill_player",
  KILL_ACTOR = "_outcome_kill_actor",
  HURT_PLAYER = "_outcome_hurt_player",
  HURT_ACTOR = "_outcome_hurt_actor",
  HEAL_PLAYER = "_outcome_heal_player",
  HEAL_ACTOR = "_outcome_heal_actor",
  SET_ACTOR_HEALTH = "_outcome_set_actor_health",
  SET_PLAYER_HEALTH = "_outcome_set_player_health",
  GET_ARMOR = "_outcome_get_armor",
  RECRUIT_ACTOR = "_outcome_recruit_actor",
  DISBAND_ACTOR = "_outcome_disband_actor",
  MAKE_ENEMY = "_outcome_make_enemy",
  MAKE_FRIEND = "_outcome_make_friend",
  MAKE_NEUTRAL = "_outcome_make_neutral",
  HOLD_POSITION = "_outcome_hold_position",
  UNHOLD_POSITION = "_outcome_unhold_position",
  ATTACK_NEAREST_ENEMY = "_outcome_attack_nearest_enemy",
  ATTACK_NEAREST_FRIEND = "_outcome_attack_nearest_friend",
  ATTACK_NEAREST_NEUTRAL = "_outcome_attack_nearest_neutral",
  ATTACK_DYOM_ACTOR = "_outcome_attack_dyom_actor",
  ATTACK_NEAREST_DYOM_ACTOR = "_outcome_attack_nearest_dyom_actor",
  FOLLOW_NEAREST_ENEMY = "_outcome_follow_nearest_enemy",
  FOLLOW_NEAREST_FRIEND = "_outcome_follow_nearest_friend",
  FOLLOW_NEAREST_NEUTRAL = "_outcome_follow_nearest_neutral",
  FOLLOW_DYOM_ACTOR = "_outcome_follow_dyom_actor",
  FOLLOW_NEAREST_DYOM_ACTOR = "_outcome_follow_nearest_dyom_actor",
  INSTA_KILL_DYOM_ACTOR = "_outcome_insta_kill_dyom_actor",
  RESSURECT_DYOM_ACTOR = "_outcome_ressurect_dyom_actor",
  REMOVE_WHOLE_GANG_INVENTORY = "_outcome_remove_whole_gang_inventory",
  KILL_WHOLE_GANG = "_requires_kill_whole_gang",
  GET_IN_NEAREST_VEHICLE_ON_SEAT = "_outcome_get_in_nearest_vehicle_on_seat",
  GET_IN_PLAYER_VEHICLE_ON_SEAT = "_outcome_get_in_player_vehicle_on_seat",
  GET_IN_DYOM_VEHICLE_ON_SEAT = "_outcome_get_in_dyom_vehicle_on_seat",
  KILL_ALL_ENEMIES = "_outcome_kill_all_enemies",
  DRIVE_TO_COORDS = "_outcome_drive_to_coords",
  DRIVE_WANDERING = "_outcome_drive_wandering",
  DRIVE_TO_OBJECTIVE = "_outcome_drive_to_objective",
  DRIVE_CHASE_PLAYER = "_outcome_drive_chase_player",
  DRIVE_FLEE_PLAYER = "_outcome_drive_flee_player",
  DRIVE_FOLLOW_PLAYER = "_outcome_drive_follow_player",
  WALK_TO_COORDS = "_outcome_walk_to_coords",
  WALK_WANDERING = "_outcome_walk_wandering",
  WALK_TO_OBJECTIVE = "_outcome_walk_to_objective",
  FLEE_PLAYER = "_outcome_flee_player",
  FOLLOW_PLAYER = "_outcome_follow_player",
  EXPLODE_ALL_CARS = "_outcome_explode_all_cars",
  EXPLODE_DYOM_CARS = "_outcome_explode_dyom_cars",
  EXPLORE_DYOM_CAR_INDEX = "_outcome_explore_dyom_car_index",
  EXPLODE_NEAREST_CAR = "_outcome_explode_nearest_car",
  EXPLODE_NEAREST_DYOM_OBJECT = "_outcome_explode_nearest_dyom_object",
  EXPLODE_DYOM_OBJECT_INDEX = "_outcome_explode_dyom_object_index",
  SET_TIME_OF_DAY = "_outcome_set_time_of_day",
  SET_WEATHER = "_outcome_set_weather",
  MISSION_PASSED = "_outcome_mission_passed",
  MISSION_FAILED = "_outcome_mission_failed",
  NEXT_OBJECTIVE = "_outcome_next_objective",
  EXPLODE_ALL_PLACED_SATCHEL_CHARGES = "_outcome_explode_all_placed_satchel_charges",
  SET_PLAYER_SKIN_ID = "_outcome_set_player_skin_id",
  SET_ACTOR_SKIN_ID = "_outcome_set_actor_skin_id",
  TELEPORT_PLAYER_TO_COORDS = "_outcome_teleport_player_to_coords",
  TELEPORT_ACTOR_TO_COORDS = "_outcome_teleport_actor_to_coords",
  TELEPORT_PLAYER_AND_ACTOR_TO_COORDS = "_outcome_teleport_player_and_actor_to_coords",
  TELEPORT_WHOLE_GANG_TO_COORDS = "_outcome_teleport_whole_gang_to_coords",
  SPAWN_HELI_TO_HELP = "_outcome_spawn_heli_to_help",
  SPAWN_HELI_TO_ATTACK_PLAYER = "_outcome_spawn_heli_to_attack_player",
  SPAWN_HELI_TO_FOLLOW_PLAYER = "_outcome_spawn_heli_to_follow_player",
  SPAWN_HYDRA_TO_HELP = "_outcome_spawn_hydra_to_help",
  SPAWN_HYDRA_TO_ATTACK_PLAYER = "_outcome_spawn_hydra_to_attack_player",
  SPAWN_HYDRA_TO_FOLLOW_PLAYER = "_outcome_spawn_hydra_to_follow_player",
  SPAWN_ENEMY_REINFORCEMENTS_OF_TYPE = "_outcome_spawn_enemy_reinforcements_of_type",
  SPAWN_FRIENDLY_REINFORCEMENTS_OF_TYPE = "_outcome_spawn_friendly_reinforcements_of_type",
}

local OS = {
  GET_MONEY = 1083,
  LOSE_MONEY = 1084,
  SET_MONEY = 1083,
  GET_WEAPON = 1150,
  LOSE_ALL_MONEY = 1084,
  GIVE_WEAPON = 1150,
  GET_ACTOR_CURRENT_WEAPON = 1150,
  GET_ACTOR_INVENTORY = 1150,
  GIVE_CURRENT_WEAPON = 1084,
  GIVE_INVENTORY = 1084
}

local S = {
  CHANCE = "speech_chance",
  RADIUS = "speech_radius",
  ACTOR_OUT_OF_AMMO = "speech_actor_out_of_ammo_",
  ACTOR_GOT_SHOT = "speech_actor_got_shot_",
  ACTOR_HEAVILY_INJURED = "speech_actor_heavily_injured_",
  ACTOR_KILLED = "speech_actor_killed_",
  ACTOR_FOUND_ENEMY = "speech_actor_found_enemy_",
  ACTOR_KILLED_ENEMY = "speech_actor_killed_enemy_",
  ACTOR_RELOADING = "speech_actor_reloading_",
  ACTOR_ENTERED_VEHICLE = "speech_actor_entered_vehicle_",
  ACTOR_LEFT_VEHICLE = "speech_actor_left_vehicle_",
  ACTOR_NEAR_OBJECTIVE = "speech_actor_near_objective_",
  PLAYER_INJURED_ACTOR = "speech_player_injured_actor_",
  PLAYER_KILLED_ACTOR = "speech_player_killed_actor_",
  PLAYER_GOT_SHOT = "speech_player_got_shot_",
  PLAYER_KILLED = "speech_player_killed_",
  PLAYER_HEAVILY_INJURED = "speech_player_heavily_injured_",
  PLAYER_FOUND_ENEMY = "speech_player_found_enemy_",
  PLAYER_KILLED_ENEMY = "speech_player_killed_enemy_",
  PLAYER_ENTERED_VEHICLE = "speech_player_entered_vehicle_",
  PLAYER_LEFT_VEHICLE = "speech_player_left_vehicle_",
  PLAYER_NEAR_OBJECTIVE = "speech_player_near_objective_",
  PLAYER_PLANTED_SATCHEL = "speech_player_planted_satchel_",
  PLAYER_USED_DETONATOR = "speech_player_used_detonator_",
  PLAYER_GOT_WANTED = "speech_player_got_wanted_",
  PLAYER_WANTED_LEVEL_INCREASED = "speech_player_wanted_level_increased_",
  PLAYER_WANTED_LEVEL_DECREASED = "speech_player_wanted_level_decreased_",
  PLAYER_WANTED_LEVEL_VANISHED = "speech_player_wanted_level_vanished_",
  PLAYER_TOO_FAR_FROM_ACTOR = "speech_player_too_far_from_actor_",
  DAYTIME = "speech_daytime",
  NIGHTTIME = "speech_nighttime",
  RAIN = "speech_rain",
  SUNNY = "speech_sunny",
  SANDSTORM = "speech_sandstorm",
  PLAYER_RECRUITED_SOMEONE = "speech_player_recruited_someone_",
  PLAYER_DISBANDED_SOMEONE = "speech_player_disbanded_someone_",
}

-- ------------------------------------------
-- Variables
-- ------------------------------------------

local dvn_enabled = false
local menu_handle = 0

local actor_dvn_active = {}
local actor_names = {}

local default_ini = {
  dvn = {
    disable_outcome_sounds = DEFAULT_DISABLE_OUTCOME_SOUNDS,
    default_actor_interaction_message = ACTOR_INTERACTION_MESSAGE
  }
}

local ini = nil

-- ------------------------------------------
-- Utils
-- ------------------------------------------

local function transferInventory(srcChar, targetChar)
  for slot = 0, 12 do
    local weapon_id, ammo = getCharWeaponInSlot(srcChar, slot)
    if weapon_id > 0 and ammo > 0 then
      giveWeaponToChar(targetChar, weapon_id, ammo)
      removeWeaponFromChar(srcChar, weapon_id)
    end
  end
end

local function playSound(sound_id)
  if
      ini ~= nil and
      ini["dvn"]["disable_outcome_sounds"] ~= 1 and
      sound_id ~= nil
  then
    local px, py, pz = getCharCoordinates(PLAYER_PED)
    addOneOffSound(px, py, pz, sound_id)
  end
end

local function isActorValidEntity(index)
  if
      actor_dvn_active[index] == true and
      doesCharExist(dyom.getActorHandle(index)) == true
  then
    if
        dyom.getObjectiveIndex() >= dyom.getActorSpawn(index) and
        dyom.getObjectiveIndex() <= dyom.getActorDespawn(index)
    then
      return true
    end
    return false
  end
  return false
end

local function shouldDisableInteraction(index)
  if ini == nil then
    return false
  end

  local ini_index = index + 1
  local actor_section = "actor_" .. ini_index
  local actor = dyom.getActorHandle(index)
  local disable_when_alive = ini[actor_section]["disable_when_alive"]
  local disable_when_dead = ini[actor_section]["disable_when_dead"]
  local disable_when_shooting = ini[actor_section]["disable_when_shooting"]

  local isActorDead = isCharDead(actor)
  local isActorShooting = isCharShooting(actor)

  if
      disable_when_alive == nil and
      disable_when_dead == nil and
      disable_when_shooting == nil
  then
    return false
  end

  if
      disable_when_alive == 1 and
      isActorDead == false
  then
    return true
  end

  if
      disable_when_dead == 1 and
      isActorDead == true
  then
    return true
  end

  if
      disable_when_shooting == 1 and
      isActorShooting == true
  then
    return true
  end

  return false
end

local function buildInteractionString(str, name)
  return string.gsub(str, "<name>", name)
end

local function calcWait(txt)
  return math.floor((#txt / 60) * 5000 + 1000)
end

local function isCharArmedAny(char)
  for slot = 0, 12 do
    local weapon_id, ammo = getCharWeaponInSlot(char, slot)
    if weapon_id >= 1 and ammo > 0 then
      return true
    end
  end
  return false
end

local function isCharArmedFirearm(char)
  for slot = 0, 12 do
    if not (slot <= 2 or slot >= 9) then
      local _, ammo = getCharWeaponInSlot(char, slot)
      if ammo > 0 then return true end
    end
  end
  return false
end

local function isCharArmedRealistic(char)
  for slot = 0, 12 do
    local weapon_id, ammo = getCharWeaponInSlot(char, slot)

    local is_firearm = (slot >= 3 and slot <= 9 and ammo > 0)
    local is_harmful_melee = dyom.harmful_special_melee_weapons[weapon_id]

    if is_firearm or is_harmful_melee then return false end
  end
  return true
end

local function getAliveGangActors(gang_ids)
  local lookup = {}
  local actors = {}
  for _, id in ipairs(gang_ids) do lookup[id] = true end
  for _, actor in ipairs(dyom.getSpawnedActors()) do
    if
        lookup[dyom.getActorGang(actor)] and
        not isCharDead(dyom.getActorHandle(actor))
    then
      table.insert(actors, actor)
    end
  end
  return actors
end

local function checkGroupCondition(condition_func)
  local group = getPlayerGroup(PLAYER_HANDLE)

  local _, count_members = getGroupSize(group)

  -- Player is part of the group
  if not condition_func(PLAYER_PED) then
    return false
  end

  -- No need to check anything else
  if count_members == 0 then
    return true
  end

  for i = 0, 6 do
    local member = getGroupMember(group, i)
    if doesCharExist(member) and not isCharDead(member) then
      if not condition_func(member) then
        return false
      end
    end
  end
  return true
end

-- ------------------------------------------
-- Functions
-- ------------------------------------------

local function handleRequirements(actor_section, selected, entity)
  if not ini or not ini[actor_section] then
    return { issues = { "UNKNOWN_ERROR" }, message = "Something went wrong." }
  end

  local label = ini[actor_section]
  local return_value = { issues = {}, message = nil }

  local p_stats = {
    money = getPlayerMoney(0),
    health = getCharHealth(PLAYER_PED),
    armor = getCharArmour(PLAYER_PED),
    wanted = select(2, storeWantedLevel(PLAYER_HANDLE))
  }

  local requirements = {
    [R.MONEY_HIGHER_THAN] = {
      fail_msg = RM.MONEY_HIGHER_THAN,
      check = function(val) return p_stats.money >= val end
    },
    [R.MONEY_LOWER_THAN] = {
      fail_msg = RM.MONEY_LOWER,
      check = function(val) return p_stats.money <= val end
    },
    [R.HEALTH_ABOVE] = {
      fail_msg = RM.HEALTH_ABOVE,
      check = function(val) return p_stats.health > val end
    },
    [R.ACTOR_HEALTH_ABOVE] = {
      fail_msg = RM.ACTOR_HEALTH_ABOVE,
      check = function(val) return getCharHealth(entity) > val end
    },
    [R.HEALTH_BELOW] = {
      fail_msg = RM.HEALTH_BELOW,
      check = function(val) return p_stats.health < val end
    },
    [R.ACTOR_HEALTH_BELOW] = {
      fail_msg = RM.ACTOR_HEALTH_BELOW,
      check = function(val) return getCharHealth(entity) < val end
    },
    [R.ARMOR_ABOVE] = {
      fail_msg = RM.ARMOR_ABOVE,
      check = function(val) return p_stats.armor > val end
    },
    [R.ARMOR_BELOW] = {
      fail_msg = RM.ARMOR_BELOW,
      check = function(val) return p_stats.armor < val end
    },
    [R.WANTED_ABOVE] = {
      fail_msg = RM.WANTED_ABOVE,
      check = function(val) return p_stats.wanted > val end
    },
    [R.WANTED_BELOW] = {
      fail_msg = RM.WANTED_BELOW,
      check = function(val) return p_stats.wanted < val end
    },
    [R.WEAPON_ID] = {
      fail_msg = RM.WEAPON_ID,
      check = function(val)
        return hasCharGotWeapon(PLAYER_PED, val) and getAmmoInCharWeapon(PLAYER_PED, val) > 0
      end
    },
    [R.ACTOR_WEAPON_ID] = {
      fail_msg = RM.ACTOR_WEAPON_ID,
      check = function(val)
        return hasCharGotWeapon(entity, val) and getAmmoInCharWeapon(entity, val) > 0
      end
    },
    [R.NOT_HAVING_WEAPON_ID] = {
      fail_msg = RM.NOT_HAVING_WEAPON_ID,
      check = function(val)
        return not hasCharGotWeapon(PLAYER_PED, val)
      end
    },
    [R.ACTOR_NOT_HAVING_WEAPON_ID] = {
      fail_msg = RM.ACTOR_NOT_HAVING_WEAPON_ID,
      check = function(val)
        return not hasCharGotWeapon(entity, val)
      end
    },
    [R.ARMED_ANY] = {
      fail_msg = RM.ARMED_ANY,
      check = function() return isCharArmedAny(PLAYER_PED) end
    },
    [R.ACTOR_ARMED_ANY] = {
      fail_msg = RM.ACTOR_ARMED_ANY,
      check = function() return isCharArmedAny(entity) end
    },
    [R.ARMED_FIREARM] = {
      fail_msg = RM.ARMED_FIREARM,
      check = function() return isCharArmedFirearm(PLAYER_PED) end
    },
    [R.ACTOR_ARMED_FIREARM] = {
      fail_msg = RM.ACTOR_ARMED_FIREARM,
      check = function() return isCharArmedFirearm(entity) end
    },
    [R.UNARMED_STRICT] = {
      fail_msg = RM.UNARMED_STRICT,
      check = function() return not isCharArmedAny(PLAYER_PED) end
    },
    [R.ACTOR_UNARMED_STRICT] = {
      fail_msg = RM.ACTOR_UNARMED_STRICT,
      check = function() return not isCharArmedAny(entity) end
    },
    [R.UNARMED_REALISTIC] = {
      fail_msg = RM.UNARMED_REALISTIC,
      check = function() return isCharArmedRealistic(PLAYER_PED) end
    },
    [R.ACTOR_UNARMED_REALISTIC] = {
      fail_msg = RM.ACTOR_UNARMED_REALISTIC,
      check = function() return isCharArmedRealistic(entity) end
    },
    [R.ACTOR_SKIN_ID] = {
      fail_msg = RM.ACTOR_SKIN_ID,
      check = function(val) return getCharModel(entity) == val end
    },
    [R.PLAYER_SKIN_ID] = {
      fail_msg = RM.PLAYER_SKIN_ID,
      check = function(val) return getCharModel(PLAYER_PED) == val end
    },
    [R.DAYTIME] = {
      fail_msg = RM.DAYTIME,
      check = function()
        local h = getTimeOfDay()
        return h >= 6 and h < 21
      end
    },
    [R.NIGHTTIME] = {
      fail_msg = RM.NIGHTTIME,
      check = function()
        local h = getTimeOfDay()
        return h >= 21 or h < 6
      end
    },
    [R.OBJECTIVE_INDEX] = {
      fail_msg = RM.OBJECTIVE_INDEX,
      check = function(val) return dyom.getObjectiveIndex() == val end
    },
    [R.OBJECTIVE_INDEX_HIGHER_THAN] = {
      fail_msg = RM.OBJECTIVE_INDEX_HIGHER_THAN,
      check = function(val) return dyom.getObjectiveIndex() > val end
    },
    [R.OBJECTIVE_INDEX_LOWER_THAN] = {
      fail_msg = RM.OBJECTIVE_INDEX_LOWER_THAN,
      check = function(val) return dyom.getObjectiveIndex() < val end
    },
    [R.PLAYER_IN_VEHICLE] = {
      fail_msg = RM.PLAYER_IN_VEHICLE,
      check = function() return isCharInAnyCar(PLAYER_PED) end
    },
    [R.PLAYER_IN_CAR] = {
      fail_msg = RM.PLAYER_IN_CAR,
      check = function()
        return isCharInAnyCar(PLAYER_PED) and
            not isCharInAnyBoat(PLAYER_PED) and
            not isCharInAnyHeli(PLAYER_PED) and
            not isCharInAnyPlane(PLAYER_PED)
      end
    },
    [R.PLAYER_IN_BOAT] = {
      fail_msg = RM.PLAYER_IN_BOAT,
      check = function() return isCharInAnyBoat(PLAYER_PED) end
    },
    [R.PLAYER_IN_PLANE] = {
      fail_msg = RM.PLAYER_IN_PLANE,
      check = function() return isCharInAnyPlane(PLAYER_PED) end
    },
    [R.PLAYER_IN_HELICOPTER] = {
      fail_msg = RM.PLAYER_IN_HELICOPTER,
      check = function() return isCharInAnyHeli(PLAYER_PED) end
    },
    [R.PLAYER_IN_POLICE_VEHICLE] = {
      fail_msg = RM.PLAYER_IN_POLICE_VEHICLE,
      check = function() return isCharInAnyPoliceVehicle(PLAYER_PED) end
    },
    [R.PLAYER_NOT_IN_POLICE_VEHICLE] = {
      fail_msg = RM.PLAYER_NOT_IN_POLICE_VEHICLE,
      check = function() return not isCharInAnyPoliceVehicle(PLAYER_PED) end
    },
    [R.WHOLE_GANG_UNARMED_STRICT] = {
      fail_msg = RM.WHOLE_GANG_UNARMED_STRICT,
      check = function() return checkGroupCondition(function(m) return not isCharArmedAny(m) end) end
    },
    [R.WHOLE_GANG_UNARMED_REALISTIC] = {
      fail_msg = RM.WHOLE_GANG_UNARMED_REALISTIC,
      check = function() return checkGroupCondition(function(m) return isCharArmedRealistic(m) end) end
    },
    [R.WHOLE_GANG_ARMED_ANY] = {
      fail_msg = RM.WHOLE_GANG_ARMED_ANY,
      check = function() return checkGroupCondition(function(m) return isCharArmedAny(m) end) end
    },
    [R.WHOLE_GANG_ARMED_FIREARM] = {
      fail_msg = RM.WHOLE_GANG_ARMED_FIREARM,
      check = function() return checkGroupCondition(function(m) return isCharArmedFirearm(m) end) end
    },
    [R.WHOLE_GANG_HEALTH_ABOVE] = {
      fail_msg = RM.WHOLE_GANG_HEALTH_ABOVE,
      check = function(val) return checkGroupCondition(function(m) return getCharHealth(m) > val end) end
    },
    [R.WHOLE_GANG_HEALTH_BELOW] = {
      fail_msg = RM.WHOLE_GANG_HEALTH_BELOW,
      check = function(val) return checkGroupCondition(function(m) return getCharHealth(m) < val end) end
    },
    [R.PLAYER_IN_VEHICLE_ID] = {
      fail_msg = RM.PLAYER_IN_VEHICLE_ID,
      check = function(val)
        if not isCharInAnyCar(PLAYER_PED) then return false end
        local car = storeCarCharIsInNoSave(PLAYER_PED)
        return getCarModel(car) == val
      end
    },
    [R.PLAYER_IN_VEHICLE_SEAT] = {
      fail_msg = RM.PLAYER_IN_VEHICLE_SEAT,
      check = function(val)
        if not isCharInAnyCar(PLAYER_PED) then return false end
        local car = storeCarCharIsInNoSave(PLAYER_PED)
        local char = getCharInCarPassengerSeat(car, val)
        return char == PLAYER_PED
      end
    },
    [R.PLAYER_IN_DYOM_VEHICLE_ANY] = {
      fail_msg = RM.PLAYER_IN_DYOM_VEHICLE_ANY,
      check = function()
        local v_count = dyom.getCarCount()
        for i = 0, v_count - 1 do
          if isCharInCar(PLAYER_PED, dyom.getCarHandle(i)) then
            return true
          end
        end
        return false
      end
    },
    [R.PLAYER_IN_DYOM_VEHICLE_INDEX] = {
      fail_msg = RM.PLAYER_IN_DYOM_VEHICLE_INDEX,
      check = function(val)
        return isCharInCar(PLAYER_PED, dyom.getCarHandle(val))
      end
    },
    [R.GANG_SIZE_BELOW] = {
      fail_msg = RM.GANG_SIZE_BELOW,
      check = function(val)
        return select(2, getGroupSize(getPlayerGroup(PLAYER_HANDLE))) < val
      end
    },
    [R.GANG_SIZE_ABOVE] = {
      fail_msg = RM.GANG_SIZE_ABOVE,
      check = function(val)
        return select(2, getGroupSize(getPlayerGroup(PLAYER_HANDLE))) > val
      end
    },
    [R.NO_ENEMIES_ALIVE] = {
      fail_msg = RM.NO_ENEMIES_ALIVE,
      check = function() return #getAliveGangActors({ 24, 26 }) == 0 end
    },
    [R.NO_ENEMIES_NEARBY_RADIUS] = {
      fail_msg = RM.NO_ENEMIES_NEARBY_RADIUS,
      check = function(val)
        local alive_enemies = getAliveGangActors({ 24, 26 })
        for _, enemy in pairs(alive_enemies) do
          local ex, ey, ez = getCharCoordinates(dyom.getActorHandle(enemy))
          local ax, ay, az = getCharCoordinates(entity)

          if
              getDistanceBetweenCoords3d(ex, ey, ez, ax, ay, az) < val
          then
            return false
          end
        end
        return true
      end
    },
    [R.SATCHEL_CHARGES_PLANTED] = {
      fail_msg = RM.SATCHEL_CHARGES_PLANTED,
      check = function(val)
        local satchelCount = 0
        local allObjects = getAllObjects()
        for _, handle in ipairs(allObjects) do
          if doesObjectExist(handle) then
            local modelId = getObjectModel(handle)
            local isModelPickup = doesPickupExist(handle) == true
            if modelId == 363 and not isModelPickup then
              satchelCount = satchelCount + 1
            end
          end
        end
        return satchelCount >= val
      end
    }
  }

  for req_key, req_data in pairs(requirements) do
    local required_value = label[selected .. req_key]

    if required_value then
      if not req_data.check(required_value) then
        local issue_string = req_key
        if type(required_value) == "number" then
          issue_string = issue_string .. " (" .. required_value .. ")"
        end
        table.insert(return_value.issues, issue_string)
        return_value.message = label[selected .. req_key .. "_msg"] or req_data.fail_msg
      end
    end
  end

  return return_value
end

local function handleOutcomes(actor_section, selected, entity)
  if not ini or not ini[actor_section] then return {} end
  if not doesCharExist(entity) then return {} end

  local label = ini[actor_section]
  local outcomes = {}

  local outcome_handlers = {
    [O.GET_MONEY] = {
      sound = OS.GET_MONEY,
      action = function(val) givePlayerMoney(PLAYER_HANDLE, val) end
    },
    [O.LOSE_MONEY] = {
      sound = OS.LOSE_MONEY,
      action = function(val) givePlayerMoney(PLAYER_HANDLE, -val) end
    },
    [O.SET_MONEY] = {
      sound = OS.SET_MONEY,
      action = function(val)
        givePlayerMoney(PLAYER_HANDLE, -getPlayerMoney(0))
        givePlayerMoney(PLAYER_HANDLE, val)
      end
    },
    [O.LOSE_ALL_MONEY] = {
      sound = OS.LOSE_ALL_MONEY,
      action = function()
        givePlayerMoney(PLAYER_HANDLE, -getPlayerMoney(PLAYER_HANDLE))
      end
    },
    [O.GET_WEAPON_ID] = {
      sound = OS.GET_WEAPON,
      action = function(val)
        local ammo = label[selected .. O.GET_WEAPON_AMMO] or DEFAULT_AMMO
        giveWeaponToChar(PLAYER_PED, val, ammo)
      end
    },
    [O.GIVE_WEAPON_ID] = {
      sound = OS.GIVE_WEAPON,
      action = function(val)
        local ammo = label[selected .. O.GIVE_WEAPON_AMMO] or DEFAULT_AMMO
        giveWeaponToChar(entity, val, ammo)
      end
    },
    [O.GET_ACTOR_CURRENT_WEAPON] = {
      sound = OS.GET_ACTOR_CURRENT_WEAPON,
      action = function()
        local weapon_id = getCurrentCharWeapon(entity)
        local ammo = getAmmoInCharWeapon(entity, weapon_id)
        giveWeaponToChar(PLAYER_PED, weapon_id, ammo)
        removeWeaponFromChar(entity, weapon_id)
      end
    },
    [O.GIVE_CURRENT_WEAPON] = {
      sound = OS.GIVE_CURRENT_WEAPON,
      action = function()
        local weapon_id = getCurrentCharWeapon(PLAYER_PED)
        local ammo = getAmmoInCharWeapon(PLAYER_PED, weapon_id)
        giveWeaponToChar(entity, weapon_id, ammo)
        removeWeaponFromChar(PLAYER_PED, weapon_id)
      end
    },
    [O.GET_ACTOR_INVENTORY] = {
      sound = OS.GET_ACTOR_INVENTORY,
      action = function() transferInventory(entity, PLAYER_PED) end
    },
    [O.GIVE_INVENTORY] = {
      sound = OS.GIVE_INVENTORY,
      action = function() transferInventory(PLAYER_PED, entity) end
    },
    [O.KILL_ACTOR] = {
      sound = nil,
      action = function() taskDie(entity) end
    },
    [O.KILL_PLAYER] = {
      sound = nil,
      action = function() taskDie(PLAYER_PED) end
    },
    [O.HURT_ACTOR] = {
      sound = nil,
      action = function(val) damageChar(entity, val, false) end
    },
    [O.HURT_PLAYER] = {
      sound = nil,
      action = function(val) damageChar(PLAYER_PED, val, false) end
    },
    [O.HEAL_ACTOR] = {
      sound = nil,
      action = function(val) setCharHealth(entity, getCharHealth(entity) + val) end
    },
    [O.HEAL_PLAYER] = {
      sound = nil,
      action = function(val) setCharHealth(PLAYER_PED, getCharHealth(PLAYER_PED) + val) end
    },
    [O.SET_ACTOR_HEALTH] = {
      sound = nil,
      action = function(val) setCharHealth(entity, val) end
    },
    [O.SET_PLAYER_HEALTH] = {
      sound = nil,
      action = function(val) setCharHealth(PLAYER_PED, val) end
    },
    [O.GET_ARMOR] = {
      sound = nil,
      action = function() addArmourToChar(PLAYER_PED, 9999) end
    },
    [O.RECRUIT_ACTOR] = {
      sound = nil,
      action = function() setGroupMember(getPlayerGroup(PLAYER_HANDLE), entity) end
    },
    [O.DISBAND_ACTOR] = {
      sound = nil,
      action = function() removeCharFromGroup(entity) end
    },
    [O.MAKE_ENEMY] = {
      sound = nil,
      action = function() setCharRelationship(entity, 4, 0) end
    },
    [O.MAKE_FRIEND] = {
      sound = nil,
      action = function() setCharRelationship(entity, 0, 0) end
    },
    [O.MAKE_NEUTRAL] = {
      sound = nil,
      action = function() setCharRelationship(entity, 2, 0) end
    },
    [O.HOLD_POSITION] = {
      sound = nil,
      action = function() taskStayInSamePlace(entity, true) end
    },
    [O.UNHOLD_POSITION] = {
      sound = nil,
      action = function() taskStayInSamePlace(entity, false) end
    },
  }

  for out_key, out_data in pairs(outcome_handlers) do
    local outcome_value = label[selected .. out_key]

    if outcome_value then
      out_data.action(outcome_value)
      local outcome_string = out_key
      if type(outcome_value) == "number" then
        outcome_string = outcome_string .. " (" .. outcome_value .. ")"
      end
      table.insert(outcomes, outcome_string)
      playSound(out_data.sound)
    end
  end

  return outcomes
end

local function handleHelpDisplay(actor_section)
  local selectedItem = nil

  if selectedItem == nil then
    local sel = getMenuItemSelected(menu_handle) + 1
    local help_message_string = sel .. "_help"
    if ini ~= nil and ini[actor_section][help_message_string] ~= nil then
      local help_message = ini[actor_section][help_message_string]
      selectedItem = getMenuItemSelected(menu_handle)
      setGxtEntry("DVNH", help_message)
      printHelpForever("DVNH")
    end
  end

  if selectedItem ~= getMenuItemSelected(menu_handle) then
    selectedItem = nil
    clearHelp()
  end
end

local function setupActors()
  if ini == nil then
    return
  end

  -- Reset actors
  actor_dvn_active = {}
  actor_names = {}

  for i = 0, (MAX_ACTORS - 1) do
    local ini_index = i + 1
    local actor_section = "actor_" .. ini_index

    if ini[actor_section] ~= nil then
      actor_dvn_active[i] = true
      actor_names[i] = ini[actor_section].name or "person"
      print("Actor " .. ini_index .. ": " .. actor_names[i])
    else
      actor_dvn_active[i] = false
    end
  end
end

local function loadConfig()
  local sd = dyom.getSD()
  if not sd then return end

  -- Load the config
  ini = inicfg.load(default_ini, sd)

  if ini then
    dvn_enabled = true
    print("Loaded " .. sd .. ".ini")
    setupActors()
  else
    dvn_enabled = false
    print("Failed to load " .. sd .. ".ini")
  end
end

local function leaveInteraction(cutscene)
  clearHelp()
  setPlayerControl(PLAYER_HANDLE, true)
  if cutscene == 1 then
    switchWidescreen(false)
    restoreCameraJumpcut()
  end
end

local function startInteraction(actor_section, selected, entity)
  if ini == nil then return end

  local cutscene = ini[actor_section]["cutscene"] or 1

  if cutscene == 1 then
    attachCameraToCharLookAtChar(PLAYER_PED, 2.00, 2.00, 1.00, entity, 0.0, 2)
    switchWidescreen(true)
  else
    setPlayerControl(PLAYER_HANDLE, true)
  end

  taskTurnCharToFaceChar(PLAYER_PED, entity)
  taskTurnCharToFaceChar(entity, PLAYER_PED)

  local requirements = handleRequirements(actor_section, selected, entity)

  if #requirements.issues > 0 then
    local wait_time = calcWait(requirements.message)
    print(
      "Player does not meet " ..
      #requirements.issues ..
      " requirement(s) (" ..
      table.concat(requirements.issues, ", ")
      .. ")"
    )
    printStringNow(requirements.message, wait_time)
    wait(wait_time)
    clearPrints()
  else
    print("Player meets all requirements for this interaction")

    for i = 1, MAX_DIALOGUES do
      local label = selected .. "_" .. i

      if ini ~= nil and ini[actor_section][label] ~= nil then
        local ifp_label = selected .. "_" .. i .. "_ifp"
        local anim_label = selected .. "_" .. i .. "_anim"
        local speaker = selected .. "_" .. i .. "_speaker"
        local reply_text = ini[actor_section][label]
        local wait_time = calcWait(reply_text)

        if
            ini[actor_section][anim_label] ~= nil and
            ini[actor_section][ifp_label] ~= nil
        then
          local player_speaks = ini[actor_section][speaker] and ini[actor_section][speaker] == 0
          if cutscene == 0 and player_speaks then
            taskPlayAnimSecondary(
              player_speaks and PLAYER_PED or entity,
              ini[actor_section][anim_label],
              ini[actor_section][ifp_label],
              4.0, false, false, false, false, wait_time
            )
          else
            taskPlayAnim(
              player_speaks and PLAYER_PED or entity,
              ini[actor_section][anim_label],
              ini[actor_section][ifp_label],
              4.0, false, false, false, false, wait_time
            )
          end
        end

        printStringNow(reply_text, wait_time)
        wait(wait_time)
        clearPrints()
      end
    end
  end

  leaveInteraction(cutscene)

  local outcomes = handleOutcomes(actor_section, selected, entity)

  if #outcomes > 0 then
    print(
      "Interaction ended with " ..
      #outcomes ..
      " outcome(s) (" ..
      table.concat(outcomes, ", ")
      .. ")"
    )
  else
    print("Interaction ended with no outcomes")
  end
end


local function handleMenuInput(actor_section, entity)
  if ini == nil then
    return
  end

  while true do
    wait(0)

    if isButtonPressed(PLAYER_HANDLE, 15) then
      deleteMenu(menu_handle)
      print("Player left interaction")
      taskStayInSamePlace(entity, false)
      leaveInteraction()
      return
    end

    if isButtonPressed(PLAYER_HANDLE, 16) then
      local selected = getMenuItemSelected(menu_handle) + 1
      deleteMenu(menu_handle)
      clearPrints()
      clearHelp()

      print(
        "Player selected: " ..
        selected ..
        " (" ..
        ini[actor_section][selected] ..
        ")"
      )

      startInteraction(actor_section, selected, entity)

      return
    end

    handleHelpDisplay(actor_section)
  end
end

local function createInteractionMenu(actor_section, name, entity)
  if ini == nil then return end

  setPlayerControl(PLAYER_HANDLE, false)
  setGxtEntry("DVNM", name)

  menu_handle = createMenu("DVNM", 18.0, 170.0, 200.0, 1, true, true, 0)

  for i = 1, MAX_MENU_CHOICES do
    if ini[actor_section][i] ~= nil then
      setGxtEntry("DVN" .. i, ini[actor_section][i])
    else
      activateMenuItem(menu_handle, i - 1, false)
    end
  end

  setMenuColumn(
    menu_handle, 0, "DUMMY", "DVN1",
    "DVN2", "DVN3", "DVN4", "DVN5", "DVN6",
    "DVN7", "DVN8", "DVN9", "DVN10", "DUMMY", "DUMMY"
  )

  taskTurnCharToFaceChar(PLAYER_PED, entity)
  taskTurnCharToFaceChar(entity, PLAYER_PED)
  taskStayInSamePlace(entity, true)

  handleMenuInput(actor_section, entity)
end

-- --------------------------
-- DYOM Methods
-- --------------------------

dyom.onMissionStart = function()
  loadConfig()
end

dyom.onMissionEnd = function(passed)
  if menu_handle then
    deleteMenu(menu_handle)
  end
end

dyom.onMissionTick = function()
  -- Lazy loading: If script was reload mid-mission, ini will be nil.
  -- We check if we are in a dyom mission and load the config.
  -- We use this to reload ini in development/design testing
  if ini == nil and dyom.getSD() ~= nil then
    loadConfig()
  end

  -- If still failed to load ini, stop here
  if dvn_enabled == false or ini == nil then
    return
  end

  if testCheat(RESET_INI_CHEAT) then
    print("Reloading DNV script...")
    printHelpString("Reloading DNV script...")
    thisScript():reload()
  end

  for i = 0, (MAX_ACTORS - 1) do
    local ini_index = i + 1
    local actor = dyom.getActorHandle(i)
    local actor_section = "actor_" .. ini_index
    local actor_name = actor_names[i]

    if isActorValidEntity(i) == true then
      if
          shouldDisableInteraction(i) == false and
          locateCharAnyMeansChar3d(
            PLAYER_PED,
            actor,
            ini[actor_section]["radius"] or ACTOR_INTERACTION_RADIUS,
            ini[actor_section]["radius"] or ACTOR_INTERACTION_RADIUS,
            ini[actor_section]["radius"] or ACTOR_INTERACTION_RADIUS,
            ini[actor_section]["corona"] ~= nil or false
          )
      then
        clearPrints()
        printStringNow(
          buildInteractionString(
            ini["dvn"]["default_actor_interaction_message"],
            actor_name),
          300
        )
        if isKeyDown(0x45) then
          print("Player started interaction with " .. actor_name)
          menu_handle = createInteractionMenu(
            actor_section, actor_name, dyom.getActorHandle(i)
          )
        end
      end
    end
  end
end

-- ------------------------------------------
-- Main
-- ------------------------------------------

function main()
  wait(1000)

  while true do
    wait(0)

    if dyom.getSD() == nil then
      goto continue_loop
    end


    cfg.vignetteRound = 0.4 -- Perfect circle
    cfg.vignetteStart = 1.0 -- Vignette starts closer to the center
    cfg.vignetteWidth = 1.0 -- Soft edge gradient
    cfg.vignetteAlpha = 0.9 -- Make the vignette dark
    cfg.vignetteMode = 1

    dyom.init(
      dyom.onMissionStart,
      dyom.onMissionEnd,
      dyom.onObjectiveStart,
      dyom.onObjectiveEnd,
      dyom.onMissionTick,
      dyom.onTick
    )

    ::continue_loop::
  end
end
