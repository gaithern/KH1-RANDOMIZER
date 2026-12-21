---@diagnostic disable: undefined-global

local kh1_lua_library = require("kh1_lua_library")

local PARASITE_CAGE_MODEL_FILE = "xa_pi_3000.mdls"
local MODEL_BUFFER_SIZE = 0x130000

local BUBBLE_EFFECT_ID = 0xE
local BUBBLE_ATTACH_POINT = 8
local BUBBLE_DROP = 10.0

local POISON_FRAMES = 240.0
local FRAMES_BETWEEN_TICKS = 30.0
local DAMAGE_PER_TICK = 1

local parasite_cage_effects = kh1_lua_library.effect_set(PARASITE_CAGE_MODEL_FILE, MODEL_BUFFER_SIZE)
local effects_wanted = false
local frames_left = 0.0
local frames_until_tick = 0.0
local bubble_instance = 0
local bubble_slot_handle = 0
local poisoned_sora = 0

local function prepare_poison()
    effects_wanted = true
end

local function poison_sora()
    local sora = kh1_lua_library.sora_actor()
    if sora == 0 then
        return false
    end
    poisoned_sora = sora
    if frames_left <= 0.0 then
        frames_until_tick = FRAMES_BETWEEN_TICKS
    end
    frames_left = POISON_FRAMES
    return true
end

local function sora_is_poisoned()
    return frames_left > 0.0
end

local function forget_bubble()
    bubble_instance = 0
    bubble_slot_handle = 0
end

local function bubble_is_alive()
    return kh1_lua_library.effect_is_alive(bubble_instance, bubble_slot_handle)
end

local function spawn_bubble_on(sora)
    local instance = kh1_lua_library.spawn_effect_following(parasite_cage_effects, BUBBLE_EFFECT_ID, sora, BUBBLE_ATTACH_POINT, 0.0, -BUBBLE_DROP, 0.0)
    if instance == 0 then
        return
    end
    bubble_instance = instance
    bubble_slot_handle = kh1_lua_library.effect_slot_handle(instance)
end

local function stop_bubble()
    kh1_lua_library.stop_effect(bubble_instance, bubble_slot_handle)
    forget_bubble()
end

local function tick_poison(sora)
    if not bubble_is_alive() then
        spawn_bubble_on(sora)
    end
    local frame_step = ReadFloat(textSpeed)
    frames_until_tick = frames_until_tick - frame_step
    if frames_until_tick <= 0.0 then
        kh1_lua_library.hurt_sora(DAMAGE_PER_TICK)
        frames_until_tick = frames_until_tick + FRAMES_BETWEEN_TICKS
    end
    frames_left = frames_left - frame_step
    if frames_left <= 0.0 then
        frames_left = 0.0
        stop_bubble()
    end
end

local function update_sora_poison()
    if effects_wanted or frames_left > 0.0 then
        kh1_lua_library.load_effect_set(parasite_cage_effects)
        effects_wanted = false
    end
    if frames_left <= 0.0 then
        return
    end
    local sora = kh1_lua_library.sora_actor()
    if sora == 0 then
        return
    end
    if sora ~= poisoned_sora then
        stop_bubble()
        frames_left = 0.0
        return
    end
    tick_poison(sora)
end

return {
    prepare_poison = prepare_poison,
    poison_sora = poison_sora,
    sora_is_poisoned = sora_is_poisoned,
    update_sora_poison = update_sora_poison,
}
