-- BiomeBadges — the kinds of zone (WoW Forever's "biomes") of every zone, dungeon and city.
--
-- The game doesn't tell addons what kind of zone you're in, so this list does. Source: the area-type
-- lists of conquestcapped.com's "WoW Forever Area Bonuses" guide (taken from the game files there),
-- read 2026-12-02. The Spanish names were added here (esES client names); the zones new in Forever
-- have only their English name until someone writes the Spanish one in.
--
-- To fix or add a zone: one line, { English name, Spanish name or false, kinds... }. Kinds:
--   pradera     forest and grassland    paramo      wasteland
--   embrujada   haunted                 pantano     swamp
--   montana     mountainous             nevada      snowy
--   desierto    desert                  ciudad      strongholds and cities
--   subterranea cavernous / underground volcanica   volcanic
-- A subzone in the list (Bahía del Botín) counts instead of its zone (Vega de Tuercespina). This list
-- is the only source: a place not in it is of no kind (/biomebadges zone tells you where you are and
-- whether it's listed).

local _, ns = ...

ns.ZONE_DATA = {
    -- Eastern Kingdoms
    { "Alterac Mountains",          "Montañas de Alterac",            "montana", "nevada" },
    { "Arathi Highlands",           "Tierras Altas de Arathi",        "pradera", "montana" },
    { "Badlands",                   "Tierras Inhóspitas",             "paramo", "desierto", "montana" },
    { "Blackrock Mountain",         "Montaña Roca Negra",             "montana", "ciudad" },
    { "Blasted Lands",              "Las Tierras Devastadas",         "paramo", "desierto" },
    { "Booty Bay",                  "Bahía del Botín",                "pradera", "ciudad" },
    { "Burning Steppes",            "Las Estepas Ardientes",          "paramo", "montana" },
    { "Deadwind Pass",              "Paso de la Muerte",              "paramo", "embrujada", "montana" },
    { "Dun Morogh",                 "Dun Morogh",                     "pradera", "montana", "nevada" },
    { "Duskwood",                   "Bosque del Ocaso",               "pradera", "embrujada" },
    { "Eastern Plaguelands",        "Tierras de la Peste del Este",   "pradera", "paramo", "embrujada" },
    { "Elwynn Forest",              "Bosque de Elwynn",               "pradera" },
    { "Gilneas",                    "Gilneas",                        "pradera", "embrujada", "ciudad" },
    { "Hillsbrad Foothills",        "Laderas de Trabalomas",          "pradera", "montana" },
    { "Ironforge",                  "Forjaz",                         "ciudad", "subterranea" },
    { "Loch Modan",                 "Loch Modan",                     "pradera", "montana" },
    { "Redridge Mountains",         "Montañas Crestagrana",           "pradera", "montana" },
    { "Ruins of Gilneas",           "Ruinas de Gilneas",              "pradera", "embrujada", "ciudad" },
    { "Ruins of Lordaeron",         "Ruinas de Lordaeron",            "paramo", "embrujada", "ciudad" },
    { "Searing Gorge",              "La Garganta de Fuego",           "paramo", "montana" },
    { "Silverpine Forest",          "Bosque de Argénteos",            "pradera", "paramo", "embrujada" },
    { "Stormwind City",             "Ciudad de Ventormenta",          "pradera", "ciudad" },
    { "Stranglethorn Vale",         "Vega de Tuercespina",            "pradera", "montana" },
    { "Swamp of Sorrows",           "Pantano de las Penas",           "pantano", "pradera", "embrujada" },
    { "The Hinterlands",            "Tierras del Interior",           "pradera", "montana" },
    { "Tirisfal Glades",            "Claros de Tirisfal",             "pradera", "paramo", "embrujada" },
    { "Undercity",                  "Entrañas",                       "paramo", "embrujada", "ciudad", "subterranea" },
    { "Western Plaguelands",        "Tierras de la Peste del Oeste",  "pradera", "paramo", "embrujada" },
    { "Westfall",                   "Páramos de Poniente",            "pradera", "paramo" },
    { "Wetlands",                   "Los Humedales",                  "pantano", "pradera" },
    { "City of Dalaran",            "Ciudad de Dalaran",              "ciudad" },

    -- Kalimdor
    { "Ashenvale",                  "Vallefresno",                    "pradera" },
    { "Azshara",                    "Azshara",                        "pradera", "montana" },
    { "Darkshore",                  "Costa Oscura",                   "pantano", "pradera" },
    { "Darkspear Islands",          "Islas Lanza Negra",              "pradera" },
    { "Darnassus",                  "Darnassus",                      "pradera", "ciudad" },
    { "Desolace",                   "Desolace",                       "paramo", "desierto" },
    { "Dustwallow Marsh",           "Marjal Revolcafango",            "pantano", "pradera" },
    { "Everlook",                   "Vista Eterna",                   "ciudad" },
    { "Felwood",                    "Frondavil",                      "pradera", "paramo", "embrujada" },
    { "Feralas",                    "Feralas",                        "pantano", "pradera" },
    { "Gadgetzan",                  "Gadgetzan",                      "ciudad" },
    { "Moonglade",                  "Claro de la Luna",               "pradera" },
    { "Mount Hyjal",                "Monte Hyjal",                    "pradera", "montana" },
    { "Mulgore",                    "Mulgore",                        "pradera", "montana" },
    { "Orgrimmar",                  "Orgrimmar",                      "paramo", "desierto", "ciudad" },
    { "Silithus",                   "Silithus",                       "paramo", "desierto" },
    { "Stonetalon Mountains",       "Sierra Espolón",                 "pradera", "montana" },
    { "Tanaris",                    "Tanaris",                        "paramo", "desierto" },
    { "Teldrassil",                 "Teldrassil",                     "pradera" },
    { "The Barrens",                "Los Baldíos",                    "paramo", "desierto", "montana" },
    { "Thousand Needles",           "Las Mil Agujas",                 "montana", "desierto" },
    { "Thunder Bluff",              "Cima del Trueno",                "montana", "ciudad" },
    { "Un'Goro Crater",             "Cráter de Un'Goro",              "pantano", "pradera" },
    { "Winterspring",               "Cuna del Invierno",              "pradera", "montana", "nevada" },

    -- new in Forever (Spanish names not known yet)
    { "Alcaz Prison",               false,                            "ciudad", "subterranea" },
    { "Blackmaw Hold",              false,                            "pradera", "montana", "ciudad", "subterranea" },
    { "Excavation Site: Wetlands",  false,                            "pantano", "pradera" },
    { "Krol'dok Stronghold",        false,                            "pradera", "montana", "ciudad" },
    { "Riverglades",                false,                            "pantano", "pradera" },
    { "Shen'dralas",                false,                            "pradera", "paramo", "embrujada" },
    { "Thalanaar",                  false,                            "pradera" },
    { "The Drowned City",           false,                            "pantano", "embrujada", "ciudad" },
    { "The Hall of Thanes",         false,                            "embrujada", "ciudad", "subterranea" },
    { "The Shaper's Terrace",       false,                            "pantano", "pradera" },
    { "Valanaar",                   false,                            "pradera", "ciudad" },
    { "Zephras Isle",               false,                            "pradera", "montana" },

    -- dungeons and raids
    { "Ahn'Qiraj",                  "Ahn'Qiraj",                      "desierto", "ciudad" },
    { "Gates of Ahn'Qiraj",         "Puertas de Ahn'Qiraj",           "desierto", "ciudad" },
    { "Ruins of Ahn'Qiraj",         "Ruinas de Ahn'Qiraj",            "desierto", "ciudad" },
    { "Temple of Ahn'Qiraj",        "Templo de Ahn'Qiraj",            "desierto", "ciudad" },
    { "Blackfathom Deeps",          "Cavernas de Brazanegra",         "ciudad" },
    { "Blackrock Depths",           "Profundidades de Roca Negra",    "ciudad", "subterranea" },
    { "Blackrock Spire",            "Cumbre de Roca Negra",           "ciudad", "subterranea" },
    { "Blackwing Lair",             "Guarida Alanegra",               "ciudad", "subterranea" },
    { "Dire Maul",                  "La Masacre",                     "pradera", "embrujada", "ciudad" },
    { "Gnomeregan",                 "Gnomeregan",                     "ciudad", "subterranea" },
    { "Maraudon",                   "Maraudon",                       "pantano", "embrujada", "subterranea" },
    { "Molten Core",                "Núcleo de Magma",                "subterranea" },
    { "Naxxramas",                  "Naxxramas",                      "embrujada", "ciudad" },
    { "Onyxia's Lair",              "Guarida de Onyxia",              "subterranea" },
    { "Ragefire Chasm",             "Sima Ígnea",                     "subterranea" },
    { "Razorfen Downs",             "Zahúrda Rajacieno",              "paramo", "embrujada", "ciudad" },
    { "Razorfen Kraul",             "Horado Rajacieno",               "paramo", "ciudad" },
    { "Scarlet Monastery",          "Monasterio Escarlata",           "embrujada", "ciudad" },
    { "Scholomance",                "Scholomance",                    "embrujada", "ciudad" },
    { "Shadowfang Keep",            "Castillo de Colmillo Oscuro",    "pradera", "embrujada", "ciudad" },
    { "Stratholme",                 "Stratholme",                     "paramo", "embrujada", "ciudad" },
    { "The Deadmines",              "Las Minas de la Muerte",         "ciudad", "subterranea" },
    { "The Stockade",               "Las Mazmorras",                  "ciudad", "subterranea" },
    { "The Temple of Atal'Hakkar",  "El Templo de Atal'Hakkar",       "pantano", "embrujada", "ciudad" },
    { "Uldaman",                    "Uldaman",                        "desierto", "ciudad", "subterranea" },
    { "Wailing Caverns",            "Cuevas de los Lamentos",         "pantano", "subterranea" },
    { "Zul'Farrak",                 "Zul'Farrak",                     "paramo", "embrujada", "desierto", "ciudad" },
    { "Zul'Gurub",                  "Zul'Gurub",                      "pradera", "embrujada", "ciudad" },

    -- battlegrounds
    { "Alterac Valley",             "Valle de Alterac",               "pradera", "montana", "nevada" },
    { "Arathi Basin",               "Cuenca de Arathi",               "pradera", "montana" },
    { "Warsong Gulch",              "Garganta Grito de Guerra",       "pradera", "ciudad" },
}
