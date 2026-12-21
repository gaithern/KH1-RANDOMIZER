---@diagnostic disable: undefined-global
LUAGUI_NAME = "1fmRandoEnemyAugments"
LUAGUI_AUTH = "Gicu"
LUAGUI_DESC = "Gives each enemy type the augment the seed picked for it"

local seed_vars = require("seed_vars")

local ERROR_LOG_INTERVAL_FRAMES = 600

local enemy_augments = nil
local error_count = 0

local function give_seed_augments(seed_augments)
    enemy_augments.clear_enemy_augments()
    for character_id_text, augment_name in pairs(seed_augments) do
        local character_id = tonumber(character_id_text)
        if character_id == nil then
            ConsolePrint("[Enemy augments] not a character id: " .. tostring(character_id_text))
        else
            local ok, problem = enemy_augments.set_enemy_augment(character_id, augment_name)
            if not ok then
                ConsolePrint("[Enemy augments] " .. tostring(problem))
            end
        end
    end
end

local function start_enemy_augments(seed_augments)
    give_seed_augments(seed_augments)
    local ok, problem = enemy_augments.start_enemy_augments()
    if not ok then
        ConsolePrint("[Enemy augments] could not start: " .. tostring(problem))
        enemy_augments = nil
    end
end

function _OnInit()
    if GAME_ID == 0xAF71841E and ENGINE_TYPE == "BACKEND" then
        require("VersionCheck")
        local seed_augments = seed_vars["enemy_augments"]
        if canExecute and seed_augments ~= nil then
            enemy_augments = require("enemy_augments")
            start_enemy_augments(seed_augments)
        end
    else
        ConsolePrint("KH1 not detected, not running script")
    end
end

local function log_error(problem)
    error_count = error_count + 1
    if error_count <= 3 or error_count % ERROR_LOG_INTERVAL_FRAMES == 0 then
        ConsolePrint("[Enemy augments] error (x" .. error_count .. "): " .. tostring(problem))
    end
end

function _OnFrame()
    if not canExecute or enemy_augments == nil then
        return
    end
    local ok, problem = pcall(enemy_augments.update_enemy_augments)
    if ok then
        error_count = 0
    else
        log_error(problem)
    end
end
