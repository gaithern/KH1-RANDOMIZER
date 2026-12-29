---@diagnostic disable: undefined-global
LUAGUI_NAME = "1fmRandoBossSwaps"
LUAGUI_AUTH = "Gicu"
LUAGUI_DESC = "Replaces bosses with the ones drawn for the seed"

local seed_vars = require("seed_vars")

local kh1_lua_library = nil
local swaps_are_on = false

local function has_boss_swaps()
    return seed_vars["boss_swaps"] ~= nil and next(seed_vars["boss_swaps"]) ~= nil
end

function _OnInit()
    if GAME_ID == 0xAF71841E and ENGINE_TYPE == "BACKEND" then
        require("VersionCheck")
        if canExecute and has_boss_swaps() then
            kh1_lua_library = require("kh1_lua_library")
            swaps_are_on = kh1_lua_library.set_boss_swaps(seed_vars["boss_swaps"])
            if not swaps_are_on then
                ConsolePrint("Bosses are not randomized, see kh1_lua_library.log")
            end
        end
    else
        ConsolePrint("KH1 not detected, not running script")
    end
end

function _OnFrame()
    if swaps_are_on then
        kh1_lua_library.update_boss_swaps()
    end
end
