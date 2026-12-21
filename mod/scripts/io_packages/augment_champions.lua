---@diagnostic disable: undefined-global

local kh1_lua_library = require("kh1_lua_library")

local champions_by_wave = {}
local solo_waves = {}
local replacements_by_wave = {}
local champions_sora = 0

local function wave_key_of(actor)
    local group = kh1_lua_library.encounter_group_of(actor)
    local wave = kh1_lua_library.wave_of(actor)
    if group == nil or wave == nil then
        return nil
    end
    return tostring(group) .. ":" .. tostring(wave)
end

local function forget_champions_after_room_change()
    local sora = kh1_lua_library.sora_actor()
    if sora == 0 then
        return
    end
    if sora ~= champions_sora then
        champions_by_wave = {}
        solo_waves = {}
        replacements_by_wave = {}
        champions_sora = sora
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

local function update_champions(can_be_champion, is_wave_member)
    forget_champions_after_room_change()
    local candidates_by_wave = {}
    local members_by_wave = {}
    local new_waves = {}
    kh1_lua_library.for_each_live_actor(function(actor)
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
    for _, key in ipairs(new_waves) do
        local rarest = members_of_rarest_species(candidates_by_wave[key])
        champions_by_wave[key] = rarest[math.random(#rarest)]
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

local function replacement_augment_of(actor)
    local key = wave_key_of(actor)
    if key == nil then
        return nil
    end
    return replacements_by_wave[key]
end

local function set_replacement_augment(actor, augment)
    local key = wave_key_of(actor)
    if key == nil then
        return
    end
    replacements_by_wave[key] = augment
end

return {
    update_champions = update_champions,
    is_champion = is_champion,
    is_solo_champion = is_solo_champion,
    replacement_augment_of = replacement_augment_of,
    set_replacement_augment = set_replacement_augment,
}
