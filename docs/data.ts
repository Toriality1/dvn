import { DocCategory } from './types';

export const docData: DocCategory[] = [
  {
    id: 'intro',
    title: 'Introduction',
    sections: [
      {
        id: 'overview',
        title: 'Overview',
        description: 'This document describes the INI configuration system for the DVN (Dialogues and interactions for DYOM) script. The INI file is named after the mission\'s SD file (e.g., mission.sd → mission.ini).',
      },
      {
        id: 'file-structure',
        title: 'File Structure',
        description: 'The standard template structure for the configuration file.',
        codeBlock: `[dvn]
disable_outcome_sounds=1
default_actor_interaction_message=Press ~y~E~w~ to interact with <name>

[actor_1]
name=person
; Dialogue and interaction configuration here`
      }
    ]
  },
  {
    id: 'base-settings',
    title: 'General Settings',
    sections: [
      {
        id: 'dvn-global',
        title: '[dvn] - Global Settings',
        tableHeaders: ['Entry', 'Type', 'Default', 'Description', 'Implemented'],
        rows: [
          { entry: 'disable_outcome_sounds', type: 'Integer', default: '1', description: 'Disables outcome sound effects (1=disable, 0=enable)', implemented: true },
          { entry: 'default_actor_interaction_message', type: 'String', default: '"Press ~y~E~w~ to interact with <name>"', description: 'Message shown when near interactable actors. <name> is replaced with actor\'s name', implemented: true },
        ]
      },
      {
        id: 'actor-settings',
        title: '[actor_X] - Per-Actor Settings',
        description: 'Replace X with actor index (1-100).',
        tableHeaders: ['Entry', 'Type', 'Default', 'Description', 'Implemented'],
        rows: [
          { entry: 'name', type: 'String', default: '"person"', description: 'Actor\'s display name', implemented: true },
          { entry: 'radius', type: 'Float', default: '1.5', description: 'Interaction detection radius in meters', implemented: true },
          { entry: 'corona', type: 'Boolean', default: 'False', description: 'Display a red corona around the actor', implemented: true },
          { entry: 'disable_when_alive', type: 'Integer', default: '0', description: 'Disables interaction when actor is alive (1=disable)', implemented: true },
          { entry: 'disable_when_dead', type: 'Integer', default: '0', description: 'Disables interaction when actor is dead (1=disable)', implemented: true },
          { entry: 'disable_when_shooting', type: 'Integer', default: '0', description: 'Disables interaction when actor is shooting (1=disable)', implemented: false },
          { entry: 'cutscene', type: 'Integer', default: '1', description: 'Enables cutscene camera during dialogue (1=enabled)', implemented: true },
        ]
      }
    ]
  },
  {
    id: 'dialogue-config',
    title: 'Dialogue Configuration',
    sections: [
      {
        id: 'menu-options',
        title: 'Menu Options (1-10)',
        description: 'Each actor can have up to 10 dialogue options.',
        tableHeaders: ['Entry Pattern', 'Type', 'Description', 'Implemented'],
        rows: [
          { entry: '1', type: 'String', description: 'Text for menu option 1', implemented: true },
          { entry: '2', type: 'String', description: 'Text for menu option 2', implemented: true },
          { entry: '...', type: '...', description: '...', implemented: true },
          { entry: '10', type: 'String', description: 'Text for menu option 10', implemented: true },
        ]
      },
      {
        id: 'dialogue-lines',
        title: 'Dialogue Lines',
        tableHeaders: ['Entry Pattern', 'Type', 'Description', 'Implemented'],
        rows: [
          { entry: '1_1', type: 'String', description: 'First dialogue line for option 1', implemented: true },
          { entry: '1_2', type: 'String', description: 'Second dialogue line for option 1', implemented: true },
          { entry: '...', type: '...', description: '...', implemented: true },
          { entry: 'N_M', type: 'String', description: 'Mth dialogue line for option N', implemented: true },
        ]
      },
      {
        id: 'dialogue-animations',
        title: 'Dialogue Animations',
        tableHeaders: ['Entry Pattern', 'Type', 'Description', 'Implemented'],
        rows: [
          { entry: 'N_M_ifp', type: 'String', description: 'IFP animation file name', implemented: true },
          { entry: 'N_M_anim', type: 'String', description: 'Animation name within IFP', implemented: true },
          { entry: 'N_M_speaker', type: 'Integer', description: 'Who speaks (0=Player, 1=Actor)', implemented: true },
        ]
      },
      {
        id: 'help-text',
        title: 'Help Text',
        tableHeaders: ['Entry Pattern', 'Type', 'Description', 'Implemented'],
        rows: [
          { entry: 'N_help', type: 'String', description: 'Help text shown when hovering over option N', implemented: true },
        ]
      }
    ]
  },
  {
    id: 'requirements',
    title: 'Requirements System',
    sections: [
      {
        id: 'req-monetary',
        title: 'Monetary Requirements',
        tableHeaders: ['Requirement', 'Type', 'Default Message', 'Description', 'Implemented'],
        rows: [
          { entry: '_requires_money_higher_than', type: 'Integer', default: '"You don\'t have enough money for this."', description: 'Player money must be ≥ value', implemented: true },
          { entry: '_requires_money_lower_than', type: 'Integer', default: '"You have too much money for this."', description: 'Player money must be ≤ value', implemented: true },
        ]
      },
      {
        id: 'req-weapon',
        title: 'Weapon Requirements',
        tableHeaders: ['Requirement', 'Type', 'Default Message', 'Description', 'Implemented'],
        rows: [
          { entry: '_requires_weapon_id', type: 'Integer', default: '"You don\'t have the right weapon for this."', description: 'Player must have specified weapon', implemented: true },
          { entry: '_requires_actor_weapon_id', type: 'Integer', default: '"I need the right weapon for this."', description: 'Actor must have specified weapon', implemented: true },
          { entry: '_requires_not_having_weapon_id', type: 'Integer', default: '"You already have that weapon."', description: 'Player must NOT have specified weapon', implemented: true },
          { entry: '_requires_actor_not_having_weapon_id', type: 'Integer', default: '"I already have that weapon."', description: 'Actor must NOT have specified weapon', implemented: true },
          { entry: '_requires_armed_any', type: 'Boolean', default: '"You need to be armed for this."', description: 'Player must have any weapon', implemented: true },
          { entry: '_requires_actor_armed_any', type: 'Boolean', default: '"I need to be armed for this."', description: 'Actor must have any weapon', implemented: true },
          { entry: '_requires_armed_firearm', type: 'Boolean', default: '"You need a firearm for this."', description: 'Player must have firearm', implemented: true },
          { entry: '_requires_actor_armed_firearm', type: 'Boolean', default: '"I need a firearm for this."', description: 'Actor must have firearm', implemented: true },
          { entry: '_requires_unarmed_strict', type: 'Boolean', default: '"You need to be totally unarmed for this."', description: 'Player must have NO weapons', implemented: true },
          { entry: '_requires_actor_unarmed_strict', type: 'Boolean', default: '"I need to be totally unarmed for this."', description: 'Actor must have NO weapons', implemented: true },
          { entry: '_requires_unarmed_realistic', type: 'Boolean', default: '"You cannot carry a gun to do this."', description: 'Player can\'t have firearms/dangerous melee', implemented: true },
          { entry: '_requires_actor_unarmed_realistic', type: 'Boolean', default: '"I cannot carry a gun to do this."', description: 'Actor can\'t have firearms/dangerous melee', implemented: true },
        ]
      },
      {
        id: 'req-health',
        title: 'Health/Armor Requirements',
        tableHeaders: ['Requirement', 'Type', 'Default Message', 'Description', 'Implemented'],
        rows: [
          { entry: '_requires_health_above', type: 'Integer', default: '"You\'re too hurt for this."', description: 'Player health must be > value', implemented: true },
          { entry: '_requires_actor_health_above', type: 'Integer', default: '"I\'m too hurt for this."', description: 'Actor health must be > value', implemented: true },
          { entry: '_requires_health_below', type: 'Integer', default: '"You\'re already healthy enough for this."', description: 'Player health must be < value', implemented: true },
          { entry: '_requires_actor_health_below', type: 'Integer', default: '"I\'m already healthy enough for this."', description: 'Actor health must be < value', implemented: true },
          { entry: '_requires_armor_above', type: 'Integer', default: '"You\'re not armored enough for this."', description: 'Player armor must be > value', implemented: true },
          { entry: '_requires_armor_below', type: 'Integer', default: '"You\'re too armored for this."', description: 'Player armor must be < value', implemented: true },
        ]
      },
      {
        id: 'req-wanted',
        title: 'Wanted Level Requirements',
        tableHeaders: ['Requirement', 'Type', 'Default Message', 'Description', 'Implemented'],
        rows: [
          { entry: '_requires_wanted_level_above', type: 'Integer', default: '"We need more police in our tail for this."', description: 'Wanted level must be > value', implemented: true },
          { entry: '_requires_wanted_level_below', type: 'Integer', default: '"We can\'t do this while there\'s too many cops around."', description: 'Wanted level must be < value', implemented: true },
        ]
      },
      {
        id: 'req-relationship',
        title: 'Relationship Requirements',
        tableHeaders: ['Requirement', 'Type', 'Default Message', 'Description', 'Implemented'],
        rows: [
          { entry: '_requires_be_friend', type: 'Boolean', default: '"We are not friends."', description: 'Actor must be friend (relationship 0)', implemented: false },
          { entry: '_requires_be_neutral', type: 'Boolean', default: '"I can\'t do this."', description: 'Actor must be neutral (relationship 2)', implemented: false },
          { entry: '_requires_be_enemy', type: 'Boolean', default: '"I can\'t do this."', description: 'Actor must be enemy (relationship 4)', implemented: false },
        ]
      },
      {
        id: 'req-gang',
        title: 'Gang Requirements',
        tableHeaders: ['Requirement', 'Type', 'Default Message', 'Description', 'Implemented'],
        rows: [
          { entry: '_requires_whole_gang_unarmed_strict', type: 'Boolean', default: '"You all gonna have to be unarmed for this."', description: 'Entire gang must have NO weapons', implemented: true },
          { entry: '_requires_whole_gang_unarmed_realistic', type: 'Boolean', default: '"You all gonna have to be unarmed for this."', description: 'Entire gang can\'t have firearms/dangerous melee', implemented: false },
          { entry: '_requires_whole_gang_armed_any', type: 'Boolean', default: '"You all gonna need to be armed for this."', description: 'Entire gang must have any weapons', implemented: true },
          { entry: '_requires_whole_gang_armed_firearm', type: 'Boolean', default: '"You all gonna need a firearm for this."', description: 'Entire gang must have firearms', implemented: true },
          { entry: '_requires_whole_gang_health_above', type: 'Integer', default: '"You all gonna need to be healthy for this."', description: 'All gang members health > value', implemented: true },
          { entry: '_requires_whole_gang_health_below', type: 'Integer', default: '"You don\'t need this."', description: 'All gang members health < value', implemented: true },
          { entry: '_requires_gang_size_above', type: 'Integer', default: '"You have too many members around for this."', description: 'Gang size must be > value', implemented: true },
          { entry: '_requires_gang_size_below', type: 'Integer', default: '"You gonna have to recruit more gang members for this."', description: 'Gang size must be < value', implemented: true },
        ]
      },
      {
        id: 'req-vehicle',
        title: 'Vehicle Requirements',
        tableHeaders: ['Requirement', 'Type', 'Default Message', 'Description', 'Implemented'],
        rows: [
          { entry: '_requires_player_in_vehicle', type: 'Boolean', default: '"You need a vehicle for this."', description: 'Player must be in any vehicle', implemented: true },
          { entry: '_requires_player_owns_vehicle', type: 'Boolean', default: '"You need a vehicle for this."', description: 'Player must own current vehicle', implemented: false },
          { entry: '_requires_player_in_vehicle_id', type: 'Integer', default: '"You need the right vehicle for this."', description: 'Player must be in specified vehicle model', implemented: true },
          { entry: '_requires_player_owns_vehicle_id', type: 'Integer', default: '"You need the right vehicle for this."', description: 'Player must own specified vehicle model', implemented: false },
          { entry: '_requires_player_in_dyom_vehicle_any', type: 'Boolean', default: '"You need a vehicle for this."', description: 'Player must be in DYOM-placed vehicle', implemented: false },
          { entry: '_requires_player_in_dyom_vehicle_index', type: 'Integer', default: '"You need the right vehicle for this."', description: 'Player must be in specific DYOM vehicle', implemented: false },
          { entry: '_requires_player_in_vehicle_seat', type: 'Integer', default: '"You need to be in the right seat for this."', description: 'Player must be in specified seat (0-7)', implemented: true },
          { entry: '_requires_player_in_car', type: 'Boolean', default: '"You need to be in a car."', description: 'Player must be in a car', implemented: true },
          { entry: '_requires_player_owns_car', type: 'Boolean', default: '"You need to have a car."', description: 'Player must own a car', implemented: false },
          { entry: '_requires_player_in_boat', type: 'Boolean', default: '"You need to be in a boat."', description: 'Player must be in a boat', implemented: true },
          { entry: '_requires_player_owns_boat', type: 'Boolean', default: '"You need to own a boat."', description: 'Player must own a boat', implemented: false },
          { entry: '_requires_player_in_plane', type: 'Boolean', default: '"You need to be in a plane."', description: 'Player must be in a plane', implemented: true },
          { entry: '_requires_player_owns_plane', type: 'Boolean', default: '"You need to own a plane."', description: 'Player must own a plane', implemented: false },
          { entry: '_requires_player_in_helicopter', type: 'Boolean', default: '"You need to be in a helicopter."', description: 'Player must be in a helicopter', implemented: true },
          { entry: '_requires_player_owns_helicopter', type: 'Boolean', default: '"You need to own a helicopter."', description: 'Player must own a helicopter', implemented: false },
          { entry: '_requires_player_in_police_vehicle', type: 'Boolean', default: '"You need to be in a police vehicle for this."', description: 'Player must be in police vehicle', implemented: true },
          { entry: '_requires_player_not_in_police_vehicle', type: 'Boolean', default: '"I can\'t talk to you while you are in a police vehicle."', description: 'Player must NOT be in police vehicle', implemented: true },
          { entry: '_requires_player_in_bike', type: 'Boolean', default: '"You need to be in a bike."', description: 'Player must be on a motorcycle', implemented: true },
          { entry: '_requires_player_owns_bike', type: 'Boolean', default: '"You need to own a bike."', description: 'Player must own a motorcycle', implemented: false },
          { entry: '_requires_player_in_bicycle', type: 'Boolean', default: '"You need to be in a bicycle."', description: 'Player must be on a bicycle', implemented: true },
          { entry: '_requires_player_owns_bicycle', type: 'Boolean', default: '"You need to own a bicycle."', description: 'Player must own a bicycle', implemented: false },
        ]
      },
      {
        id: 'req-environment',
        title: 'Environmental Requirements',
        tableHeaders: ['Requirement', 'Type', 'Default Message', 'Description', 'Implemented'],
        rows: [
          { entry: '_requires_no_enemies_nearby_radius', type: 'Float', default: '"We can\'t do this. There are too many enemies nearby."', description: 'No enemies within specified radius', implemented: false },
          { entry: '_requires_no_enemies_alive', type: 'Boolean', default: '"We can\'t do this until there are enemies alive."', description: 'No enemies alive', implemented: false },
          { entry: '_requires_daytime', type: 'Boolean', default: '"We can\'t do this during the night."', description: 'Must be daytime (6:00-20:59)', implemented: true },
          { entry: '_requires_nighttime', type: 'Boolean', default: '"We can\'t do this during the day."', description: 'Must be nighttime (21:00-5:59)', implemented: true },
        ]
      },
      {
        id: 'req-mission',
        title: 'Mission Requirements',
        tableHeaders: ['Requirement', 'Type', 'Default Message', 'Description', 'Implemented'],
        rows: [
          { entry: '_requires_objective_index', type: 'Integer', default: '"I can\'t do this right now."', description: 'Current objective must equal value', implemented: true },
          { entry: '_requires_objective_index_higher_than', type: 'Integer', default: '"I can\'t do this right now."', description: 'Current objective must be > value', implemented: true },
          { entry: '_requires_objective_index_lower_than', type: 'Integer', default: '"I can\'t do this right now."', description: 'Current objective must be < value', implemented: true },
          { entry: '_requires_satchel_charges_planted', type: 'Integer', default: '"You gotta plant more satchels."', description: 'Satchels planted must be ≥ value', implemented: false },
          { entry: '_requires_satchel_charges_detonated', type: 'Integer', default: '"You gotta detonate more satchels."', description: 'Satchels detonated must be ≥ value', implemented: false },
        ]
      },
      {
        id: 'req-skin',
        title: 'Skin/Appearance Requirements',
        tableHeaders: ['Requirement', 'Type', 'Default Message', 'Description', 'Implemented'],
        rows: [
          { entry: '_requires_actor_skin_id', type: 'Integer', default: '"I\'m not disguised for this."', description: 'Actor must have specified skin ID', implemented: true },
          { entry: '_requires_player_skin_id', type: 'Integer', default: '"You\'re not disguised for this."', description: 'Player must have specified skin ID', implemented: true },
        ]
      },
      {
        id: 'req-custom',
        title: 'Custom Requirement Messages',
        description: 'For any requirement, you can add a custom message by appending _msg.',
        codeBlock: `1_requires_money_higher_than=1000
1_requires_money_higher_than_msg=You need at least $1000 to buy this item.`,
        tableHeaders: [],
        rows: []
      }
    ]
  },
  {
    id: 'outcomes',
    title: 'Outcomes System',
    sections: [
      {
        id: 'out-monetary',
        title: 'Monetary Outcomes',
        tableHeaders: ['Outcome', 'Type', 'Sound ID', 'Description', 'Implemented'],
        rows: [
          { entry: '_outcome_get_money', type: 'Integer', soundId: '1083', description: 'Give money to player', implemented: true },
          { entry: '_outcome_lose_money', type: 'Integer', soundId: '1084', description: 'Take money from player', implemented: true },
          { entry: '_outcome_set_money', type: 'Integer', soundId: '1083', description: 'Set player\'s money to amount', implemented: true },
          { entry: '_outcome_lose_all_money', type: 'Boolean', soundId: '1084', description: 'Take all player\'s money', implemented: true },
        ]
      },
      {
        id: 'out-weapon',
        title: 'Weapon Outcomes',
        tableHeaders: ['Outcome', 'Type', 'Sound ID', 'Description', 'Implemented'],
        rows: [
          { entry: '_outcome_get_weapon_id', type: 'Integer', soundId: '1150', description: 'Give weapon to player', implemented: true },
          { entry: '_outcome_get_weapon_ammo', type: 'Integer', soundId: '-', description: 'Ammo amount (used with get_weapon_id)', implemented: true },
          { entry: '_outcome_give_weapon_id', type: 'Integer', soundId: '1150', description: 'Give weapon to actor', implemented: true },
          { entry: '_outcome_give_weapon_ammo', type: 'Integer', soundId: '-', description: 'Ammo amount (used with give_weapon_id)', implemented: true },
          { entry: '_outcome_get_actor_current_weapon', type: 'Boolean', soundId: '1150', description: 'Take actor\'s current weapon', implemented: true },
          { entry: '_outcome_get_actor_inventory', type: 'Boolean', soundId: '1150', description: 'Take all actor\'s weapons', implemented: true },
          { entry: '_outcome_give_current_weapon', type: 'Boolean', soundId: '1084', description: 'Give player\'s current weapon to actor', implemented: true },
          { entry: '_outcome_give_inventory', type: 'Boolean', soundId: '1084', description: 'Give all player\'s weapons to actor', implemented: true },
        ]
      },
      {
        id: 'out-health',
        title: 'Health Outcomes',
        tableHeaders: ['Outcome', 'Type', 'Sound ID', 'Description', 'Implemented'],
        rows: [
          { entry: '_outcome_kill_player', type: 'Boolean', soundId: 'None', description: 'Kill player', implemented: true },
          { entry: '_outcome_kill_actor', type: 'Boolean', soundId: 'None', description: 'Kill actor', implemented: true },
          { entry: '_outcome_hurt_player', type: 'Integer', soundId: 'None', description: 'Damage player by amount', implemented: true },
          { entry: '_outcome_hurt_actor', type: 'Integer', soundId: 'None', description: 'Damage actor by amount', implemented: true },
          { entry: '_outcome_heal_player', type: 'Integer', soundId: 'None', description: 'Heal player by amount', implemented: true },
          { entry: '_outcome_heal_actor', type: 'Integer', soundId: 'None', description: 'Heal actor by amount', implemented: true },
          { entry: '_outcome_set_actor_health', type: 'Integer', soundId: 'None', description: 'Set actor\'s health to amount', implemented: true },
          { entry: '_outcome_set_player_health', type: 'Integer', soundId: 'None', description: 'Set player\'s health to amount', implemented: true },
          { entry: '_outcome_get_armor', type: 'Boolean', soundId: 'None', description: 'Give player full armor', implemented: true },
        ]
      },
      {
        id: 'out-gang',
        title: 'Gang/Relationship Outcomes',
        tableHeaders: ['Outcome', 'Type', 'Sound ID', 'Description', 'Implemented'],
        rows: [
          { entry: '_outcome_recruit_actor', type: 'Boolean', soundId: 'None', description: 'Add actor to player\'s gang', implemented: true },
          { entry: '_outcome_disband_actor', type: 'Boolean', soundId: 'None', description: 'Remove actor from gang', implemented: true },
          { entry: '_outcome_make_enemy', type: 'Boolean', soundId: 'None', description: 'Make actor enemy (relationship 4)', implemented: true },
          { entry: '_outcome_make_friend', type: 'Boolean', soundId: 'None', description: 'Make actor friend (relationship 0)', implemented: true },
          { entry: '_outcome_make_neutral', type: 'Boolean', soundId: 'None', description: 'Make actor neutral (relationship 2)', implemented: true },
        ]
      },
      {
        id: 'out-combat',
        title: 'Combat/Task Outcomes',
        tableHeaders: ['Outcome', 'Type', 'Sound ID', 'Description', 'Implemented'],
        rows: [
          { entry: '_outcome_hold_position', type: 'Boolean', soundId: 'None', description: 'Actor holds position', implemented: true },
          { entry: '_outcome_unhold_position', type: 'Boolean', soundId: 'None', description: 'Actor stops holding position', implemented: true },
          { entry: '_outcome_attack_nearest_enemy', type: 'Boolean', soundId: 'None', description: 'Actor attacks nearest enemy', implemented: false },
          { entry: '_outcome_attack_nearest_friend', type: 'Boolean', soundId: 'None', description: 'Actor attacks nearest friend', implemented: false },
          { entry: '_outcome_attack_nearest_neutral', type: 'Boolean', soundId: 'None', description: 'Actor attacks nearest neutral', implemented: false },
          { entry: '_outcome_attack_dyom_actor', type: 'Integer', soundId: 'None', description: 'Actor attacks specific DYOM actor', implemented: false },
          { entry: '_outcome_attack_nearest_dyom_actor', type: 'Boolean', soundId: 'None', description: 'Actor attacks nearest DYOM actor', implemented: false },
          { entry: '_outcome_follow_nearest_enemy', type: 'Boolean', soundId: 'None', description: 'Actor follows nearest enemy', implemented: false },
          { entry: '_outcome_follow_nearest_friend', type: 'Boolean', soundId: 'None', description: 'Actor follows nearest friend', implemented: false },
          { entry: '_outcome_follow_nearest_neutral', type: 'Boolean', soundId: 'None', description: 'Actor follows nearest neutral', implemented: false },
          { entry: '_outcome_follow_dyom_actor', type: 'Integer', soundId: 'None', description: 'Actor follows specific DYOM actor', implemented: false },
          { entry: '_outcome_follow_nearest_dyom_actor', type: 'Boolean', soundId: 'None', description: 'Actor follows nearest DYOM actor', implemented: false },
          { entry: '_outcome_insta_kill_dyom_actor', type: 'Integer', soundId: 'None', description: 'Instantly kill DYOM actor', implemented: false },
          { entry: '_outcome_ressurect_dyom_actor', type: 'Integer', soundId: 'None', description: 'Resurrect DYOM actor', implemented: false },
          { entry: '_outcome_remove_whole_gang_inventory', type: 'Boolean', soundId: 'None', description: 'Remove all weapons from gang', implemented: false },
          { entry: '_outcome_kill_whole_gang', type: 'Boolean', soundId: 'None', description: 'Kill entire gang', implemented: false },
          { entry: '_outcome_kill_all_enemies', type: 'Boolean', soundId: 'None', description: 'Kill all enemies', implemented: false },
        ]
      },
      {
        id: 'out-vehicle',
        title: 'Vehicle Outcomes',
        tableHeaders: ['Outcome', 'Type', 'Sound ID', 'Description', 'Implemented'],
        rows: [
          { entry: '_outcome_get_in_nearest_vehicle_on_seat', type: 'Integer', soundId: 'None', description: 'Actor enters nearest vehicle in seat', implemented: false },
          { entry: '_outcome_get_in_player_vehicle_on_seat', type: 'Integer', soundId: 'None', description: 'Actor enters player\'s vehicle in seat', implemented: false },
          { entry: '_outcome_get_in_dyom_vehicle_on_seat', type: 'Integer', soundId: 'None', description: 'Actor enters DYOM vehicle in seat', implemented: false },
          { entry: '_outcome_drive_to_coords', type: 'Coordinates', soundId: 'None', description: 'Actor drives to coordinates (x,y,z)', implemented: false },
          { entry: '_outcome_drive_wandering', type: 'Boolean', soundId: 'None', description: 'Actor drives wandering', implemented: false },
          { entry: '_outcome_drive_to_objective', type: 'Boolean', soundId: 'None', description: 'Actor drives to objective', implemented: false },
          { entry: '_outcome_drive_chase_player', type: 'Boolean', soundId: 'None', description: 'Actor chases player in vehicle', implemented: false },
          { entry: '_outcome_drive_flee_player', type: 'Boolean', soundId: 'None', description: 'Actor flees from player in vehicle', implemented: false },
          { entry: '_outcome_drive_follow_player', type: 'Boolean', soundId: 'None', description: 'Actor follows player in vehicle', implemented: false },
          { entry: '_outcome_explode_all_cars', type: 'Boolean', soundId: 'None', description: 'Explode all cars', implemented: false },
          { entry: '_outcome_explode_dyom_cars', type: 'Boolean', soundId: 'None', description: 'Explode DYOM cars', implemented: false },
          { entry: '_outcome_explode_dyom_car_index', type: 'Integer', soundId: 'None', description: 'Explode specific DYOM car', implemented: false },
          { entry: '_outcome_explode_nearest_car', type: 'Boolean', soundId: 'None', description: 'Explode nearest car', implemented: false },
          { entry: '_outcome_explode_nearest_dyom_object', type: 'Boolean', soundId: 'None', description: 'Explode nearest DYOM object', implemented: false },
          { entry: '_outcome_explode_dyom_object_index', type: 'Integer', soundId: 'None', description: 'Explode specific DYOM object', implemented: false },
        ]
      },
      {
        id: 'out-movement',
        title: 'Movement Outcomes',
        tableHeaders: ['Outcome', 'Type', 'Sound ID', 'Description', 'Implemented'],
        rows: [
          { entry: '_outcome_walk_to_coords', type: 'Coordinates', soundId: 'None', description: 'Actor walks to coordinates', implemented: false },
          { entry: '_outcome_walk_wandering', type: 'Boolean', soundId: 'None', description: 'Actor walks wandering', implemented: false },
          { entry: '_outcome_walk_to_objective', type: 'Boolean', soundId: 'None', description: 'Actor walks to objective', implemented: false },
          { entry: '_outcome_flee_player', type: 'Boolean', soundId: 'None', description: 'Actor flees from player on foot', implemented: false },
          { entry: '_outcome_follow_player', type: 'Boolean', soundId: 'None', description: 'Actor follows player on foot', implemented: false },
        ]
      },
      {
        id: 'out-world',
        title: 'World/Time Outcomes',
        tableHeaders: ['Outcome', 'Type', 'Sound ID', 'Description', 'Implemented'],
        rows: [
          { entry: '_outcome_set_time_of_day', type: 'Integer', soundId: 'None', description: 'Set time of day (0-23)', implemented: false },
          { entry: '_outcome_set_weather', type: 'Integer', soundId: 'None', description: 'Set weather ID', implemented: false },
          { entry: '_outcome_explode_all_placed_satchel_charges', type: 'Boolean', soundId: 'None', description: 'Detonate all satchels', implemented: false },
        ]
      },
      {
        id: 'out-mission',
        title: 'Mission Outcomes',
        tableHeaders: ['Outcome', 'Type', 'Sound ID', 'Description', 'Implemented'],
        rows: [
          { entry: '_outcome_mission_passed', type: 'Boolean', soundId: 'None', description: 'Mission passed', implemented: false },
          { entry: '_outcome_mission_failed', type: 'Boolean', soundId: 'None', description: 'Mission failed', implemented: false },
          { entry: '_outcome_next_objective', type: 'Boolean', soundId: 'None', description: 'Advance to next objective', implemented: false },
        ]
      },
      {
        id: 'out-appearance',
        title: 'Appearance Outcomes',
        tableHeaders: ['Outcome', 'Type', 'Sound ID', 'Description', 'Implemented'],
        rows: [
          { entry: '_outcome_set_player_skin_id', type: 'Integer', soundId: 'None', description: 'Change player\'s skin', implemented: false },
          { entry: '_outcome_set_actor_skin_id', type: 'Integer', soundId: 'None', description: 'Change actor\'s skin', implemented: false },
        ]
      },
      {
        id: 'out-teleport',
        title: 'Teleportation Outcomes',
        tableHeaders: ['Outcome', 'Type', 'Sound ID', 'Description', 'Implemented'],
        rows: [
          { entry: '_outcome_teleport_player_to_coords', type: 'Coordinates', soundId: 'None', description: 'Teleport player to coordinates', implemented: false },
          { entry: '_outcome_teleport_actor_to_coords', type: 'Coordinates', soundId: 'None', description: 'Teleport actor to coordinates', implemented: false },
          { entry: '_outcome_teleport_player_and_actor_to_coords', type: 'Coordinates', soundId: 'None', description: 'Teleport both to coordinates', implemented: false },
          { entry: '_outcome_teleport_whole_gang_to_coords', type: 'Coordinates', soundId: 'None', description: 'Teleport entire gang to coordinates', implemented: false },
        ]
      },
      {
        id: 'out-reinforcement',
        title: 'Reinforcement Outcomes',
        tableHeaders: ['Outcome', 'Type', 'Sound ID', 'Description', 'Implemented'],
        rows: [
          { entry: '_outcome_spawn_heli_to_help', type: 'Boolean', soundId: 'None', description: 'Spawn friendly helicopter', implemented: false },
          { entry: '_outcome_spawn_heli_to_attack_player', type: 'Boolean', soundId: 'None', description: 'Spawn enemy helicopter', implemented: false },
          { entry: '_outcome_spawn_heli_to_follow_player', type: 'Boolean', soundId: 'None', description: 'Spawn following helicopter', implemented: false },
          { entry: '_outcome_spawn_hydra_to_help', type: 'Boolean', soundId: 'None', description: 'Spawn friendly Hydra', implemented: false },
          { entry: '_outcome_spawn_hydra_to_attack_player', type: 'Boolean', soundId: 'None', description: 'Spawn enemy Hydra', implemented: false },
          { entry: '_outcome_spawn_hydra_to_follow_player', type: 'Boolean', soundId: 'None', description: 'Spawn following Hydra', implemented: false },
          { entry: '_outcome_spawn_enemy_reinforcements_of_type', type: 'Integer', soundId: 'None', description: 'Spawn enemy reinforcements (skin ID)', implemented: false },
          { entry: '_outcome_spawn_friendly_reinforcements_of_type', type: 'Integer', soundId: 'None', description: 'Spawn friendly reinforcements (skin ID)', implemented: false },
        ]
      },
    ]
  },
  {
    id: 'misc',
    title: 'Miscellaneous',
    sections: [
      {
        id: 'speech-system',
        title: 'Speech System Constants',
        description: 'Displays a in-game line of dialogue (Without cutscene) when a condition is met. For example, if the actor runs out of ammo, they will say "I\'m out of ammo!" or your custom message. (Currently Not Implemented)',
        tableHeaders: [],
        rows: []
      },
      {
        id: 'example-config',
        title: 'Example Configuration',
        codeBlock: `[dvn]
disable_outcome_sounds=0
default_actor_interaction_message=Talk to ~g~<name>~w~

[actor_1]
name=Ryder
radius=2.0
cutscene=1
disable_when_dead=1

1=Let's go on a drive-by
1_requires_gang_size_above=2
1_requires_money_higher_than_msg=You gotta recruit more people if you wanna do this.
1_1=Let's go!
1_1_ifp=ped
1_1_anim=IDLE_CHAT
1_1_speaker=1
1_outcome_recruit_actor=true

2=Ask for AK-47
2_requires_money_lower_than=2000
2_1=Take that shitty AK-47 from Emmet.
2_1_ifp=ped
2_1_anim=IDLE_CHAT
2_1_speaker=1
2_outcome_get_actor_current_weapon=true`
      },
      {
        id: 'cheat-code',
        title: 'Cheat Code',
        description: 'Type RESET in-game to reload the DVN script configuration. Useful for testing.',
        tableHeaders: ['Code', 'Description', 'Implemented'],
        rows: [
          { entry: 'RESET', type: 'Cheat', description: 'Reload the DVN script configuration', implemented: true }
        ]
      }
    ]
  }
];