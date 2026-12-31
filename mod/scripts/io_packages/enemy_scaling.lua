local ENEMIES = require("modules.enemy_files")

local LAST_NORMAL_LEVEL = 17
local PERCENT_HP = 8
local STOP = 9

local LAST_SHADOW_PAGE = 18
local HARMLESS_SHADOW_PAGE = 2
local BOSS_LOWEST_HP = 300
local BOSS_HIGHEST_DAMAGE_CAP = 30

local HEARTLESS_HP_GROWTH = 1.1218
local BOSS_HP_GROWTH = 1.065
local EXP_GROWTH = 1.275
local OUTGOING_DAMAGE_GROWTH = 1.079

local SCALED_HEARTLESS = {
    [ENEMIES.SOLDIER] = true,
    [ENEMIES.POWERWILD] = true,
    [ENEMIES.BOUNCYWILD] = true,
    [ENEMIES.LARGE_BODY] = true,
    [ENEMIES.FAT_BANDIT] = true,
    [ENEMIES.SEA_NEON] = true,
    [ENEMIES.SHELTERING_ZONE] = true,
    [ENEMIES.BANDIT] = true,
    [ENEMIES.PIRATE] = true,
    [ENEMIES.RED_NOCTURNE] = true,
    [ENEMIES.BLUE_RHAPSODY] = true,
    [ENEMIES.YELLOW_OPERA] = true,
    [ENEMIES.GREEN_REQUIEM] = true,
    [ENEMIES.WIZARD] = true,
    [ENEMIES.AIR_SOLDIER] = true,
    [ENEMIES.POT_SPIDER] = true,
    [ENEMIES.BARREL_SPIDER] = true,
    [ENEMIES.WIGHT_KNIGHT] = true,
    [ENEMIES.AIR_PIRATE] = true,
    [ENEMIES.GARGOYLE] = true,
    [ENEMIES.SEARCH_GHOST] = true,
    [ENEMIES.AQUATANK] = true,
    [ENEMIES.SCREWDIVER] = true,
    [ENEMIES.CHIMERA] = true,
    [ENEMIES.BATTLESHIP] = true,
    [ENEMIES.DARKBALL] = true,
    [ENEMIES.INVISIBLE] = true,
    [ENEMIES.WYVERN] = true,
    [ENEMIES.ANGEL_STAR] = true,
    [ENEMIES.DEFENDER] = true,
    [ENEMIES.BIT_SNIPER] = true,
}

