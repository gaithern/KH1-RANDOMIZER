---@diagnostic disable: undefined-global
LUAGUI_NAME = "1fmRandoWideSpeciesSlots"
LUAGUI_AUTH = "Gicu"
LUAGUI_DESC = "Gives every enemy species enough memory, so the enemy randomizer can put big enemies in small places"

local kh1_lua_library = nil
local waiting = false

local function widen_species_slots()
    local result, explanation = kh1_lua_library.widen_species_slots()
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
            widen_species_slots()
            kh1_lua_library.guard_mesh_queue()
            kh1_lua_library.add_handle_windows()
        end
    else
        ConsolePrint("KH1 not detected, not running script")
    end
end

function _OnFrame()
    if waiting then
        widen_species_slots()
    end
end
