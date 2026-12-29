---@diagnostic disable: undefined-global
LUAGUI_NAME = "1fmRandoRaisedLimits"
LUAGUI_AUTH = "Gicu"
LUAGUI_DESC = "Raises the memory and drawing limits of the game, so the enemy randomizer can put any enemy anywhere"

local kh1_lua_library = nil
local waiting = false

local function raise_limits()
    local result, explanation = kh1_lua_library.raise_limits()
    waiting = result == "waiting"
    if not waiting then
        ConsolePrint("Wide species slots " .. result .. ": " .. explanation)
    end
end

function _OnInit()
    if GAME_ID == 0xAF71841E and ENGINE_TYPE == "BACKEND" then
        require("VersionCheck")
        if canExecute then
            kh1_lua_library = require("kh1_lua_library")
            raise_limits()
        end
    else
        ConsolePrint("KH1 not detected, not running script")
    end
end

function _OnFrame()
    if waiting then
        raise_limits()
    end
end
