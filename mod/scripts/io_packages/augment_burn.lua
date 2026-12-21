---@diagnostic disable: undefined-global

local kh1_lua_library = require("kh1_lua_library")

local NO_RESISTANCE_BURN_FRAMES = 300.0
local ONE_ACCESSORY_BURN_FRAMES = 120.0
local NO_RESISTANCE_LOWEST_MULTIPLIER = 0.9
local ONE_ACCESSORY_LOWEST_MULTIPLIER = 0.7
local IMMUNE = 0.0

local FRAMES_PUT_OUT_BY_DODGE_ROLL = 60.0
local FRAMES_BETWEEN_DRAINS = 12.0

local PULSE_FRAMES = 12.0
local PULSE_RED = 1.8
local PULSE_GREEN = 0.8
local PULSE_BLUE = 0.3

local frames_left = 0.0
local frames_burning = 0.0
local frames_until_drain = FRAMES_BETWEEN_DRAINS
local sora_was_dodge_rolling = false
local burning_sora = 0

local function burn_frames_for(sora)
    local fire_multiplier = kh1_lua_library.actor_resistance(sora, kh1_lua_library.ELEMENT_FIRE)
    if fire_multiplier >= NO_RESISTANCE_LOWEST_MULTIPLIER then
        return NO_RESISTANCE_BURN_FRAMES
    end
    if fire_multiplier >= ONE_ACCESSORY_LOWEST_MULTIPLIER then
        return ONE_ACCESSORY_BURN_FRAMES
    end
    return IMMUNE
end

local function burn_sora()
    local sora = kh1_lua_library.sora_actor()
    if sora == 0 then
        return false
    end
    local burn_frames = burn_frames_for(sora)
    if burn_frames == IMMUNE then
        return false
    end
    if frames_left <= 0.0 then
        frames_burning = 0.0
        frames_until_drain = FRAMES_BETWEEN_DRAINS
        sora_was_dodge_rolling = kh1_lua_library.sora_is_untouchable()
    end
    burning_sora = sora
    if burn_frames > frames_left then
        frames_left = burn_frames
    end
    return true
end

local function sora_is_burning()
    return frames_left > 0.0
end

local function put_out(sora)
    frames_left = 0.0
    if sora ~= 0 then
        kh1_lua_library.clear_actor_tint(sora)
    end
end

local function shorten_burn_on_dodge_roll()
    local sora_is_dodge_rolling = kh1_lua_library.sora_is_untouchable()
    if sora_is_dodge_rolling and not sora_was_dodge_rolling then
        frames_left = frames_left - FRAMES_PUT_OUT_BY_DODGE_ROLL
    end
    sora_was_dodge_rolling = sora_is_dodge_rolling
end

local function drain_mp(frame_step)
    frames_until_drain = frames_until_drain - frame_step
    if frames_until_drain <= 0.0 then
        kh1_lua_library.drain_sora_mp_gauge()
        frames_until_drain = FRAMES_BETWEEN_DRAINS
    end
end

local function update_sora_burn()
    if frames_left <= 0.0 then
        return
    end
    local sora = kh1_lua_library.sora_actor()
    if sora == 0 then
        return
    end
    if sora ~= burning_sora then
        frames_left = 0.0
        return
    end
    shorten_burn_on_dodge_roll()
    if frames_left <= 0.0 then
        put_out(sora)
        return
    end
    local frame_step = ReadFloat(textSpeed)
    kh1_lua_library.pulse_actor_tint(sora, frames_burning, PULSE_FRAMES, PULSE_RED, PULSE_GREEN, PULSE_BLUE)
    drain_mp(frame_step)
    frames_burning = frames_burning + frame_step
    frames_left = frames_left - frame_step
    if frames_left <= 0.0 then
        put_out(sora)
    end
end

return {
    burn_sora = burn_sora,
    sora_is_burning = sora_is_burning,
    update_sora_burn = update_sora_burn,
}
