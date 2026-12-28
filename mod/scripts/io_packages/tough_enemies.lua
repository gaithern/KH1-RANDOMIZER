local WORLDS = require("modules.world_ids")
local ROOMS = require("modules.room_ids")
local ENEMIES = require("modules.enemy_files")

local TOUGH_ENEMIES = {
    [WORLDS.TRAVERSE_TOWN] = {
        [ROOMS.TRAVERSE_TOWN.SECOND_DISTRICT] = {
            [ENEMIES.LARGE_BODY] = true,
            [ENEMIES.RED_NOCTURNE] = true,
            [ENEMIES.BLUE_RHAPSODY] = true,
            [ENEMIES.YELLOW_OPERA] = true,
            [ENEMIES.GREEN_REQUIEM] = true,
            [ENEMIES.SEARCH_GHOST] = true,
            [ENEMIES.DARKBALL] = true,
            [ENEMIES.WYVERN] = true,
            [ENEMIES.OPPOSITE_ARMOR] = true,
        },
        [ROOMS.TRAVERSE_TOWN.THIRD_DISTRICT_1] = {
            [ENEMIES.RED_NOCTURNE] = true,
            [ENEMIES.BLUE_RHAPSODY] = true,
            [ENEMIES.AIR_SOLDIER] = true,
        },
        [ROOMS.TRAVERSE_TOWN.ALLEYWAY] = {
            [ENEMIES.RED_NOCTURNE] = true,
            [ENEMIES.BLUE_RHAPSODY] = true,
            [ENEMIES.YELLOW_OPERA] = true,
            [ENEMIES.GREEN_REQUIEM] = true,
            [ENEMIES.WIZARD] = true,
            [ENEMIES.SEARCH_GHOST] = true,
            [ENEMIES.DARKBALL] = true,
        },
        [ROOMS.TRAVERSE_TOWN.GREEN_ROOM] = {
            [ENEMIES.BLUE_RHAPSODY] = true,
            [ENEMIES.SEARCH_GHOST] = true,
        },
        [ROOMS.TRAVERSE_TOWN.RED_ROOM] = {
            [ENEMIES.RED_NOCTURNE] = true,
            [ENEMIES.DARKBALL] = true,
        },
        [ROOMS.TRAVERSE_TOWN.HALLWAY] = {
            [ENEMIES.RED_NOCTURNE] = true,
            [ENEMIES.BLUE_RHAPSODY] = true,
            [ENEMIES.YELLOW_OPERA] = true,
            [ENEMIES.WIZARD] = true,
            [ENEMIES.DEFENDER] = true,
        },
        [ROOMS.TRAVERSE_TOWN.GIZMO_SHOP] = {
            [ENEMIES.LARGE_BODY] = true,
            [ENEMIES.YELLOW_OPERA] = true,
            [ENEMIES.GREEN_REQUIEM] = true,
            [ENEMIES.WIZARD] = true,
            [ENEMIES.AIR_SOLDIER] = true,
            [ENEMIES.SEARCH_GHOST] = true,
            [ENEMIES.DARKBALL] = true,
            [ENEMIES.WYVERN] = true,
            [ENEMIES.DEFENDER] = true,
        },
        [ROOMS.TRAVERSE_TOWN.THIRD_DISTRICT_2] = {
            [ENEMIES.RED_NOCTURNE] = true,
            [ENEMIES.BLUE_RHAPSODY] = true,
            [ENEMIES.AIR_SOLDIER] = true,
            [ENEMIES.DARKBALL] = true,
            [ENEMIES.DEFENDER] = true,
        },
    },
    [WORLDS.WONDERLAND] = {
        [ROOMS.WONDERLAND.RABBIT_HOLE] = {
            [ENEMIES.LARGE_BODY] = true,
            [ENEMIES.BLUE_RHAPSODY] = true,
            [ENEMIES.YELLOW_OPERA] = true,
            [ENEMIES.WIZARD] = true,
            [ENEMIES.AIR_SOLDIER] = true,
            [ENEMIES.SEARCH_GHOST] = true,
            [ENEMIES.DARKBALL] = true,
            [ENEMIES.DEFENDER] = true,
        },
        [ROOMS.WONDERLAND.BIZARRE_ROOM_SMALL] = {
            [ENEMIES.LARGE_BODY] = true,
            [ENEMIES.BLUE_RHAPSODY] = true,
            [ENEMIES.YELLOW_OPERA] = true,
            [ENEMIES.AIR_SOLDIER] = true,
            [ENEMIES.SEARCH_GHOST] = true,
            [ENEMIES.DARKBALL] = true,
            [ENEMIES.WYVERN] = true,
            [ENEMIES.DEFENDER] = true,
        },
        [ROOMS.WONDERLAND.QUEENS_CASTLE] = {
            [ENEMIES.LARGE_BODY] = true,
            [ENEMIES.BLUE_RHAPSODY] = true,
            [ENEMIES.YELLOW_OPERA] = true,
            [ENEMIES.GREEN_REQUIEM] = true,
            [ENEMIES.AIR_SOLDIER] = true,
            [ENEMIES.SEARCH_GHOST] = true,
            [ENEMIES.DARKBALL] = true,
        },
        [ROOMS.WONDERLAND.LOTUS_FOREST] = {
            [ENEMIES.LARGE_BODY] = true,
            [ENEMIES.BLUE_RHAPSODY] = true,
            [ENEMIES.YELLOW_OPERA] = true,
            [ENEMIES.WIZARD] = true,
            [ENEMIES.AIR_SOLDIER] = true,
            [ENEMIES.SEARCH_GHOST] = true,
            [ENEMIES.DARKBALL] = true,
        },
        [ROOMS.WONDERLAND.BIZARRE_ROOM_SIDEWAYS_1] = {
            [ENEMIES.LARGE_BODY] = true,
            [ENEMIES.BLUE_RHAPSODY] = true,
            [ENEMIES.YELLOW_OPERA] = true,
            [ENEMIES.WIZARD] = true,
            [ENEMIES.AIR_SOLDIER] = true,
            [ENEMIES.SEARCH_GHOST] = true,
            [ENEMIES.DARKBALL] = true,
            [ENEMIES.WYVERN] = true,
            [ENEMIES.DEFENDER] = true,
        },
        [ROOMS.WONDERLAND.BIZARRE_ROOM_SIDEWAYS_2] = {
            [ENEMIES.LARGE_BODY] = true,
            [ENEMIES.BLUE_RHAPSODY] = true,
            [ENEMIES.WIZARD] = true,
            [ENEMIES.AIR_SOLDIER] = true,
            [ENEMIES.SEARCH_GHOST] = true,
            [ENEMIES.DARKBALL] = true,
            [ENEMIES.WYVERN] = true,
            [ENEMIES.DEFENDER] = true,
        },
        [ROOMS.WONDERLAND.BIZARRE_ROOM_UPSIDE_DOWN] = {
            [ENEMIES.LARGE_BODY] = true,
            [ENEMIES.YELLOW_OPERA] = true,
            [ENEMIES.WIZARD] = true,
            [ENEMIES.AIR_SOLDIER] = true,
            [ENEMIES.SEARCH_GHOST] = true,
            [ENEMIES.DARKBALL] = true,
            [ENEMIES.WYVERN] = true,
            [ENEMIES.DEFENDER] = true,
        },
        [ROOMS.WONDERLAND.TEAPARTY_GARDEN] = {
            [ENEMIES.LARGE_BODY] = true,
            [ENEMIES.BLUE_RHAPSODY] = true,
            [ENEMIES.YELLOW_OPERA] = true,
            [ENEMIES.WIZARD] = true,
            [ENEMIES.AIR_SOLDIER] = true,
            [ENEMIES.DARKBALL] = true,
            [ENEMIES.DEFENDER] = true,
        },
    },
    [WORLDS.DEEP_JUNGLE] = {
        [ROOMS.DEEP_JUNGLE.TREEHOUSE] = {
            [ENEMIES.DARKBALL] = true,
            [ENEMIES.WYVERN] = true,
        },
        [ROOMS.DEEP_JUNGLE.BAMBOO_THICKET] = {
            [ENEMIES.GREEN_REQUIEM] = true,
            [ENEMIES.WIZARD] = true,
            [ENEMIES.DARKBALL] = true,
            [ENEMIES.WYVERN] = true,
        },
        [ROOMS.DEEP_JUNGLE.JUNGLE_CLIFF] = {
            [ENEMIES.GREEN_REQUIEM] = true,
            [ENEMIES.DARKBALL] = true,
            [ENEMIES.WYVERN] = true,
        },
        [ROOMS.DEEP_JUNGLE.CAMP_2] = {
            [ENEMIES.WIZARD] = true,
            [ENEMIES.DARKBALL] = true,
            [ENEMIES.WYVERN] = true,
        },
    },
    [WORLDS.AGRABAH] = {
        [ROOMS.AGRABAH.DESERT_CAVE] = {
            [ENEMIES.WYVERN] = true,
        },
        [ROOMS.AGRABAH.PLAZA] = {
            [ENEMIES.DARKBALL] = true,
        },
        [ROOMS.AGRABAH.ALLEY] = {
            [ENEMIES.WIZARD] = true,
            [ENEMIES.DARKBALL] = true,
        },
        [ROOMS.AGRABAH.BAZAAR] = {
            [ENEMIES.DARKBALL] = true,
        },
        [ROOMS.AGRABAH.MAIN_STREET] = {
            [ENEMIES.WIZARD] = true,
        },
        [ROOMS.AGRABAH.PALACE_GATES] = {
            [ENEMIES.WIZARD] = true,
            [ENEMIES.DARKBALL] = true,
        },
        [ROOMS.AGRABAH.CAVE_ENTRANCE] = {
            [ENEMIES.WIZARD] = true,
            [ENEMIES.DARKBALL] = true,
        },
        [ROOMS.AGRABAH.CAVE_HALL] = {
            [ENEMIES.WIZARD] = true,
            [ENEMIES.DARKBALL] = true,
            [ENEMIES.WYVERN] = true,
        },
        [ROOMS.AGRABAH.BOTTOMLESS_HALL] = {
            [ENEMIES.DARKBALL] = true,
            [ENEMIES.WYVERN] = true,
        },
        [ROOMS.AGRABAH.TREASURE_ROOM] = {
            [ENEMIES.WIZARD] = true,
            [ENEMIES.DARKBALL] = true,
        },
        [ROOMS.AGRABAH.LAMP_CHAMBER] = {
            [ENEMIES.WYVERN] = true,
        },
    },
    [WORLDS.ATLANTICA] = {
        [ROOMS.ATLANTICA.UNDERSEA_CAVE] = {
            [ENEMIES.DARKBALL] = true,
        },
        [ROOMS.ATLANTICA.ROOM_7] = {
            [ENEMIES.DARKBALL] = true,
        },
        [ROOMS.ATLANTICA.SUNKEN_SHIP] = {
            [ENEMIES.DARKBALL] = true,
        },
        [ROOMS.ATLANTICA.DEN_OF_TIDES] = {
            [ENEMIES.DARKBALL] = true,
        },
        [ROOMS.ATLANTICA.TIDAL_ABYSS] = {
            [ENEMIES.DARKBALL] = true,
        },
        [ROOMS.ATLANTICA.TRITONS_PALACE] = {
            [ENEMIES.DARKBALL] = true,
        },
    },
    [WORLDS.HALLOWEEN_TOWN] = {
        [ROOMS.HALLOWEEN_TOWN.GRAVEYARD] = {
            [ENEMIES.WIZARD] = true,
        },
        [ROOMS.HALLOWEEN_TOWN.MOONLIGHT_HILL] = {
            [ENEMIES.DARKBALL] = true,
        },
        [ROOMS.HALLOWEEN_TOWN.BRIDGE] = {
            [ENEMIES.WIZARD] = true,
            [ENEMIES.DARKBALL] = true,
            [ENEMIES.WYVERN] = true,
        },
        [ROOMS.HALLOWEEN_TOWN.MANOR_RUINS] = {
            [ENEMIES.WIZARD] = true,
            [ENEMIES.DARKBALL] = true,
        },
    },
    [WORLDS.OLYMPUS_COLISEUM] = {
        [ROOMS.OLYMPUS_COLISEUM.COLISEUM_PRELIMINARIES] = {
            [ENEMIES.POWERWILD] = true,
            [ENEMIES.FAT_BANDIT] = true,
            [ENEMIES.BANDIT] = true,
            [ENEMIES.PIRATE] = true,
            [ENEMIES.GREEN_REQUIEM] = true,
            [ENEMIES.AIR_SOLDIER] = true,
            [ENEMIES.BARREL_SPIDER] = true,
            [ENEMIES.WIGHT_KNIGHT] = true,
            [ENEMIES.AIR_PIRATE] = true,
            [ENEMIES.SEARCH_GHOST] = true,
            [ENEMIES.DARKBALL] = true,
            [ENEMIES.INVISIBLE] = true,
            [ENEMIES.WYVERN] = true,
            [ENEMIES.ANGEL_STAR] = true,
        },
        [ROOMS.OLYMPUS_COLISEUM.MAIN_GATES] = {
            [ENEMIES.MALEFICENT] = true,
            [ENEMIES.POWERWILD] = true,
            [ENEMIES.FAT_BANDIT] = true,
            [ENEMIES.BANDIT] = true,
            [ENEMIES.PIRATE] = true,
            [ENEMIES.GREEN_REQUIEM] = true,
            [ENEMIES.AIR_SOLDIER] = true,
            [ENEMIES.BARREL_SPIDER] = true,
            [ENEMIES.WIGHT_KNIGHT] = true,
            [ENEMIES.AIR_PIRATE] = true,
            [ENEMIES.SEARCH_GHOST] = true,
            [ENEMIES.DARKBALL] = true,
            [ENEMIES.INVISIBLE] = true,
            [ENEMIES.WYVERN] = true,
        },
    },
    [WORLDS.MONSTRO] = {
        [ROOMS.MONSTRO.STOMACH] = {
            [ENEMIES.PIRATE] = true,
            [ENEMIES.AIR_PIRATE] = true,
        },
        [ROOMS.MONSTRO.THROAT] = {
            [ENEMIES.PIRATE] = true,
            [ENEMIES.AIR_PIRATE] = true,
            [ENEMIES.DARKBALL] = true,
        },
        [ROOMS.MONSTRO.BOWELS] = {
            [ENEMIES.PIRATE] = true,
            [ENEMIES.AIR_PIRATE] = true,
            [ENEMIES.DARKBALL] = true,
        },
        [ROOMS.MONSTRO.CHAMBER_1] = {
            [ENEMIES.PIRATE] = true,
            [ENEMIES.DARKBALL] = true,
        },
        [ROOMS.MONSTRO.CHAMBER_2] = {
            [ENEMIES.PIRATE] = true,
            [ENEMIES.AIR_PIRATE] = true,
            [ENEMIES.DARKBALL] = true,
        },
        [ROOMS.MONSTRO.CHAMBER_3] = {
            [ENEMIES.PIRATE] = true,
            [ENEMIES.DARKBALL] = true,
        },
        [ROOMS.MONSTRO.CHAMBER_5] = {
            [ENEMIES.PIRATE] = true,
            [ENEMIES.DARKBALL] = true,
        },
        [ROOMS.MONSTRO.CHAMBER_6] = {
            [ENEMIES.AIR_PIRATE] = true,
        },
    },
    [WORLDS.NEVERLAND] = {
        [ROOMS.NEVERLAND.SHIP_HOLD_1] = {
            [ENEMIES.DARKBALL] = true,
        },
        [ROOMS.NEVERLAND.SHIP_HOLD_2] = {
            [ENEMIES.DARKBALL] = true,
        },
        [ROOMS.NEVERLAND.SHIP_HOLD_3] = {
            [ENEMIES.DARKBALL] = true,
        },
        [ROOMS.NEVERLAND.SHIP_FREEZER] = {
            [ENEMIES.DARKBALL] = true,
        },
        [ROOMS.NEVERLAND.SHIP_GALLEY] = {
            [ENEMIES.DARKBALL] = true,
        },
        [ROOMS.NEVERLAND.SHIP_CABIN_1] = {
            [ENEMIES.DARKBALL] = true,
        },
        [ROOMS.NEVERLAND.PIRATE_SHIP_1] = {
            [ENEMIES.DARKBALL] = true,
        },
        [ROOMS.NEVERLAND.PIRATE_SHIP_2] = {
            [ENEMIES.DARKBALL] = true,
        },
        [ROOMS.NEVERLAND.CLOCK_TOWER] = {
            [ENEMIES.DARKBALL] = true,
            [ENEMIES.WYVERN] = true,
        },
    },
    [WORLDS.HOLLOW_BASTION] = {
        [ROOMS.HOLLOW_BASTION.DARK_DEPTHS] = {
            [ENEMIES.BEHEMOTH] = true,
        },
    },
}

local function is_tough_for_room(bd_name, world, room)
    local tough_rooms = TOUGH_ENEMIES[world]
    if tough_rooms == nil then
        return false
    end
    local tough_enemies = tough_rooms[room]
    if tough_enemies == nil then
        return false
    end
    return tough_enemies[bd_name] == true
end

return {
    is_tough_for_room = is_tough_for_room,
}
