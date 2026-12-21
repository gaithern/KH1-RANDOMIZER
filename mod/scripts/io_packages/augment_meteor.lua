---@diagnostic disable: undefined-global

local kh1_lua_library = require("kh1_lua_library")

local RED_NOCTURNE_MODEL_FILE = "xa_ex_2110.mdls"
local MODEL_BUFFER_SIZE = 0x60000

local FIREBALL_EFFECT_ID = 7
local EXPLOSION_EFFECT_ID = 6
local EXPLOSION_DEFINITION = 0x124A0
local DEFINITION_TRANSLATION = 0x80
local METEOR_SCALE = 8.0
local EXPLOSION_SCALE = 5.0
local IMPACT_RUMBLE_PATTERN = 0

local RING_COLOR = kh1_lua_library.floor_ring_color(120, 35, 0)
local RING_RADIUS = 250.0
local RING_HEIGHT = 0.5

local METEORS_PER_VOLLEY = 3
local SCATTER_DISTANCE = 600.0
local FRAMES_BETWEEN_DROPS = 20.0

local START_HEIGHT = 1200.0
local FALL_SPEED = 8.0
local BLAST_HEIGHT = 100.0

local METEOR_ATTACK_RECORD = {
    stat_source = kh1_lua_library.STAT_SOURCE_OWNER_STRENGTH,
    element = kh1_lua_library.ELEMENT_FIRE,
    reaction_vs_party = kh1_lua_library.REACTION_BLOW_AWAY,
    reaction_vs_enemies = kh1_lua_library.REACTION_NONE,
    bone = kh1_lua_library.FREE_STANDING_BONE,
    power_vs_party = 12,
    min_damage_vs_party = 8,
    max_damage_vs_party = 24,
    hit_effect = 2,
    flags = 1,
    clash = 0x10006,
    clash_motion = 0x6E,
    power_vs_enemies = 12,
    min_damage_vs_enemies = 8,
    max_damage_vs_enemies = 24,
    unknown_0x64 = 1.0,
    attack_id = 10704,
}

local red_nocturne_effects = kh1_lua_library.effect_set(RED_NOCTURNE_MODEL_FILE, MODEL_BUFFER_SIZE)
local effects_wanted = false
local leftovers_cleared = false
local meteors = {}
local waiting_drops = {}

local function prepare_meteor()
    effects_wanted = true
end

local function load_wanted_effects()
    if effects_wanted then
        kh1_lua_library.load_effect_set(red_nocturne_effects)
        effects_wanted = false
    end
end

local function clear_leftovers_once()
    if leftovers_cleared then
        return
    end
    if not kh1_lua_library.effect_set_is_ready(red_nocturne_effects) then
        return
    end
    kh1_lua_library.stop_all_effects_of_set(red_nocturne_effects)
    leftovers_cleared = true
end

local function owner_can_call(owner)
    if not kh1_lua_library.is_live_actor(owner) then
        return false
    end
    return kh1_lua_library.hp_of(owner) > 0
end

local function scale_evenly(instance, scale)
    kh1_lua_library.set_effect_scale(instance, scale, scale, scale)
end

local function drop_meteor(owner, sora, x, floor_y, z)
    local ring = kh1_lua_library.start_floor_ring(RING_COLOR, x, floor_y, z, RING_RADIUS, RING_HEIGHT)
    if ring == nil then
        return false
    end
    local instance = kh1_lua_library.spawn_effect_at_position(red_nocturne_effects, FIREBALL_EFFECT_ID, x, floor_y - START_HEIGHT, z)
    if instance == 0 then
        kh1_lua_library.stop_floor_ring(ring)
        return false
    end
    scale_evenly(instance, METEOR_SCALE)
    local meteor = {}
    meteor.owner = owner
    meteor.sora = sora
    meteor.x = x
    meteor.floor_y = floor_y
    meteor.z = z
    meteor.height = START_HEIGHT
    meteor.instance = instance
    meteor.slot_handle = kh1_lua_library.effect_slot_handle(instance)
    meteor.ring = ring
    table.insert(meteors, meteor)
    return true
end

local function call_meteors(owner)
    if not kh1_lua_library.effect_set_is_ready(red_nocturne_effects) then
        return false
    end
    clear_leftovers_once()
    local sora = kh1_lua_library.sora_actor()
    if sora == 0 then
        return false
    end
    local sora_x, sora_y, sora_z = kh1_lua_library.actor_position(sora)
    local floor_y = kh1_lua_library.ground_height_under(sora)
    for meteor_number = 1, METEORS_PER_VOLLEY do
        local angle = math.random() * 2.0 * math.pi
        local distance = math.random() * SCATTER_DISTANCE
        local waiting_drop = {}
        waiting_drop.owner = owner
        waiting_drop.sora = sora
        waiting_drop.x = sora_x + math.cos(angle) * distance
        waiting_drop.floor_y = floor_y
        waiting_drop.z = sora_z + math.sin(angle) * distance
        waiting_drop.frames_left = (meteor_number - 1) * FRAMES_BETWEEN_DROPS
        table.insert(waiting_drops, waiting_drop)
    end
    return true
