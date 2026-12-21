---@diagnostic disable: undefined-global

local kh1_lua_library = require("kh1_lua_library")

local WAVE_COLOR = kh1_lua_library.floor_ring_color(120, 50, 10)
local WAVE_HEIGHT = 0.5
local START_RADIUS = 50.0
local END_RADIUS = 1500.0
local GROWTH_PER_FRAME = 10.0
local SAME_LEVEL_HEIGHT = 50.0

local WAVE_ATTACK_RECORD = {
    stat_source = kh1_lua_library.STAT_SOURCE_OWNER_STRENGTH,
    element = kh1_lua_library.ELEMENT_PHYSICAL,
    reaction_vs_party = kh1_lua_library.REACTION_KNOCK_DOWN,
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
    attack_id = 10703,
}

local waves = {}

local function owner_can_hit(owner)
    if not kh1_lua_library.is_live_actor(owner) then
        return false
    end
    return kh1_lua_library.hp_of(owner) > 0
end

local function wave_floor_height(sora, owner)
    if kh1_lua_library.actor_is_on_ground(sora) then
        local sora_x, sora_y, sora_z = kh1_lua_library.actor_position(sora)
        return sora_y
    end
    return kh1_lua_library.ground_height_under(owner)
end

local function start_shockwave(owner)
    local sora = kh1_lua_library.sora_actor()
    if sora == 0 then
        return false
    end
    local owner_x, owner_y, owner_z = kh1_lua_library.actor_position(owner)
    local floor_y = wave_floor_height(sora, owner)
    local ring = kh1_lua_library.start_floor_ring(WAVE_COLOR, owner_x, floor_y, owner_z, START_RADIUS, WAVE_HEIGHT)
    if ring == nil then
        return false
    end
    local new_wave = {}
    new_wave.owner = owner
    new_wave.sora = sora
    new_wave.x = owner_x
    new_wave.y = floor_y
    new_wave.z = owner_z
    new_wave.radius = START_RADIUS
    new_wave.ring = ring
    new_wave.passed_sora = false
    table.insert(waves, new_wave)
    return true
end

local function flat_distance_to(actor, x, z)
    local actor_x, actor_y, actor_z = kh1_lua_library.actor_position(actor)
    local distance_x = actor_x - x
    local distance_z = actor_z - z
    return math.sqrt(distance_x * distance_x + distance_z * distance_z)
end

local function knock_down_sora(current_wave)
    local record = kh1_lua_library.attack_record("shockwave", WAVE_ATTACK_RECORD)
    if record == 0 then
        return
    end
    local attack = kh1_lua_library.build_attack(current_wave.owner, record)
    if attack == 0 then
        return
    end
    kh1_lua_library.place_attack(attack, current_wave.x, current_wave.y, current_wave.z)
    kh1_lua_library.hit_actor(attack, current_wave.sora)
end

local function sora_stands_on_wave_level(current_wave)
    if not kh1_lua_library.actor_is_on_ground(current_wave.sora) then
        return false
    end
    local sora_x, sora_y, sora_z = kh1_lua_library.actor_position(current_wave.sora)
    local height_difference = math.abs(sora_y - current_wave.y)
    return height_difference <= SAME_LEVEL_HEIGHT
end

local function check_wave_passing_sora(current_wave, previous_radius)
    if current_wave.passed_sora then
        return
    end
    local distance = flat_distance_to(current_wave.sora, current_wave.x, current_wave.z)
    if distance > current_wave.radius then
        return
    end
    current_wave.passed_sora = true
    if distance <= previous_radius then
        return
    end
    if sora_stands_on_wave_level(current_wave) then
        knock_down_sora(current_wave)
    end
end

local function wave_should_end(current_wave, sora)
    if sora ~= current_wave.sora then
        return true
    end
    if not owner_can_hit(current_wave.owner) then
        return true
    end
    return current_wave.radius >= END_RADIUS
end

local function grow_wave(current_wave)
    local previous_radius = current_wave.radius
    current_wave.radius = previous_radius + GROWTH_PER_FRAME * ReadFloat(textSpeed)
    if current_wave.radius >= END_RADIUS then
        return
    end
    kh1_lua_library.set_floor_ring_radius(current_wave.ring, current_wave.radius)
    check_wave_passing_sora(current_wave, previous_radius)
end

local function update_shockwave()
    if #waves == 0 then
        return
    end
    local sora = kh1_lua_library.sora_actor()
    if sora == 0 then
        return
    end
    local growing_waves = {}
    for _, current_wave in ipairs(waves) do
        if not wave_should_end(current_wave, sora) then
            grow_wave(current_wave)
        end
        if wave_should_end(current_wave, sora) then
            kh1_lua_library.stop_floor_ring(current_wave.ring)
        else
            table.insert(growing_waves, current_wave)
        end
    end
    waves = growing_waves
end

return {
    start_shockwave = start_shockwave,
    update_shockwave = update_shockwave,
}
