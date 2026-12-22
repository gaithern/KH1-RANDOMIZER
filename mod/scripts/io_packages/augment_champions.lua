---@diagnostic disable: undefined-global

local kh1_lua_library = require("kh1_lua_library")
local augment_rolls = require("augment_rolls")

local CHAMPION_CHANCE_PERCENT = 20

local wave_seed = nil
local decisions_by_record = {}
local lone_by_record = {}
local current_world = -1
local current_room = -1

local function set_wave_seed(new_wave_seed)
    wave_seed = new_wave_seed
    decisions_by_record = {}
    lone_by_record = {}
end

local function forget_after_room_change()
    local world = kh1_lua_library.get_world()
    local room = kh1_lua_library.get_room()
    if world ~= current_world or room ~= current_room then
        decisions_by_record = {}
        lone_by_record = {}
        current_world = world
        current_room = room
    end
end

local function placement_key_of(actor)
    local group = kh1_lua_library.encounter_group_of(actor)
    local name = kh1_lua_library.placement_name_of(actor)
    if group == nil or name == nil then
        return nil
    end
    local world = kh1_lua_library.get_world()
    local room = kh1_lua_library.get_room()
    return tostring(world) .. ":" .. tostring(room) .. ":" .. tostring(group) .. ":" .. name
end

local function decide(actor)
    local decision = {}
    decision.is_champion = false
    decision.augment_roll = 0
    local key = placement_key_of(actor)
    if key == nil or wave_seed == nil then
        return decision
    end
    local champion_roll = augment_rolls.roll(wave_seed, key .. ":champion")
    decision.is_champion = champion_roll % 100 < CHAMPION_CHANCE_PERCENT
    decision.augment_roll = augment_rolls.roll(wave_seed, key .. ":augment")
    return decision
end

local function decision_of(actor)
    local record = kh1_lua_library.placement_record_of(actor)
    if record == 0 then
        return nil
    end
    local decision = decisions_by_record[record]
    if decision == nil then
        decision = decide(actor)
        decisions_by_record[record] = decision
    end
    return decision
end

local function is_champion(actor)
    local decision = decision_of(actor)
    if decision == nil then
        return false
    end
    return decision.is_champion
end

local function augment_roll_of(actor)
    local decision = decision_of(actor)
    if decision == nil then
        return 0
    end
    return decision.augment_roll
end

local function wave_key_of(actor)
    local group = kh1_lua_library.encounter_group_of(actor)
    local wave = kh1_lua_library.wave_of(actor)
    if group == nil or wave == nil then
        return nil
    end
    return tostring(group) .. ":" .. tostring(wave)
end

local function update_champions(is_wave_member, can_be_champion)
    if wave_seed == nil then
        return
    end
    forget_after_room_change()
    local members_by_wave = {}
    local new_champions = {}
    kh1_lua_library.for_each_live_actor(function(actor)
        if not is_wave_member(actor) then
            return
        end
        local wave_key = wave_key_of(actor)
        if wave_key == nil then
            return
        end
        local members = members_by_wave[wave_key] or 0
        members_by_wave[wave_key] = members + 1
        local record = kh1_lua_library.placement_record_of(actor)
        if lone_by_record[record] == nil and can_be_champion(actor) then
            new_champions[#new_champions + 1] = actor
        end
    end)
    for _, actor in ipairs(new_champions) do
        local record = kh1_lua_library.placement_record_of(actor)
        lone_by_record[record] = members_by_wave[wave_key_of(actor)] == 1
    end
end

local function is_lone_champion(actor)
    local record = kh1_lua_library.placement_record_of(actor)
    return lone_by_record[record] == true
end

return {
    set_wave_seed = set_wave_seed,
    update_champions = update_champions,
    is_champion = is_champion,
    is_lone_champion = is_lone_champion,
    augment_roll_of = augment_roll_of,
}
