-- Mob levels measured inside dungeons, collected from SavedVariables with
-- tools/harvest-levels.lua. The script rewrites this file; edit it by hand
-- only to remove a measurement that turned out to be wrong.
--
-- [instance name as the client gives it] = { min, max, atLow, atHigh, levels },
-- where atLow/atHigh are your own level at the measurements and levels every
-- level seen (the addon leaves out a low group of pets with them).
local _, ns = ...

ns.MEASURED_LEVELS = {
    ["Blackfathom Deeps"] = { min = 22, max = 28, atLow = 26, atHigh = 27 },
    ["City of Dalaran"] = { min = 26, max = 33, atLow = 34, atHigh = 34 },
    ["Deadmines"] = { min = 16, max = 21, atLow = 20, atHigh = 46, levels = { [16] = true, [17] = true, [18] = true, [19] = true, [20] = true, [21] = true } },
    ["Excavation Site: Wetlands"] = { min = 26, max = 31, atLow = 32, atHigh = 32 },
    ["Gnomeregan"] = { min = 25, max = 34, atLow = 35, atHigh = 35 },
    ["Krol'dok Stronghold"] = { min = 40, max = 45, atLow = 46, atHigh = 46, levels = { [40] = true, [41] = true, [42] = true, [43] = true, [44] = true, [45] = true } },
    ["Ragefire Chasm"] = { min = 13, max = 16, atLow = 13, atHigh = 30 },
    ["Razorfen Downs"] = { min = 34, max = 41, atLow = 45, atHigh = 45, levels = { [34] = true, [35] = true, [36] = true, [37] = true, [38] = true, [39] = true, [40] = true, [41] = true } },
    ["Razorfen Kraul"] = { min = 19, max = 33, atLow = 38, atHigh = 38, levels = { [19] = true, [20] = true, [21] = true, [24] = true, [25] = true, [26] = true, [27] = true, [28] = true, [29] = true, [30] = true, [31] = true, [32] = true, [33] = true } },
    ["Ruins of Lordaeron"] = { min = 15, max = 20, atLow = 21, atHigh = 33 },
    ["Scarlet Monastery - Armory"] = { min = 35, max = 40, atLow = 40, atHigh = 41, levels = { [35] = true, [36] = true, [37] = true, [38] = true, [40] = true } },
    ["Scarlet Monastery - Cathedral"] = { min = 35, max = 42, atLow = 40, atHigh = 41, levels = { [35] = true, [36] = true, [37] = true, [38] = true, [39] = true, [40] = true, [42] = true } },
    ["Scarlet Monastery - Graveyard"] = { min = 30, max = 34, atLow = 41, atHigh = 41, levels = { [30] = true, [31] = true, [32] = true, [33] = true, [34] = true } },
    ["Scarlet Monastery - Library"] = { min = 33, max = 37, atLow = 40, atHigh = 41, levels = { [33] = true, [34] = true, [35] = true, [36] = true, [37] = true } },
    ["Shadowfang Keep"] = { min = 18, max = 25, atLow = 25, atHigh = 25 },
    ["Stormwind Stockade"] = { min = 23, max = 29, atLow = 25, atHigh = 38, levels = { [23] = true, [24] = true, [25] = true, [26] = true, [27] = true, [28] = true, [29] = true } },
    ["The Drowned City"] = { min = 35, max = 45, atLow = 42, atHigh = 43, levels = { [35] = true, [36] = true, [37] = true, [38] = true, [39] = true, [40] = true, [45] = true } },
    ["The Hall of Thanes"] = { min = 13, max = 16, atLow = 14, atHigh = 18, levels = { [13] = true, [14] = true, [15] = true, [16] = true } },
    ["Uldaman"] = { min = 36, max = 47, atLow = 47, atHigh = 47, levels = { [36] = true, [37] = true, [38] = true, [39] = true, [40] = true, [41] = true, [42] = true, [43] = true, [44] = true, [45] = true, [46] = true, [47] = true } },
    ["Wailing Caverns"] = { min = 17, max = 22, atLow = 20, atHigh = 34 },
}