local SCALED_BOSSES = {
    [ENEMIES.IAGO] = true,
    [ENEMIES.JAFARS_LAMP] = true,
    [ENEMIES.JAFAR] = true,
    [ENEMIES.JAFAR_GENIE] = true,
    [ENEMIES.POT_CENTIPEDE] = true,
    [ENEMIES.POT_CENTIPEDE_TAIL] = true,
    [ENEMIES.CAVE_OF_WONDERS_GUARDIAN] = true,
    [ENEMIES.QUEEN_OF_HEARTS] = true,
    [ENEMIES.SPADE_CARD] = true,
    [ENEMIES.HEART_CARD] = true,
    [ENEMIES.TRICKMASTER] = true,
    [ENEMIES.DARKSIDE] = true,
    [ENEMIES.LEON] = true,
    [ENEMIES.YUFFIE] = true,
    [ENEMIES.MALEFICENT] = true,
    [ENEMIES.CLOUD] = true,
    [ENEMIES.DARK_RIKU] = true,
    [ENEMIES.RIKU_ANSEM] = true,
    [ENEMIES.BEHEMOTH] = true,
    [ENEMIES.HERCULES] = true,
    [ENEMIES.GENIE] = true,
    [ENEMIES.HADES] = true,
    [ENEMIES.ROCK_TITAN] = true,
    [ENEMIES.CERBERUS] = true,
    [ENEMIES.URSULA] = true,
    [ENEMIES.GIANT_URSULA] = true,
    [ENEMIES.FLOTSAM_AND_JETSAM] = true,
    [ENEMIES.GLUT] = true,
    [ENEMIES.LOCK] = true,
    [ENEMIES.SHOCK] = true,
    [ENEMIES.BARREL] = true,
    [ENEMIES.OOGIE_BOOGIE] = true,
    [ENEMIES.OOGIES_MANOR] = true,
    [ENEMIES.OOGIES_MANOR_PART] = true,
    [ENEMIES.DRAGON_MALEFICENT] = true,
    [ENEMIES.CHERNABOG] = true,
    [ENEMIES.PARASITE_CAGE] = true,
    [ENEMIES.CAPTAIN_HOOK] = true,
    [ENEMIES.SHADOW_SORA] = true,
    [ENEMIES.ANTI_SORA] = true,
    [ENEMIES.GUARD_ARMOR] = true,
    [ENEMIES.OPPOSITE_ARMOR] = true,
    [ENEMIES.SABOR] = true,
    [ENEMIES.CLAYTON] = true,
    [ENEMIES.STEALTH_SNEAK] = true,
    [ENEMIES.WORLD_OF_CHAOS_ARTILLERY_1] = true,
    [ENEMIES.WORLD_OF_CHAOS_ARTILLERY_2] = true,
    [ENEMIES.WORLD_OF_CHAOS_FACE] = true,
    [ENEMIES.WORLD_OF_CHAOS_CORE_1] = true,
    [ENEMIES.WORLD_OF_CHAOS_CORE_2] = true,
    [ENEMIES.WORLD_OF_CHAOS] = true,
    [ENEMIES.ANSEM] = true,
    [ENEMIES.KURT_ZISA] = true,
    [ENEMIES.SEPHIROTH] = true,
    [ENEMIES.UNKNOWN] = true,
    [ENEMIES.ICE_TITAN] = true,
    [ENEMIES.PHANTOM] = true,
}

local ISLAND_CHILDREN = {
    [ENEMIES.TIDUS] = true,
    [ENEMIES.SELPHIE] = true,
    [ENEMIES.WAKKA] = true,
}

local function round_to_at_least_one(value)
    if value <= 0 then
        return 0
    end
    local rounded = math.floor(value + 0.5)
    if rounded < 1 then
        return 1
    end
    return rounded
end

local function blend_by_ratio(first, last, progress)
    if first <= 0 or last <= 0 then
        return first
    end
    return first * (last / first) ^ progress
end

local function blend_evenly(first, last, progress)
    return math.floor(first + (last - first) * progress + 0.5)
end

local function stats_from_growth(home_stats, level, hp_growth)
    local levels_away = level - home_stats.atk_level
    local hp_change = hp_growth ^ levels_away
    local exp_change = EXP_GROWTH ^ levels_away
    local outgoing_damage_change = OUTGOING_DAMAGE_GROWTH ^ levels_away
    local max_damage_taken = round_to_at_least_one(home_stats.max_damage_taken * hp_change)
    if max_damage_taken < home_stats.min_damage_taken then
        max_damage_taken = home_stats.min_damage_taken
    end
    return {
        hp = round_to_at_least_one(home_stats.hp * hp_change),
        exp = round_to_at_least_one(home_stats.exp * exp_change),
        outgoing_damage = home_stats.outgoing_damage * outgoing_damage_change,
        max_damage_taken = max_damage_taken,
        min_damage_taken = home_stats.min_damage_taken,
        mp_recovery_on_hit = home_stats.mp_recovery_on_hit,
        resistances = {
            [PERCENT_HP] = home_stats.resistances[PERCENT_HP],
            [STOP] = home_stats.resistances[STOP],
        },
    }
end

