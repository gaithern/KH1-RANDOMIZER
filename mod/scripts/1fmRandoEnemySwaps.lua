---@diagnostic disable: undefined-global
LUAGUI_NAME = "1fmRandoEnemySwaps"
LUAGUI_AUTH = "Gicu"
LUAGUI_DESC = "Replaces regular enemies with the ones drawn for the seed"

local seed_vars = require("seed_vars")

local function has_enemy_swaps()
    return seed_vars["enemy_swaps"] ~= nil and next(seed_vars["enemy_swaps"]) ~= nil
end

function _OnInit()
    if GAME_ID == 0xAF71841E and ENGINE_TYPE == "BACKEND" then
        require("VersionCheck")
        if canExecute and has_enemy_swaps() then
            local kh1_lua_library = require("kh1_lua_library")
            if not kh1_lua_library.set_enemy_swaps(seed_vars["enemy_swaps"]) then
                ConsolePrint("Enemies are not randomized, see kh1_lua_library.log")
            end
        end
    else
        ConsolePrint("KH1 not detected, not running script")
    end
end
