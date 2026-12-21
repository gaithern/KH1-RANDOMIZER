---@diagnostic disable: undefined-global

local kh1_lua_library = require("kh1_lua_library")
local YELLOW_OPERA_MODEL_FILE = "xa_ex_2130.mdls"
local MODEL_BUFFER_SIZE = 0x60000
local SPARK_EFFECT_ID = 0xC
local SPARK_ATTACH_POINT = 0x8003

local NO_RESISTANCE_FLINCHES = 5
local ONE_ACCESSORY_FLINCHES = 1
local NO_RESISTANCE_LOWEST_MULTIPLIER = 0.9
local ONE_ACCESSORY_LOWEST_MULTIPLIER = 0.7
local FRAMES_BEFORE_FIRST_FLINCH = 10.0
local FRAMES_TO_WAIT_FOR_REACTION = 10.0
local PULSE_FRAMES = 15.0
local PULSE_RED = 1.0
local PULSE_GREEN = 1.0
local PULSE_BLUE = 0.2

local yellow_opera_effects = kh1_lua_library.effect_set(YELLOW_OPERA_MODEL_FILE, MODEL_BUFFER_SIZE)
local effects_wanted = false
local flinches_left = 0
local frames_shocked = 0.0
local frames_until_flinch = 0.0
local waiting_for_reaction = false
local frames_waited_for_reaction = 0.0

local function prepare_shock()
    effects_wanted = true
end

local function load_wanted_effects()
    if effects_wanted then
        kh1_lua_library.load_effect_set(yellow_opera_effects)
        effects_wanted = false
    end
end

local function flinches_for(sora)
    local thunder_multiplier = kh1_lua_library.actor_resistance(sora, kh1_lua_library.ELEMENT_THUNDER)
    if thunder_multiplier >= NO_RESISTANCE_LOWEST_MULTIPLIER then
        return NO_RESISTANCE_FLINCHES
    end
    if thunder_multiplier >= ONE_ACCESSORY_LOWEST_MULTIPLIER then
        return ONE_ACCESSORY_FLINCHES
    end
    return 0
end

local function shock_sora()
    local sora = kh1_lua_library.sora_actor()
    if sora == 0 then
        return false
    end
    local flinches = flinches_for(sora)
    if flinches == 0 then
        return false
    end
    if flinches_left == 0 then
        frames_shocked = 0.0
        frames_until_flinch = FRAMES_BEFORE_FIRST_FLINCH
        waiting_for_reaction = false
    end
    if flinches > flinches_left then
        flinches_left = flinches
    end
    return true
end

local function sora_is_shocked()
    return flinches_left > 0
end

local function try_to_flinch(sora)
    if not kh1_lua_library.flinch_sora() then
        return
    end
    kh1_lua_library.spawn_effect_on_actor(yellow_opera_effects, SPARK_EFFECT_ID, sora, SPARK_ATTACH_POINT)
    waiting_for_reaction = true
    frames_waited_for_reaction = 0.0
end

local function wait_for_reaction(frame_step)
    if kh1_lua_library.sora_is_reacting() then
        flinches_left = flinches_left - 1
        waiting_for_reaction = false
        return
    end
    frames_waited_for_reaction = frames_waited_for_reaction + frame_step
    if frames_waited_for_reaction >= FRAMES_TO_WAIT_FOR_REACTION then
        waiting_for_reaction = false
    end
end

local function update_sora_shock()
    load_wanted_effects()
    if flinches_left == 0 then
        return
    end
    local sora = kh1_lua_library.sora_actor()
    if sora == 0 then
        return
    end
    local frame_step = ReadFloat(textSpeed)
    kh1_lua_library.pulse_actor_tint(sora, frames_shocked, PULSE_FRAMES, PULSE_RED, PULSE_GREEN, PULSE_BLUE)
    frames_shocked = frames_shocked + frame_step
    frames_until_flinch = frames_until_flinch - frame_step
    if waiting_for_reaction then
        wait_for_reaction(frame_step)
    elseif frames_until_flinch <= 0.0 and kh1_lua_library.sora_can_react() then
        try_to_flinch(sora)
    end
    if flinches_left == 0 then
        kh1_lua_library.clear_actor_tint(sora)
    end
end

return {
    prepare_shock = prepare_shock,
    shock_sora = shock_sora,
    sora_is_shocked = sora_is_shocked,
    update_sora_shock = update_sora_shock,
}
