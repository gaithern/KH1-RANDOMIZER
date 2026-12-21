---@diagnostic disable: undefined-global

local kh1_lua_library = require("kh1_lua_library")

local HALF_TURN = math.pi
local QUARTER_TURN = math.pi / 2
local LONGEST_BLINK_FRAMES = 20
local BLINK_ARRIVED_DISTANCE = 20.0
local INVISIBLE = 0.0
local VISIBLE = 1.0

local blinks = {}

local function start_blink_away_from_sora(actor, distance)
    if blinks[actor] ~= nil then
        return
    end
    local sora = kh1_lua_library.sora_actor()
    if sora == 0 then
        return
    end
    local actor_x, _, actor_z = kh1_lua_library.actor_position(actor)
    local sora_x, _, sora_z = kh1_lua_library.actor_position(sora)
    local angle_away = math.atan(actor_z - sora_z, actor_x - sora_x)
    local random_turn = math.random() * HALF_TURN - QUARTER_TURN
    local angle = angle_away + random_turn
    blinks[actor] = {
        target_x = actor_x + math.cos(angle) * distance,
        target_z = actor_z + math.sin(angle) * distance,
        frames_left = LONGEST_BLINK_FRAMES,
    }
end

local function end_blink(actor)
    blinks[actor] = nil
    kh1_lua_library.set_actor_alpha(actor, VISIBLE)
end

local function update_blink(actor, blink)
    local actor_x, _, actor_z = kh1_lua_library.actor_position(actor)
    local left_x = blink.target_x - actor_x
    local left_z = blink.target_z - actor_z
    local distance_left = math.sqrt(left_x * left_x + left_z * left_z)
    if distance_left < BLINK_ARRIVED_DISTANCE or blink.frames_left <= 0 or kh1_lua_library.hp_of(actor) <= 0 then
        end_blink(actor)
        return
    end
    kh1_lua_library.set_actor_alpha(actor, INVISIBLE)
    kh1_lua_library.push_actor(actor, left_x, 0.0, left_z)
    blink.frames_left = blink.frames_left - 1
end

local function update_blinks()
    local blinking_actors = {}
    for actor in pairs(blinks) do
        table.insert(blinking_actors, actor)
    end
    for _, actor in ipairs(blinking_actors) do
        update_blink(actor, blinks[actor])
    end
end

return {
    start_blink_away_from_sora = start_blink_away_from_sora,
    update_blinks = update_blinks,
}
