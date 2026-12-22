---@diagnostic disable: undefined-global

local kh1_lua_library = require("kh1_lua_library")
local augment_poison = require("augment_poison")
local augment_freeze = require("augment_freeze")
local augment_shock = require("augment_shock")
local augment_storm = require("augment_storm")
local augment_blink = require("augment_blink")
local augment_frostbite = require("augment_frostbite")
local augment_burn = require("augment_burn")
local augment_rings = require("augment_rings")
local augment_shockwave = require("augment_shockwave")
local augment_ward = require("augment_ward")
local augment_hunt = require("augment_hunt")
local augment_meteor = require("augment_meteor")
local augment_champions = require("augment_champions")

local NO_AUGMENT = 0
local NOT_PAUSED = 0

local FIRST_REGULAR_ENEMY_ID = 300
local LAST_REGULAR_ENEMY_ID = 399
local LOCK_ID = 524
local SHOCK_ID = 525
local BARREL_ID = 526

local APPLIED_TAG = 0x41554731

local FORTIFIED = 1
local MIGHTY = 2
local SWIFT = 3
local GHOSTLY = 5
local TINY = 6
local FROSTBITE = 7
local VENOMOUS = 8
local BURSTING = 9
local LEECHING = 11
local SANGUINE = 13
local VENGEFUL = 14
local THORNS = 15
local BLINKING = 16
local STORMING = 19
local CHARGED = 21
local SCORCHING = 22
local TEMPEST = 23
local SHOCKWAVE = 24
local ENRAGED = 25
local WARDING = 26
local HUNTING = 27
local METEOR = 28

local AUGMENTS_BY_NAME = {
    fortified = FORTIFIED,
    mighty = MIGHTY,
    swift = SWIFT,
    ghostly = GHOSTLY,
    tiny = TINY,
    frostbite = FROSTBITE,
    venomous = VENOMOUS,
    bursting = BURSTING,
    leeching = LEECHING,
    sanguine = SANGUINE,
    vengeful = VENGEFUL,
    thorns = THORNS,
    blinking = BLINKING,
    storming = STORMING,
    charged = CHARGED,
    scorching = SCORCHING,
    tempest = TEMPEST,
    shockwave = SHOCKWAVE,
    enraged = ENRAGED,
    warding = WARDING,
    hunting = HUNTING,
    meteor = METEOR,
}

local COLORS = {
    [MIGHTY] = { 1.0, 0.3, 0.3 },
    [SWIFT] = { 0.4, 0.6, 1.0 },
    [FROSTBITE] = { 0.3, 1.2, 1.99 },
    [VENOMOUS] = { 0.4, 1.0, 0.4 },
    [BURSTING] = { 0.8, 0.4, 1.0 },
    [LEECHING] = { 1.2, 0.3, 0.8 },
    [SANGUINE] = { 0.7, 0.1, 0.1 },
    [VENGEFUL] = { 1.8, 0.7, 0.1 },
    [THORNS] = { 0.6, 0.7, 0.2 },
    [BLINKING] = { 0.7, 0.3, 1.6 },
    [STORMING] = { 1.6, 1.5, 0.3 },
    [CHARGED] = { 1.2, 1.6, 0.5 },
    [SCORCHING] = { 1.9, 0.9, 0.3 },
    [TEMPEST] = { 1.9, 1.8, 0.2 },
    [SHOCKWAVE] = { 1.8, 1.0, 0.4 },
}