local function stats_between_pages(home_stats, strong_stats, level)
    local progress = (level - home_stats.atk_level) / (LAST_NORMAL_LEVEL - home_stats.atk_level)
    local home_resistances = home_stats.resistances
    local strong_resistances = strong_stats.resistances
    return {
        hp = round_to_at_least_one(blend_by_ratio(home_stats.hp, strong_stats.hp, progress)),
        exp = round_to_at_least_one(blend_by_ratio(home_stats.exp, strong_stats.exp, progress)),
        outgoing_damage = blend_by_ratio(home_stats.outgoing_damage, strong_stats.outgoing_damage, progress),
        max_damage_taken = round_to_at_least_one(blend_by_ratio(home_stats.max_damage_taken, strong_stats.max_damage_taken, progress)),
        min_damage_taken = blend_evenly(home_stats.min_damage_taken, strong_stats.min_damage_taken, progress),
        mp_recovery_on_hit = blend_evenly(home_stats.mp_recovery_on_hit, strong_stats.mp_recovery_on_hit, progress),
        resistances = {
            [PERCENT_HP] = blend_evenly(home_resistances[PERCENT_HP], strong_resistances[PERCENT_HP], progress),
            [STOP] = blend_evenly(home_resistances[STOP], strong_resistances[STOP], progress),
        },
    }
end

local function scaled_boss_stats(boss_stats, level)
    local stats = stats_from_growth(boss_stats, level, BOSS_HP_GROWTH)
    stats.max_damage_taken = boss_stats.max_damage_taken
    return stats
end

local function scaled_shadow_stats(level, read_page)
    if level <= HARMLESS_SHADOW_PAGE then
        return read_page(HARMLESS_SHADOW_PAGE - 1)
    end
    if level <= LAST_SHADOW_PAGE then
        return read_page(level)
    end
    return stats_from_growth(read_page(LAST_SHADOW_PAGE), level, HEARTLESS_HP_GROWTH)
end

local function scaled_heartless_stats(level, read_page)
    local home_stats = read_page(0)
    local home_level = home_stats.atk_level
    if level < home_level or home_level >= LAST_NORMAL_LEVEL then
        return stats_from_growth(home_stats, level, HEARTLESS_HP_GROWTH)
    end
    if level > LAST_NORMAL_LEVEL then
        return stats_from_growth(read_page(1), level, HEARTLESS_HP_GROWTH)
    end
    return stats_between_pages(home_stats, read_page(1), level)
end

local function is_converted_boss(home_stats)
    return home_stats.hp >= BOSS_LOWEST_HP and home_stats.max_damage_taken <= BOSS_HIGHEST_DAMAGE_CAP
end

local function scaled_converted_enemy_stats(home_stats, level)
    if is_converted_boss(home_stats) then
        return scaled_boss_stats(home_stats, level)
    end
    return stats_from_growth(home_stats, level, HEARTLESS_HP_GROWTH)
end

local function is_scaled(bd_name)
    if bd_name == nil or bd_name == ENEMIES.SHADOW then
        return true
    end
    return SCALED_BOSSES[bd_name] ~= nil or SCALED_HEARTLESS[bd_name] ~= nil
end

local function is_boss(bd_name, page, read_page)
    if bd_name == nil then
        return is_converted_boss(read_page(page))
    end
    return SCALED_BOSSES[bd_name] ~= nil or ISLAND_CHILDREN[bd_name] ~= nil
end

local function get_own_level(bd_name, page, read_page)
    if bd_name ~= nil and SCALED_HEARTLESS[bd_name] ~= nil then
        return read_page(0).atk_level
    end
    return read_page(page).atk_level
end

local function scaled_stats(bd_name, page, level, read_page)
    local stats = nil
    if bd_name == nil then
        stats = scaled_converted_enemy_stats(read_page(page), level)
    elseif bd_name == ENEMIES.SHADOW then
        stats = scaled_shadow_stats(level, read_page)
    elseif is_boss(bd_name, page, read_page) then
        stats = scaled_boss_stats(read_page(page), level)
    else
        stats = scaled_heartless_stats(level, read_page)
    end
    stats.atk_level = level
    stats.def_level = level
    return stats
end

return {
    is_scaled = is_scaled,
    is_boss = is_boss,
    get_own_level = get_own_level,
    scaled_stats = scaled_stats,
}
