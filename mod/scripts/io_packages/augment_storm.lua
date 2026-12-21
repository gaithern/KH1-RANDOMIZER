---@diagnostic disable: undefined-global

local kh1_lua_library = require("kh1_lua_library")
local YELLOW_OPERA_MODEL_FILE = "xa_ex_2130.mdls"
local MODEL_BUFFER_SIZE = 0x60000

local MARKER_EFFECT_ID = 0xE
local BOLT_EFFECT_ID = 0xB
local SPARK_EFFECT_ID = 0xC
local SPARK_ATTACH_POINT = 0x8003

local BOLT_RADIUS = 50.0
local BOLT_HEIGHT = 128.0

local BOLT_ATTACK_RECORD = {
    stat_source = kh1_lua_library.STAT_SOURCE_OWNER_STRENGTH,
    element = kh1_lua_library.ELEMENT_THUNDER,
    reaction_vs_party = kh1_lua_library.REACTION_NONE,
    reaction_vs_enemies = kh1_lua_library.REACTION_NONE,
    bone = kh1_lua_library.FREE_STANDING_BONE,
    power_vs_party = 4,
    min_damage_vs_party = 2,
    max_damage_vs_party = 8,
    hit_effect = 2,
    flags = 1,
    clash = 0x10006,
    clash_motion = 0x6E,
    power_vs_enemies = 4,
    min_damage_vs_enemies = 2,
    max_damage_vs_enemies = 8,
    unknown_0x64 = 1.0,
    attack_id = 10702,
}

local MARKER_HEIGHT = 200.0
local WARNING_FRAMES = 30.0
local PULSE_FRAMES = 15.0
local PULSE_RED = 1.0
local PULSE_GREEN = 1.0
local PULSE_BLUE = 0.2

local yellow_opera_effects = kh1_lua_library.effect_set(YELLOW_OPERA_MODEL_FILE, MODEL_BUFFER_SIZE)
local effects_wanted = false
local strikes = {}

local function prepare_storm()
    effects_wanted = true
end

local function load_wanted_effects()
    if effects_wanted then
        kh1_lua_library.load_effect_set(yellow_opera_effects)
        effects_wanted = false
    end
end

local function owner_can_strike(owner)
    if not kh1_lua_library.is_live_actor(owner) then
        return false
    end
    return kh1_lua_library.hp_of(owner) > 0
end

local function strike_party_members(attack, current_strike)
    local center_y = current_strike.y - BOLT_HEIGHT
    local party_members = kh1_lua_library.party_members_in_cylinder(current_strike.x, center_y, current_strike.z, BOLT_RADIUS, BOLT_HEIGHT)
    for _, party_member in ipairs(party_members) do
        kh1_lua_library.hit_actor(attack, party_member)
        kh1_lua_library.spawn_effect_on_actor(yellow_opera_effects, SPARK_EFFECT_ID, party_member, SPARK_ATTACH_POINT)
    end
end

local function land_bolt(current_strike)
    if not owner_can_strike(current_strike.owner) then
        return
    end
    kh1_lua_library.spawn_effect_at_position(yellow_opera_effects, BOLT_EFFECT_ID, current_strike.x, current_strike.y, current_strike.z)
    local record = kh1_lua_library.attack_record("storm_bolt", BOLT_ATTACK_RECORD)
    if record == 0 then
        return
    end
    local attack = kh1_lua_library.build_attack(current_strike.owner, record)
    if attack == 0 then
        return
    end
    kh1_lua_library.place_attack(attack, current_strike.x, current_strike.y, current_strike.z)
    strike_party_members(attack, current_strike)
end

local function start_strike(owner)
    local sora = kh1_lua_library.sora_actor()
    if sora == 0 then
        return false
    end
    local sora_x, sora_y, sora_z = kh1_lua_library.actor_position(sora)
    local new_strike = {}
    new_strike.owner = owner
    new_strike.sora = sora
    new_strike.x = sora_x
    new_strike.y = kh1_lua_library.ground_height_under(sora)
    new_strike.z = sora_z
    new_strike.frames_left = WARNING_FRAMES
    kh1_lua_library.spawn_effect_at_position(yellow_opera_effects, MARKER_EFFECT_ID, new_strike.x, new_strike.y - MARKER_HEIGHT, new_strike.z)
    table.insert(strikes, new_strike)
    return true
end

local function strike_is_running()
    return #strikes > 0
end

local function pulse_sora_for_oldest_strike(sora)
    local oldest_strike = strikes[1]
    local frames_passed = WARNING_FRAMES - oldest_strike.frames_left
    kh1_lua_library.pulse_actor_tint(sora, frames_passed, PULSE_FRAMES, PULSE_RED, PULSE_GREEN, PULSE_BLUE)
end

local function count_down_strike(current_strike)
    current_strike.frames_left = current_strike.frames_left - ReadFloat(textSpeed)
    if current_strike.frames_left <= 0.0 then
        land_bolt(current_strike)
        return true
    end
    return false
end

local function update_storm()
    load_wanted_effects()
    if #strikes == 0 then
        return
    end
    local sora = kh1_lua_library.sora_actor()
    if sora == 0 then
        return
    end
    local waiting_strikes = {}
    for _, current_strike in ipairs(strikes) do
        if current_strike.sora == sora then
            local landed = count_down_strike(current_strike)
            if not landed then
                table.insert(waiting_strikes, current_strike)
            end
        end
    end
    strikes = waiting_strikes
    if #strikes == 0 then
        kh1_lua_library.clear_actor_tint(sora)
    else
        pulse_sora_for_oldest_strike(sora)
    end
end

return {
    prepare_storm = prepare_storm,
    start_strike = start_strike,
    strike_is_running = strike_is_running,
    update_storm = update_storm,
}