local LABELS = {
    [FORTIFIED] = { text = "Fortified", color = 0x8030A0FF },
    [MIGHTY] = { text = "Mighty", color = 0x803030FF },
    [SWIFT] = { text = "Swift", color = 0x80FFA060 },
    [GHOSTLY] = { text = "Ghostly", color = 0x80FFD0D0 },
    [TINY] = { text = "Tiny", color = 0x80D090FF },
    [FROSTBITE] = { text = "Frostbite", color = 0x80FFC050 },
    [VENOMOUS] = { text = "Venomous", color = 0x8050FF50 },
    [BURSTING] = { text = "Bursting", color = 0x80FF60C0 },
    [LEECHING] = { text = "Leeching", color = 0x80B060FF },
    [SANGUINE] = { text = "Sanguine", color = 0x804040E0 },
    [VENGEFUL] = { text = "Vengeful", color = 0x802070FF },
    [THORNS] = { text = "Thorns", color = 0x8050D0B0 },
    [BLINKING] = { text = "Blinking", color = 0x80FF70B0 },
    [STORMING] = { text = "Storming", color = 0x8040E0FF },
    [CHARGED] = { text = "Charged", color = 0x8050FFC0 },
    [SCORCHING] = { text = "Scorching", color = 0x803090FF },
    [TEMPEST] = { text = "Tempest", color = 0x8000D0FF },
    [SHOCKWAVE] = { text = "Shockwave", color = 0x803080FF },
    [ENRAGED] = { text = "Enraged", color = 0x802020FF },
    [WARDING] = { text = "Warding", color = 0x80FFFF40 },
    [HUNTING] = { text = "Hunting", color = 0x80FFA040 },
    [METEOR] = { text = "Meteor", color = 0x802060FF },
}

local SIZES = {
    [FORTIFIED] = 1.4,
    [TINY] = 0.6,
}

local GHOSTLY_ALPHA = 0.35
local SWIFT_ANIMATION_SPEED = 2.0
local SWIFT_EXTRA_GROUND_SPEED = 1.0
local FORTIFIED_HP_MULTIPLIER = 2
local CHAMPION_BASE_HP = 300
local CHAMPION_HP_MULTIPLIER = 2
local CHAMPION_DAMAGE_MULTIPLIER = 2.0
local CHAMPION_GRAVITY_RESISTANCE = 0.04
local CHAMPION_STOP_RESISTANCE = 0.0
local CHAMPION_HIT_CAP_PART = 0.2
local MIGHTY_DAMAGE_MULTIPLIER = 2.0
local LEECHING_HEALED_PART = 1.0
local SANGUINE_RANGE = 400.0
local SANGUINE_HEALED_PART = 0.1
local FRAMES_BETWEEN_SANGUINE_HEALS = 30.0
local THORNS_DAMAGE = 1
local THORNS_RANGE = 400.0
local BLINKING_DISTANCE = 800.0
local FROSTBITE_RANGE = 300.0
local FRAMES_BETWEEN_STORM_STRIKES = 150.0
local FRAMES_BETWEEN_TEMPEST_STRIKES = 45.0
local FRAMES_BETWEEN_SHOCKWAVES = 90.0
local ENRAGED_TINT = { 1.0, 0.3, 0.3 }
local FRAMES_BETWEEN_METEORS = 120.0

local RING_COLORS = {
    [FROSTBITE] = kh1_lua_library.floor_ring_color(20, 60, 120),
    [SANGUINE] = kh1_lua_library.floor_ring_color(110, 15, 15),
}

local RING_RADII = {
    [FROSTBITE] = FROSTBITE_RANGE,
    [SANGUINE] = SANGUINE_RANGE,
}

local CHAMPION_AUGMENTS = {
    FORTIFIED, MIGHTY, SWIFT, GHOSTLY, TINY, FROSTBITE, VENOMOUS, BURSTING,
    LEECHING, SANGUINE, VENGEFUL, THORNS, BLINKING, STORMING, CHARGED, SCORCHING,
}

local augments_by_character = {}
local champion_species = {}
local triggers_started = false
local frames_until_storm_strike = FRAMES_BETWEEN_STORM_STRIKES
local frames_until_tempest_strike = FRAMES_BETWEEN_TEMPEST_STRIKES
local frames_until_shockwave = FRAMES_BETWEEN_SHOCKWAVES
local frames_until_meteor = FRAMES_BETWEEN_METEORS
local frames_until_sanguine_heal = FRAMES_BETWEEN_SANGUINE_HEALS

local function set_enemy_augment(character_id, augment_name)
    local augment = AUGMENTS_BY_NAME[augment_name]
    if augment == nil then
        return false, "unknown augment " .. tostring(augment_name)
    end
    augments_by_character[character_id] = augment
    return true, nil
end

local function allow_champion_species(character_id)
    champion_species[character_id] = true
end

local function set_wave_seed(wave_seed)
    augment_champions.set_wave_seed(wave_seed)
end

local function clear_enemy_augments()
    augments_by_character = {}
    champion_species = {}
    augment_champions.set_wave_seed(nil)
end

