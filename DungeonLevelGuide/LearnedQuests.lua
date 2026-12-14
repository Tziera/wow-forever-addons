-- Dungeon quests learned in play, collected from SavedVariables with
-- tools/harvest-learned.lua. The script rewrites this file; edit it by hand
-- only to remove a record that turned out to be wrong.
--
-- [questID] = { dungeon, confirmed, title, level, giver, zone, mapID, x, y, side }
local _, ns = ...

ns.LEARNED_QUESTS = {
    [92489] = { dungeon = "City of Dalaran", title = "Power Overwhelming", level = 33, giver = "High Sorcerer Andromath", zone = "Stormwind City", mapID = 1453, x = 49, y = 87.8, side = "A" },
    [96988] = { dungeon = "City of Dalaran", title = "Source of Power", level = 33, giver = "Doctor Martin Felben", zone = "Undercity", mapID = 1458, x = 46.9, y = 74.2, side = "H" },
    [2841] = { dungeon = "Gnomeregan", title = "Rig Wars", level = 35, giver = "Nogg", zone = "Orgrimmar", mapID = 1454, x = 75.9, y = 25.2, side = "H" },
    [2904] = { dungeon = "Gnomeregan", confirmed = true, title = "A Fine Mess" },
    [2922] = { dungeon = "Gnomeregan", title = "Save Techbot's Brain!", level = 26, giver = "Tinkmaster Overspark", zone = "Ironforge", mapID = 1455, x = 69.5, y = 50.4, side = "A" },
    [2924] = { dungeon = "Gnomeregan", confirmed = true, title = "Essential Artificials", level = 30, giver = "Klockmort Spannerspan", zone = "Ironforge", mapID = 1455, x = 67.8, y = 45.9, side = "A" },
    [2928] = { dungeon = "Gnomeregan", confirmed = true, title = "Gyrodrillmatic Excavationators", level = 30, giver = "Shoni the Shilent", zone = "Stormwind City", mapID = 1453, x = 62.5, y = 34.1, side = "A" },
    [2930] = { dungeon = "Gnomeregan", confirmed = true, title = "Data Rescue", level = 30, giver = "Master Mechanic Castpipe", zone = "Ironforge", mapID = 1455, x = 69.7, y = 49, side = "A" },
    [2951] = { dungeon = "Gnomeregan", confirmed = true, title = "The Sparklematic 5200!", level = 30, side = "A" },
    [4601] = { dungeon = "Gnomeregan", confirmed = true, title = "The Sparklematic 5200!", level = 30, side = "A" },
    [94984] = { dungeon = "Krol'dok Stronghold", title = "Tome of Twilight", level = 44, giver = "Ashe Amberhall", zone = "Riverglades", mapID = 2548, x = 66.8, y = 81.1, side = "A" },
    [96771] = { dungeon = "Krol'dok Stronghold", title = "Vengeance of the Highborne", level = 45, giver = "Ranath Nightstride", zone = "Alterac Mountains", mapID = 1416, x = 17.8, y = 66, side = "A" },
    [1102] = { dungeon = "Razorfen Kraul", title = "A Vengeful Fate", level = 34, giver = "Auld Stonespire", zone = "Thunder Bluff", mapID = 1456, x = 36.5, y = 59.8, side = "H" },
    [1109] = { dungeon = "Razorfen Kraul", title = "Going, Going, Guano!", level = 33, giver = "Master Apothecary Faranell", zone = "Undercity", mapID = 1458, x = 49.2, y = 69.6, side = "H" },
    [1142] = { dungeon = "Razorfen Kraul", confirmed = true, title = "Mortality Wanes", level = 30, side = "A" },
    [96774] = { dungeon = "The Drowned City", title = "Ancient Gurubashi Idol", level = 40, giver = "Mazu'kon", zone = "Mulgore", mapID = 1412, x = 32.6, y = 20.7, side = "H" },
    [1360] = { dungeon = "Uldaman", title = "Reclaimed Treasures", level = 43, giver = "Krom Stoutarm", zone = "Ironforge", mapID = 1455, x = 74.4, y = 10.2, side = "A" },
}
