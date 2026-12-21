---@diagnostic disable: undefined-global

local kh1_lua_library = require("kh1_lua_library")

local ICE_TITAN_MODEL_FILE = "xa_he_3010.mdls"
local MODEL_BUFFER_SIZE = 0x200000

local ICE_BLOCK_EFFECT_ID = 0x10
local ICE_SHATTER_EFFECT_ID = 0x11
local ICE_BLOCK_ATTACH_POINT = 0x8001
local ICE_SHATTER_ATTACH_POINT = 0x8003

local FREEZE_FRAMES = 180.0

local ice_titan_effects = kh1_lua_library.effect_set(ICE_TITAN_MODEL_FILE, MODEL_BUFFER_SIZE)
local effects_wanted = false
local frames_left = 0.0
local ice_instance = 0
local ice_slot_handle = 0
local frozen_sora = 0

local function prepare_freeze()
    effects_wanted = true
end

local function freeze_sora()
    if frames_left > 0.0 then
        return false
    end
    local sora = kh1_lua_library.sora_actor()
    if sora == 0 then
        return false
    end
    frozen_sora = sora
    frames_left = FREEZE_FRAMES
    return true
end

local function sora_is_frozen()
    return frames_left > 0.0
end

local function forget_ice()
    ice_instance = 0
    ice_slot_handle = 0
end

local function ice_is_alive()
    return kh1_lua_library.effect_is_alive(ice_instance, ice_slot_handle)
end

local function spawn_ice_on(sora)
    local instance = kh1_lua_library.spawn_effect_on_actor(ice_titan_effects, ICE_BLOCK_EFFECT_ID, sora, ICE_BLOCK_ATTACH_POINT)
    if instance == 0 then
        return
    end
    ice_instance = instance
    ice_slot_handle = kh1_lua_library.effect_slot_handle(instance)
end

local function shatter(sora)
    kh1_lua_library.stop_effect(ice_instance, ice_slot_handle)
    forget_ice()
    kh1_lua_library.spawn_effect_on_actor(ice_titan_effects, ICE_SHATTER_EFFECT_ID, sora, ICE_SHATTER_ATTACH_POINT)
    kh1_lua_library.let_actor_go(sora)
end

local function tick_freeze(sora)
    kh1_lua_library.hold_actor_still(sora)
    if not ice_is_alive() then
        spawn_ice_on(sora)
    end
    frames_left = frames_left - ReadFloat(textSpeed)
    if frames_left <= 0.0 then
        frames_left = 0.0
        shatter(sora)
    end
end

local function update_sora_freeze()
    if effects_wanted or frames_left > 0.0 then
        kh1_lua_library.load_effect_set(ice_titan_effects)
        effects_wanted = false
    end
    if frames_left <= 0.0 then
        return
    end
    local sora = kh1_lua_library.sora_actor()
    if sora == 0 then
        return
    end
    if sora ~= frozen_sora then
        kh1_lua_library.stop_effect(ice_instance, ice_slot_handle)
        forget_ice()
        frames_left = 0.0
        return
    end
    tick_freeze(sora)
end

return {
    prepare_freeze = prepare_freeze,
    freeze_sora = freeze_sora,
    sora_is_frozen = sora_is_frozen,
    update_sora_freeze = update_sora_freeze,
}