local function augment_of_character(character_id)
    if character_id == nil then
        return NO_AUGMENT
    end
    local augment = augments_by_character[character_id]
    if augment == nil then
        return NO_AUGMENT
    end
    return augment
end

local function is_regular_character(character_id)
    if character_id == nil then
        return false
    end
    if character_id == LOCK_ID or character_id == SHOCK_ID or character_id == BARREL_ID then
        return true
    end
    return character_id >= FIRST_REGULAR_ENEMY_ID and character_id <= LAST_REGULAR_ENEMY_ID
end

local function is_regular_enemy(actor)
    if not kh1_lua_library.is_enemy(actor) then
        return false
    end
    return is_regular_character(kh1_lua_library.character_id_of(actor))
end

local function is_champion(actor)
    if not is_regular_enemy(actor) then
        return false
    end
    if champion_species[kh1_lua_library.character_id_of(actor)] ~= true then
        return false
    end
    return augment_champions.is_champion(actor)
end

local function is_living_regular_enemy(actor)
    if not is_regular_enemy(actor) then
        return false
    end
    return kh1_lua_library.hp_of(actor) > 0
end

local function is_living_champion(actor)
    return is_living_regular_enemy(actor) and is_champion(actor)
end

local function needs_other_enemies(augment)
    return augment == SANGUINE or augment == BURSTING
end

