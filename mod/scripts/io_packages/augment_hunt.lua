---@diagnostic disable: undefined-global

local kh1_lua_library = require("kh1_lua_library")
local augment_freeze = require("augment_freeze")

local RING_COLOR = kh1_lua_library.floor_ring_color(20, 60, 120)
local RING_RADIUS = 200.0
local RING_HEIGHT = 0.5
local RING_SPEED = 3.0
local REACH_HEIGHT = 100.0

local hunt = nil

local function flat_distance(from_x, from_z, to_x, to_z)
    local distance_x = to_x - from_x
    local distance_z = to_z - from_z
    return math.sqrt(distance_x * distance_x + distance_z * distance_z)
end

local function send_ring_home(current_hunt)
    local owner_x, owner_y, owner_z = kh1_lua_library.actor_position(current_hunt.owner)
    current_hunt.ring_x = owner_x
    current_hunt.ring_z = owner_z
end

local function start_hunt(owner)
    local sora = kh1_lua_library.sora_actor()
    if sora == 0 then
        return
    end
    local new_hunt = {}
    new_hunt.owner = owner
    new_hunt.sora = sora
    new_hunt.ring = nil
    new_hunt.ring_y = 0.0
    send_ring_home(new_hunt)
    hunt = new_hunt
end

local function hide_ring(current_hunt)
    if current_hunt.ring ~= nil then
        kh1_lua_library.stop_floor_ring(current_hunt.ring)
        current_hunt.ring = nil
    end
end

local function end_hunt()
    hide_ring(hunt)
    hunt = nil
end

local function chase_sora(current_hunt)
    local sora_x, sora_y, sora_z = kh1_lua_library.actor_position(current_hunt.sora)
    local distance = flat_distance(current_hunt.ring_x, current_hunt.ring_z, sora_x, sora_z)
    local step = RING_SPEED * ReadFloat(textSpeed)
    if distance <= step then
        current_hunt.ring_x = sora_x
        current_hunt.ring_z = sora_z
        return
    end
    current_hunt.ring_x = current_hunt.ring_x + (sora_x - current_hunt.ring_x) / distance * step
    current_hunt.ring_z = current_hunt.ring_z + (sora_z - current_hunt.ring_z) / distance * step
end

local function show_ring(current_hunt)
    local floor_y = kh1_lua_library.ground_height_under(current_hunt.sora)
    current_hunt.ring_y = floor_y
    local ring = current_hunt.ring
    if ring == nil or not kh1_lua_library.floor_ring_is_alive(ring) then
        current_hunt.ring = kh1_lua_library.start_floor_ring(RING_COLOR, current_hunt.ring_x, floor_y, current_hunt.ring_z, RING_RADIUS, RING_HEIGHT)
        return
    end
    kh1_lua_library.move_floor_ring(ring, current_hunt.ring_x, floor_y, current_hunt.ring_z)
end

local function sora_is_in_ring(current_hunt)
    local sora_x, sora_y, sora_z = kh1_lua_library.actor_position(current_hunt.sora)
    local height_from_ring = math.abs(sora_y - current_hunt.ring_y)
    if height_from_ring > REACH_HEIGHT then
        return false
    end
    local distance = flat_distance(sora_x, sora_z, current_hunt.ring_x, current_hunt.ring_z)
    return distance <= RING_RADIUS
end

local function update_hunt(owner)
    local sora = kh1_lua_library.sora_actor()
    if sora == 0 then
        return false
    end
    if hunt ~= nil then
        if hunt.owner ~= owner or sora ~= hunt.sora then
            end_hunt()
        end
    end
    if owner == 0 then
        return false
    end
    if hunt == nil then
        start_hunt(owner)
    end
    if hunt == nil then
        return false
    end
    if augment_freeze.sora_is_frozen() then
        send_ring_home(hunt)
    else
        chase_sora(hunt)
    end
    show_ring(hunt)
    return sora_is_in_ring(hunt)
end

return {
    update_hunt = update_hunt,
}