end

local function update_waiting_drop(waiting_drop, sora)
    if sora ~= waiting_drop.sora then
        return false
    end
    if not owner_can_call(waiting_drop.owner) then
        return false
    end
    if waiting_drop.frames_left > 0.0 then
        waiting_drop.frames_left = waiting_drop.frames_left - ReadFloat(textSpeed)
        return true
    end
    drop_meteor(waiting_drop.owner, waiting_drop.sora, waiting_drop.x, waiting_drop.floor_y, waiting_drop.z)
    return false
end

local function update_waiting_drops(sora)
    local still_waiting = {}
    for _, waiting_drop in ipairs(waiting_drops) do
        if update_waiting_drop(waiting_drop, sora) then
            table.insert(still_waiting, waiting_drop)
        end
    end
    waiting_drops = still_waiting
end

local function remove_meteor(meteor)
    kh1_lua_library.stop_effect(meteor.instance, meteor.slot_handle)
    kh1_lua_library.stop_floor_ring(meteor.ring)
end

local function keep_ring_showing(meteor)
    if kh1_lua_library.floor_ring_is_alive(meteor.ring) then
        return
    end
    local ring = kh1_lua_library.start_floor_ring(RING_COLOR, meteor.x, meteor.floor_y, meteor.z, RING_RADIUS, RING_HEIGHT)
    if ring ~= nil then
        meteor.ring = ring
    end
end

local function blast_party_members(meteor)
    local center_y = meteor.floor_y - BLAST_HEIGHT
    local party_members = kh1_lua_library.party_members_in_cylinder(meteor.x, center_y, meteor.z, RING_RADIUS, BLAST_HEIGHT)
    if #party_members == 0 then
        return
    end
    local record = kh1_lua_library.attack_record("meteor", METEOR_ATTACK_RECORD)
    if record == 0 then
        return
    end
    local attack = kh1_lua_library.build_attack(meteor.owner, record)
    if attack == 0 then
        return
    end
    kh1_lua_library.place_attack(attack, meteor.x, meteor.floor_y, meteor.z)
    for _, party_member in ipairs(party_members) do
        kh1_lua_library.hit_actor(attack, party_member)
    end
end

local function center_the_explosion()
    local section = kh1_lua_library.effect_set_section(red_nocturne_effects)
    local translation = section + EXPLOSION_DEFINITION + DEFINITION_TRANSLATION
    WriteFloat(translation, 0.0, true)
    WriteFloat(translation + 4, 0.0, true)
    WriteFloat(translation + 8, 0.0, true)
end

local function land(meteor)
    remove_meteor(meteor)
    center_the_explosion()
    local explosion = kh1_lua_library.spawn_effect_at_position(red_nocturne_effects, EXPLOSION_EFFECT_ID, meteor.x, meteor.floor_y, meteor.z)
    if explosion ~= 0 then
        scale_evenly(explosion, EXPLOSION_SCALE)
    end
    kh1_lua_library.rumble_pad(IMPACT_RUMBLE_PATTERN)
    blast_party_members(meteor)
end

local function update_meteor(meteor, sora)
    if sora ~= meteor.sora then
        remove_meteor(meteor)
        return false
    end
    if not owner_can_call(meteor.owner) then
        remove_meteor(meteor)
        return false
    end
    meteor.height = meteor.height - FALL_SPEED * ReadFloat(textSpeed)
    if meteor.height <= 0.0 then
        land(meteor)
        return false
    end
    kh1_lua_library.set_effect_position(meteor.instance, meteor.x, meteor.floor_y - meteor.height, meteor.z)
    keep_ring_showing(meteor)
    return true
end

local function update_meteors()
    load_wanted_effects()
    clear_leftovers_once()
    if #meteors == 0 and #waiting_drops == 0 then
        return
    end
    local sora = kh1_lua_library.sora_actor()
    if sora == 0 then
        return
    end
    update_waiting_drops(sora)
    local falling_meteors = {}
    for _, meteor in ipairs(meteors) do
        if update_meteor(meteor, sora) then
            table.insert(falling_meteors, meteor)
        end
    end
    meteors = falling_meteors
end

return {
    prepare_meteor = prepare_meteor,
    call_meteors = call_meteors,
    update_meteors = update_meteors,
}