local function augments_for_lone_champions()
    local choices = {}
    for _, augment in ipairs(CHAMPION_AUGMENTS) do
        if not needs_other_enemies(augment) then
            choices[#choices + 1] = augment
        end
    end
    return choices
end

local function champion_augment_of(actor)
    local choices = CHAMPION_AUGMENTS
    if augment_champions.is_lone_champion(actor) then
        choices = augments_for_lone_champions()
    end
    local roll = augment_champions.augment_roll_of(actor)
    return choices[roll % #choices + 1]
end

local function augment_of(actor)
    if is_regular_enemy(actor) then
        if not is_champion(actor) then
            return NO_AUGMENT
        end
        return champion_augment_of(actor)
    end
    return augment_of_character(kh1_lua_library.character_id_of(actor))
end

local function for_each_other_enemy(defeated_enemy, action)
    kh1_lua_library.for_each_live_actor(function(actor)
        if actor ~= defeated_enemy and is_regular_enemy(actor) and kh1_lua_library.hp_of(actor) > 0 then
            action(actor)
        end
    end)
end

local function distance_to_sora(actor)
    local sora = kh1_lua_library.sora_actor()
    if sora == 0 then
        return math.huge
    end
    return kh1_lua_library.distance_between(actor, sora)
end

local function heal_part_of_max_hp(actor, part)
    local max_hp = kh1_lua_library.max_hp_of(actor)
    kh1_lua_library.heal_actor(actor, math.ceil(max_hp * part))
end

local function apply_stats_once(actor, augment)
    if kh1_lua_library.max_hp_of(actor) <= 0 then
        return
    end
    if kh1_lua_library.hp_of(actor) <= 0 then
        return
    end
    local tag = kh1_lua_library.actor_tag_of(actor)
    if tag == APPLIED_TAG then
        return
    end
    if is_champion(actor) then
        local champion_max_hp = CHAMPION_BASE_HP + kh1_lua_library.max_hp_of(actor) * CHAMPION_HP_MULTIPLIER
        kh1_lua_library.set_max_hp(actor, champion_max_hp)
    end
    if augment == FORTIFIED then
        kh1_lua_library.multiply_max_hp(actor, FORTIFIED_HP_MULTIPLIER)
    end
    kh1_lua_library.set_actor_tag(actor, APPLIED_TAG)
end

local function apply_looks(actor, augment)
    local color = COLORS[augment]
    if color ~= nil then
        kh1_lua_library.set_actor_tint(actor, color[1], color[2], color[3])
    end
    local size = SIZES[augment]
    if size ~= nil then
        kh1_lua_library.set_actor_size(actor, size)
    end
end

local function harden_champion(actor)
    kh1_lua_library.set_actor_resistance(actor, kh1_lua_library.ELEMENT_PERCENT_HP, CHAMPION_GRAVITY_RESISTANCE)
    kh1_lua_library.set_actor_resistance(actor, kh1_lua_library.ELEMENT_STOP, CHAMPION_STOP_RESISTANCE)
end

local function make_ghostly(actor)
    kh1_lua_library.set_actor_alpha(actor, GHOSTLY_ALPHA)
    kh1_lua_library.disable_actor_body_collision(actor)
end

local function speed_up(actor)
    kh1_lua_library.set_actor_motion_speed(actor, SWIFT_ANIMATION_SPEED)
    kh1_lua_library.add_ground_speed(actor, SWIFT_EXTRA_GROUND_SPEED)
end

local function prepare_effects(augment)
    if augment == FROSTBITE or augment == HUNTING then
        augment_freeze.prepare_freeze()
    elseif augment == VENOMOUS or augment == BURSTING then
        augment_poison.prepare_poison()
    elseif augment == STORMING or augment == TEMPEST then
        augment_storm.prepare_storm()
    elseif augment == METEOR then
        augment_meteor.prepare_meteor()
    elseif augment == CHARGED then
        augment_shock.prepare_shock()
    end
end

local function is_enraged(actor)
    local hp = kh1_lua_library.hp_of(actor)
    if hp <= 0 then
        return false
    end
    return hp * 2 <= kh1_lua_library.max_hp_of(actor)
end

local function is_last_one_standing(actor)
    if kh1_lua_library.hp_of(actor) <= 0 then
        return false
    end
    local others_alive = 0
    for_each_other_enemy(actor, function(enemy)
        others_alive = others_alive + 1
    end)
    return others_alive == 0
end

local function show_rage(actor)
    kh1_lua_library.set_actor_tint(actor, ENRAGED_TINT[1], ENRAGED_TINT[2], ENRAGED_TINT[3])
    speed_up(actor)
end

local function multiply_hit_damage(hit_record, multiplier)
    local damage = kh1_lua_library.hit_damage(hit_record)
    if damage > 0 then
        kh1_lua_library.set_hit_damage(hit_record, math.ceil(damage * multiplier))
    end
end

local function a_charged_enemy_is_alive()
    local found = false
    kh1_lua_library.for_each_live_actor(function(actor)
        if is_regular_enemy(actor) and kh1_lua_library.hp_of(actor) > 0 and augment_of(actor) == CHARGED then
            found = true
        end
    end)
    return found
end

local function on_sora_hit(enemy, attack, hit_record)
    if is_champion(enemy) then
        multiply_hit_damage(hit_record, CHAMPION_DAMAGE_MULTIPLIER)
    end
    if is_regular_enemy(enemy) and a_charged_enemy_is_alive() then
        augment_shock.shock_sora()
    end
    local augment = augment_of(enemy)
    if augment == MIGHTY then
        multiply_hit_damage(hit_record, MIGHTY_DAMAGE_MULTIPLIER)
    elseif augment == ENRAGED and is_enraged(enemy) then
        multiply_hit_damage(hit_record, MIGHTY_DAMAGE_MULTIPLIER)
    elseif augment == VENGEFUL and is_last_one_standing(enemy) then
        multiply_hit_damage(hit_record, MIGHTY_DAMAGE_MULTIPLIER)
    elseif augment == VENOMOUS then
        augment_poison.poison_sora()
    elseif augment == LEECHING then
        heal_part_of_max_hp(enemy, LEECHING_HEALED_PART)
    elseif augment == SCORCHING then
        augment_burn.burn_sora()
    end
end

local function on_enemy_hit(enemy, attack, hit_record)
    if not kh1_lua_library.is_enemy(enemy) then
        return
    end
    local damage = kh1_lua_library.hit_damage(hit_record)
    if damage <= 0 then
        return
    end
    if is_champion(enemy) then
        local hit_cap = math.ceil(kh1_lua_library.max_hp_of(enemy) * CHAMPION_HIT_CAP_PART)
        if damage > hit_cap then
            damage = hit_cap
            kh1_lua_library.set_hit_damage(hit_record, damage)
        end
    end
    local augment = augment_of(enemy)
    if augment == WARDING and augment_ward.ward_protects(enemy) then
        kh1_lua_library.set_hit_damage(hit_record, 0)
        return
    end
    if augment == THORNS then
        if distance_to_sora(enemy) <= THORNS_RANGE then
            kh1_lua_library.hurt_sora(THORNS_DAMAGE)
        end
    elseif augment == BLINKING and kh1_lua_library.hp_of(enemy) > damage then
        augment_blink.start_blink_away_from_sora(enemy, BLINKING_DISTANCE)
    end
end

local function another_bursting_enemy_is_alive(defeated_enemy)
    local found = false
    for_each_other_enemy(defeated_enemy, function(enemy)
        if augment_of(enemy) == BURSTING then
            found = true
        end
    end)
    return found
end

local function on_enemy_killed(enemy)
    if enemy == nil or enemy == 0 then
        return
    end
    if is_regular_enemy(enemy) and another_bursting_enemy_is_alive(enemy) then
        augment_poison.poison_sora()
    end
end

local function is_unflinching(actor)
    if not kh1_lua_library.is_enemy(actor) then
        return false
    end
    return is_champion(actor)
end

local function label_of(actor)
    if not kh1_lua_library.is_enemy(actor) then
        return nil
    end
    local label = LABELS[augment_of(actor)]
    if label == nil then
        return nil
    end
    return label.text, label.color
end

local function start_enemy_augments()
    if triggers_started then
        return true, nil
    end
    local hits_ok, hits_problem = kh1_lua_library.on_sora_hit_by_enemy(on_sora_hit)
    if not hits_ok then
        return false, hits_problem
    end
    local sora_hits_ok, sora_hits_problem = kh1_lua_library.on_enemy_hit_by_sora(on_enemy_hit)
    if not sora_hits_ok then
        return false, sora_hits_problem
    end
    local kills_ok, kills_problem = kh1_lua_library.on_enemy_killed(on_enemy_killed)
    if not kills_ok then
        return false, kills_problem
    end
    local unflinching_ok, unflinching_problem = kh1_lua_library.start_unflinching(is_unflinching)
    if not unflinching_ok then
        return false, unflinching_problem
    end
    local labels_ok, labels_problem = kh1_lua_library.start_lock_on_labels(label_of)
    if not labels_ok then
        return false, labels_problem
    end
    triggers_started = true
    return true, nil
end

local function sora_is_in_aura_of(actor, range)
    if kh1_lua_library.hp_of(actor) <= 0 then
        return false
    end
    return distance_to_sora(actor) <= range
end

local function update_storm_strikes(storming_enemy)
    if storming_enemy == 0 or augment_storm.strike_is_running() then
        return
    end
    frames_until_storm_strike = frames_until_storm_strike - ReadFloat(textSpeed)
    if frames_until_storm_strike <= 0.0 then
        augment_storm.start_strike(storming_enemy)
        frames_until_storm_strike = FRAMES_BETWEEN_STORM_STRIKES
    end
end

local function update_tempest_strikes(tempest_enemy)
    if tempest_enemy == 0 then
        return
    end
    frames_until_tempest_strike = frames_until_tempest_strike - ReadFloat(textSpeed)
    if frames_until_tempest_strike <= 0.0 then
        augment_storm.start_strike(tempest_enemy)
        frames_until_tempest_strike = FRAMES_BETWEEN_TEMPEST_STRIKES
    end
end

local function update_meteor_timer(meteor_enemy)
    if meteor_enemy == 0 then
        return
    end
    frames_until_meteor = frames_until_meteor - ReadFloat(textSpeed)
    if frames_until_meteor > 0.0 then
        return
    end
    if augment_meteor.call_meteors(meteor_enemy) then
        frames_until_meteor = FRAMES_BETWEEN_METEORS
    end
end

local function update_shockwave_timer(shockwave_enemy)
    if shockwave_enemy == 0 then
        return
    end
    frames_until_shockwave = frames_until_shockwave - ReadFloat(textSpeed)
    if frames_until_shockwave > 0.0 then
        return
    end
    if augment_shockwave.start_shockwave(shockwave_enemy) then
        frames_until_shockwave = FRAMES_BETWEEN_SHOCKWAVES
    end
end

local function heal_enemies_around(sanguine_enemy)
    for_each_other_enemy(sanguine_enemy, function(enemy)
        if kh1_lua_library.distance_between(sanguine_enemy, enemy) <= SANGUINE_RANGE then
            heal_part_of_max_hp(enemy, SANGUINE_HEALED_PART)
        end
    end)
end

local function update_sanguine_heals(sanguine_enemies)
    if #sanguine_enemies == 0 then
        frames_until_sanguine_heal = FRAMES_BETWEEN_SANGUINE_HEALS
        return
    end
    frames_until_sanguine_heal = frames_until_sanguine_heal - ReadFloat(textSpeed)
    if frames_until_sanguine_heal > 0.0 then
        return
    end
    frames_until_sanguine_heal = FRAMES_BETWEEN_SANGUINE_HEALS
    for _, sanguine_enemy in ipairs(sanguine_enemies) do
        heal_enemies_around(sanguine_enemy)
    end
end

local function show_range_ring(actor, augment)
    local ring_color = RING_COLORS[augment]
    if ring_color == nil then
        return
    end
    if kh1_lua_library.hp_of(actor) <= 0 then
        return
    end
    augment_rings.show_ring_under(actor, ring_color, RING_RADII[augment])
end

local function update_enemies()
    augment_champions.update_champions(is_living_regular_enemy, is_living_champion)
    augment_blink.update_blinks()
    local sora_is_near_frostbite = false
    local storming_enemy = 0
    local tempest_enemy = 0
    local shockwave_enemy = 0
    local warding_enemy = 0
    local hunting_enemy = 0
    local meteor_enemy = 0
    local sanguine_enemies = {}
    kh1_lua_library.for_each_live_actor(function(actor)
        if not kh1_lua_library.is_enemy(actor) then
            return
        end
        local augment = augment_of(actor)
        if augment == NO_AUGMENT and not is_champion(actor) then
            return
        end
        apply_stats_once(actor, augment)
        if is_champion(actor) then
            harden_champion(actor)
        end
        apply_looks(actor, augment)
        prepare_effects(augment)
        show_range_ring(actor, augment)
        if augment == SWIFT then
            speed_up(actor)
        elseif augment == GHOSTLY then
            make_ghostly(actor)
        elseif augment == ENRAGED and is_enraged(actor) then
            show_rage(actor)
        elseif augment == VENGEFUL and is_last_one_standing(actor) then
            show_rage(actor)
        elseif augment == FROSTBITE and sora_is_in_aura_of(actor, FROSTBITE_RANGE) then
            sora_is_near_frostbite = true
        elseif augment == STORMING and kh1_lua_library.hp_of(actor) > 0 then
            storming_enemy = actor
        elseif augment == TEMPEST and kh1_lua_library.hp_of(actor) > 0 then
            tempest_enemy = actor
        elseif augment == SHOCKWAVE and kh1_lua_library.hp_of(actor) > 0 then
            shockwave_enemy = actor
        elseif augment == WARDING and kh1_lua_library.hp_of(actor) > 0 then
            warding_enemy = actor
        elseif augment == HUNTING and kh1_lua_library.hp_of(actor) > 0 then
            hunting_enemy = actor
        elseif augment == METEOR and kh1_lua_library.hp_of(actor) > 0 then
            meteor_enemy = actor
        elseif augment == SANGUINE and kh1_lua_library.hp_of(actor) > 0 then
            sanguine_enemies[#sanguine_enemies + 1] = actor
        end
    end)
    augment_rings.stop_rings_not_shown()
    if augment_hunt.update_hunt(hunting_enemy) then
        sora_is_near_frostbite = true
    end
    augment_frostbite.update_sora_chill(sora_is_near_frostbite)
    augment_storm.update_storm()
    update_storm_strikes(storming_enemy)
    update_tempest_strikes(tempest_enemy)
    augment_shockwave.update_shockwave()
    update_shockwave_timer(shockwave_enemy)
    augment_ward.update_ward(warding_enemy)
    update_meteor_timer(meteor_enemy)
    update_sanguine_heals(sanguine_enemies)
    augment_meteor.update_meteors()
    augment_shock.update_sora_shock()
    augment_burn.update_sora_burn()
end

local function update_enemy_augments()
    augment_poison.update_sora_poison()
    augment_freeze.update_sora_freeze()
    if ReadInt(g_nPauseState) ~= NOT_PAUSED then
        return
    end
    update_enemies()
end

return {
    set_enemy_augment = set_enemy_augment,
    allow_champion_species = allow_champion_species,
    set_wave_seed = set_wave_seed,
    clear_enemy_augments = clear_enemy_augments,
    start_enemy_augments = start_enemy_augments,
    update_enemy_augments = update_enemy_augments,
}
