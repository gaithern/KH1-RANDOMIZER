---@diagnostic disable: undefined-global

local kh1_lua_library = require("kh1_lua_library")
local augment_freeze = require("augment_freeze")

local NO_RESISTANCE_FRAMES_TO_FREEZE = 60.0
local ONE_ACCESSORY_FRAMES_TO_FREEZE = 120.0
local NO_RESISTANCE_LOWEST_MULTIPLIER = 0.9
local ONE_ACCESSORY_LOWEST_MULTIPLIER = 0.7
local IMMUNE = 0.0

local NORMAL_TINT = 1.0
local FROZEN_RED = 0.3
local FROZEN_GREEN = 0.6
local FROZEN_BLUE = 1.6

local NOT_CHILLED = 0.0

local frames_chilled = NOT_CHILLED
local chilled_sora = 0

local function frames_to_freeze(sora)
    local blizzard_multiplier = kh1_lua_library.actor_resistance(sora, kh1_lua_library.ELEMENT_BLIZZARD)
    if blizzard_multiplier >= NO_RESISTANCE_LOWEST_MULTIPLIER then
        return NO_RESISTANCE_FRAMES_TO_FREEZE
    end
    if blizzard_multiplier >= ONE_ACCESSORY_LOWEST_MULTIPLIER then
        return ONE_ACCESSORY_FRAMES_TO_FREEZE
    end
    return IMMUNE
end

local function tint_strength(frozen_strength, chill)
    return NORMAL_TINT + (frozen_strength - NORMAL_TINT) * chill
end

local function show_chill(sora, freeze_frames)
    if frames_chilled <= NOT_CHILLED then
        kh1_lua_library.clear_actor_tint(sora)
        return
    end
    local chill = frames_chilled / freeze_frames
    kh1_lua_library.set_actor_tint(sora, tint_strength(FROZEN_RED, chill), tint_strength(FROZEN_GREEN, chill), tint_strength(FROZEN_BLUE, chill))
end

local function build_up_chill(sora, freeze_frames)
    frames_chilled = frames_chilled + ReadFloat(textSpeed)
    if frames_chilled >= freeze_frames then
        frames_chilled = NOT_CHILLED
        kh1_lua_library.clear_actor_tint(sora)
        augment_freeze.freeze_sora()
        return
    end
    show_chill(sora, freeze_frames)
end

local function thaw(sora, freeze_frames)
    if freeze_frames == IMMUNE then
        frames_chilled = NOT_CHILLED
    else
        frames_chilled = frames_chilled - ReadFloat(textSpeed)
    end
    if frames_chilled < NOT_CHILLED then
        frames_chilled = NOT_CHILLED
    end
    show_chill(sora, freeze_frames)
end

local function update_sora_chill(sora_is_near_frostbite)
    local sora = kh1_lua_library.sora_actor()
    if sora == 0 then
        return
    end
    if sora ~= chilled_sora then
        frames_chilled = NOT_CHILLED
        chilled_sora = sora
    end
    if augment_freeze.sora_is_frozen() then
        return
    end
    local freeze_frames = frames_to_freeze(sora)
    if sora_is_near_frostbite and freeze_frames ~= IMMUNE then
        build_up_chill(sora, freeze_frames)
    elseif frames_chilled > NOT_CHILLED then
        thaw(sora, freeze_frames)
    end
end

return {
    update_sora_chill = update_sora_chill,
}
