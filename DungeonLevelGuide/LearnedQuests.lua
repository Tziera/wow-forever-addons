-- Dungeon quests learned in play, collected from SavedVariables with
-- tools/harvest-learned.lua. The script rewrites this file; edit it by hand
-- only to remove a record that turned out to be wrong.
--
-- [questID] = { dungeon, confirmed, title, level, giver, zone, mapID, x, y, side }
local _, ns = ...

ns.LEARNED_QUESTS = {
    [96772] = { dungeon = "Alcaz Prison", title = "The Dragon's Journal", level = 53, giver = "Archmage Lan'dalock", zone = "Alterac Mountains", mapID = 1416, x = 15.4, y = 73.8, side = "A" },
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
    [94982] = { dungeon = "Krol'dok Stronghold", confirmed = true, title = "Eye of Mugg", level = 45, giver = "Demar Brant", zone = "Riverglades", mapID = 2548, x = 66.7, y = 81, side = "A" },
    [94983] = { dungeon = "Krol'dok Stronghold", confirmed = true, title = "Twilight Mementos", level = 42, giver = "Sergeant Riftan", zone = "Riverglades", mapID = 2548, x = 30.7, y = 49, side = "A" },
    [94984] = { dungeon = "Krol'dok Stronghold", confirmed = true, title = "Tome of Twilight", level = 44, giver = "Ashe Amberhall", zone = "Riverglades", mapID = 2548, x = 66.8, y = 81.1, side = "A" },
    [96771] = { dungeon = "Krol'dok Stronghold", confirmed = true, title = "Vengeance of the Highborne", level = 45, giver = "Ranath Nightstride", zone = "Alterac Mountains", mapID = 1416, x = 17.8, y = 66, side = "A" },
    [1102] = { dungeon = "Razorfen Kraul", title = "A Vengeful Fate", level = 34, giver = "Auld Stonespire", zone = "Thunder Bluff", mapID = 1456, x = 36.5, y = 59.8, side = "H" },
    [1109] = { dungeon = "Razorfen Kraul", title = "Going, Going, Guano!", level = 33, giver = "Master Apothecary Faranell", zone = "Undercity", mapID = 1458, x = 49.2, y = 69.6, side = "H" },
    [1142] = { dungeon = "Razorfen Kraul", confirmed = true, title = "Mortality Wanes", level = 30, side = "A" },
    [96774] = { dungeon = "The Drowned City", title = "Ancient Gurubashi Idol", level = 40, giver = "Mazu'kon", zone = "Mulgore", mapID = 1412, x = 32.6, y = 20.7, side = "H" },
    [17] = { dungeon = "Uldaman", title = "Uldaman Reagent Run", level = 42, giver = "Ghak Healtouch", zone = "Loch Modan", mapID = 1432, x = 37.1, y = 49.4, side = "A" },
    [704] = { dungeon = "Uldaman", title = "Agmond's Fate", level = 38, giver = "Prospector Ironband", zone = "Loch Modan", mapID = 1432, x = 65.9, y = 65.6, side = "A" },
    [709] = { dungeon = "Uldaman", title = "Solution to Doom", level = 40, giver = "Theldurin the Lost", zone = "Badlands", mapID = 1418, x = 51.3, y = 76.6, side = "A" },
    [721] = { dungeon = "Uldaman", title = "A Sign of Hope", level = 35, giver = "Prospector Ryedol", zone = "Badlands", mapID = 1418, x = 53.5, y = 43.5, side = "A" },
    [722] = { dungeon = "Uldaman", title = "Amulet of Secrets", level = 40, giver = "Hammertoe Grez", zone = "Badlands", mapID = 1418, x = 37.9, y = 10.5, side = "A" },
    [1139] = { dungeon = "Uldaman", confirmed = true, title = "The Lost Tablets of Will", level = 45, giver = "Advisor Belgrum", zone = "Ironforge", mapID = 1455, x = 76.9, y = 9.7, side = "A" },
    [1360] = { dungeon = "Uldaman", title = "Reclaimed Treasures", level = 43, giver = "Krom Stoutarm", zone = "Ironforge", mapID = 1455, x = 74.4, y = 10.2, side = "A" },
    [2201] = { dungeon = "Uldaman", confirmed = true, title = "Find the Gems", level = 43, side = "A" },
    [2204] = { dungeon = "Uldaman", confirmed = true, title = "Restoring the Necklace", level = 44, side = "A" },
    [2240] = { dungeon = "Uldaman", confirmed = true, title = "The Hidden Chamber", level = 40, side = "A" },
    [2278] = { dungeon = "Uldaman", confirmed = true, title = "The Platinum Discs" },
    [2418] = { dungeon = "Uldaman", title = "Power Stones", level = 36, giver = "Rigglefuzz", zone = "Badlands", mapID = 1418, x = 42.4, y = 52.7, side = "A" },
    [2861] = { dungeon = "Zul'Farak", title = "Tabetha's Task", level = 46, giver = "Bink", zone = "Ironforge", mapID = 1455, x = 27.2, y = 8.2, side = "A" },
    [2865] = { dungeon = "Zul'Farak", title = "Scarab Shells", level = 45, giver = "Tran'rek", zone = "Tanaris", mapID = 1446, x = 51.5, y = 26.8, side = false },
}
