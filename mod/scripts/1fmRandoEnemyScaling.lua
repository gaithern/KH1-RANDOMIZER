---@diagnostic disable: undefined-global
LUAGUI_NAME = "1fmRandoEnemyScaling"
LUAGUI_AUTH = "Gicu"
LUAGUI_DESC = "Scales enemies and bosses to the battle level of their world, cup or super boss"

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
local stars_change = false

local function setting_is_on(name)
    local settings = seed_vars["settings"]
    return settings ~= nil and settings[name] == true
end

local function scaling_is_on()
    if seed_vars["world_levels"] == nil then
        return false
    end
    return setting_is_on("scale_enemies_to_world") or setting_is_on("scale_bosses_to_world")
end

local function install()
    local enemy_battle_level = require("enemy_battle_level")
    local world_levels = seed_vars["world_levels"]
    local worlds_are_scaled = setting_is_on("scale_worlds_to_spheres")
    local scale_enemies = setting_is_on("scale_enemies_to_world")
    local scale_bosses = setting_is_on("scale_bosses_to_world")

    local function must_be_scaled(bd_name, page, read_page, replaced_boss)
        if replaced_boss == nil and not enemy_scaling.is_scaled(bd_name) then
            return false
        end
        if enemy_scaling.is_boss(bd_name, page, read_page) then
            return scale_bosses
        end
        return scale_enemies
    end

    local function find_level(bd_name, page, read_page, character_id, replaced_boss)
        if replaced_boss ~= nil then
            return enemy_battle_level.get_level_of_replaced_boss(replaced_boss, world_levels, worlds_are_scaled)
        end
        local own_level = enemy_scaling.get_own_level(bd_name, page, read_page)
        return enemy_battle_level.get_level(bd_name, own_level, character_id, world_levels, worlds_are_scaled)
    end

    local function change_stats(bd_name, page, read_page, character_id, replaced_boss)
        if not must_be_scaled(bd_name, page, read_page, replaced_boss) then
            return nil
        end
        local level = find_level(bd_name, page, read_page, character_id, replaced_boss)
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
            stars_change = setting_is_on("scale_worlds_to_spheres")
        end
    else
        ConsolePrint("KH1 not detected, not running script")
    end
end

function _OnFrame()
    if active and stars_change and kh1_lua_library.is_in_gummi_garage() then
        write_stars()
    end
end
