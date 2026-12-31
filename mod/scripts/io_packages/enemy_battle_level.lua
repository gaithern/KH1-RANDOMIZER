---@diagnostic disable: undefined-global
local kh1_lua_library = require("kh1_lua_library")
local original_enemy_levels = require("original_enemy_levels")
local WORLDS = require("modules.world_ids")
local ROOMS = require("modules.room_ids")
local ENEMIES = require("modules.enemy_files")
local CHARACTERS = require("modules.character_ids")

local FIRST_FINAL_FIGHT_ROOM = ROOMS.END_OF_THE_WORLD.ROOM_30

local LOWEST_LEVEL = 1
local HIGHEST_NORMAL_LEVEL = 19

local PRELIMINARIES_ROOM = ROOMS.OLYMPUS_COLISEUM.COLISEUM_PRELIMINARIES
local CUPS_ROOM = ROOMS.OLYMPUS_COLISEUM.COLISEUM_CUPS
local ARENA_ROOM = ROOMS.OLYMPUS_COLISEUM.COLISEUM_ARENA

local PHIL_CUP = "phil_cup"
local PEGASUS_CUP = "pegasus_cup"
local HERCULES_CUP = "hercules_cup"
local HADES_CUP = "hades_cup"

local SUPER_BOSSES = {
    [ENEMIES.KURT_ZISA] = { place = "kurt_zisa", world = WORLDS.AGRABAH },
    [ENEMIES.SEPHIROTH] = { place = "sephiroth", world = WORLDS.OLYMPUS_COLISEUM },
    [ENEMIES.ICE_TITAN] = { place = "ice_titan", world = WORLDS.OLYMPUS_COLISEUM },
    [ENEMIES.PHANTOM] = { place = "phantom", world = WORLDS.NEVERLAND },
    [ENEMIES.UNKNOWN] = { place = "unknown", world = WORLDS.HOLLOW_BASTION },
}

local PRELIMINARIES_CUP_SETS = {
    [0x4] = HADES_CUP,
    [0x7] = PHIL_CUP,
    [0x9] = HERCULES_CUP,
    [0xB] = HADES_CUP,
    [0xD] = HERCULES_CUP,
    [0xE] = HADES_CUP,
}

local PEGASUS_CUP_SET = 0x0

local THIRD_RABBIT_HOLE_FIGHT_SET = 0x10

local SPARE_ENEMIES = {
    [CHARACTERS.SCREWDIVER] = true,
    [CHARACTERS.SEA_NEON] = true,
}

local HOME_WORLDS_OF_SPARE_ENEMIES = {
    [WORLDS.ATLANTICA] = true,
    [WORLDS.END_OF_THE_WORLD] = true,
}

local function get_current_cup()
    if kh1_lua_library.get_world() ~= WORLDS.OLYMPUS_COLISEUM then
        return nil
    end
    local room = kh1_lua_library.get_room()
    local set_number = kh1_lua_library.get_set_number()
    if room == PRELIMINARIES_ROOM then
        return PRELIMINARIES_CUP_SETS[set_number]
    end
    if room == CUPS_ROOM and set_number == PEGASUS_CUP_SET then
        return PEGASUS_CUP
    end
    if room == CUPS_ROOM or room == ARENA_ROOM then
        return HADES_CUP
    end
    return nil
end

local function is_final_fight()
    if kh1_lua_library.get_world() ~= WORLDS.END_OF_THE_WORLD then
        return false
    end
    return kh1_lua_library.get_room() >= FIRST_FINAL_FIGHT_ROOM
end

local function is_third_rabbit_hole_fight()
    if kh1_lua_library.get_world() ~= WORLDS.WONDERLAND then
        return false
    end
    if kh1_lua_library.get_room() ~= ROOMS.WONDERLAND.RABBIT_HOLE then
        return false
    end
    return kh1_lua_library.get_set_number() == THIRD_RABBIT_HOLE_FIGHT_SET
end

local function came_with_another_enemy(character_id)
    if not SPARE_ENEMIES[character_id] then
        return false
    end
    return HOME_WORLDS_OF_SPARE_ENEMIES[kh1_lua_library.get_world()] == nil
end

local function get_vanilla_level(bd_name, own_level, character_id, normal_level)
    if bd_name == ENEMIES.GLUT then
        return own_level
    end
    if character_id == CHARACTERS.SHADOW or came_with_another_enemy(character_id) then
        return normal_level
    end
    local original_level = original_enemy_levels[character_id]
    if original_level ~= nil then
        return original_level
    end
    if bd_name == ENEMIES.SHADOW then
        return normal_level
    end
    return own_level
end

local function get_normal_level_here(world_levels)
    local cup = get_current_cup()
    if cup ~= nil then
        return world_levels[cup].normal_level
    end
    local place = world_levels[tostring(kh1_lua_library.get_world())]
    if place == nil then
        return nil
    end
    return place.normal_level
end

local function get_level_in_normal_worlds(bd_name, own_level, character_id, world_levels)
    if is_final_fight() then
        return nil
    end
    if character_id == nil then
        return nil
    end
    if bd_name == ENEMIES.SHADOW and character_id == CHARACTERS.SHADOW then
        return nil
    end
    local normal_level = get_normal_level_here(world_levels)
    if normal_level == nil then
        return nil
    end
    local level = get_vanilla_level(bd_name, own_level, character_id, normal_level)
    if level == own_level then
        return nil
    end
    return level
end

local function limit_level(level)
    if level < LOWEST_LEVEL then
        return LOWEST_LEVEL
    end
    if level > HIGHEST_NORMAL_LEVEL then
        return HIGHEST_NORMAL_LEVEL
    end
    return level
end

local function get_level_in_scaled_worlds(bd_name, own_level, character_id, world_levels)
    if is_final_fight() then
        return nil
    end
    local world = kh1_lua_library.get_world()
    local super_boss = SUPER_BOSSES[bd_name]
    if super_boss ~= nil and super_boss.world == world then
        return world_levels[super_boss.place].level
    end
    local cup = get_current_cup()
    if cup ~= nil then
        return limit_level(world_levels[cup].level)
    end
    local place = world_levels[tostring(world)]
    if place == nil then
        return nil
    end
    if is_third_rabbit_hole_fight() then
        return limit_level(place.level)
    end
    local vanilla_level = get_vanilla_level(bd_name, own_level, character_id, place.normal_level)
    local level_change = place.level - place.normal_level
    return limit_level(vanilla_level + level_change)
end

local function get_level(bd_name, own_level, character_id, world_levels, worlds_are_scaled)
    if worlds_are_scaled then
        return get_level_in_scaled_worlds(bd_name, own_level, character_id, world_levels)
    end
    return get_level_in_normal_worlds(bd_name, own_level, character_id, world_levels)
end

local function get_level_of_replaced_boss(boss, world_levels, worlds_are_scaled)
    if not worlds_are_scaled then
        return boss.level
    end
    local level = get_level_in_scaled_worlds(boss.bd_name, boss.level, boss.character_id, world_levels)
    if level == nil then
        return boss.level
    end
    return level
end

return {
    get_level = get_level,
    get_level_of_replaced_boss = get_level_of_replaced_boss,
}
