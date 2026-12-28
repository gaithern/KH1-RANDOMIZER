---@diagnostic disable: undefined-global
local kh1_lua_library = require("kh1_lua_library")
local tough_enemies = require("tough_enemies")
local WORLDS = require("modules.world_ids")
local ENEMIES = require("modules.enemy_files")

local FIRST_FINAL_FIGHT_ROOM = 31

local LOWEST_LEVEL = 1
local HIGHEST_NORMAL_LEVEL = 19

local PRELIMINARIES_ROOM = 3
local CUPS_ROOM = 6
local ARENA_ROOM = 7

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

local function limit_level(level)
    if level < LOWEST_LEVEL then
        return LOWEST_LEVEL
    end
    if level > HIGHEST_NORMAL_LEVEL then
        return HIGHEST_NORMAL_LEVEL
    end
    return level
end

local function get_level(bd_name, own_level, world_levels)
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
    local level = place.level
    if tough_enemies.is_tough_for_room(bd_name, world, kh1_lua_library.get_room()) then
        level = level + own_level - place.normal_level
    end
    return limit_level(level)
end

return {
    get_level = get_level,
}
