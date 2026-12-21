---@diagnostic disable: undefined-global

local kh1_lua_library = require("kh1_lua_library")

local RING_HEIGHT = 0.5

local rings_by_enemy = {}
local rings_shown_this_frame = {}

local function show_ring_under(enemy, color, radius)
    local x, y, z = kh1_lua_library.actor_position(enemy)
    local ring = rings_by_enemy[enemy]
    if ring == nil or not kh1_lua_library.floor_ring_is_alive(ring) then
        ring = kh1_lua_library.start_floor_ring(color, x, y, z, radius, RING_HEIGHT)
    end
    if ring == nil then
        return
    end
    kh1_lua_library.move_floor_ring(ring, x, y, z)
    rings_shown_this_frame[enemy] = ring
end

local function stop_rings_not_shown()
    for enemy, ring in pairs(rings_by_enemy) do
        if rings_shown_this_frame[enemy] == nil then
            kh1_lua_library.stop_floor_ring(ring)
        end
    end
    rings_by_enemy = rings_shown_this_frame
    rings_shown_this_frame = {}
end

return {
    show_ring_under = show_ring_under,
    stop_rings_not_shown = stop_rings_not_shown,
}
