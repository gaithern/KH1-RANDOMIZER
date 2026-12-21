---@diagnostic disable: undefined-global

local kh1_lua_library = require("kh1_lua_library")

local RING_COLOR = kh1_lua_library.floor_ring_color(110, 90, 20)
local RING_RADIUS = 150.0
local RING_HEIGHT = 0.5
local RING_SPEED = 4.0
local WANDER_DISTANCE = 500.0
local FRAMES_TO_UNLOCK = 120.0
local UNLOCKED_FRAMES = 600.0
local SHIELDED_ALPHA = 0.5
local NORMAL_ALPHA = 1.0
local NORMAL_TINT = 1.0
local CHARGED_RED = 1.6
local CHARGED_GREEN = 1.4
local CHARGED_BLUE = 0.3

local ward = nil

local function flat_distance(from_x, from_z, to_x, to_z)
    local distance_x = to_x - from_x
    local distance_z = to_z - from_z
    return math.sqrt(distance_x * distance_x + distance_z * distance_z)
end

local function pick_new_target(current_ward)
    local sora_x, sora_y, sora_z = kh1_lua_library.actor_position(current_ward.sora)
    local angle = math.random() * 2.0 * math.pi
    local distance = math.random() * WANDER_DISTANCE
    current_ward.target_x = sora_x + math.cos(angle) * distance
    current_ward.target_z = sora_z + math.sin(angle) * distance
end

local function place_ring_somewhere_new(current_ward)
    pick_new_target(current_ward)
    current_ward.ring_x = current_ward.target_x
    current_ward.ring_z = current_ward.target_z
    pick_new_target(current_ward)
end

local function start_ward(owner)
    local sora = kh1_lua_library.sora_actor()
    if sora == 0 then
        return
    end
    local new_ward = {}
    new_ward.owner = owner
    new_ward.sora = sora
    new_ward.ring = nil
    new_ward.charge = 0.0
    new_ward.sora_tinted = false
    new_ward.unlocked_frames_left = 0.0
    place_ring_somewhere_new(new_ward)
    ward = new_ward
end

local function hide_ring(current_ward)
    if current_ward.ring ~= nil then
        kh1_lua_library.stop_floor_ring(current_ward.ring)
        current_ward.ring = nil
    end
end

local function show_ring(current_ward)
    local floor_y = kh1_lua_library.ground_height_under(current_ward.sora)
    local ring = current_ward.ring
    if ring == nil or not kh1_lua_library.floor_ring_is_alive(ring) then
        current_ward.ring = kh1_lua_library.start_floor_ring(RING_COLOR, current_ward.ring_x, floor_y, current_ward.ring_z, RING_RADIUS, RING_HEIGHT)
        return
    end
    kh1_lua_library.move_floor_ring(ring, current_ward.ring_x, floor_y, current_ward.ring_z)
end

local function move_ring(current_ward)
    local distance = flat_distance(current_ward.ring_x, current_ward.ring_z, current_ward.target_x, current_ward.target_z)
    local step = RING_SPEED * ReadFloat(textSpeed)
    if distance <= step then
        current_ward.ring_x = current_ward.target_x
        current_ward.ring_z = current_ward.target_z
        pick_new_target(current_ward)
        return
    end
    current_ward.ring_x = current_ward.ring_x + (current_ward.target_x - current_ward.ring_x) / distance * step
    current_ward.ring_z = current_ward.ring_z + (current_ward.target_z - current_ward.ring_z) / distance * step
end

local function sora_is_in_ring(current_ward)
    local sora_x, sora_y, sora_z = kh1_lua_library.actor_position(current_ward.sora)
    local distance = flat_distance(sora_x, sora_z, current_ward.ring_x, current_ward.ring_z)
    return distance <= RING_RADIUS
end

local function tint_part_of_the_way(charged_value, part)
    return NORMAL_TINT + (charged_value - NORMAL_TINT) * part
end

local function show_charge(current_ward)
    local part = current_ward.charge / FRAMES_TO_UNLOCK
    local red = tint_part_of_the_way(CHARGED_RED, part)
    local green = tint_part_of_the_way(CHARGED_GREEN, part)
    local blue = tint_part_of_the_way(CHARGED_BLUE, part)
    kh1_lua_library.set_actor_tint(current_ward.sora, red, green, blue)
    current_ward.sora_tinted = true
end

local function clear_sora_tint(current_ward)
    if current_ward.sora_tinted then
        kh1_lua_library.clear_actor_tint(current_ward.sora)
        current_ward.sora_tinted = false
    end
end

local function clear_charge(current_ward)
    clear_sora_tint(current_ward)
    current_ward.charge = 0.0
end

local function update_charge(current_ward)
    local frames_passed = ReadFloat(textSpeed)
    if sora_is_in_ring(current_ward) then
        current_ward.charge = current_ward.charge + frames_passed
    else
        current_ward.charge = math.max(current_ward.charge - frames_passed, 0.0)
    end
end

local function unlock(current_ward)
    clear_charge(current_ward)
    hide_ring(current_ward)
    kh1_lua_library.set_actor_alpha(current_ward.owner, NORMAL_ALPHA)
    current_ward.unlocked_frames_left = UNLOCKED_FRAMES
end

local function update_shielded(current_ward)
    kh1_lua_library.set_actor_alpha(current_ward.owner, SHIELDED_ALPHA)
    move_ring(current_ward)
    show_ring(current_ward)
    update_charge(current_ward)
    if current_ward.charge >= FRAMES_TO_UNLOCK then
        unlock(current_ward)
        return
    end
    if current_ward.charge > 0.0 then
        show_charge(current_ward)
    else
        clear_sora_tint(current_ward)
    end
end

local function update_unlocked(current_ward)
    current_ward.unlocked_frames_left = current_ward.unlocked_frames_left - ReadFloat(textSpeed)
    if current_ward.unlocked_frames_left <= 0.0 then
        current_ward.unlocked_frames_left = 0.0
        place_ring_somewhere_new(current_ward)
    end
end

local function end_ward()
    hide_ring(ward)
    if kh1_lua_library.sora_actor() == ward.sora then
        clear_charge(ward)
    end
    if kh1_lua_library.is_live_actor(ward.owner) then
        kh1_lua_library.set_actor_alpha(ward.owner, NORMAL_ALPHA)
    end
    ward = nil
end

local function update_ward(owner)
    local sora = kh1_lua_library.sora_actor()
    if sora == 0 then
        return
    end
    if ward ~= nil then
        if ward.owner ~= owner or sora ~= ward.sora then
            end_ward()
        end
    end
    if owner == 0 then
        return
    end
    if ward == nil then
        start_ward(owner)
    end
    if ward == nil then
        return
    end
    if ward.unlocked_frames_left > 0.0 then
        update_unlocked(ward)
    else
        update_shielded(ward)
    end
end

local function ward_protects(enemy)
    if ward == nil then
        return false
    end
    if ward.owner ~= enemy then
        return false
    end
    return ward.unlocked_frames_left <= 0.0
end

return {
    update_ward = update_ward,
    ward_protects = ward_protects,
}
