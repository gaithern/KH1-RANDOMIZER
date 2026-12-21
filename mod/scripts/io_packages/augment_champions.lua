---@diagnostic disable: undefined-global

local kh1_lua_library = require("kh1_lua_library")
local augment_rolls = require("augment_rolls")

local wave_seed = nil
local champions_by_wave = {}
local solo_waves = {}
local defeated_waves = {}
local champions_world = -1
local champions_room = -1

local function set_wave_seed(new_wave_seed)
    wave_seed = new_wave_seed
end

local function wave_key_of(actor)
    local group = kh1_lua_library.encounter_group_of(actor)
    local wave = kh1_lua_library.wave_of(actor)
    if group == nil or wave == nil then
        return nil
    end
    return tostring(champions_world) .. ":" .. tostring(champions_room) .. ":" .. tostring(group) .. ":" .. tostring(wave)
end

local function forget_champions()
    champions_by_wave = {}
    solo_waves = {}
    defeated_waves = {}
end

local function forget_champions_after_room_change()
    local world = kh1_lua_library.get_world()
    local room = kh1_lua_library.get_room()
    if world ~= champions_world or room ~= champions_room then
        forget_champions()
        champions_world = world
        champions_room = room
    end
end

local function members_of_rarest_species(candidates)
    local count_by_species = {}
    for _, actor in ipairs(candidates) do
        local species = kh1_lua_library.character_id_of(actor)
        local count = count_by_species[species] or 0
        count_by_species[species] = count + 1
    end
    local fewest = nil
    for _, count in pairs(count_by_species) do
        if fewest == nil or count < fewest then
            fewest = count
        end
    end
    local rarest = {}
    for _, actor in ipairs(candidates) do
        local species = kh1_lua_library.character_id_of(actor)
        if count_by_species[species] == fewest then
            rarest[#rarest + 1] = actor
        end
    end
    return rarest
end

local function comes_first_in_room_file(actor, other_actor)
    return kh1_lua_library.placement_record_of(actor) < kh1_lua_library.placement_record_of(other_actor)
end

local function pick_champion(key, candidates)
    local rarest = members_of_rarest_species(candidates)
    table.sort(rarest, comes_first_in_room_file)
    local roll = augment_rolls.roll(wave_seed, key .. ":champion")
    return rarest[roll % #rarest + 1]
end

local function forget_champions_that_left(live_actors)
    for key, champion in pairs(champions_by_wave) do
        if not live_actors[champion] and not defeated_waves[key] then
            champions_by_wave[key] = nil
            solo_waves[key] = nil
        end
    end
end

local function update_champions(can_be_champion, is_wave_member)
    if wave_seed == nil then
        return
    end
    forget_champions_after_room_change()
    local live_actors = {}
    local candidates_by_wave = {}
    local members_by_wave = {}
    local new_waves = {}
    kh1_lua_library.for_each_live_actor(function(actor)
        live_actors[actor] = true
        if not is_wave_member(actor) then
            return
        end
        local key = wave_key_of(actor)
        if key == nil then
            return
        end
        if champions_by_wave[key] ~= nil then
            return
        end
        local members = members_by_wave[key] or 0
        members_by_wave[key] = members + 1
        if not can_be_champion(actor) then
            return
        end
        local candidates = candidates_by_wave[key]
        if candidates == nil then
            candidates = {}
            candidates_by_wave[key] = candidates
            new_waves[#new_waves + 1] = key
        end
        candidates[#candidates + 1] = actor
    end)
    forget_champions_that_left(live_actors)
    for _, key in ipairs(new_waves) do
        champions_by_wave[key] = pick_champion(key, candidates_by_wave[key])
        solo_waves[key] = members_by_wave[key] == 1
    end
end

local function is_champion(actor)
    local key = wave_key_of(actor)
    if key == nil then
        return false
    end
    return champions_by_wave[key] == actor
end

local function is_solo_champion(actor)
    if not is_champion(actor) then
        return false
    end
    local key = wave_key_of(actor)
    return solo_waves[key] == true
end

local function augment_roll_of(actor)
    local key = wave_key_of(actor)
    if key == nil then
        return 0
    end
    return augment_rolls.roll(wave_seed, key .. ":augment")
end

local function remember_defeat(actor)
    if not is_champion(actor) then
        return
    end
    defeated_waves[wave_key_of(actor)] = true
end

return {
    set_wave_seed = set_wave_seed,
    update_champions = update_champions,
    is_champion = is_champion,
    is_solo_champion = is_solo_champion,
    augment_roll_of = augment_roll_of,
    remember_defeat = remember_defeat,
}
