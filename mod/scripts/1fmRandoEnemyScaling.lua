---@diagnostic disable: undefined-global
LUAGUI_NAME = "1fmRandoEnemyScaling"
LUAGUI_AUTH = "Gicu"
LUAGUI_DESC = "Scales enemies to the battle level the seed gave their world, cup or super boss"

local STAR_TABLE_SLOTS = {
    [3] = "3",
    [4] = "4",
    [5] = "5",
    [8] = "8",
    [9] = "9",
    [10] = "10",
    [11] = "11",
    [13] = "13",
    [15] = "15",
    [16] = "16",
    [17] = "12",
    [18] = "12",
    [19] = "13",
    [20] = "13",
    [27] = "13",
}

local LEVELS_PER_STAR = 2

local seed_vars = require("seed_vars")
local enemy_scaling = require("enemy_scaling")
local kh1_lua_library = nil
local active = false

local function scaling_is_on()
    local settings = seed_vars["settings"]
    if settings == nil or settings["enemy_scaling"] ~= true then
        return false
    end
    return seed_vars["world_levels"] ~= nil
end

local function install()
    local enemy_battle_level = require("enemy_battle_level")
    local world_levels = seed_vars["world_levels"]

    local function change_stats(bd_name, page, read_page, character_id)
        if not enemy_scaling.is_scaled(bd_name) then
            return nil
        end
        local own_level = enemy_scaling.get_own_level(bd_name, page, read_page)
        local level = enemy_battle_level.get_level(bd_name, own_level, character_id, world_levels)
        if level == nil then
            return nil
        end
        return enemy_scaling.scaled_stats(bd_name, page, level, read_page)
    end

    if not kh1_lua_library.set_enemy_stats_handler(change_stats) then
        ConsolePrint("Could not install the enemy scaling hook")
        return false
    end
    return true
end

local function get_stars(world_id)
    local level = seed_vars["world_levels"][world_id].level
    return math.ceil(level / LEVELS_PER_STAR)
end

local function write_stars()
    for slot, world_id in pairs(STAR_TABLE_SLOTS) do
        WriteInt(world_map_battle_levels + slot * 4, get_stars(world_id))
    end
end

function _OnInit()
    if GAME_ID == 0xAF71841E and ENGINE_TYPE == "BACKEND" then
        require("VersionCheck")
        if canExecute and scaling_is_on() then
            kh1_lua_library = require("kh1_lua_library")
            active = install()
        end
    else
        ConsolePrint("KH1 not detected, not running script")
    end
end

function _OnFrame()
    if active and kh1_lua_library.is_in_gummi_garage() then
        write_stars()
    end
end
