---@diagnostic disable: undefined-global

local kh1_lua_library = require("kh1_lua_library")

local champions_by_wave = {}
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
        champions_sora = sora
    end
end

local function update_champions(can_be_champion)
    forget_champions_after_room_change()
    local candidates_by_wave = {}
    local new_waves = {}
    kh1_lua_library.for_each_live_actor(function(actor)
        if not can_be_champion(actor) then
            return
        end
        local key = wave_key_of(actor)
        if key == nil then
            return
        end
        if champions_by_wave[key] ~= nil then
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
        local candidates = candidates_by_wave[key]
        champions_by_wave[key] = candidates[math.random(#candidates)]
    end
end

local function is_champion(actor)
    local key = wave_key_of(actor)
    if key == nil then
        return false
    end
    return champions_by_wave[key] == actor
end

return {
    update_champions = update_champions,
    is_champion = is_champion,
}
