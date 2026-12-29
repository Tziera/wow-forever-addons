local ADDON_NAME, ns = ...

-- ============================================================
-- Zone Level Guide -- the zones that suit your level, read from the level
-- ranges the Group Finder gives them, each with the quests you have picked up
-- there: who gave them, where they stood, and the quest's level.
-- ============================================================

local PREFIX = "|cff00ff00ZoneLevelGuide|r: "

local ROW_HEIGHT = 20
local DEFAULT_RANGE = 0
local MIN_FONT_SIZE, MAX_FONT_SIZE = 6, 24
local DONE_ALPHA = 0.45
-- How far above your level a city's quest may be and still list the city,
-- and with hideHigh on, how far above it a zone's quest may be.
local QUEST_WINDOW = 5

-- ------------------------------------------------------------
-- Styles
--
-- Seven looks for the same panel. "blizzard" is the client's own fonts and
-- colours -- the panel as it looked before styles existed -- and every field
-- it leaves out means exactly that. The others bring their own fonts,
-- shipped in Fonts/ under the SIL Open Font License, and a palette kept as
-- hex strings so one value can go both into SetColorTexture and into a |cff
-- colour code. "elvui", "details" and "pfui" are there to sit next to those addons.
-- Chrome fields left out (edge, outline, bar, accentLine, divider) are not
-- drawn; bgScale scales the background opacity setting.
--
-- (Copied between DungeonLevelGuide and TurnInQueue for the same reason
-- as the font helpers below.)
-- ------------------------------------------------------------

local FONT_DIR = "Interface\\AddOns\\" .. ADDON_NAME .. "\\Fonts\\"
local STYLE_ORDER = { "blizzard", "flat", "warm", "elvui", "details", "pfui", "minimal" }
local DEFAULT_STYLE = "warm"

local STYLES = {
    blizzard = { label = "Blizzard" },
    flat = {
        label = "Flat dark",
        body = "BarlowSemiCondensed-Regular.ttf",
        heading = "BarlowSemiCondensed-SemiBold.ttf",
        sizeBoost = 2,
        bg = "15171b", edge = "2b2f36", bar = "1c1f24", accentLine = "4fb3c9",
        titleColor = "e6e8eb", text = "e6e8eb", dim = "8a919c", faint = "6b727d",
        span = "c9ced6", selected = "1e2227",
        buttonBg = "1c1f24", buttonEdge = "2b2f36", buttonText = "e6e8eb",
        lfg = "LFG", lfgColor = "4fb3c9", marker = "dot",
        active = "5fd38a", open = "e8c547", done = "5c636d",
        xpNow = "7a86e6", xpPending = "e8c547", xpTrack = "23272d", ding = "5fd38a",
        difficulty = {
            impossible = "e0564a", verydifficult = "f08a4b", difficult = "e8d547",
            standard = "5fb85f", trivial = "7d848e",
        },
    },
    warm = {
        label = "Warm classic",
        body = "AlegreyaSans-Regular.ttf",
        heading = "Cinzel-SemiBold.ttf",
        sizeBoost = 2,
        bg = "1a1410", edge = "c9a45c", outline = "3a2e1f", divider = "4a3b25",
        titleColor = "c9a45c", text = "eadfc8", dim = "9c8b6c", faint = "7a6a4f",
        span = "c9b893", selected = "251c14",
        buttonBg = "221a13", buttonEdge = "4a3b25", buttonText = "c9a45c",
        lfg = "\226\151\134", lfgColor = "8fc3d6", marker = "line",
        active = "8fd18a", open = "e8c86a", done = "6b5e48",
        xpNow = "8a6fc9", xpPending = "c9a45c", xpTrack = "2c2218", ding = "8fd18a",
        difficulty = {
            impossible = "e05a4a", verydifficult = "e8894b", difficult = "e8d86a",
            standard = "6fbf5f", trivial = "8a7d66",
        },
    },
    -- Matches ElvUI's defaults: its font, 1px black borders, its blue.
    elvui = {
        label = "ElvUI",
        body = "PT_Sans-Narrow-Web-Regular.ttf",
        heading = "PT_Sans-Narrow-Web-Bold.ttf",
        sizeBoost = 2,
        bg = "1a1a1a", edge = "000000", divider = "000000",
        titleColor = "1784d1", text = "ffffff", dim = "b3b3b3", faint = "7f7f7f",
        span = "d9d9d9", selected = "262626",
        buttonBg = "1a1a1a", buttonEdge = "000000", buttonText = "ffffff",
        lfg = "LFG", lfgColor = "1784d1", marker = "dot",
        active = "40bf40", open = "ffd200", done = "7f7f7f",
        xpNow = "0066ff", xpPending = "40bf40", xpTrack = "0f0f0f", ding = "40bf40",
        difficulty = {
            impossible = "ff1a1a", verydifficult = "ff8040", difficult = "ffff00",
            standard = "40bf40", trivial = "808080",
        },
    },
    -- Matches a Details! window: near-black, a darker title bar, no border.
    details = {
        label = "Details!",
        body = "BarlowSemiCondensed-Regular.ttf",
        heading = "BarlowSemiCondensed-SemiBold.ttf",
        sizeBoost = 2,
        bg = "131313", bar = "0a0a0a", divider = "2a2a2a",
        titleColor = "e6e6e6", text = "f2f2f2", dim = "a6a6a6", faint = "737373",
        span = "d9d9d9", selected = "242424",
        buttonBg = "1f1f1f", buttonEdge = "1f1f1f", buttonText = "e6e6e6",
        lfg = "LFG", lfgColor = "4fa3e0", marker = "line",
        active = "33cc66", open = "ffcc33", done = "595959",
        xpNow = "3d8fd9", xpPending = "ffcc33", xpTrack = "1f1f1f", ding = "33cc66",
        difficulty = {
            impossible = "ff1a1a", verydifficult = "ff8040", difficult = "ffff00",
            standard = "40bf40", trivial = "808080",
        },
    },
    -- Matches pfUI: black with a grey 1px edge, white text, its teal.
    -- pfUI's own Myriad Pro cannot be shipped; Source Sans is its free cousin.
    pfui = {
        label = "pfUI",
        body = "SourceSans3-Regular.ttf",
        heading = "SourceSans3-Semibold.ttf",
        sizeBoost = 2,
        bg = "000000", edge = "333333", divider = "333333",
        titleColor = "ffffff", text = "ffffff", dim = "aaaaaa", faint = "777777",
        span = "dddddd", selected = "1a1a1a",
        buttonBg = "0d0d0d", buttonEdge = "333333", buttonText = "ffffff",
        lfg = "LFG", lfgColor = "33ffcc", marker = "dot",
        active = "40bf40", open = "ffd200", done = "777777",
        xpNow = "4040ff", xpPending = "33ffcc", xpTrack = "1a1a1a", ding = "33ffcc",
        difficulty = {
            impossible = "ff1a1a", verydifficult = "ff8040", difficult = "ffff00",
            standard = "40bf40", trivial = "808080",
        },
    },
    -- Text over a faint shade: no border, no title bar.
    minimal = {
        label = "Minimal",
        body = "BarlowSemiCondensed-Regular.ttf",
        heading = "BarlowSemiCondensed-SemiBold.ttf",
        sizeBoost = 2,
        bg = "000000", bgScale = 0.25,
        titleColor = "8c8c8c", text = "e6e6e6", dim = "8c8c8c", faint = "666666",
        span = "bfbfbf", selected = "262626",
        buttonBg = "1a1a1a", buttonEdge = "333333", buttonText = "e6e6e6",
        lfg = "\226\128\162", lfgColor = "7fb8d4", marker = "dot",
        active = "7fd18f", open = "e6c35c", done = "595959",
        xpNow = "bfbfbf", xpPending = "e6c35c", xpTrack = "262626", ding = "7fd18f",
        difficulty = {
            impossible = "e05a4a", verydifficult = "e8894b", difficult = "e8d86a",
            standard = "6fbf5f", trivial = "7f7f7f",
        },
    },
}

local function Style()
    return STYLES[ZoneLevelGuideDB and ZoneLevelGuideDB.style] or STYLES[DEFAULT_STYLE]
end

-- true for the looks that bring their own fonts and palette.
local function Styled()
    return Style().body ~= nil
end

local function RGB(hex)
    return tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255,
        tonumber(hex:sub(5, 6), 16) / 255
end

-- Four one-pixel textures around `parent`, `offset` pixels outside it. A
-- single texture behind the frame would show through a see-through
-- background as a tint over the whole panel.
local function MakeEdges(parent, offset, layer)
    local edges = {}
    for _, side in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
        local t = parent:CreateTexture(nil, layer or "BORDER")
        if side == "TOP" then
            t:SetPoint("TOPLEFT", -offset, offset)
            t:SetPoint("TOPRIGHT", offset, offset)
            t:SetHeight(1)
        elseif side == "BOTTOM" then
            t:SetPoint("BOTTOMLEFT", -offset, -offset)
            t:SetPoint("BOTTOMRIGHT", offset, -offset)
            t:SetHeight(1)
        elseif side == "LEFT" then
            t:SetPoint("TOPLEFT", -offset, offset)
            t:SetPoint("BOTTOMLEFT", -offset, -offset)
            t:SetWidth(1)
        else
            t:SetPoint("TOPRIGHT", offset, offset)
            t:SetPoint("BOTTOMRIGHT", offset, -offset)
            t:SetWidth(1)
        end
        table.insert(edges, t)
    end
    return edges
end

-- nil hides them.
local function PaintEdges(edges, hex)
    for _, t in ipairs(edges) do
        if hex then
            t:SetColorTexture(RGB(hex))
            t:Show()
        else
            t:Hide()
        end
    end
end

-- A plain button for the styled looks: a fill, a one-pixel edge and a label.
-- Blizzard's red UIPanelButtonTemplate cannot be recoloured, so the panel
-- keeps one of each and shows whichever the style asks for.
local function PlainButton(parent, label, width, height)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(width, height)
    b.fill = b:CreateTexture(nil, "BACKGROUND")
    b.fill:SetAllPoints()
    b.edges = MakeEdges(b, 0)
    b.glow = b:CreateTexture(nil, "HIGHLIGHT")
    b.glow:SetAllPoints()
    b.glow:SetColorTexture(1, 1, 1, 0.08)
    b.label = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    b.label:SetPoint("CENTER")
    b.label:SetText(label)
    return b
end

-- The style picker: a button naming the current style that opens a list of
-- them all. Built from plain buttons because the client's own menu API has
-- changed between versions, and which one Forever has is unknown.
local function StyleDropdown(parent, x, y, onPick)
    local width = 150
    local dropdown = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    dropdown:SetSize(width, 20)
    dropdown:SetPoint("TOPLEFT", x, y)
    dropdown.arrow = dropdown:CreateTexture(nil, "OVERLAY")
    dropdown.arrow:SetSize(12, 12)
    dropdown.arrow:SetPoint("RIGHT", -6, -1)
    dropdown.arrow:SetTexture("Interface\\Buttons\\Arrow-Down-Up")

    local list = CreateFrame("Frame", nil, dropdown)
    list:SetPoint("TOPLEFT", dropdown, "BOTTOMLEFT", 0, -2)
    list:SetSize(width, #STYLE_ORDER * 18 + 8)
    list:SetFrameStrata("FULLSCREEN_DIALOG")
    list:EnableMouse(true)
    local fill = list:CreateTexture(nil, "BACKGROUND")
    fill:SetAllPoints()
    fill:SetColorTexture(0.06, 0.06, 0.06, 0.96)
    for _, edge in ipairs(MakeEdges(list, 0)) do edge:SetColorTexture(1, 1, 1, 0.25) end
    list:Hide()
    dropdown.list = list

    -- Alphabetical by what the reader sees, not in STYLE_ORDER.
    local names = {}
    for i, name in ipairs(STYLE_ORDER) do names[i] = name end
    table.sort(names, function(a, b) return STYLES[a].label:lower() < STYLES[b].label:lower() end)

    list.items = {}
    for i, name in ipairs(names) do
        local item = CreateFrame("Button", nil, list)
        item:SetSize(width - 8, 18)
        item:SetPoint("TOPLEFT", 4, -4 - (i - 1) * 18)
        local glow = item:CreateTexture(nil, "HIGHLIGHT")
        glow:SetAllPoints()
        glow:SetColorTexture(1, 1, 1, 0.12)
        item.text = item:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        item.text:SetPoint("LEFT", 6, 0)
        item.text:SetText(STYLES[name].label)
        item:SetScript("OnClick", function()
            list:Hide()
            onPick(name)
        end)
        list.items[name] = item
    end

    dropdown:SetScript("OnClick", function()
        if list:IsShown() then list:Hide() else list:Show() end
    end)
    dropdown:SetScript("OnHide", function() list:Hide() end)

    -- The current style in gold, as the client marks a selected entry.
    function dropdown.Refresh(current)
        if not STYLES[current] then current = DEFAULT_STYLE end
        dropdown:SetText(STYLES[current].label)
        for name, item in pairs(list.items) do
            if name == current then
                item.text:SetTextColor(1, 0.82, 0)
            else
                item.text:SetTextColor(0.9, 0.9, 0.9)
            end
        end
    end

    return dropdown
end

-- `bare` leaves out the fill and the edge: the close cross is only a glyph.
local function PaintButton(b, bare)
    local style = Style()
    if not style.body then return end
    if bare then
        b.fill:Hide()
        PaintEdges(b.edges, nil)
        b.label:SetTextColor(RGB(style.dim))
    else
        b.fill:SetColorTexture(RGB(style.buttonBg))
        b.fill:Show()
        PaintEdges(b.edges, style.buttonEdge)
        b.label:SetTextColor(RGB(style.buttonText))
    end
    pcall(b.label.SetFont, b.label, FONT_DIR .. style.body, bare and 16 or 14, "")
end

-- ------------------------------------------------------------
-- Font size
--
-- Every FontString the panel owns is registered here, so a size or style
-- change reaches all of them, including rows built on demand later. The
-- starting size is read off the client's own font object.
-- ------------------------------------------------------------

local fontStrings = {}
local baseFontSize

-- `role` is "heading" for the title and "body" (the default) for the rest.
local function TrackFont(fs, role)
    local file, size, flags = fs:GetFont()
    if not baseFontSize then baseFontSize = size end
    fs.baseFile, fs.baseFlags, fs.fontRole = file, flags, role or "body"
    table.insert(fontStrings, fs)
    return fs
end

local function BaseFontSize()
    return baseFontSize or 10
end

local function FontSize()
    return (ZoneLevelGuideDB and ZoneLevelGuideDB.fontSize) or BaseFontSize()
end

local function TextSize()
    return FontSize() + (Style().sizeBoost or 0)
end

local function TextHeight()
    return math.ceil(TextSize() * 1.25)
end

local function StringHeight(fs)
    local measured = fs.GetStringHeight and fs:GetStringHeight() or 0
    return math.max(measured or 0, TextHeight())
end

local function RowHeight(fs)
    local oneLine = math.max(12, ROW_HEIGHT + (TextSize() - BaseFontSize()))
    if not fs then return oneLine end
    local extra = StringHeight(fs) - TextHeight()
    if extra <= 0 then return oneLine end
    return oneLine + math.ceil(extra)
end

-- The style's font when it has one, else the one the string was born with.
-- A font file the client cannot load makes SetFont answer false, and then
-- the client's own is the fallback rather than an invisible string.
local function ApplyFontSize(fs)
    local file = Style()[fs.fontRole or "body"]
    if file then
        local ok, set = pcall(fs.SetFont, fs, FONT_DIR .. file, TextSize(), fs.baseFlags or "")
        if ok and set ~= false then return end
    end
    local base, _, flags = fs.baseFile, nil, fs.baseFlags
    if not base then base, _, flags = fs:GetFont() end
    if base then pcall(fs.SetFont, fs, base, TextSize(), flags) end
end

local function ApplyFont()
    for _, fs in ipairs(fontStrings) do ApplyFontSize(fs) end
end

-- ------------------------------------------------------------
-- Zones
--
-- The Group Finder knows each zone's level range but not whose it is, so the
-- side comes from here: "A" and "H" for a faction's own zones, nothing for
-- contested ground. shared marks a starting zone both factions begin in,
-- pvp a zone both factions fight over, neutralTown one faction's zone with a
-- town that gives quests to both (Ratchet).
-- mapID is the zone's uiMapID, used to open the world map on it. Keys are
-- spelled the way the Group Finder spells them.
-- ------------------------------------------------------------

local ZONES = {
    ["Durotar"] = { side = "H", mapID = 1411 },
    ["Mulgore"] = { side = "H", mapID = 1412 },
    ["The Barrens"] = { side = "H", neutralTown = true, mapID = 1413 },
    ["Tirisfal Glades"] = { side = "H", mapID = 1420 },
    ["Silverpine Forest"] = { side = "H", mapID = 1421 },
    -- A PvP zone, by the user (2026-10-20).
    ["Darkspear Islands"] = { pvp = true },
    ["Elwynn Forest"] = { side = "A", mapID = 1429 },
    ["Dun Morogh"] = { side = "A", mapID = 1426 },
    ["Teldrassil"] = { side = "A", mapID = 1438 },
    ["Zephras Isle"] = { shared = true, mapID = 2521 },
    ["Westfall"] = { side = "A", mapID = 1436 },
    ["Loch Modan"] = { side = "A", mapID = 1432 },
    ["Darkshore"] = { side = "A", mapID = 1439 },
    ["Redridge Mountains"] = { side = "A", mapID = 1433 },
    ["Alterac Mountains"] = { mapID = 1416 },
    ["Arathi Highlands"] = { mapID = 1417 },
    ["Badlands"] = { mapID = 1418 },
    ["Blasted Lands"] = { mapID = 1419 },
    ["Western Plaguelands"] = { mapID = 1422 },
    ["Eastern Plaguelands"] = { mapID = 1423 },
    ["Hillsbrad Foothills"] = { mapID = 1424 },
    ["Hinterlands"] = { mapID = 1425 },
    ["Searing Gorge"] = { mapID = 1427 },
    ["Burning Steppes"] = { mapID = 1428 },
    ["Duskwood"] = { mapID = 1431 },
    ["Stranglethorn Vale"] = { mapID = 1434 },
    ["Swamp of Sorrows"] = { mapID = 1435 },
    ["Wetlands"] = { mapID = 1437 },
    ["Ashenvale"] = { mapID = 1440 },
    ["Thousand Needles"] = { mapID = 1441 },
    ["Stonetalon Mountains"] = { mapID = 1442 },
    ["Desolace"] = { mapID = 1443 },
    ["Feralas"] = { mapID = 1444 },
    ["Dustwallow Marsh"] = { mapID = 1445 },
    ["Tanaris"] = { mapID = 1446 },
    ["Azshara"] = { mapID = 1447 },
    ["Felwood"] = { mapID = 1448 },
    ["Un'Goro Crater"] = { mapID = 1449 },
    ["Silithus"] = { mapID = 1451 },
    ["Winterspring"] = { mapID = 1452 },
    ["Riverglades"] = { mapID = 2548 },
    ["Mount Hyjal"] = { mapID = 2482 },

    -- Cities are not in the Group Finder, but a good share of quests start in
    -- them. They are listed for those quests alone, see CityRows.
    ["Orgrimmar"] = { side = "H", mapID = 1454, city = true },
    ["Thunder Bluff"] = { side = "H", mapID = 1456, city = true },
    ["Undercity"] = { side = "H", mapID = 1458, city = true },
    ["Stormwind City"] = { side = "A", mapID = 1453, city = true },
    ["Ironforge"] = { side = "A", mapID = 1455, city = true },
    ["Darnassus"] = { side = "A", mapID = 1457, city = true },
    -- Not a city, and not in the Group Finder either; listed the same way,
    -- for its quests alone (the druids' trips there).
    ["Moonglade"] = { mapID = 1450, city = true },
    -- The dungeon city in Alterac Mountains: the quests given at its gates.
    ["City of Dalaran"] = { mapID = 1416, city = true },
}
ns.ZONES = ZONES

-- "The Hinterlands" and "Hinterlands" are the same zone: the map says one,
-- the Group Finder the other.
local function NormalName(name)
    return (name:lower():gsub("^the ", ""):gsub("[^%w]", ""))
end

local ZONES_BY_NORMAL = {}
for name, zone in pairs(ZONES) do ZONES_BY_NORMAL[NormalName(name)] = zone end

local function ZoneInfo(name)
    return ZONES_BY_NORMAL[NormalName(name)]
end

-- ------------------------------------------------------------
-- SavedVariables
-- ------------------------------------------------------------

-- Defaults for a character with no saved settings yet; saved values win.
-- Recorded quests reach other characters by being harvested into
-- RecordedQuests.lua.
local DEFAULTS = {
    shown = true,
    range = DEFAULT_RANGE,      -- levels beyond a zone's own range, 0-15
    hideOtherSide = true,       -- hide the other faction's own zones
    hideDone = false,           -- hide recorded quests you have handed in
    hideEmpty = false,          -- hide zones with no quest left to do
    greyZones = "show",         -- zones above whose levels you are: "show", "group" (under Hidden) or "hide"
    hideHigh = false,           -- hide quests more than QUEST_WINDOW levels above you
    hideProfession = false,     -- hide quests for a profession you do not have
    hideAboveSkill = false,     -- hide profession quests above your skill (otherwise red, up to 10 above)
    hideChainSteps = false,     -- hide a chain's later steps until the one before is done
    chainHelp = false,          -- show chain suggestions and let the player answer them
    openMap = false,            -- open the world map on a click (see OpenMapAt)
    hideInRaid = false,         -- hide the zone list in a raid group
    questCount = true,          -- quests in the log out of the most, in the title bar
    style = DEFAULT_STYLE,      -- one of STYLE_ORDER
    bgAlpha = 0.75,             -- 0 see-through, 1 solid
    -- barAlpha, the title bar's own, is absent: the bar follows bgAlpha until set.
    fontSize = 12,              -- 6-24; nil follows the client
    size = { width = 260, height = 320 },
}

local function EnsureDB()
    -- Fills the fields the kept record lacks from the other, so a note made on
    -- one character survives a newer recording on another.
    local function MergeRecord(a, b)
        local newer, older = a, b
        if (b.taken or 0) > (a.taken or 0) then newer, older = b, a end
        for key, value in pairs(older) do
            if newer[key] == nil then newer[key] = value end
        end
        return newer
    end

    -- Recorded quests are kept for the account, so an alt starts with what the
    -- others have seen. The character's own file holds the same table: should
    -- the account file not come back, nothing is lost.
    local function MergeQuests(own)
        ZoneLevelGuideAccountDB = ZoneLevelGuideAccountDB or {}
        local account = ZoneLevelGuideAccountDB
        account.quests = account.quests or {}
        if own and own ~= account.quests then
            for id, q in pairs(own) do
                local kept = account.quests[id]
                account.quests[id] = kept and MergeRecord(kept, q) or q
            end
        end
        return account.quests
    end

    ZoneLevelGuideDB = ZoneLevelGuideDB or {}
    local db = ZoneLevelGuideDB
    for key, value in pairs(DEFAULTS) do
        if db[key] == nil then
            if type(value) == "table" then
                local copy = {}
                for k, v in pairs(value) do copy[k] = v end
                db[key] = copy
            else
                db[key] = value
            end
        end
    end
    -- [zone name] = true for the zones whose quest list is unfolded
    db.expanded = db.expanded or {}
    -- [questID] = { title, level, group, dungeon, zone, mapID, x, y, giver, fromItem, handIn, repeatable,
    --               side, after, afterTitle, afterGuess, afterGuessTitle, needs, needsQuest, needsQuestTitle,
    --               instead, during, leadsTo, class,
    --               profession, itemZone, itemMapID, itemX, itemY, turnIn, turnInZone, turnInMapID, turnInX, turnInY,
    --               find, findZone, findMapID, findX, findY }
    -- item*: where the item the quest needs lies, e.g. a book; ctrl-click marks it.
    -- turnIn*: where it is handed in, when the quest only hints at it; ctrl-click marks it.
    -- find*: who or what the quest sends you to find, when the map does not show it; ctrl-click marks it.
    -- after = false: the chain was taken away, and harvest removes it too. needsQuest = false likewise.
    -- needsQuest/needsQuestTitle: one quest, or a list when several hand-ins are needed.
    db.quests = MergeQuests(db.quests)
    -- The latest hand-ins, newest first: { id, title }
    db.turnedIn = db.turnedIn or {}
    -- Every hand-in seen, for good: Forever does not flag them all completed.
    db.handedIn = db.handedIn or {}
    for _, turnIn in ipairs(db.turnedIn) do db.handedIn[turnIn.id] = true end
end

EnsureDB()

-- AllQuests' cache, dropped whenever a quest is recorded or noted, and the
-- quests that come right after each one (by `after`).
local allQuests, questsByZone, questFollowers

local function QuestsChanged()
    allQuests, questsByZone, questFollowers = nil, nil, nil
end

-- "DRUID", "WARRIOR" and so on: the client's own token, the same in every
-- language. `class` lists the classes a quest is for ("WARRIOR PALADIN"),
-- and only they are shown it.
local function PlayerClass()
    if not UnitClass then return nil end
    local _, token = UnitClass("player")
    return token
end

-- `races` lists the race tokens a quest is for ("Gnome"), as UnitRace gives them.
local function ForYourRace(q)
    if not (q.races and UnitRace) then return true end
    local _, token = UnitRace("player")
    if not token then return true end
    for race in q.races:gmatch("%S+") do
        if race == token then return true end
    end
    return false
end

-- The level a quest can be taken from, by Questie (QUESTIE_MIN_LEVEL), and
-- how many levels you have left to it; 0 when you are there or it is unknown.
local function LevelsToGo(q, level, id)
    id = id or q.id
    local need = q.minLevel or (id and ns.QUESTIE_MIN_LEVEL and ns.QUESTIE_MIN_LEVEL[id])
    level = level or (UnitLevel and UnitLevel("player")) or 1
    return need and math.max(0, need - level) or 0, need
end

-- Forever's Legacy Track is a renown track; a legacy reward is handed out
-- once the account's level on it reaches the reward's. Nil if unreadable.
local LEGACY_TRACK = 2802
local function LegacyLevel()
    if not (C_MajorFactions and C_MajorFactions.GetCurrentRenownLevel) then return nil end
    local ok, level = pcall(C_MajorFactions.GetCurrentRenownLevel, LEGACY_TRACK)
    if ok and type(level) == "number" then return level end
    return nil
end

local function ReachedLegacy(q)
    return not q.legacy or (LegacyLevel() or 0) >= q.legacy
end

-- A holiday quest (`holiday = "Hallow's End"`) is shown only while the
-- holiday is on. The calendar says so when it has today's events; otherwise
-- the usual dates do. What was seen is kept in ZoneLevelGuideDB.holidayCheck.
local Holiday = { checked = {}, texts = {} }
-- Classic's usual dates; the Lunar Festival follows the moon, so it gets a
-- wide window.
Holiday.DATES = {
    ["Hallow's End"] = { from = { 10, 18 }, to = { 11, 1 } },
    ["Feast of Winter Veil"] = { from = { 12, 15 }, to = { 1, 2 } },
    ["Lunar Festival"] = { from = { 1, 20 }, to = { 2, 20 } },
    ["Love is in the Air"] = { from = { 2, 7 }, to = { 2, 20 } },
}

-- The calendar counts months from the one it is turned to, which need not be
-- this one: how many months ahead of that today is, and what it is turned to.
function Holiday.MonthOffset(now)
    if not (C_Calendar.GetMonthInfo and now.month and now.year) then return 0, "month unknown" end
    local ok, turned = pcall(C_Calendar.GetMonthInfo, 0)
    if not (ok and type(turned) == "table" and turned.month and turned.year) then return 0, "month unknown" end
    return (now.year - turned.year) * 12 + now.month - turned.month, ("%d-%02d"):format(turned.year, turned.month)
end

function Holiday.FromCalendar(name)
    if not (C_Calendar and C_Calendar.GetNumDayEvents and C_Calendar.GetDayEvent
        and C_DateAndTime and C_DateAndTime.GetCurrentCalendarTime) then return nil, "no calendar" end
    local okNow, now = pcall(C_DateAndTime.GetCurrentCalendarTime)
    if not (okNow and now and now.monthDay) then return nil, "no date" end
    local offset, turned = Holiday.MonthOffset(now)
    Holiday.turned = turned
    local okNum, count = pcall(C_Calendar.GetNumDayEvents, offset, now.monthDay)
    if not (okNum and type(count) == "number") or count == 0 then return nil, "no events today" end
    local seen = {}
    for i = 1, count do
        local ok, event = pcall(C_Calendar.GetDayEvent, offset, now.monthDay, i)
        if ok and type(event) == "table" and event.title then
            table.insert(seen, event.title)
            -- One name inside the other: "Winter Veil" is the Feast of Winter Veil.
            local title, wanted = event.title:lower(), name:lower()
            if title:find(wanted, 1, true) or wanted:find(title, 1, true) then
                local text = event.title
                if C_Calendar.GetHolidayInfo then
                    local okInfo, info = pcall(C_Calendar.GetHolidayInfo, offset, now.monthDay, i)
                    if okInfo and type(info) == "table" and type(info.description) == "string" then
                        text = text .. " " .. info.description
                    end
                end
                Holiday.texts[name] = text
                return true, table.concat(seen, ", ")
            end
        end
    end
    return false, table.concat(seen, ", ")
end

function Holiday.FromDates(name)
    local dates = Holiday.DATES[name]
    if not dates then return nil end
    local today = tonumber(date("%m")) * 100 + tonumber(date("%d"))
    local from, to = dates.from[1] * 100 + dates.from[2], dates.to[1] * 100 + dates.to[2]
    if from <= to then return today >= from and today <= to end
    return today >= from or today <= to
end

-- Asked again at most once a minute; the list asks for every quest.
function Holiday.IsOn(name)
    local now = GetTime and GetTime() or 0
    local cached = Holiday.checked[name]
    if cached and now - cached.at < 60 then return cached.on end
    local on, seen = Holiday.FromCalendar(name)
    local source = "calendar"
    if on == nil then
        on, source = Holiday.FromDates(name), "dates"
    end
    on = on and true or false
    Holiday.checked[name] = { on = on, at = now }
    if ZoneLevelGuideDB then
        ZoneLevelGuideDB.holidayCheck = ZoneLevelGuideDB.holidayCheck or {}
        ZoneLevelGuideDB.holidayCheck[name] = { on = on, source = source, calendar = seen, day = date("%Y-%m-%d"),
            turned = Holiday.turned,
            text = on and Holiday.texts[name] or nil }
    end
    return on
end

-- A holiday that moves (the Darkmoon Faire) has a quest's other places in
-- `holidayAt`. The calendar's text for the holiday names the zone it is in
-- now; the zone named first wins. A town names its zone. Nothing named: the
-- quest stays where it is.
Holiday.TOWNS = { ["Elwynn Forest"] = { "Goldshire" }, ["Mulgore"] = { "Thunder Bluff" } }

function Holiday.Place(name, places)
    if not Holiday.IsOn(name) then return nil end
    local text = Holiday.texts[name]
    if type(text) ~= "string" then return nil end
    text = text:lower()
    local best, at
    for _, place in ipairs(places) do
        local words = { place.zone }
        for _, town in ipairs(Holiday.TOWNS[place.zone] or {}) do table.insert(words, town) end
        for _, word in ipairs(words) do
            local found = text:find(word:lower(), 1, true)
            if found and (not at or found < at) then best, at = place, found end
        end
    end
    return best
end

-- Most holiday quests have level 60 whoever takes them: a filler, not a
-- danger, so they are shown with no level. One with a real level keeps it.
function Holiday.NoLevel(q)
    return q.holiday ~= nil and q.level == 60
end

-- A holiday quest in your log is shown whatever the date.
function Holiday.Shown(q, id)
    if not q.holiday then return true end
    if C_QuestLog and C_QuestLog.IsOnQuest then
        local ok, active = pcall(C_QuestLog.IsOnQuest, id)
        if ok and active then return true end
    end
    return Holiday.IsOn(q.holiday)
end

-- ------------------------------------------------------------
-- Professions
--
-- Your skills by name, with the rank where the client gives it. A profession
-- quest's skill requirement comes from Questie (QUESTIE_SKILL). One a little
-- above your skill is shown red with the requirement after its title; one
-- more than REACH above is hidden, and with hideAboveSkill so is the rest.
-- ------------------------------------------------------------

local Skills = {
    REACH = 10,
    SECONDARY = { Cooking = true, ["First Aid"] = true, Fishing = true },
    SECONDARY_GROUP = "Secondary Skills",
}

-- The professions you have, by name ("Tailoring") with their rank. The
-- client's own list of professions is asked first; it does not care how the
-- skill window is folded.
function Skills.Professions()
    if not (GetProfessions and GetProfessionInfo) then return nil end
    local ok, a, b, c, d, e = pcall(GetProfessions)
    if not ok then return nil end
    local found = {}
    for _, index in pairs({ a, b, c, d, e }) do
        local gotInfo, name, _, rank = pcall(GetProfessionInfo, index)
        if gotInfo and type(name) == "string" then found[name] = tonumber(rank) or true end
    end
    return next(found) and found or nil
end

-- The skills you have, by the name the skill list shows, each with its rank
-- or true. Nil when neither list can be read whole: a collapsed header hides
-- its lines, and a quest is only dimmed or hidden for a profession we know
-- you lack.
function Skills.Player()
    local professions = Skills.Professions()
    if professions then return professions end
    if not (GetNumSkillLines and GetSkillLineInfo) then return nil end
    local found = {}
    for i = 1, GetNumSkillLines() do
        local name, isHeader, isExpanded, rank = GetSkillLineInfo(i)
        if isHeader and not isExpanded then return nil end
        if name and not isHeader then found[name] = tonumber(rank) or true end
    end
    return next(found) and found or nil
end

function Skills.Lacks(q)
    if not q.profession then return false end
    local skills = Skills.Player()
    return skills ~= nil and not skills[q.profession]
end

-- `id` for a quest straight from the data, which does not carry its own.
function Skills.Required(q, id)
    id = id or q.id
    return q.skill or (q.profession and id and ns.QUESTIE_SKILL and ns.QUESTIE_SKILL[id]) or nil
end

-- How many points above your skill the quest asks for; 0 when you have
-- enough, or when either number is unknown.
function Skills.Gap(q, id)
    local need = Skills.Required(q, id)
    local skills = need and Skills.Player()
    local rank = skills and skills[q.profession]
    if type(rank) ~= "number" then return 0 end
    return math.max(0, need - rank)
end

-- The group a profession's quests are gathered under.
function Skills.Group(profession)
    return Skills.SECONDARY[profession] and Skills.SECONDARY_GROUP or profession
end

local Class = {
    NAME = {
        DRUID = "Druid", HUNTER = "Hunter", MAGE = "Mage", PALADIN = "Paladin", PRIEST = "Priest",
        ROGUE = "Rogue", SHAMAN = "Shaman", WARLOCK = "Warlock", WARRIOR = "Warrior",
    },
    ORDER = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" },
}

function Class.ForYou(q)
    local mine = q.class and PlayerClass()
    if not mine then return true end
    for class in q.class:gmatch("%S+") do
        if class == mine then return true end
    end
    return false
end

-- The classes a quest is gathered under: none when it is for most of them,
-- as Vile Familiars is for all but the warlock, who has their own.
function Class.Groups(q)
    local list = {}
    for class in (q.class or ""):gmatch("%S+") do table.insert(list, class) end
    if #list > 3 then return {} end
    return list
end

-- A class quest is left out of the lists until you can take it, or until
-- the margin reaches it: from its lowest level by Questie, else its own.
function Class.Ahead(q, level, id)
    if #Class.Groups(q) == 0 then return false end
    local togo, need = LevelsToGo(q, level, id)
    if not need and q.level then togo = q.level - level end
    return togo > (ZoneLevelGuideDB.range or DEFAULT_RANGE)
end

-- "Warrior/Paladin", or "not Warlock" when that is shorter.
function Class.Tag(list)
    local has, yes, no = {}, {}, {}
    for class in list:gmatch("%S+") do has[class] = true end
    for _, class in ipairs(Class.ORDER) do
        table.insert(has[class] and yes or no, Class.NAME[class])
    end
    for class in pairs(has) do
        if not Class.NAME[class] then table.insert(yes, class) end
    end
    if #no > 0 and #no < #yes then return "not " .. table.concat(no, "/") end
    return table.concat(yes, "/")
end

local function PlayerSide()
    local faction = UnitFactionGroup and UnitFactionGroup("player")
    if faction == "Alliance" then return "A" end
    if faction == "Horde" then return "H" end
    return nil
end

-- ------------------------------------------------------------
-- The Group Finder's zones
--
-- The finder lists dungeons and zones in separate categories, and says which
-- is which only by name. A category counts as zones when any of its
-- activities is a zone we know; everything in it is then taken, which is how
-- a zone added later still shows, with no side until it is added above,
-- once a quest has been recorded there (ShownZones: the dungeons filed here
-- have none).
-- ------------------------------------------------------------

local function LevelField(value)
    if type(value) == "number" and value > 0 then return value end
    return nil
end

local function ActivityDetails(activityID)
    if not (C_LFGList and C_LFGList.GetActivityInfoTable) then return nil end
    local ok, info = pcall(C_LFGList.GetActivityInfoTable, activityID)
    if not (ok and info) then return nil end
    return info.fullName or info.shortName,
        LevelField(info.minLevelSuggestion) or LevelField(info.minLevel),
        LevelField(info.maxLevelSuggestion) or LevelField(info.maxLevel)
end

-- { { name, minLevel, maxLevel }, ... }, or nil while the client has not answered.
local finderZones

local function ScanZones()
    finderZones = nil
    if not (C_LFGList and C_LFGList.GetAvailableCategories and C_LFGList.GetAvailableActivities) then
        return
    end
    local ok, categories = pcall(C_LFGList.GetAvailableCategories)
    if not (ok and categories) then return end

    local found = {}
    for _, categoryID in ipairs(categories) do
        local gotList, activities = pcall(C_LFGList.GetAvailableActivities, categoryID)
        local inCategory, isZones = {}, false
        for _, activityID in ipairs((gotList and activities) or {}) do
            local name, minLevel, maxLevel = ActivityDetails(activityID)
            if name and minLevel and maxLevel then
                table.insert(inCategory, { name = name, minLevel = minLevel, maxLevel = maxLevel })
                if ZoneInfo(name) then isZones = true end
            end
        end
        if isZones then
            for _, zone in ipairs(inCategory) do table.insert(found, zone) end
        end
    end
    if #found > 0 then finderZones = found end
end

local function EnsureZoneScan()
    if finderZones == nil then ScanZones() end
end

-- ------------------------------------------------------------
-- Recording quests
--
-- Each quest you accept is written down with where you stood and who gave
-- it. The giver is caught when the quest text opens (QUEST_DETAIL), since by
-- QUEST_ACCEPTED the dialog is closing and the NPC may be gone. The position
-- is read on the zone's own map, not on a building or cave inside it, so the
-- mark lands in the right place when the zone map is opened.
-- ------------------------------------------------------------

local ZONE_MAP_TYPE = 3   -- Enum.UIMapType.Zone
local GIVER_WINDOW = 120  -- seconds a caught giver stays valid

local CHAIN_WINDOW = 5    -- seconds after a hand-in that an offered quest counts as its follow-up
local RECENT_TURN_INS = 8 -- hand-ins kept for the chain menu
local CHAIN_MENU_AGE = 3600 -- seconds before a quest was taken that a hand-in may still be its previous step

local pendingGiver, pendingGiverAt, pendingText, pendingFromItem, pendingShared, pendingAfter
-- The quest /zlg after and /zlg needs apply to when no ID is given.
local lastRecorded
-- The last hand-in: { id, title, npc, at, menu }. `menu` is set when the
-- NPC's menu opened after it, so what came next was picked, not offered.
local lastTurnIn
local completeTitle, completeNpc, completeID, completeDirect

local function ZoneOfMap(mapID)
    if not (mapID and C_Map and C_Map.GetMapInfo) then return nil end
    local ok, info = pcall(C_Map.GetMapInfo, mapID)
    if not ok then return nil end
    for _ = 1, 5 do
        if not (info and info.mapType and info.mapType > ZONE_MAP_TYPE
            and info.parentMapID and info.parentMapID > 0) then
            break
        end
        ok, info = pcall(C_Map.GetMapInfo, info.parentMapID)
        if not ok then return nil end
    end
    if not info then return nil end
    -- Some caves (Wailing Caverns' mouth) hang straight under the continent:
    -- ask the continent which zone the player is standing in.
    if info.mapType and info.mapType < ZONE_MAP_TYPE and info.mapID ~= mapID
        and C_Map.GetMapInfoAtPosition and C_Map.GetPlayerMapPosition then
        local okPos, pos = pcall(C_Map.GetPlayerMapPosition, info.mapID, "player")
        local x, y
        if okPos and pos and pos.GetXY then x, y = pos:GetXY() end
        if x and y then
            local okAt, at = pcall(C_Map.GetMapInfoAtPosition, info.mapID, x, y)
            if okAt and at and at.mapType == ZONE_MAP_TYPE then info = at end
        end
    end
    return info.name, info.mapID or mapID
end

local function IsContinent(mapID)
    if not (mapID and C_Map and C_Map.GetMapInfo) then return false end
    local ok, info = pcall(C_Map.GetMapInfo, mapID)
    return ok and info and info.mapType and info.mapType < ZONE_MAP_TYPE or false
end

local function PlayerPosition(mapID)
    if not (C_Map and C_Map.GetPlayerMapPosition) then return nil end
    local ok, pos = pcall(C_Map.GetPlayerMapPosition, mapID, "player")
    if not (ok and pos and pos.GetXY) then return nil end
    local x, y = pos:GetXY()
    if not (x and y) or (x == 0 and y == 0) then return nil end
    return math.floor(x * 1000 + 0.5) / 10, math.floor(y * 1000 + 0.5) / 10
end

-- The quest log's entry for a quest, however this client lets us find it.
local function QuestLogInfo(questID)
    if not (C_QuestLog and C_QuestLog.GetInfo) then return nil end
    if C_QuestLog.GetLogIndexForQuestID then
        local ok, index = pcall(C_QuestLog.GetLogIndexForQuestID, questID)
        if ok and index then
            local gotInfo, info = pcall(C_QuestLog.GetInfo, index)
            if gotInfo and info then return info end
        end
    end
    local ok, count = pcall(C_QuestLog.GetNumQuestLogEntries)
    if not (ok and type(count) == "number") then return nil end
    for index = 1, count do
        local gotInfo, info = pcall(C_QuestLog.GetInfo, index)
        if gotInfo and info and info.questID == questID then return info end
    end
    return nil
end

-- Quest tags that mean "this is done in a dungeon": Dungeon and Heroic.
local DUNGEON_TAGS = { [81] = true, [85] = true }

local function IsDungeonQuest(questID)
    if not (C_QuestLog and C_QuestLog.GetQuestTagInfo) then return nil end
    local ok, info = pcall(C_QuestLog.GetQuestTagInfo, questID)
    if ok and info and DUNGEON_TAGS[info.tagID] then return true end
    return nil
end

-- The giver's name and the quest's text, while the dialog is open. The text
-- is kept for dungeon quests only: DungeonLevelGuide reads it to tell which
-- dungeon the quest belongs to.
--
-- A quest started from an item opens the same dialog with no NPC behind it,
-- and the dialog's unit is then you. Your own name is never a giver; the
-- quest is marked as started from an item instead, taken where you stood.
--
-- A quest shared by another player opens it too, with that player behind it.
-- Neither the player nor where you stood says anything about where the quest
-- is picked up, so a shared quest is not recorded at all.
local function Now()
    return (GetTime and GetTime()) or 0
end

-- Inside an instance the client hands out an NPC's name as a secret value:
-- it can be passed on, but not compared or saved.
local function IsSecret(value)
    if issecretvalue then return issecretvalue(value) == true end
    if type(value) ~= "string" then return false end
    return not pcall(function() return value == "" end)
end

local function Readable(value)
    if IsSecret(value) then return nil end
    return value
end

-- Wall-clock seconds, which unlike GetTime survive a logout: when a quest was
-- taken and when one was handed in, so the chain menu offers only earlier ones.
local function Stamp()
    return time and time() or nil
end

local function IsOtherPlayer(unit)
    if not (UnitIsPlayer and UnitIsPlayer(unit)) then return false end
    return not (UnitIsUnit and UnitIsUnit(unit, "player"))
end

-- A quest offered straight after a hand-in, by the same NPC and without its
-- menu in between, is the next step of a chain: the client only does that
-- for a follow-up. Returns the quest handed in.
local function OfferedAfterHandIn(giver)
    local turnIn = lastTurnIn
    if not turnIn or turnIn.menu or Now() - turnIn.at > CHAIN_WINDOW then return nil end
    if giver and turnIn.npc and giver ~= turnIn.npc then return nil end
    lastTurnIn = nil
    return { id = turnIn.id, title = turnIn.title }
end

local function CatchGiver()
    local raw = UnitName and (UnitName("questnpc") or UnitName("npc"))
    -- A hidden name is still an NPC; only the giver is left out.
    local hidden = IsSecret(raw)
    local name = Readable(raw)
    if name and UnitName and name == UnitName("player") then name = nil end
    -- Forever names the item itself instead, and the item is still in the bags.
    -- The modern client only has the C_Item version.
    local itemCount = (C_Item and C_Item.GetItemCount) or GetItemCount
    if name and itemCount then
        local ok, count = pcall(itemCount, name)
        if ok and type(count) == "number" and count > 0 then name = nil end
    end
    pendingGiverAt = Now()
    pendingShared = name ~= nil and (IsOtherPlayer("questnpc") or IsOtherPlayer("npc"))
    pendingGiver = name
    pendingFromItem = name == nil and not hidden
    pendingAfter = not pendingShared and OfferedAfterHandIn(name) or nil
    local okText, text = pcall(GetQuestText)
    local okGoal, goal = pcall(GetObjectiveText)
    pendingText = ((okText and Readable(text)) or "") .. " " .. ((okGoal and Readable(goal)) or "")
end

-- An escort another player started asks before it joins you, with no dialog.
local function CatchSharedEscort()
    pendingGiver, pendingText, pendingFromItem, pendingAfter = nil, nil, nil, nil
    pendingGiverAt = Now()
    pendingShared = true
end

-- The quest's name and NPC while the hand-in dialog is open; by
-- QUEST_TURNED_IN the log no longer has it. A quest that is not in the log
-- while it is being handed in was never taken: the NPC takes an item and the
-- quest is done on the spot, so it is recorded at the hand-in instead.
local function CatchHandIn()
    local ok, text = pcall(GetTitleText)
    text = ok and Readable(text) or nil
    completeTitle = type(text) == "string" and text ~= "" and text or nil
    completeNpc = UnitName and Readable(UnitName("questnpc") or UnitName("npc"))
    local okID, id = pcall(GetQuestID)
    completeID = okID and type(id) == "number" and id > 0 and id or nil
    completeDirect = false
    if completeID and C_QuestLog and C_QuestLog.IsOnQuest then
        local okLog, active = pcall(C_QuestLog.IsOnQuest, completeID)
        completeDirect = okLog and active == false
    end
end

-- A quest handed straight in, recorded where you stood with the NPC as its
-- giver. Only the first time: a later hand-in says nothing new.
local function RecordStraightHandIn(questID, title, npc)
    local known = ZoneLevelGuideDB.quests[questID]
    if known and known.zone then return end
    local mapID = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
    local zone, zoneMapID = ZoneOfMap(mapID)
    local x, y = PlayerPosition(zoneMapID or mapID)
    local level
    if C_QuestLog and C_QuestLog.GetQuestDifficultyLevel then
        local ok, value = pcall(C_QuestLog.GetQuestDifficultyLevel, questID)
        if ok and type(value) == "number" and value > 0 then level = value end
    end
    local q = known or {}
    q.title, q.level, q.zone, q.mapID, q.x, q.y = title, level, zone, zoneMapID or mapID, x, y
    q.giver, q.handIn, q.side, q.taken = npc, true, PlayerSide(), Stamp()
    ZoneLevelGuideDB.quests[questID] = q
    lastRecorded = questID
    QuestsChanged()
end

local function RecordHandIn(questID)
    if type(questID) ~= "number" then return end
    local title = (C_QuestLog and C_QuestLog.GetTitleForQuestID and C_QuestLog.GetTitleForQuestID(questID))
    title = Readable(title)
    if type(title) ~= "string" then title = completeTitle end
    lastTurnIn = { id = questID, title = title, npc = completeNpc, at = Now() }
    if completeDirect and completeID == questID then RecordStraightHandIn(questID, title, completeNpc) end
    completeTitle, completeNpc, completeID, completeDirect = nil, nil, nil, nil

    ZoneLevelGuideDB.handedIn[questID] = true
    local recent = ZoneLevelGuideDB.turnedIn
    for i = #recent, 1, -1 do
        if recent[i].id == questID then table.remove(recent, i) end
    end
    table.insert(recent, 1, { id = questID, title = title, at = Stamp() })
    for i = #recent, RECENT_TURN_INS + 1, -1 do recent[i] = nil end

    -- The follow-up's dialog can arrive a moment before the hand-in is told.
    if pendingGiverAt and not pendingShared and not pendingAfter and Now() - pendingGiverAt <= 1 then
        pendingAfter = OfferedAfterHandIn(pendingGiver)
    end
end

-- The NPC's menu opened: whatever is taken next was chosen from it.
local function MenuOpened()
    if lastTurnIn then lastTurnIn.menu = true end
end

-- What the quest log says the quest is about, when the dialog was never seen
-- (a quest shared or picked up off an item).
local function ObjectivesText(questID)
    if not (C_QuestLog and C_QuestLog.GetQuestObjectives) then return nil end
    local ok, objectives = pcall(C_QuestLog.GetQuestObjectives, questID)
    if not (ok and objectives) then return nil end
    local parts = {}
    for _, objective in ipairs(objectives) do
        if objective.text then table.insert(parts, objective.text) end
    end
    return #parts > 0 and table.concat(parts, " ") or nil
end

-- A quest just accepted may not have its text yet: the objective then reads
-- "0/8" and nothing more. Dungeon Level Guide looks for the dungeon's name in
-- the text, so it is read again from the log until there are words in it.
function ns.HasWords(text)
    return type(text) == "string" and text:find("[^%d%s/:]") ~= nil
end

function ns.FillTexts()
    local log = C_QuestLog
    if not (ZoneLevelGuideDB and ZoneLevelGuideDB.quests and log and log.GetLogIndexForQuestID) then return end
    for id, q in pairs(ZoneLevelGuideDB.quests) do
        if q.dungeon and not ns.HasWords(q.text) then
            local okIndex, index = pcall(log.GetLogIndexForQuestID, id)
            if okIndex and type(index) == "number" and index > 0 then
                local parts = {}
                local okText, description, goal = pcall(GetQuestLogQuestText, index)
                if okText then
                    for _, part in ipairs({ Readable(description) or "", Readable(goal) or "" }) do
                        if ns.HasWords(part) then table.insert(parts, part) end
                    end
                end
                local objectives = Readable(ObjectivesText(id))
                if ns.HasWords(objectives) then table.insert(parts, objectives) end
                if #parts > 0 then q.text = table.concat(parts, " ") end
            end
        end
    end
end

-- Forever's "Camping 101: Skinning" and its kin name their profession.
-- `profession = false` in the shipped data means it was checked: none needed.
-- Cooking's never needs it: that one sends you to learn it.
local function TitleProfession(title, questID)
    local shipped = ns.RECORDED_QUESTS and ns.RECORDED_QUESTS[questID]
    if shipped and shipped.profession == false then return nil end
    local profession = type(title) == "string" and title:match("^Camping 101: (.+)$") or nil
    if profession == "Cooking" then return nil end
    return profession
end

local function RecordQuest(questID)
    if type(questID) ~= "number" or questID <= 0 then return false end

    local mapID = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
    local zone, zoneMapID = ZoneOfMap(mapID)
    local x, y = PlayerPosition(zoneMapID or mapID)

    local info = QuestLogInfo(questID)
    local title = (C_QuestLog and C_QuestLog.GetTitleForQuestID and C_QuestLog.GetTitleForQuestID(questID))
        or (info and info.title)
    title = Readable(title)

    local giver, text, fromItem, shared, offeredAfter
    if pendingGiverAt and Now() - pendingGiverAt <= GIVER_WINDOW then
        giver, text, fromItem = pendingGiver, pendingText, pendingFromItem or nil
        shared, offeredAfter = pendingShared, pendingAfter
    end
    pendingGiver, pendingGiverAt, pendingText, pendingFromItem = nil, nil, nil, nil
    pendingShared, pendingAfter = nil, nil
    if shared then return false end
    local dungeon = IsDungeonQuest(questID)

    lastRecorded = questID
    local annotations = ZoneLevelGuideDB.quests[questID] or {}
    -- A suggestion waits for a yes in the chain menu; a no (false) sticks.
    local afterGuess, afterGuessTitle = annotations.afterGuess, annotations.afterGuessTitle
    if offeredAfter and afterGuess ~= false and not annotations.after then
        afterGuess, afterGuessTitle = offeredAfter.id, offeredAfter.title
    end
    ZoneLevelGuideDB.quests[questID] = {
        after = annotations.after,
        afterTitle = annotations.afterTitle,
        afterGuess = afterGuess,
        afterGuessTitle = afterGuessTitle,
        needs = annotations.needs,
        needsQuest = annotations.needsQuest,
        needsQuestTitle = annotations.needsQuestTitle,
        instead = annotations.instead,
        during = annotations.during,
        leadsTo = annotations.leadsTo,
        class = annotations.class,
        profession = annotations.profession or TitleProfession(title, questID),
        title = title,
        level = info and (info.difficultyLevel or info.level),
        group = info and info.suggestedGroup and info.suggestedGroup > 0 or nil,
        dungeon = dungeon,
        text = dungeon and (text or ObjectivesText(questID)) or nil,
        zone = zone,
        mapID = zoneMapID or mapID,
        x = x,
        y = y,
        giver = giver,
        fromItem = fromItem,
        side = PlayerSide(),
        taken = Stamp(),
    }
    QuestsChanged()
    return true
end

-- Where the item a quest needs lies: Books.lua's places for a book handed
-- straight in, or for an item that starts a quest, by its title, else
-- Questie's places for that item, else the quest's own item* fields.
local function ItemSpots(q)
    local spots = q.handIn and ns.BOOKS and q.title and ns.BOOKS[q.title]
    if spots then return spots end
    spots = q.fromItem and ns.QUEST_ITEMS and q.title and ns.QUEST_ITEMS[q.title]
    if spots then return spots end
    if q.itemSpots then return q.itemSpots end
    if q.itemZone and q.itemMapID and q.itemX and q.itemY then
        return { { zone = q.itemZone, mapID = q.itemMapID, x = q.itemX, y = q.itemY } }
    end
    return nil
end

-- Who takes a book on each side, for a book whose quest is not recorded yet.
local LIBRARIANS = {
    A = { giver = "Garion Wendell", zone = "Stormwind City", mapID = 1453, x = 49, y = 86.5 },
    H = { giver = "Owen Thadd", zone = "Undercity", mapID = 1458, x = 73.4, y = 33 },
}

local function SpotsIn(q, zoneName)
    local here, wanted = {}, NormalName(zoneName)
    for _, spot in ipairs(ItemSpots(q) or {}) do
        if NormalName(spot.zone) == wanted then table.insert(here, spot) end
    end
    return here
end

-- Classic's quests first, then the harvested ones, then this session's on
-- top, keyed by quest ID. A harvested quest replaces Classic's whole: it is
-- what Forever showed. This session's go on top field by field: a session
-- entry may hold nothing but a note typed in with /zlg needs, and that must
-- not wipe out where the quest is picked up.
--
-- Built once and kept, with the quests grouped by zone, until QuestsChanged.
local function AllQuests()
    if allQuests then return allQuests end
    local all = {}
    for id, q in pairs(ns.CLASSIC_QUESTS or {}) do all[id] = q end
    -- A quest both sides take, each somewhere else: yours is the place shown.
    local prefix = ({ A = "alliance", H = "horde" })[PlayerSide() or ""]
    for id, q in pairs(ns.RECORDED_QUESTS or {}) do
        -- Only notes (patrols, needs, the other side's place...) for a quest
        -- not recorded yet: on top of Classic's.
        if not q.zone and all[id] then
            local noted = {}
            for k, v in pairs(all[id]) do noted[k] = v end
            for k, v in pairs(q) do noted[k] = v end
            q = noted
        end
        if prefix and q[prefix .. "Zone"] then
            local yours = {}
            for k, v in pairs(q) do yours[k] = v end
            for _, field in ipairs({ "zone", "mapID", "x", "y", "giver" }) do
                yours[field] = q[prefix .. field:sub(1, 1):upper() .. field:sub(2)]
            end
            q = yours
        end
        -- Each side reaches it through its own quest.
        if prefix and q[prefix .. "After"] then
            local yours = {}
            for k, v in pairs(q) do yours[k] = v end
            yours.after, yours.afterTitle = q[prefix .. "After"], q[prefix .. "AfterTitle"]
            q = yours
        end
        -- Taken in a zone your side does not see: listed where it is done.
        if prefix and q[prefix .. "ListZone"] then
            local yours = {}
            for k, v in pairs(q) do yours[k] = v end
            yours.listZone = q[prefix .. "ListZone"]
            q = yours
        end
        all[id] = q
    end
    for id, q in pairs(ZoneLevelGuideDB.quests or {}) do
        local merged = {}
        for k, v in pairs(all[id] or {}) do merged[k] = v end
        for k, v in pairs(q) do merged[k] = v end
        -- Recorded on the continent map before ZoneOfMap looked past it:
        -- the file's place is better.
        if all[id] and all[id].zone and IsContinent(q.mapID) then
            merged.zone, merged.mapID, merged.x, merged.y = all[id].zone, all[id].mapID, all[id].x, all[id].y
        end
        -- Taken in play, not just noted: Forever has shown it.
        if q.zone then merged.classic = nil end
        if (all[id] or {}).profession == false then merged.profession = nil end
        -- Tagged as a dungeon quest by the game, but done outside.
        if (all[id] or {}).dungeon == false then merged.dungeon = nil end
        -- A chain noted in play, after a quest the file calls a breadcrumb to this one.
        local before = q.after and all[q.after]
        if before and before.leadsTo == id then merged.after, merged.afterTitle = nil, nil end
        all[id] = merged
    end
    -- A book no quest of your side hands in yet still shows, as handed in to
    -- your side's librarian, and the other side's quest for it does not.
    -- The real quest takes its place once it is recorded.
    local mine = PlayerSide()
    local librarian = mine and LIBRARIANS[mine]
    if librarian and ns.BOOKS then
        local have = {}
        for _, q in pairs(all) do
            if q.handIn and q.title and (not q.side or q.side == mine) then have[q.title] = true end
        end
        for title in pairs(ns.BOOKS) do
            if not have[title] then
                all["book:" .. title] = { title = title, handIn = true, side = mine, giver = librarian.giver,
                    zone = librarian.zone, mapID = librarian.mapID, x = librarian.x, y = librarian.y,
                    needs = "The book of the same name", unrecorded = true }
            end
        end
        for id, q in pairs(all) do
            if q.handIn and q.side and q.side ~= mine and q.title and ns.BOOKS[q.title] then all[id] = nil end
        end
    end
    -- Who drops the item that starts a quest, or where it lies, by Questie:
    -- a recording only saw where you stood when it started the quest.
    for id, info in pairs(ns.QUESTIE_ITEMS or {}) do
        local q = all[id]
        if q and not (q.itemZone and q.itemMapID) then
            local withItem = {}
            for k, v in pairs(q) do withItem[k] = v end
            withItem.fromItem = true
            withItem.needs = q.needs or info.needs
            withItem.itemSpots = info.spots
            all[id] = withItem
        end
    end
    -- At the holiday's place this time, by the calendar. A recording keeps
    -- Questie's other places.
    for id, q in pairs(all) do
        local classic = (ns.CLASSIC_QUESTS or {})[id]
        local others = q.holidayAt or (classic and classic.holidayAt)
        if q.holiday and others and q.zone then
            local places = { { zone = q.zone, mapID = q.mapID, x = q.x, y = q.y } }
            local listed = { [q.zone] = true }
            local more = { others }
            if classic and classic.holidayAt and classic.holidayAt ~= others then table.insert(more, classic.holidayAt) end
            if classic and classic.zone then table.insert(more, { classic }) end
            for _, list in ipairs(more) do
                for _, place in ipairs(list) do
                    if place.zone and not listed[place.zone] then
                        listed[place.zone] = true
                        table.insert(places, { zone = place.zone, mapID = place.mapID, x = place.x, y = place.y })
                    end
                end
            end
            local place = Holiday.Place(q.holiday, places)
            if place and place.zone ~= q.zone then
                local moved = {}
                for k, v in pairs(q) do moved[k] = v end
                moved.zone, moved.mapID, moved.x, moved.y, moved.listZone = place.zone, place.mapID, place.x, place.y, nil
                all[id] = moved
            end
        end
    end
    -- A book is listed where it lies, in each zone it lies in, not where it
    -- is handed in.
    local byZone = {}
    local function add(zone, id, q)
        local key = NormalName(zone)
        byZone[key] = byZone[key] or {}
        byZone[key][id] = q
    end
    for id, q in pairs(all) do
        local spots = ItemSpots(q)
        if spots then
            for _, spot in ipairs(spots) do add(spot.zone, id, q) end
        elseif q.listZone or q.zone then
            add(q.listZone or q.zone, id, q)
        end
        -- Also given somewhere else: listed in each of those zones too, with
        -- that place, and the row there names the others. One quest id, so
        -- taking it anywhere takes it everywhere.
        if q.also and not spots then
            local listed = { [NormalName(q.listZone or q.zone or "")] = true }
            local main = { zone = q.zone, mapID = q.mapID, x = q.x, y = q.y, giver = q.giver }
            for i, place in ipairs(q.also) do
                local key = NormalName(place.zone or "")
                if not listed[key] then
                    listed[key] = true
                    local there = {}
                    for k, v in pairs(q) do there[k] = v end
                    there.zone, there.mapID, there.x, there.y, there.giver = place.zone, place.mapID, place.x, place.y, place.giver
                    there.listZone = nil
                    there.also = { main }
                    for j, other in ipairs(q.also) do
                        if j ~= i then table.insert(there.also, other) end
                    end
                    add(place.zone, id, there)
                end
            end
        end
        -- A holiday's quests are also gathered under the holiday's name, a
        -- class quest under the class's, and a profession quest under the
        -- profession's (the secondary ones together).
        if q.holiday then add(q.holiday, id, q) end
        for _, class in ipairs(Class.Groups(q)) do add(Class.NAME[class] or class, id, q) end
        if type(q.profession) == "string" then add(Skills.Group(q.profession), id, q) end
    end
    local followers = {}
    for id, q in pairs(all) do
        if type(q.after) == "number" then
            followers[q.after] = followers[q.after] or {}
            table.insert(followers[q.after], id)
        end
    end
    allQuests, questsByZone, questFollowers = all, byZone, followers
    return all
end

local function ZoneQuests(zoneName)
    AllQuests()
    return questsByZone[NormalName(zoneName)] or {}
end

-- ------------------------------------------------------------
-- Colours
--
-- A quest is coloured the way the quest log colours it, bucket for bucket. A
-- zone is coloured by where you stand in its range: near the bottom it is
-- still hard going, in the middle it is right, near the top it is easy.
-- ------------------------------------------------------------

local FALLBACK_COLORS = {
    impossible    = { r = 1,    g = 0.1,  b = 0.1 },
    verydifficult = { r = 1,    g = 0.5,  b = 0.25 },
    difficult     = { r = 1,    g = 1,    b = 0 },
    standard      = { r = 0.25, g = 0.75, b = 0.25 },
    trivial       = { r = 0.5,  g = 0.5,  b = 0.5 },
}

local function GreenRange()
    local ok, range = pcall(GetQuestGreenRange, "player")
    if ok and type(range) == "number" and range > 0 then return range end
    return 5
end

local function QuestBucket(level, playerLevel)
    local diff = level - playerLevel
    if diff >= 5 then return "impossible" end
    if diff >= 3 then return "verydifficult" end
    if diff >= -2 then return "difficult" end
    if -diff <= GreenRange() then return "standard" end
    return "trivial"
end

local function ZoneBucket(zone, playerLevel)
    if playerLevel < zone.minLevel then return "impossible" end
    if playerLevel > zone.maxLevel then return "trivial" end
    local span = math.max(1, zone.maxLevel - zone.minLevel)
    local share = (playerLevel - zone.minLevel) / span
    if share < 0.25 then return "verydifficult" end
    if share < 0.75 then return "difficult" end
    return "standard"
end

local function BucketColor(bucket)
    if Styled() then return RGB(Style().difficulty[bucket]) end
    local color = (QuestDifficultyColors and QuestDifficultyColors[bucket]) or FALLBACK_COLORS[bucket]
    return color.r, color.g, color.b
end

-- ------------------------------------------------------------
-- Quests
-- ------------------------------------------------------------

-- The "Low Level Quests" box in the minimap's tracking menu. Nil when the
-- client does not say, and then nothing is hidden by it. The modern client
-- returns a table, older ones the fields one by one.
local function TracksLowLevelQuests()
    local wanted = MINIMAP_TRACKING_TRIVIAL_QUESTS
    if not (wanted and C_Minimap and C_Minimap.GetNumTrackingTypes and C_Minimap.GetTrackingInfo) then
        return nil
    end
    local ok, count = pcall(C_Minimap.GetNumTrackingTypes)
    if not ok or type(count) ~= "number" then return nil end
    for i = 1, count do
        local got, info, _, active = pcall(C_Minimap.GetTrackingInfo, i)
        if got then
            local name = info
            if type(info) == "table" then name, active = info.name, info.active end
            if name == wanted then return active and true or false end
        end
    end
    return nil
end

local function QuestStatus(questID, depth)
    if C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then
        local ok, done = pcall(C_QuestLog.IsQuestFlaggedCompleted, questID)
        if ok and done then return "done" end
    end
    if C_QuestLog and C_QuestLog.IsOnQuest then
        local ok, active = pcall(C_QuestLog.IsOnQuest, questID)
        if ok and active then return "active" end
    end
    -- Forever does not flag every quest it hands in (Call of Earth's second
    -- and third steps on Zephras Isle): one seen handed in is done, and so is
    -- one whose next step has been taken.
    depth = depth or 0
    if depth < 20 then
        local q = AllQuests()[questID]
        if (ZoneLevelGuideDB.handedIn or {})[questID] and not (q and q.repeatable) then return "done" end
        for _, nextID in ipairs(questFollowers[questID] or {}) do
            if QuestStatus(nextID, depth + 1) ~= "open" then return "done" end
        end
    end
    return "open"
end

-- One table rather than more locals: the main chunk may hold no more than 200.
local Chains = {}

-- Done for certain: seen handed in, or its next step taken (recorded, or
-- by Questie).
function Chains.SurelyDone(id)
    if (ZoneLevelGuideDB.handedIn or {})[id] then return true end
    local questieNext = ns.QUESTIE_NEXT and ns.QUESTIE_NEXT[id]
    if questieNext and QuestStatus(questieNext) ~= "open" then return true end
    AllQuests()
    for _, nextID in ipairs(questFollowers[id] or {}) do
        if QuestStatus(nextID) ~= "open" then return true end
    end
    return false
end

-- Forever flags all of Questie's either-or quests completed once one is
-- (Call of Earth 1516 and 1519 after Zephras Isle's 92466): the one surely
-- done is the one done, and this is the quest it was done instead of.
function Chains.DoneElsewhere(id)
    if Chains.SurelyDone(id) then return nil end
    for _, other in ipairs(ns.QUESTIE_EXCLUSIVE and ns.QUESTIE_EXCLUSIVE[id] or {}) do
        if Chains.SurelyDone(other) then return other end
    end
    return nil
end

-- `instead` is one quest or a list of them, when only one of several can be done.
function Chains.Insteads(q)
    if type(q.instead) == "number" then return { q.instead } end
    return type(q.instead) == "table" and q.instead or {}
end

function Chains.Done(id)
    return QuestStatus(id) == "done" and not Chains.DoneElsewhere(id)
end

-- `needsQuest` is one quest or a list of them, each a hand-in that is needed.
function Chains.NeedsQuests(q)
    if type(q.needsQuest) == "number" then return { q.needsQuest } end
    return type(q.needsQuest) == "table" and q.needsQuest or {}
end

function Chains.NeedsQuestTitle(q, i)
    if type(q.needsQuestTitle) == "table" then return q.needsQuestTitle[i] end
    return i == 1 and type(q.needsQuestTitle) == "string" and q.needsQuestTitle or nil
end

-- Every quest recorded in play as needed first, or nil when nothing was
-- (false counts as recorded: nothing is needed). A menu answer names one
-- quest, so when it is one of Questie's `all`, the rest of those come along.
function Chains.Recorded(q, id)
    if q.after == nil and q.needsQuest == nil then return nil end
    local out, has = {}, {}
    local function put(other)
        if other and not has[other] then has[other] = true; table.insert(out, other) end
    end
    put(q.after or nil)
    for _, other in ipairs(Chains.NeedsQuests(q)) do put(other) end
    local need = ns.QUESTIE_NEEDS and ns.QUESTIE_NEEDS[id]
    local named = false
    for _, other in ipairs(need and need.all or {}) do named = named or has[other] end
    if named then
        for _, other in ipairs(need.all) do put(other) end
    end
    return out
end

-- The quest done in this one's place, when only one of them can be: the
-- recorded `instead` or Questie's disabled-by once done, or one Questie
-- calls exclusive once taken. A step whose every way in was closed like
-- that is closed with it, as Durotar's second Call of Earth is once Zephras
-- Isle's first is done. Nil while this one is still open to you.
function Chains.Instead(q, id, depth)
    local status = QuestStatus(id)
    local elsewhere = status == "done" and Chains.DoneElsewhere(id)
    if elsewhere then return elsewhere end
    if status ~= "done" then
        for _, other in ipairs(Chains.Insteads(q)) do
            if QuestStatus(other) == "done" then return other end
        end
    end
    if status ~= "open" then return nil end
    local by = ns.QUESTIE_DISABLED_BY and ns.QUESTIE_DISABLED_BY[id]
    if by and QuestStatus(by) == "done" then return by end
    for _, other in ipairs(ns.QUESTIE_EXCLUSIVE and ns.QUESTIE_EXCLUSIVE[id] or {}) do
        if QuestStatus(other) ~= "open" then return other end
    end
    depth = depth or 0
    if depth >= 10 then return nil end
    local function closed(other)
        local otherQ = AllQuests()[other]
        if other == id or not otherQ then return nil end
        return Chains.Instead(otherQ, other, depth + 1)
    end
    -- What was recorded in play wins over Questie's data, as in UnmetNeed.
    local recorded = Chains.Recorded(q, id)
    if recorded then
        for _, other in ipairs(recorded) do
            local instead = closed(other)
            if instead then return instead end
        end
        return nil
    end
    local need = ns.QUESTIE_NEEDS and ns.QUESTIE_NEEDS[id]
    if not need then return nil end
    for _, other in ipairs(need.all or {}) do
        local instead = closed(other)
        if instead then return instead end
    end
    local first, open
    for _, other in ipairs(need.any or {}) do
        if other ~= id then
            local instead = closed(other)
            first = first or instead
            if not instead then open = true end
        end
    end
    if first and not open then return first end
    return nil
end

-- A breadcrumb is no longer offered once you have the quest it leads to,
-- or once that one is closed by the other of an either-or (Gakin's Summons
-- after Ironforge's The Slaughtered Lamb). "taken", the closing quest, or nil.
function Chains.BreadcrumbSpent(q, id)
    if q.leadsTo == nil or QuestStatus(id) ~= "open" then return nil end
    if QuestStatus(q.leadsTo) ~= "open" then return "taken" end
    local target = AllQuests()[q.leadsTo]
    return target and Chains.Instead(target, q.leadsTo) or nil
end

-- The quests in `during`, one or a list in the order they come, and whether
-- one of them is in your log; true when there is no such condition.
function Chains.Durings(q)
    return type(q.during) == "table" and q.during or { q.during }
end

function Chains.DuringNow(q)
    if q.during == nil then return true end
    for _, id in ipairs(Chains.Durings(q)) do
        if QuestStatus(id) == "active" then return true end
    end
    return false
end

-- Never to be taken again: the other of an either-or is done, the quest it
-- can only be done during is, or a breadcrumb's target is taken. The "hide
-- handed in" filter counts it as done.
local function ClosedForGood(q, id)
    if Chains.Instead(q, id) then return true end
    if Chains.BreadcrumbSpent(q, id) then return true end
    local durings = Chains.Durings(q)
    return #durings > 0 and not Chains.DuringNow(q) and QuestStatus(durings[#durings]) == "done"
end

-- A book: handed straight in, and not again and again. It is found somewhere
-- else, so its level says nothing about the zone it is handed in to. A
-- holiday's present or a step in a chain can be handed in the same way, but
-- is no book.
local function IsBook(q)
    return q.handIn == true and not q.repeatable and not q.holiday and not q.after and not q.needsQuest
end

function Chains.IsEditor()
    return ns.EDITOR == true
end

-- Chain help shows every quest, so its chains can be found.
function Chains.Helps()
    return Chains.IsEditor() or ZoneLevelGuideDB.chainHelp == true
end

-- The quest that still has to be done (or, for `during`, taken) before this
-- one is offered, or nil. What was recorded in play wins over Questie's
-- data, even a recorded "no chain" (false).
function Chains.UnmetNeed(q, id)
    local recorded = Chains.Recorded(q, id)
    if recorded then
        for _, other in ipairs(recorded) do
            if not Chains.Done(other) then return other end
        end
        return nil
    end
    if q.during ~= nil and Chains.DuringNow(q) then return nil end
    local need = ns.QUESTIE_NEEDS and ns.QUESTIE_NEEDS[id]
    if not need then return nil end
    if need.any then
        local done = false
        for _, other in ipairs(need.any) do
            if Chains.Done(other) then done = true; break end
        end
        if not done then return need.any[1] end
    end
    for _, other in ipairs(need.all or {}) do
        if not Chains.Done(other) then return other end
    end
    if need.during and QuestStatus(need.during) ~= "active" then return need.during end
    return nil
end

-- The recorded quests for a zone, lowest level first, minus the ones the
-- filters hide, and how many were hidden. Grey quests follow the minimap's
-- "Low Level Quests" box, as they do on the map, except one in your log and
-- a holiday's: those are only there for a few weeks.
local function QuestsIn(zoneName, window, level)
    local mine = PlayerSide()
    local playerLevel = level or (UnitLevel and UnitLevel("player")) or 1
    local hideLow = TracksLowLevelQuests() == false
    local out, hidden = {}, 0
    for id, q in pairs(ZoneQuests(zoneName)) do
        -- A window (a city's row) leaves out quests far from your level, a
        -- class quest waits until you can take it, and another class's quests
        -- are never yours to take. None is hidden by a filter; they are just
        -- not what the row is about.
        -- A book's level is the librarian's quest, not where the book lies.
        local questLevel = not (q.legacy or Holiday.NoLevel(q) or IsBook(q)) and q.level or nil
        local inWindow = not window or Holiday.NoLevel(q)
            or (questLevel == nil and window[1] <= 0)
            or (questLevel and questLevel >= window[1] and questLevel <= window[2])
        inWindow = inWindow and not (Class.Ahead(q, playerLevel, id) and QuestStatus(id) ~= "active")
        if inWindow and Class.ForYou(q) and ForYourRace(q) and ReachedLegacy(q) and Holiday.Shown(q, id) then
            local otherSide = q.side and mine and q.side ~= mine
            -- One in your log is yours, whatever side recorded it.
            if otherSide and ZoneLevelGuideDB.hideOtherSide and QuestStatus(id) ~= "active" then
                hidden = hidden + 1
            elseif ZoneLevelGuideDB.hideDone and (QuestStatus(id) == "done" or ClosedForGood(q, id)) then
                hidden = hidden + 1
            elseif ZoneLevelGuideDB.hideProfession and Skills.Lacks(q) and QuestStatus(id) ~= "active" then
                -- One in your log stays: you took it, so it is yours to do.
                hidden = hidden + 1
            elseif zoneName == Skills.SECONDARY_GROUP and Skills.Lacks(q) then
                -- Not one of your secondary skills: not what the group is about.
            elseif QuestStatus(id) ~= "active"
                and (Skills.Gap(q, id) > Skills.REACH or (ZoneLevelGuideDB.hideAboveSkill and Skills.Gap(q, id) > 0)) then
                hidden = hidden + 1
            elseif (ZoneLevelGuideDB.hideChainSteps or not Chains.Helps())
                and QuestStatus(id) == "open" and Chains.UnmetNeed(q, id) then
                hidden = hidden + 1
            elseif hideLow and q.level and not q.holiday and QuestBucket(q.level, playerLevel) == "trivial"
                and QuestStatus(id) ~= "active" then
                hidden = hidden + 1
            else
                local entry = { id = id }
                for k, v in pairs(q) do entry[k] = v end
                entry.here = ItemSpots(q) and SpotsIn(q, zoneName) or nil
                table.insert(out, entry)
            end
        end
    end
    table.sort(out, function(a, b)
        -- A book goes last, level or not: it has none to sort by, nor does
        -- a quest with no level.
        local aBook, bBook = IsBook(a), IsBook(b)
        if aBook ~= bBook then return bBook end
        local al, bl = a.level or math.huge, b.level or math.huge
        if al ~= bl then return al < bl end
        return (a.title or "") < (b.title or "")
    end)
    return out, hidden
end


-- ------------------------------------------------------------
-- UI
-- ------------------------------------------------------------

local frame = CreateFrame("Frame", "ZoneLevelGuideFrame", UIParent)
frame:SetSize(260, 320)
frame:SetPoint("CENTER")
frame:SetMovable(true)
frame:SetResizable(true)
frame:SetFrameStrata("MEDIUM")
-- Above the invisible model scenes of Blizzard's widget containers (level 121
-- seen), which take the clicks over the rows. Set before the children are
-- made, so they are built on top of it. The client has been seen putting the
-- panel back at level 1, so the level is fixed and set again when it shows.
-- (300 written out: the main chunk may hold no more than 200 locals.)
frame:SetFrameLevel(300)
if frame.SetFixedFrameLevel then frame:SetFixedFrameLevel(true) end

-- With hideInRaid on, the panel moves under a hidden holder while you are in
-- a raid group, and back to UIParent when you leave it. Its own shown state
-- is left alone. On ns rather than locals: the main chunk is near 200.
ns.RaidHide = { holder = CreateFrame("Frame", nil, UIParent), events = CreateFrame("Frame") }
ns.RaidHide.holder:Hide()

function ns.RaidHide.Active()
    return ZoneLevelGuideDB and ZoneLevelGuideDB.hideInRaid and IsInRaid and IsInRaid() and true or false
end

function ns.RaidHide.Apply()
    local parent = ns.RaidHide.Active() and ns.RaidHide.holder or UIParent
    if frame:GetParent() == parent then return end
    frame:SetParent(parent)
    frame:SetFrameStrata("MEDIUM")
end

ns.RaidHide.events:RegisterEvent("GROUP_ROSTER_UPDATE")
ns.RaidHide.events:RegisterEvent("PLAYER_ENTERING_WORLD")
ns.RaidHide.events:SetScript("OnEvent", function() ns.RaidHide.Apply() end)

frame:HookScript("OnShow", function(self)
    if self:GetFrameLevel() < 300 then self:SetFrameLevel(300) end
end)
frame:SetClampedToScreen(true)
if frame.SetResizeBounds then
    frame:SetResizeBounds(200, 160, 500, 700)
elseif frame.SetMinResize then
    frame:SetMinResize(200, 160)
    frame:SetMaxResize(500, 700)
end

local bg = frame:CreateTexture(nil, "BACKGROUND")
bg:SetAllPoints()

-- The title bar has a background of its own, so it can be more see-through
-- than the list: barAlpha, or as the list while that is not set.
bg:ClearAllPoints()
frame.barBg = frame:CreateTexture(nil, "BACKGROUND")

local function ApplyBackground()
    local db, r, g, b = ZoneLevelGuideDB or {}, 0, 0, 0
    if Styled() then r, g, b = RGB(Style().bg) end
    local scale, list = Style().bgScale or 1, db.bgAlpha or 0.75
    bg:SetColorTexture(r, g, b, list * scale)
    if db.collapsed then bg:Hide() else bg:Show() end
    -- A style that fills the bar with a colour of its own lets go of being
    -- solid once the bar's opacity is set.
    local fill = Style().bar
    frame.barBg:SetColorTexture(r, g, b, (fill and db.barAlpha) and 0 or (db.barAlpha or list) * scale)
    if fill and frame.barFill then
        local fr, fg, fb = RGB(fill)
        frame.barFill:SetColorTexture(fr, fg, fb, (db.barAlpha or 1) * scale)
    end
end

local border = frame:CreateTexture(nil, "BORDER")
border:SetPoint("TOPLEFT", -1, 1)
border:SetPoint("BOTTOMRIGHT", 1, -1)
border:SetColorTexture(1, 1, 1, 0.15)

local titleBar = CreateFrame("Frame", nil, frame)
titleBar:SetPoint("TOPLEFT")
titleBar:SetPoint("TOPRIGHT")
titleBar:SetHeight(24)
titleBar:EnableMouse(true)
titleBar:RegisterForDrag("LeftButton")
frame.barBg:SetAllPoints(titleBar)
bg:SetPoint("TOPLEFT", titleBar, "BOTTOMLEFT")
bg:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT")

local title = TrackFont(titleBar:CreateFontString(nil, "OVERLAY", "GameFontNormal"), "heading")
title:SetPoint("LEFT", 8, 0)
title:SetText("Zone Level Guide")

-- How many quests are in the log, and how many it holds.
function ns.QuestLogCount()
    if not (C_QuestLog and C_QuestLog.GetNumQuestLogEntries) then return nil end
    local ok, entries, quests = pcall(C_QuestLog.GetNumQuestLogEntries)
    if not ok then return nil end
    if type(quests) ~= "number" or IsSecret(quests) then
        if type(entries) ~= "number" or IsSecret(entries) or not C_QuestLog.GetInfo then return nil end
        quests = 0
        for index = 1, entries do
            local gotInfo, info = pcall(C_QuestLog.GetInfo, index)
            if gotInfo and info and not info.isHeader and not info.isHidden then quests = quests + 1 end
        end
    end
    local max
    if C_QuestLog.GetMaxNumQuestsCanAccept then
        local gotMax, n = pcall(C_QuestLog.GetMaxNumQuestsCanAccept)
        if gotMax and type(n) == "number" and not IsSecret(n) and n > 0 then max = n end
    end
    return quests, max or 40
end

-- Right-aligned in the title bar, left of the fold button.
function ns.UpdateTitle()
    local count = ns.questCount
    if not count then return end
    local quests, max = ns.QuestLogCount()
    if not quests or (ZoneLevelGuideDB and ZoneLevelGuideDB.questCount == false) then
        count:SetText("")
    elseif quests >= max then
        count:SetText(("|cffff5050%d/%d|r"):format(quests, max))
    else
        count:SetText(("%d/%d"):format(quests, max))
    end
end

-- On the title bar, or the bar (same level, there to be dragged) takes the click.
local closeBtn = CreateFrame("Button", nil, titleBar, "UIPanelCloseButton")
closeBtn:SetPoint("TOPRIGHT", -2, -2)

local rangeLabel = TrackFont(frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"))
rangeLabel:SetPoint("TOPLEFT", titleBar, "BOTTOMLEFT", 8, -6)

local plusBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
plusBtn:SetSize(20, 20)
plusBtn:SetText("+")
plusBtn:SetPoint("TOPRIGHT", titleBar, "BOTTOMRIGHT", -8, -4)

local minusBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
minusBtn:SetSize(20, 20)
minusBtn:SetText("-")
minusBtn:SetPoint("RIGHT", plusBtn, "LEFT", -2, 0)

rangeLabel:SetPoint("TOPRIGHT", minusBtn, "TOPLEFT", -6, 0)
rangeLabel:SetJustifyH("LEFT")

local scrollFrame = CreateFrame("ScrollFrame", "ZoneLevelGuideScrollFrame", frame, "UIPanelScrollFrameTemplate")
scrollFrame:SetPoint("TOPLEFT", 8, -50)
scrollFrame:SetPoint("BOTTOMRIGHT", -28, 20)
scrollFrame.scrollBarHideable = true

local content = CreateFrame("Frame", nil, scrollFrame)
content:SetSize(1, 1)
scrollFrame:SetScrollChild(content)

local resizeGrip = CreateFrame("Button", nil, frame)
resizeGrip:SetSize(16, 16)
resizeGrip:SetPoint("BOTTOMRIGHT", -2, 2)
resizeGrip:EnableMouse(true)
resizeGrip.tex = resizeGrip:CreateTexture(nil, "OVERLAY")
resizeGrip.tex:SetAllPoints()
resizeGrip.tex:SetTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")

-- The styled looks' own chrome, built once and shown or hidden by ApplyStyle.
local edges = MakeEdges(frame, 0)
local outline = MakeEdges(frame, 3)

local barFill = titleBar:CreateTexture(nil, "BACKGROUND")
barFill:SetAllPoints()
frame.barFill = barFill

local accentLine = titleBar:CreateTexture(nil, "ARTWORK")
accentLine:SetPoint("TOPLEFT")
accentLine:SetPoint("TOPRIGHT")
accentLine:SetHeight(2)

local divider = frame:CreateTexture(nil, "ARTWORK")
divider:SetPoint("TOPLEFT", titleBar, "BOTTOMLEFT", 10, 0)
divider:SetPoint("TOPRIGHT", titleBar, "BOTTOMRIGHT", -10, 0)
divider:SetHeight(1)

local plainClose = PlainButton(titleBar, "\195\151", 18, 18)
plainClose:SetPoint("TOPRIGHT", -4, -3)

-- ------------------------------------------------------------
-- Search
--
-- A box under the level row. While it holds two letters or more, the list
-- shows every quest whose title, giver, zone, profession, class, holiday or
-- needed item matches, from every zone, instead
-- of the zones. A quest you cannot take for your level yet, too high or
-- grey, is shown faded; one whose chain you have not reached says what
-- comes first. Kept on the frame: the main chunk is at Lua's 200-local limit.
-- ------------------------------------------------------------

frame.Search = { LIMIT = 60, FADED = 0.5, under = { gathered = true, search = true } }
do
    local box = CreateFrame("EditBox", "ZoneLevelGuideSearchBox", frame)
    box:SetAutoFocus(false)
    box:SetHeight(18)
    box:SetFontObject(GameFontHighlightSmall)
    TrackFont(box)
    box:SetTextInsets(6, 20, 0, 0)
    box.fill = box:CreateTexture(nil, "BACKGROUND")
    box.fill:SetAllPoints()
    box.edges = MakeEdges(box, 0)
    box.hint = TrackFont(box:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall"))
    box.hint:SetPoint("LEFT", 6, 0)
    box.hint:SetText("Quest, giver or zone...")
    box.clear = PlainButton(box, "\195\151", 16, 16)
    box.clear:SetPoint("RIGHT", -1, 0)
    box.clear:Hide()
    frame.Search.box = box

    local function sync(self)
        local empty = (self:GetText() or "") == ""
        self.hint:SetShown(empty and not (self.HasFocus and self:HasFocus()) and true or false)
        self.clear:SetShown(not empty)
    end
    box:SetScript("OnTextChanged", function(self)
        sync(self)
        if ns.RefreshList then ns.RefreshList() end
    end)
    box:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:SetText("Search every quest", 1, 1, 1)
        GameTooltip:AddLine("By title, giver, zone, profession, class, holiday or the item it needs.", 0.8, 0.8, 0.8, true)
        GameTooltip:AddLine("For example: Call of Water, Brine, Stonetalon, Leatherworking, Shaman.", 0.6, 0.8, 1, true)
        GameTooltip:AddLine("Too high or grey for you: faded. Escape empties the box.", 0.6, 0.6, 0.6, true)
        GameTooltip:Show()
    end)
    box:SetScript("OnLeave", function() GameTooltip:Hide() end)
    box:SetScript("OnEditFocusGained", sync)
    box:SetScript("OnEditFocusLost", sync)
    box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    -- Escape empties the box and gives the keyboard back.
    box:SetScript("OnEscapePressed", function(self)
        self:SetText("")
        self:ClearFocus()
    end)
    box.clear:SetScript("OnClick", function()
        box:SetText("")
        box:ClearFocus()
    end)
end

function frame.Search.Paint()
    local box, style = frame.Search.box, Style()
    if Styled() then
        box.fill:SetColorTexture(RGB(style.buttonBg))
        PaintEdges(box.edges, style.buttonEdge)
        box:SetTextColor(RGB(style.text))
        box.hint:SetTextColor(RGB(style.faint))
    else
        box.fill:SetColorTexture(0, 0, 0, 0.5)
        PaintEdges(box.edges, "4d4d4d")
        box:SetTextColor(1, 1, 1)
        box.hint:SetTextColor(0.5, 0.5, 0.5)
    end
    PaintButton(box.clear, true)
end

-- The lower-cased text, or nil while it is too short to search for.
function frame.Search.Query()
    local text = (frame.Search.box:GetText() or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if #text < 2 then return nil end
    return text:lower()
end

-- Everything a quest can be found by, lower-cased, one field per line.
function frame.Search.Text(q, id)
    local strings = {}
    local function add(text)
        if type(text) == "string" then table.insert(strings, text) end
    end
    add(q.title); add(q.giver); add(q.zone); add(q.listZone); add(q.holiday); add(q.profession); add(q.needs)
    for _, place in ipairs(q.also or {}) do
        add(place.zone); add(place.giver)
    end
    for class in (q.class or ""):gmatch("%S+") do add(Class.NAME[class] or class) end
    local item = ns.QUESTIE_ITEMS and ns.QUESTIE_ITEMS[id]
    if item then add(item.needs) end
    return table.concat(strings, "\n"):lower()
end

-- List entries for RefreshList: what you can take now first, then by level.
function frame.Search.Entries(query, level)
    local range = ZoneLevelGuideDB.range or DEFAULT_RANGE
    local mine = PlayerSide()
    local found = {}
    for id, q in pairs(AllQuests()) do
        local hit = frame.Search.Text(q, id):find(query, 1, true)
        local otherSide = q.side and mine and q.side ~= mine
        if hit and Class.ForYou(q) and ForYourRace(q) and ReachedLegacy(q) and Holiday.Shown(q, id)
            and not (otherSide and ZoneLevelGuideDB.hideOtherSide and QuestStatus(id) ~= "active")
            and not (ZoneLevelGuideDB.hideDone and (QuestStatus(id) == "done" or ClosedForGood(q, id))) then
            local entry = { id = id }
            for k, v in pairs(q) do entry[k] = v end
            local faded = q.level and not Holiday.NoLevel(q)
                and (q.level > level + QUEST_WINDOW + range or QuestBucket(q.level, level) == "trivial")
            table.insert(found, { quest = entry, under = frame.Search.under, faded = faded and true or false })
        end
    end
    table.sort(found, function(a, b)
        if a.faded ~= b.faded then return b.faded end
        local al, bl = a.quest.level or math.huge, b.quest.level or math.huge
        if al ~= bl then return al < bl end
        return (a.quest.title or "") < (b.quest.title or "")
    end)
    for i = #found, frame.Search.LIMIT + 1, -1 do found[i] = nil end
    return found
end

-- The -/+ that folds the panel up to its title bar; see the Collapse section.
-- On the frame rather than a local: the main chunks are at Lua's 200-local limit.
frame.Collapse = { hidden = {} }
frame.Collapse.button = PlainButton(titleBar, "-", 18, 18)
frame.collapseButton = frame.Collapse.button
ns.questCount = TrackFont(titleBar:CreateFontString(nil, "OVERLAY", "GameFontNormal"), "heading")

function frame.Collapse.Paint()
    local b = frame.Collapse.button
    b:ClearAllPoints()
    if Styled() then
        b:SetPoint("RIGHT", plainClose, "LEFT", -2, 0)
        PaintButton(b, true)
    else
        b:SetPoint("RIGHT", closeBtn, "LEFT", 2, 0)
        b.fill:Hide()
        b.label:SetTextColor(1, 0.82, 0)
    end
    local folded = ZoneLevelGuideDB and ZoneLevelGuideDB.collapsed
    b.label:SetText(folded and "+" or (Styled() and "\226\136\146" or "-"))
    -- Centred on the title bar like the title, left of the buttons: the close
    -- button is 32 wide at -2 (18 at -4 when styled), the fold button 18.
    ns.questCount:ClearAllPoints()
    ns.questCount:SetPoint("RIGHT", titleBar, "RIGHT", Styled() and -48 or -56, 0)
end
local plainPlus = PlainButton(frame, "+", 20, 20)
plainPlus:SetPoint("TOPLEFT", plusBtn, "TOPLEFT")
local plainMinus = PlainButton(frame, "\226\136\146", 20, 20)
plainMinus:SetPoint("TOPLEFT", minusBtn, "TOPLEFT")

local function ShowIf(region, show)
    if show then region:Show() else region:Hide() end
end

local function ApplyStyle()
    local style = Style()
    local styled = Styled()
    ApplyBackground()

    ShowIf(border, not styled)
    PaintEdges(edges, style.edge)
    PaintEdges(outline, style.outline)
    ShowIf(barFill, style.bar ~= nil)
    ShowIf(accentLine, style.accentLine ~= nil)
    if style.accentLine then accentLine:SetColorTexture(RGB(style.accentLine)) end
    ShowIf(divider, style.divider ~= nil)
    if style.divider then divider:SetColorTexture(RGB(style.divider)) end

    if styled then
        title:SetTextColor(RGB(style.titleColor))
        ns.questCount:SetTextColor(RGB(style.titleColor))
        rangeLabel:SetTextColor(RGB(style.dim))
    else
        title:SetTextColor(1, 0.82, 0)
        ns.questCount:SetTextColor(1, 0.82, 0)
        rangeLabel:SetTextColor(1, 0.82, 0)
    end

    ShowIf(closeBtn, not styled)
    ShowIf(plusBtn, not styled)
    ShowIf(minusBtn, not styled)
    ShowIf(plainClose, styled)
    ShowIf(plainPlus, styled)
    ShowIf(plainMinus, styled)
    PaintButton(plainClose, true)
    PaintButton(plainPlus)
    PaintButton(plainMinus)
    frame.Search.Paint()
    frame.Collapse.Paint()
    frame.Collapse.HideBody()
end

-- ------------------------------------------------------------
-- Layout
-- ------------------------------------------------------------

local LIST_PAD = 2
local HEAD_GAP = 8
local BAR_INSET, PLAIN_INSET = 28, 10
local scrollBarShown = true

local function ListInset()
    return scrollBarShown and BAR_INSET or PLAIN_INSET
end

local function ListWidth()
    return math.max(1, (frame:GetWidth() or 220) - 8 - ListInset())
end

local function ShowScrollBar(show)
    if show == scrollBarShown then return false end
    scrollBarShown = show
    local bar = _G["ZoneLevelGuideScrollFrameScrollBar"]
    if bar then
        if show then bar:Show() else bar:Hide() end
    end
    if not show then scrollFrame:SetVerticalScroll(0) end
    scrollFrame:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -ListInset(), 20)
    return true
end

local function LayoutPanel()
    titleBar:SetHeight(math.max(24, StringHeight(title) + 8))
    local barHeight = titleBar:GetHeight()
    local labelBottom = barHeight + 6 + StringHeight(rangeLabel)
    local buttonBottom = barHeight + 4 + 20
    local searchTop = math.max(labelBottom, buttonBottom) + 6
    local box = frame.Search.box
    box:ClearAllPoints()
    box:SetPoint("TOPLEFT", frame, "TOPLEFT", 8, -searchTop)
    box:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -8, -searchTop)
    box:SetHeight(math.max(18, TextHeight() + 6))
    local listTop = searchTop + box:GetHeight() + HEAD_GAP
    scrollFrame:SetPoint("TOPLEFT", frame, "TOPLEFT", 8, -listTop)
end

-- Always against the screen: a docked panel's own anchor is relative to the
-- panel it hangs from, and RestoreFrame anchors to UIParent. Docking picks it
-- up again after login, since it then stands edge to edge.
-- Filled further down: the other characters' positions. One table rather
-- than eight locals, and on ns, since the main chunk is at Lua's limit of
-- 200 locals.
ns.Layouts = {}

local function SavePosition()
    local left, top = frame:GetLeft(), frame:GetTop()
    if not (left and top) then return end
    ZoneLevelGuideDB.point = { point = "TOPLEFT", relativePoint = "BOTTOMLEFT", x = left, y = top }
    ns.Layouts.Remember()
end

local function SaveSize()
    ZoneLevelGuideDB.size = { width = frame:GetWidth(), height = frame:GetHeight() }
    ns.Layouts.Remember()
end

local function RestoreFrame()
    local p = ZoneLevelGuideDB.point
    frame:ClearAllPoints()
    if p then
        frame:SetPoint(p.point, UIParent, p.relativePoint, p.x, p.y)
    else
        frame:SetPoint("CENTER")
    end
    local s = ZoneLevelGuideDB.size
    if s then frame:SetSize(s.width, s.height) end
    ShowIf(frame, ZoneLevelGuideDB.shown)
    frame.Collapse.Apply()
end

-- ------------------------------------------------------------
-- Positions from other characters
--
-- Each character's position and size is also kept in the account file, so
-- another character can take them over from the options page or with
-- /zlg position. Nothing is taken over unless you pick it.
-- ------------------------------------------------------------

function ns.Layouts.Say(text)
    print(PREFIX .. text)
end

-- Nil while the client has not told the realm, which it does not always do
-- at login: a key without it would be a second entry for the same character.
function ns.Layouts.CharacterKey()
    local name = UnitName and UnitName("player")
    if not name or name == "" or name == UNKNOWNOBJECT then return nil end
    local realm = GetRealmName and GetRealmName()
    return (realm and realm ~= "") and (name .. "-" .. realm) or nil
end

-- Forever gives every character a surname: "Tziera Rootmender".
function ns.Layouts.FullName()
    local name, surname
    if UnitNameUnmodified then name, surname = UnitNameUnmodified("player") end
    if type(name) ~= "string" or name == "" then name, surname = UnitName("player"), nil end
    if type(surname) == "string" and surname ~= "" then return name .. " " .. surname end
    return name
end

-- Moved or resized by hand: the position is this character's own again.
function ns.Layouts.Own()
    if ZoneLevelGuideDB then ZoneLevelGuideDB.layoutFrom = nil end
end

function ns.Layouts.Copy(t)
    if type(t) ~= "table" then return nil end
    local c = {}
    for k, v in pairs(t) do c[k] = v end
    return c
end

-- Versions before this one could save a character without its realm too.
function ns.Layouts.DropOld()
    local layouts = ZoneLevelGuideAccountDB and ZoneLevelGuideAccountDB.layouts
    if not layouts then return end
    local full = {}
    for key, layout in pairs(layouts) do
        if key:find("-", 1, true) and type(layout) == "table" then full[layout.name or key] = true end
    end
    local me = ns.Layouts.CharacterKey() and UnitName("player")
    for key, layout in pairs(layouts) do
        if not key:find("-", 1, true) and (key == me or (type(layout) == "table" and full[layout.name or key])) then
            layouts[key] = nil
        end
    end
end

function ns.Layouts.Remember()
    ns.Layouts.DropOld()
    local db = ZoneLevelGuideDB
    -- A position taken from someone else is theirs, not this character's.
    if not (db and db.point) or db.layoutFrom then return end
    local key = ns.Layouts.CharacterKey()
    if not key then return end
    ZoneLevelGuideAccountDB = ZoneLevelGuideAccountDB or {}
    ZoneLevelGuideAccountDB.layouts = ZoneLevelGuideAccountDB.layouts or {}
    ZoneLevelGuideAccountDB.layouts[key] = {
        name = ns.Layouts.FullName(), point = ns.Layouts.Copy(db.point), size = ns.Layouts.Copy(db.size),
        expandedHeight = db.expandedHeight,
    }
end

ns.Layouts.events = CreateFrame("Frame")
ns.Layouts.events:RegisterEvent("PLAYER_ENTERING_WORLD")
ns.Layouts.events:SetScript("OnEvent", function() ns.Layouts.Remember() end)

-- The other characters with a saved position, by name.
function ns.Layouts.Others()
    local out = {}
    local layouts = ZoneLevelGuideAccountDB and ZoneLevelGuideAccountDB.layouts or {}
    local me = ns.Layouts.CharacterKey()
    for key, layout in pairs(layouts) do
        if key ~= me and type(layout) == "table" and layout.point then
            out[#out + 1] = { key = key, name = layout.name or key }
        end
    end
    table.sort(out, function(a, b) return a.name:lower() < b.name:lower() end)
    return out
end

function ns.Layouts.Load(key)
    local layout = ZoneLevelGuideAccountDB and ZoneLevelGuideAccountDB.layouts and ZoneLevelGuideAccountDB.layouts[key]
    if not (layout and layout.point) then return false end
    local db = ZoneLevelGuideDB
    db.point = ns.Layouts.Copy(layout.point)
    db.size = ns.Layouts.Copy(layout.size) or db.size
    if layout.expandedHeight then db.expandedHeight = layout.expandedHeight end
    db.layoutFrom = key
    local me = ns.Layouts.CharacterKey()
    if me then ZoneLevelGuideAccountDB.layouts[me] = nil end
    RestoreFrame()
    ns.Layouts.Say(("position and size from %s."):format(layout.name or key))
    return true
end

-- /zlg position [name]: a name, or the start of one, takes that position.
function ns.Layouts.Command(arg)
    local others = ns.Layouts.Others()
    arg = (arg or ""):lower()
    if arg ~= "" then
        for _, o in ipairs(others) do
            if o.name:lower():sub(1, #arg) == arg then return ns.Layouts.Load(o.key) end
        end
    end
    if #others == 0 then
        ns.Layouts.Say("no other character on this account has a saved position yet.")
        return
    end
    local names = {}
    for i, o in ipairs(others) do names[i] = o.name end
    ns.Layouts.Say("/zlg position <name> takes the position from: " .. table.concat(names, ", ") .. ".")
end

-- A button that lists the other characters when clicked.
function ns.Layouts.Dropdown(parent, onPick)
    local width = 180
    local dropdown = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    dropdown:SetSize(width, 20)
    dropdown:SetText("Choose a character")
    dropdown.arrow = dropdown:CreateTexture(nil, "OVERLAY")
    dropdown.arrow:SetSize(12, 12)
    dropdown.arrow:SetPoint("RIGHT", -6, -1)
    dropdown.arrow:SetTexture("Interface\\Buttons\\Arrow-Down-Up")

    local list = CreateFrame("Frame", nil, dropdown)
    list:SetPoint("TOPLEFT", dropdown, "BOTTOMLEFT", 0, -2)
    list:SetFrameStrata("FULLSCREEN_DIALOG")
    list:EnableMouse(true)
    local fill = list:CreateTexture(nil, "BACKGROUND")
    fill:SetAllPoints()
    fill:SetColorTexture(0.06, 0.06, 0.06, 0.96)
    for _, edge in ipairs(MakeEdges(list, 0)) do edge:SetColorTexture(1, 1, 1, 0.25) end
    list:Hide()
    dropdown.list = list
    list.items = {}

    local function Item(i)
        local item = list.items[i]
        if item then return item end
        item = CreateFrame("Button", nil, list)
        item:SetSize(width - 8, 18)
        item:SetPoint("TOPLEFT", 4, -4 - (i - 1) * 18)
        local glow = item:CreateTexture(nil, "HIGHLIGHT")
        glow:SetAllPoints()
        glow:SetColorTexture(1, 1, 1, 0.12)
        item.text = item:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        item.text:SetPoint("LEFT", 6, 0)
        item:SetScript("OnClick", function(self)
            list:Hide()
            if self.key then onPick(self.key) end
        end)
        list.items[i] = item
        return item
    end

    -- Filled when opened: a character saved since the page was built shows up.
    function dropdown.Fill()
        local others = ns.Layouts.Others()
        local rows = math.max(1, #others)
        for i = 1, rows do
            local item, o = Item(i), others[i]
            item.key = o and o.key or nil
            item.text:SetText(o and o.name or "No other character yet")
            item.text:SetTextColor(o and 0.9 or 0.5, o and 0.9 or 0.5, o and 0.9 or 0.5)
            item:Show()
        end
        for i = rows + 1, #list.items do list.items[i]:Hide() end
        list:SetSize(width, rows * 18 + 8)
    end

    dropdown:SetScript("OnClick", function()
        if list:IsShown() then list:Hide() else dropdown.Fill(); list:Show() end
    end)
    dropdown:SetScript("OnHide", function() list:Hide() end)
    return dropdown
end

-- The label and dropdown on the options page, below `anchor`.
function ns.Layouts.Controls(page, anchor)
    local label = page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    label:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -14)
    label:SetText("Take position and size from")
    local dropdown = ns.Layouts.Dropdown(page, ns.Layouts.Load)
    dropdown:SetPoint("LEFT", label, "RIGHT", 10, 0)
    page.layoutDropdown = dropdown
    return label
end

-- ------------------------------------------------------------
-- Map
-- ------------------------------------------------------------

-- Opening a Blizzard panel from addon code is only safe out of combat: in
-- combat the client holds it back and opens it afterwards, still carrying the
-- addon's taint, and Blizzard's own code then fails on the values it keeps
-- secret (the buff frame's aura timers). The Controller UI guards the map at
-- all times (SetPreferredGamepadInteractTarget gets blocked). It has no API
-- of its own to ask; its frames give it away: the gamepad action bar shows,
-- and the cinematic skip button only exists there. Then the pin is set and
-- the map left to the player.
local function MayOpenPanels()
    if InCombatLockdown and InCombatLockdown() then return false end
    local bar = GamepadMainActionBarFrame
    return not (GamepadCinematicSkipButton or (bar and bar.IsShown and bar:IsShown()))
end

-- A map opened from addon code keeps the addon's taint in the pins it
-- draws, and the pool hands them out again: opening the map yourself in
-- combat later then fails (SetPassThroughButtons gets blocked). So a click
-- only opens it when openMap is on; otherwise the pin is set and the map
-- left to the player.
local function OpenMapAt(mapID)
    if not (mapID and WorldMapFrame) then return false end
    if not ZoneLevelGuideDB.openMap then return true end
    if not MayOpenPanels() then
        print(PREFIX .. "the map stays closed in combat or with the Controller UI -- open it yourself.")
        return true
    end
    if not WorldMapFrame:IsShown() then
        if ShowUIPanel then ShowUIPanel(WorldMapFrame) else WorldMapFrame:Show() end
    end
    if WorldMapFrame.SetMapID then pcall(WorldMapFrame.SetMapID, WorldMapFrame, mapID) end
    return true
end

local function SetWaypoint(mapID, x, y)
    if not (C_Map and C_Map.SetUserWaypoint and UiMapPoint and UiMapPoint.CreateFromCoordinates) then
        return false
    end
    return pcall(function()
        C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(mapID, x / 100, y / 100))
        if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then
            C_SuperTrack.SetSuperTrackedUserWaypoint(true)
        end
    end)
end

-- A zone's map: the table's when it has one, else one a recorded quest was
-- picked up on, which is how a new zone gets a map before it is listed.
local function ZoneMapID(zoneName)
    local info = ZoneInfo(zoneName)
    if info and info.mapID then return info.mapID end
    local wanted = NormalName(zoneName)
    for _, q in pairs(AllQuests()) do
        if q.zone and q.mapID and NormalName(q.zone) == wanted then return q.mapID end
    end
    return nil
end

local RefreshList

local function OnZoneClicked(zone)
    -- A holiday or a class has no map: a click opens or closes it.
    if zone.gathered then
        ZoneLevelGuideDB.expanded[zone.name] = (not ZoneLevelGuideDB.expanded[zone.name]) or nil
        RefreshList()
        return
    end
    if not ZoneLevelGuideDB.openMap then
        print(PREFIX .. "opening the map on a click is off -- /zlg map turns it on.")
        return
    end
    if not OpenMapAt(ZoneMapID(zone.name)) then
        print((PREFIX .. "no map known for %s yet."):format(zone.name))
    end
end

-- Ctrl-click goes to where the item the quest needs lies, or else to who or
-- what it sends you to find, or else to where it is handed in, when known.
-- A book is listed where it lies, so there a plain click finds the book and
-- ctrl-click the one who takes it.
-- One table rather than more locals: the main chunk may hold no more than 200.
local Spots = {}

-- Who or what the quest sends you to find: find* and each of findAlso,
-- as spots with the name they are found by. Nil when none is known.
function Spots.Find(q)
    local spots = {}
    if q.findMapID and q.findX and q.findY then
        table.insert(spots, { name = q.find, zone = q.findZone, mapID = q.findMapID, x = q.findX, y = q.findY })
    end
    for _, place in ipairs(q.findAlso or {}) do
        if place.mapID and place.x and place.y then
            table.insert(spots, { name = place.find or q.find, zone = place.zone, mapID = place.mapID, x = place.x, y = place.y })
        end
    end
    return #spots > 0 and spots or nil
end

do
    -- The spots nearest first, those on the player's map before the rest.
    local function SpotsByDistance(spots)
        local order = {}
        for i, spot in ipairs(spots) do order[i] = spot end
        local mapID = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
        local pos = mapID and C_Map.GetPlayerMapPosition and C_Map.GetPlayerMapPosition(mapID, "player")
        if #order > 1 and pos and pos.GetXY then
            local px, py = pos:GetXY()
            local rank = {}
            for i, spot in ipairs(order) do
                local dx, dy = spot.x / 100 - px, spot.y / 100 - py
                rank[spot] = { here = spot.mapID == mapID, distance = dx * dx + dy * dy, i = i }
            end
            table.sort(order, function(a, b)
                local ra, rb = rank[a], rank[b]
                if ra.here ~= rb.here then return ra.here end
                if ra.here and ra.distance ~= rb.distance then return ra.distance < rb.distance end
                return ra.i < rb.i
            end)
        end
        return order
    end

    -- Clicking the same quest again goes on to the next spot, nearest first;
    -- another quest starts over.
    local cycle

    function Spots.Next(q, spots)
        spots = spots or (q.here and #q.here > 0) and q.here or ItemSpots(q)
        if not spots or #spots == 0 then
            if cycle and cycle.id ~= q.id then cycle = nil end
            return nil
        end
        local key = ("%s:%s:%s:%d"):format(tostring(q.id), tostring(spots[1].zone), tostring(spots[1].name), #spots)
        if cycle and cycle.key == key then
            cycle.index = cycle.index % #cycle.order + 1
        else
            cycle = { key = key, id = q.id, order = SpotsByDistance(spots), index = 1 }
        end
        return cycle.order[cycle.index], cycle.index, #cycle.order
    end
end

local function OnQuestClicked(q, toItem)
    local spot, index, count = Spots.Next(q)
    if spot then toItem = not toItem end
    if toItem and spot then
        SetWaypoint(spot.mapID, spot.x, spot.y)
        OpenMapAt(spot.mapID)
        print((PREFIX .. "marked the item for %s%s (%.1f, %.1f)%s."):format(q.title or q.id,
            spot.zone and (", " .. spot.zone) or "", spot.x, spot.y,
            count > 1 and (", %d of %d"):format(index, count) or ""))
        return
    end
    local finds = toItem and Spots.Find(q)
    if finds then
        spot, index, count = Spots.Next(q, finds)
        SetWaypoint(spot.mapID, spot.x, spot.y)
        OpenMapAt(spot.mapID)
        print((PREFIX .. "marked %s for %s%s (%.1f, %.1f)%s."):format(spot.name or "the goal", q.title or q.id,
            spot.zone and (", " .. spot.zone) or "", spot.x, spot.y,
            count > 1 and (", %d of %d"):format(index, count) or ""))
        return
    end
    if toItem and q.turnInMapID and q.turnInX and q.turnInY then
        SetWaypoint(q.turnInMapID, q.turnInX, q.turnInY)
        OpenMapAt(q.turnInMapID)
        print((PREFIX .. "marked where %s is handed in%s (%.1f, %.1f)."):format(q.title or q.id,
            q.turnInZone and (", " .. q.turnInZone) or "", q.turnInX, q.turnInY))
        return
    end
    if not (q.mapID and q.x and q.y) then
        print((PREFIX .. "no position was recorded for %s."):format(q.title or q.id))
        return
    end
    SetWaypoint(q.mapID, q.x, q.y)
    OpenMapAt(q.mapID)
    print((PREFIX .. "marked %s%s (%.1f, %.1f)."):format(q.giver or q.title or q.id,
        q.zone and (", " .. q.zone) or "", q.x, q.y))
end

-- ------------------------------------------------------------
-- Tooltips
-- ------------------------------------------------------------

-- ------------------------------------------------------------
-- Chains and prerequisites
--
-- `after` is the quest that has to be done first, `afterTitle` its name for
-- when that quest is not recorded itself, and `needs` is free text for
-- anything else it takes -- an item that summons the mob that drops it, say.
-- `needsQuest` is a quest whose hand-in unlocks this one without it being the
-- next step of a chain: one quest may open several, each its own errand.
-- It is a list when it takes several hand-ins.
-- `instead` is the quest this one is an alternative to: only one of the two
-- can be done, so doing that one closes this one.
-- They come from the seed, from /zlg after and /zlg needs, or by hand in
-- RecordedQuests.lua, and harvest never overwrites them with nothing.
-- ------------------------------------------------------------

-- The quest a chain starts with: `after` followed back as far as it goes.
-- Returns nil for a quest that is not part of a known chain.
local function ChainStart(q)
    if not q.after then return nil end
    local all = AllQuests()
    local seen = {}
    local id, knownTitle = q.after, q.afterTitle
    while id and not seen[id] do
        seen[id] = true
        local prev = all[id]
        if not (prev and prev.after) then
            local start = { id = id, title = (prev and prev.title) or knownTitle }
            if prev then
                for k, v in pairs(prev) do if start[k] == nil then start[k] = v end end
            end
            return start
        end
        id, knownTitle = prev.after, prev.afterTitle
    end
    return nil
end

-- The quest an annotation is for: this session's, or a stub that carries only
-- the annotation, which harvest adds to the record it already has.
local function AnnotationTarget(questID)
    local id = questID or lastRecorded
    if not id then return nil end
    ZoneLevelGuideDB.quests[id] = ZoneLevelGuideDB.quests[id] or {}
    return id, ZoneLevelGuideDB.quests[id]
end

local function QuestTitle(id)
    local q = AllQuests()[id]
    if q and q.title then return q.title end
    if C_QuestLog and C_QuestLog.GetTitleForQuestID then
        local ok, logTitle = pcall(C_QuestLog.GetTitleForQuestID, id)
        if ok and logTitle then return logTitle end
    end
    return "quest " .. id
end

-- Setting chains from the list -- only with Editor.lua present, which the
-- shared zip leaves out. A quest offered straight after a hand-in carries
-- that hand-in as `afterGuess` until it is confirmed or turned down, which
-- anyone who has turned on chain help can do.
local function HasGuess(q)
    return q.afterGuess and not q.after and Chains.Helps()
end

-- `previous` nil takes the chain away; `title` is its name when known.
local function SetAfter(questID, previous, title)
    local _, q = AnnotationTarget(questID)
    if previous then
        q.after, q.afterTitle = previous, title or QuestTitle(previous)
    else
        q.after, q.afterTitle = false, false
    end
    if q.afterGuess ~= nil then q.afterGuess, q.afterGuessTitle = false, nil end
    QuestsChanged()
end

-- `previous` nil takes it away. A guess is answered by it too: the quest
-- offered after the hand-in was unlocked by it rather than chained to it.
local function SetNeedsQuest(questID, previous, title)
    local _, q = AnnotationTarget(questID)
    if previous then
        q.needsQuest, q.needsQuestTitle = previous, title or QuestTitle(previous)
    else
        q.needsQuest, q.needsQuestTitle = false, false
    end
    if q.afterGuess ~= nil then q.afterGuess, q.afterGuessTitle = false, nil end
    QuestsChanged()
end

-- Several hand-ins can be needed: `other` is added to the ones `shown` has,
-- or taken away when it is one of them.
function Chains.ToggleNeedsQuest(shown, other, title)
    local _, q = AnnotationTarget(shown.id)
    local ids, titles, found = {}, {}, false
    for i, id in ipairs(Chains.NeedsQuests(shown)) do
        if id == other then
            found = true
        else
            table.insert(ids, id)
            table.insert(titles, Chains.NeedsQuestTitle(shown, i) or QuestTitle(id))
        end
    end
    if not found then
        table.insert(ids, other)
        table.insert(titles, title or QuestTitle(other))
    end
    if #ids == 0 then
        q.needsQuest, q.needsQuestTitle = false, false
    elseif #ids == 1 then
        q.needsQuest, q.needsQuestTitle = ids[1], titles[1]
    else
        q.needsQuest, q.needsQuestTitle = ids, titles
    end
    if q.afterGuess ~= nil then q.afterGuess, q.afterGuessTitle = false, nil end
    QuestsChanged()
end

local function DismissGuess(questID)
    local _, q = AnnotationTarget(questID)
    q.afterGuess, q.afterGuessTitle = false, nil
    QuestsChanged()
end

local function PlaceText(q)
    local where = q.zone or "?"
    if q.x and q.y then where = ("%s (%.1f, %.1f)"):format(where, q.x, q.y) end
    return where
end

local SIDE_NAME = { A = "Alliance", H = "Horde" }

local function ShowZoneTooltip(row, zone)
    GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
    GameTooltip:SetText(zone.name, 1, 1, 1)
    if zone.zones then
        GameTooltip:AddLine(("%d grey zone%s, whose levels you are above"):format(#zone.zones,
            #zone.zones == 1 and "" or "s"), 0.8, 0.8, 0.8, true)
        GameTooltip:AddLine("Click to open or close the list.", 0.6, 0.6, 0.6)
        GameTooltip:Show()
        return
    end
    if zone.gathered then
        local quests = QuestsIn(zone.name, zone.window)
        local open = 0
        for _, q in ipairs(quests) do
            if QuestStatus(q.id) ~= "done" then open = open + 1 end
        end
        GameTooltip:AddLine(zone.holiday and "A holiday: its quests, gathered from every zone"
            or zone.profession and ("Your %s quests, gathered from every zone"):format(
                zone.name == Skills.SECONDARY_GROUP and "secondary skill" or zone.name)
            or "Your class quests, gathered from every zone", 0.8, 0.8, 0.8, true)
        GameTooltip:AddLine(("%d quest%s, %d not handed in"):format(#quests, #quests == 1 and "" or "s", open),
            0.6, 0.8, 1)
        GameTooltip:AddLine("Click to open or close the list.", 0.6, 0.6, 0.6)
        GameTooltip:Show()
        return
    end
    if zone.city then
        GameTooltip:AddLine(("Listed for its quests at levels %d-%d"):format(zone.minLevel,
            zone.maxLevel), 0.8, 0.8, 0.8)
    else
        GameTooltip:AddLine(("Level %d-%d (the Group Finder's range)"):format(zone.minLevel,
            zone.maxLevel), 0.8, 0.8, 0.8)
    end
    local info = ZoneInfo(zone.name)
    local side = info and info.side
    if info then
        if not info.city then
            GameTooltip:AddLine(side and (SIDE_NAME[side] .. " territory")
                or (info.shared and "Both factions start here") or (info.pvp and "PvP zone")
                or "Contested", 0.8, 0.8, 0.8)
        end
    else
        GameTooltip:AddLine("Side not known yet", 0.6, 0.6, 0.6)
    end
    local quests, hidden = QuestsIn(zone.name, zone.window)
    local open, classic = 0, 0
    for _, q in ipairs(quests) do
        if QuestStatus(q.id) ~= "done" then open = open + 1 end
        if q.classic then classic = classic + 1 end
    end
    GameTooltip:AddLine(("%d quest%s, %d not handed in%s"):format(#quests,
        #quests == 1 and "" or "s", open, hidden > 0 and (", " .. hidden .. " hidden") or ""),
        0.6, 0.8, 1)
    if classic > 0 then
        GameTooltip:AddLine(("%d of them from Classic's data, not yet seen in Forever"):format(classic),
            0.6, 0.6, 0.6)
    end
    if zone.window and not zone.city then
        local later = #(QuestsIn(zone.name)) - #quests
        if later > 0 then
            GameTooltip:AddLine(("%d more for later levels, hidden"):format(later), 0.6, 0.6, 0.6)
        end
    end
    GameTooltip:AddLine("Click to open the zone on the world map.", 0.6, 0.6, 0.6)
    GameTooltip:Show()
end

local STATUS_TEXT = { done = "Handed in", active = "In your quest log", open = "Not picked up" }

local function ShowQuestTooltip(row, q)
    GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
    GameTooltip:SetText(q.title or tostring(q.id), 1, 1, 1)
    if q.level then
        GameTooltip:AddLine(("Quest level %d%s"):format(q.level,
            q.dungeon and ", dungeon" or (q.group and ", group" or "")), 0.8, 0.8, 0.8)
    end
    local levelsToGo, minLevel = LevelsToGo(q)
    if levelsToGo > 0 and QuestStatus(q.id) ~= "done" then
        GameTooltip:AddLine(("Can be taken from level %d"):format(minLevel), 1, 0.5, 0.25)
    end
    local where = PlaceText(q)
    if q.fromItem then
        GameTooltip:AddLine(("Starts from an item, taken here: %s"):format(where), 1, 0.82, 0)
    elseif q.handIn then
        GameTooltip:AddLine(("Handed straight in to %s, %s%s"):format(q.giver or "an unknown NPC", where,
            ItemSpots(q) and " -- ctrl-click to mark it" or ""), 1, 0.82, 0, true)
    else
        GameTooltip:AddLine(("From %s, %s"):format(q.giver or "an unknown giver", where), 1, 0.82, 0)
    end
    for _, place in ipairs(q.also or {}) do
        GameTooltip:AddLine(("Also from %s, %s"):format(place.giver or "an unknown giver", PlaceText(place)),
            0.8, 0.8, 0.8, true)
    end
    if q.patrols then
        GameTooltip:AddLine(("%s patrols, so look along the way"):format(q.giver or "The giver"), 1, 0.82, 0, true)
    end
    if q.holiday then
        GameTooltip:AddLine(("Only during %s"):format(q.holiday), 1, 0.82, 0, true)
    end
    if q.legacy then
        GameTooltip:AddLine(("Legacy reward from Legacy level %d (yours: %s)"):format(q.legacy,
            tostring(LegacyLevel() or "unknown")), 1, 0.82, 0, true)
    end
    if q.after then
        local previous = AllQuests()[q.after]
        local previousTitle = (previous and previous.title) or q.afterTitle or ("quest " .. q.after)
        local done = QuestStatus(q.after) == "done"
        GameTooltip:AddLine(("After: %s%s"):format(previousTitle, done and " (done)" or ""),
            done and 0.6 or 1, done and 0.6 or 0.5, done and 0.6 or 0.25, true)
        local start = ChainStart(q)
        if start and start.id ~= q.after then
            GameTooltip:AddLine(("Chain starts with %s: %s, %s"):format(start.title or ("quest " .. start.id),
                start.giver or "unknown giver", PlaceText(start)), 1, 0.82, 0, true)
        elseif previous and not done then
            GameTooltip:AddLine(("Get it from %s, %s"):format(previous.giver or "an unknown giver",
                PlaceText(previous)), 1, 0.82, 0, true)
        end
    end
    if HasGuess(q) then
        GameTooltip:AddLine(("Probably after: %s -- offered straight after you handed it in"):format(
            q.afterGuessTitle or ("quest " .. q.afterGuess)), 1, 0.5, 0.25, true)
    end
    local needsQuests = Chains.NeedsQuests(q)
    for i, id in ipairs(needsQuests) do
        local previous = AllQuests()[id]
        local previousTitle = (previous and previous.title) or Chains.NeedsQuestTitle(q, i) or ("quest " .. id)
        local done = QuestStatus(id) == "done"
        GameTooltip:AddLine(("%s %s%s"):format(i == 1 and "Unlocked by handing in" or "and", previousTitle,
            done and " (done)" or ""), done and 0.6 or 1, done and 0.6 or 0.5, done and 0.6 or 0.25, true)
        if previous and not done then
            GameTooltip:AddLine(("Get it from %s, %s"):format(previous.giver or "an unknown giver",
                PlaceText(previous)), 1, 0.82, 0, true)
        end
    end
    local recorded = Chains.Recorded(q, q.id)
    if recorded then
        -- The rest of Questie's `all`, which the recording did not name.
        local named = { [q.after or 0] = true }
        for _, id in ipairs(needsQuests) do named[id] = true end
        for _, id in ipairs(recorded) do
            if not named[id] then
                local previous = AllQuests()[id]
                local done = QuestStatus(id) == "done"
                GameTooltip:AddLine(("Questie: also needs %s%s"):format(
                    (previous and previous.title) or ("quest " .. id), done and " (done)" or ""),
                    done and 0.6 or 1, done and 0.6 or 0.5, done and 0.6 or 0.25, true)
            end
        end
    else
        local missing = Chains.UnmetNeed(q, q.id)
        if missing then
            local previous = AllQuests()[missing]
            GameTooltip:AddLine(("Questie: needs %s first -- not confirmed in Forever"):format(
                (previous and previous.title) or ("quest " .. missing)), 1, 0.5, 0.25, true)
        end
    end
    if q.needs then
        GameTooltip:AddLine("Needs: " .. q.needs, 1, 0.5, 0.25, true)
    end
    if q.tip then
        GameTooltip:AddLine("Tip: " .. q.tip, 0.6, 0.8, 1, true)
    end
    local spots = ItemSpots(q)
    if spots then
        local here = (q.here and #q.here > 0) and q.here or { spots[1] }
        if #here == 1 then
            GameTooltip:AddLine(("The item lies in %s (%.1f, %.1f) -- click to mark it"):format(
                here[1].zone or "?", here[1].x, here[1].y), 1, 0.82, 0, true)
        else
            GameTooltip:AddLine(("The item lies in one of %d places in %s -- click marks the nearest, click again for the next"):format(
                #here, here[1].zone or "?"), 1, 0.82, 0, true)
        end
        if here[1].hint then GameTooltip:AddLine(here[1].hint, 0.8, 0.8, 0.8, true) end
        local elsewhere, seen = {}, { [NormalName(here[1].zone or "")] = true }
        for _, spot in ipairs(spots) do
            if not seen[NormalName(spot.zone)] then
                seen[NormalName(spot.zone)] = true
                table.insert(elsewhere, spot.zone)
            end
        end
        if #elsewhere > 0 then
            GameTooltip:AddLine("Also lies in " .. table.concat(elsewhere, ", "), 0.8, 0.8, 0.8, true)
        end
    end
    local find = Spots.Find(q)
    for i, place in ipairs(find or {}) do
        local action = (not spots and i == #find) and (#find > 1 and " -- ctrl-click to mark them in turn"
            or " -- ctrl-click to mark it") or ""
        GameTooltip:AddLine(("Find %s in %s (%.1f, %.1f)%s"):format(place.name or "the goal", place.zone or "?",
            place.x, place.y, action), 1, 0.82, 0, true)
    end
    if q.turnInMapID and q.turnInX and q.turnInY then
        local action = (spots or find) and "" or " -- ctrl-click to mark it"
        GameTooltip:AddLine(("Handed in %sin %s (%.1f, %.1f)%s"):format(
            q.turnIn and ("at " .. q.turnIn .. " ") or "", q.turnInZone or "?",
            q.turnInX, q.turnInY, action), 1, 0.82, 0, true)
    end
    if q.leadsTo then
        local target = AllQuests()[q.leadsTo] or {}
        local targetTitle = target.title or ("quest " .. q.leadsTo)
        local spent = Chains.BreadcrumbSpent(q, q.id)
        if spent == "taken" then
            GameTooltip:AddLine(("Not available: you already have %s, which it leads to."):format(targetTitle),
                0.6, 0.6, 0.6, true)
        elseif spent then
            local other = AllQuests()[spent] or {}
            GameTooltip:AddLine(("Not available: it leads to %s, closed since you did %s."):format(
                targetTitle, other.title or ("quest " .. spent)), 0.6, 0.6, 0.6, true)
        else
            GameTooltip:AddLine(("Leads to %s: %s, %s -- which can be taken without this one"):format(
                targetTitle, target.giver or "unknown giver", PlaceText(target)), 0.6, 0.8, 1, true)
        end
    end
    if q.profession then
        local lacks = Skills.Lacks(q)
        local need, rank = Skills.Required(q), (Skills.Player() or {})[q.profession]
        local text = "Needs " .. q.profession .. (need and (" " .. need) or "")
        if need and type(rank) == "number" then text = text .. (" (you have %d)"):format(rank) end
        local short = lacks or Skills.Gap(q) > 0
        GameTooltip:AddLine(text, short and 1 or 0.6, short and 0.5 or 0.6, short and 0.25 or 0.6, true)
    end
    if q.repeatable then
        GameTooltip:AddLine("Repeatable: it can be handed in again and again.", 0.6, 0.8, 1, true)
    end
    if q.during then
        local titles = {}
        for _, id in ipairs(Chains.Durings(q)) do
            local other = AllQuests()[id]
            table.insert(titles, (other and other.title) or ("quest " .. id))
        end
        local otherTitle = table.remove(titles)
        if #titles > 0 then otherTitle = table.concat(titles, ", ") .. " or " .. otherTitle end
        local open = Chains.DuringNow(q)
        GameTooltip:AddLine(("Only while %s is in your quest log."):format(otherTitle),
            open and 1 or 0.6, open and 0.5 or 0.6, open and 0.25 or 0.6, true)
    end
    local insteadID = Chains.Instead(q, q.id)
    if insteadID then
        local other = AllQuests()[insteadID]
        local otherTitle = (other and other.title) or ("quest " .. insteadID)
        local verb = QuestStatus(insteadID) == "done" and "did" or "took"
        GameTooltip:AddLine(("Not available: you %s %s instead."):format(verb, otherTitle), 0.6, 0.6, 0.6, true)
    elseif q.instead then
        local titles = {}
        for _, otherID in ipairs(Chains.Insteads(q)) do
            local other = AllQuests()[otherID]
            table.insert(titles, (other and other.title) or ("quest " .. otherID))
        end
        GameTooltip:AddLine(("Or instead: %s -- only one of them can be done."):format(table.concat(titles, " or ")),
            1, 0.5, 0.25, true)
    end
    if q.classic then
        GameTooltip:AddLine("From Classic's data, not yet seen in Forever.", 0.6, 0.6, 0.6, true)
    end
    if q.unrecorded then
        GameTooltip:AddLine("Quest not recorded yet: handed in to the librarian, probably", 0.6, 0.6, 0.6, true)
    else
        GameTooltip:AddLine(STATUS_TEXT[QuestStatus(q.id)], 0.6, 0.8, 1)
    end
    GameTooltip:AddLine("Click to mark where it is picked up.", 0.6, 0.6, 0.6)
    if Chains.IsEditor() then
        GameTooltip:AddLine("Right-click to set which quest comes before it or unlocks it.", 0.6, 0.6, 0.6)
    elseif HasGuess(q) then
        GameTooltip:AddLine("Right-click to confirm or turn it down.", 0.6, 0.6, 0.6)
    end
    GameTooltip:Show()
end

-- ------------------------------------------------------------
-- List
-- ------------------------------------------------------------

-- Blizzard's dungeon swirl, the one the map puts on an instance entrance, as
-- an inline atlas. A client without that atlas would draw nothing at all, so
-- it is asked first and a short text mark stands in.
local dungeonMark

local function DungeonMark()
    if dungeonMark then return dungeonMark end
    local ok, info = pcall(function() return C_Texture and C_Texture.GetAtlasInfo("Dungeon") end)
    if ok and info then
        dungeonMark = "|A:Dungeon:0:0|a "
    else
        dungeonMark = "|cff8fc3d6[D]|r "
    end
    return dungeonMark
end

local rowPool = {}

-- The chain menu, on right-clicking a quest: the quest offered right after a
-- hand-in first, then the latest hand-ins, then taking the chain away.
local MENU_WIDTH, MENU_ITEM = 380, 18
local chainMenu
-- "after" sets a chain, "needs" the quest that unlocks it; switched in the menu.
local menuMode = "after"
local OpenChainMenu

-- The same hand-ins, for the quest whose hand-in unlocked this one. That can
-- be long before it was taken, so the hour's limit does not apply.
local function NeedsMenuEntries(q, add, named)
    local gold, dim, white = { 1, 0.82, 0 }, { 0.6, 0.6, 0.6 }, { 0.9, 0.9, 0.9 }
    add((q.title or ("Quest " .. q.id)) .. " is unlocked by handing in:", gold)
    local skip = { [q.id] = true }
    -- Click one marked (now) to take it away, another hand-in to add it.
    for i, id in ipairs(Chains.NeedsQuests(q)) do
        skip[id] = true
        local title = (AllQuests()[id] or {}).title or Chains.NeedsQuestTitle(q, i)
        add("  " .. named(id, title) .. " (now)", dim, function() Chains.ToggleNeedsQuest(q, id, title) end)
    end
    if q.afterGuess and not q.after and not q.needsQuest then
        skip[q.afterGuess] = true
        local title = q.afterGuessTitle or ("quest " .. q.afterGuess)
        add(named(q.afterGuess, title) .. "  |cffff8040(offered after it)|r", white,
            function() SetNeedsQuest(q.id, q.afterGuess, title) end)
    end
    local shown = 0
    for _, turnIn in ipairs(ZoneLevelGuideDB.turnedIn or {}) do
        local later = q.taken and turnIn.at and turnIn.at > q.taken
        if not skip[turnIn.id] and not later and shown < 8 then
            shown = shown + 1
            add(named(turnIn.id, turnIn.title), white,
                function() Chains.ToggleNeedsQuest(q, turnIn.id, turnIn.title) end)
        end
    end
    if shown == 0 and not q.afterGuess then add("  No hand-ins saved from before you took it.", dim) end
    if q.needsQuest then
        add("Not unlocked by a quest", { 1, 0.5, 0.25 }, function() SetNeedsQuest(q.id, nil) end)
    end
    add("Back to the chain", { 0.6, 0.8, 1 }, "after")
    add("Cancel", dim, function() end)
end

local function ChainMenuEntries(q)
    local entries = {}
    local function add(text, color, onClick)
        table.insert(entries, { text = text, color = color, onClick = onClick })
    end
    local gold, dim, white = { 1, 0.82, 0 }, { 0.6, 0.6, 0.6 }, { 0.9, 0.9, 0.9 }
    -- Without Editor.lua the suggestion is the only choice: yes or no.
    if not Chains.IsEditor() then
        local title = q.afterGuessTitle or ("quest " .. q.afterGuess)
        add(("Is %s part of a chain?"):format(q.title or ("quest " .. q.id)), gold)
        add(("Yes, it comes after %s"):format(title), white, function() SetAfter(q.id, q.afterGuess, title) end)
        add(("No, but %s unlocked it"):format(title), white, function() SetNeedsQuest(q.id, q.afterGuess, title) end)
        add("Not a chain", { 1, 0.5, 0.25 }, function() DismissGuess(q.id) end)
        add("Cancel", dim, function() end)
        return entries
    end
    -- Chain steps often share one title, so the ID and the giver tell them apart.
    local function named(id, title)
        local giver = (AllQuests()[id] or {}).giver
        return (title or ("quest " .. id)) .. "  |cff999999#" .. id .. (giver and (" - " .. giver) or "") .. "|r"
    end

    if menuMode == "needs" then
        NeedsMenuEntries(q, add, named)
        return entries
    end

    add((q.title or ("Quest " .. q.id)) .. " comes after:", gold)
    local skip = { [q.id] = true }
    if q.after then
        skip[q.after] = true
        add("  " .. named(q.after, (AllQuests()[q.after] or {}).title or q.afterTitle) .. " (now)", dim)
    end
    if q.afterGuess and not q.after then
        skip[q.afterGuess] = true
        local title = q.afterGuessTitle or ("quest " .. q.afterGuess)
        add(named(q.afterGuess, title) .. "  |cffff8040(offered after it)|r", white, function() SetAfter(q.id, q.afterGuess, title) end)
    end
    local shown = 0
    local reference = q.taken or Stamp()
    for _, turnIn in ipairs(ZoneLevelGuideDB.turnedIn or {}) do
        -- One handed in after the quest was taken cannot come before it, and
        -- one handed in long before is some other errand.
        local later = q.taken and turnIn.at and turnIn.at > q.taken
        local old = reference and turnIn.at and reference - turnIn.at > CHAIN_MENU_AGE
        if not skip[turnIn.id] and not later and not old and shown < 6 then
            shown = shown + 1
            add(named(turnIn.id, turnIn.title), white,
                function() SetAfter(q.id, turnIn.id, turnIn.title) end)
        end
    end
    if shown == 0 and not q.afterGuess then add("  No hand-ins saved from the hour before you took it.", dim) end
    if q.after then
        add("Not a chain", { 1, 0.5, 0.25 }, function() SetAfter(q.id, nil) end)
    elseif q.afterGuess then
        add("Not a chain", { 1, 0.5, 0.25 }, function() DismissGuess(q.id) end)
    end
    add("Needs: unlocked by a hand-in, not a chain ...", { 0.6, 0.8, 1 }, "needs")
    add("Cancel", dim, function() end)
    return entries
end

function OpenChainMenu(row, q)
    if not chainMenu then
        chainMenu = CreateFrame("Frame", nil, UIParent)
        chainMenu:SetFrameStrata("FULLSCREEN_DIALOG")
        chainMenu:EnableMouse(true)
        chainMenu:SetWidth(MENU_WIDTH)
        local fill = chainMenu:CreateTexture(nil, "BACKGROUND")
        fill:SetAllPoints()
        fill:SetColorTexture(0.06, 0.06, 0.06, 0.96)
        for _, edge in ipairs(MakeEdges(chainMenu, 0)) do edge:SetColorTexture(1, 1, 1, 0.25) end
        chainMenu.items = {}
        frame:HookScript("OnHide", function() chainMenu:Hide() end)
    end
    local entries = ChainMenuEntries(q)
    for i, entry in ipairs(entries) do
        local item = chainMenu.items[i]
        if not item then
            item = CreateFrame("Button", nil, chainMenu)
            item:SetSize(MENU_WIDTH - 8, MENU_ITEM)
            item:SetPoint("TOPLEFT", 4, -4 - (i - 1) * MENU_ITEM)
            item.glow = item:CreateTexture(nil, "HIGHLIGHT")
            item.glow:SetAllPoints()
            item.glow:SetColorTexture(1, 1, 1, 0.12)
            item.text = item:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            item.text:SetPoint("LEFT", 6, 0)
            item.text:SetPoint("RIGHT", -6, 0)
            item.text:SetJustifyH("LEFT")
            chainMenu.items[i] = item
        end
        item.text:SetText(entry.text)
        item.text:SetTextColor(entry.color[1], entry.color[2], entry.color[3])
        item:EnableMouse(entry.onClick ~= nil)
        ShowIf(item.glow, entry.onClick ~= nil)
        item:SetScript("OnClick", function()
            chainMenu:Hide()
            if type(entry.onClick) == "string" then
                menuMode = entry.onClick
                OpenChainMenu(row, q)
            elseif entry.onClick then
                entry.onClick()
                RefreshList()
            end
        end)
        item:Show()
    end
    for i = #entries + 1, #chainMenu.items do chainMenu.items[i]:Hide() end
    chainMenu:SetHeight(#entries * MENU_ITEM + 8)
    chainMenu:ClearAllPoints()
    chainMenu:SetPoint("TOPLEFT", row, "BOTTOMLEFT", 20, 0)
    chainMenu:Show()
end

local function GetOrCreateRow(index)
    local row = rowPool[index]
    if row then return row end

    row = CreateFrame("Button", nil, content)
    row:SetHeight(RowHeight())

    row.hl = row:CreateTexture(nil, "HIGHLIGHT")
    row.hl:SetAllPoints()
    row.fill = row:CreateTexture(nil, "BACKGROUND")
    row.fill:SetAllPoints()
    row.fill:Hide()

    row.text = TrackFont(row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
    ApplyFontSize(row.text)
    row.text:SetJustifyH("LEFT")

    row.meta = TrackFont(row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
    ApplyFontSize(row.meta)
    row.meta:SetPoint("RIGHT", -4, 0)
    row.meta:SetJustifyH("RIGHT")

    row.guide = row:CreateTexture(nil, "ARTWORK")
    row.guide:SetWidth(1)
    row.guide:Hide()

    row.toggle = CreateFrame("Button", nil, row)
    row.toggle:SetSize(14, 14)
    row.toggle:SetPoint("LEFT", 2, 0)
    row.toggle.text = TrackFont(row.toggle:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"))
    ApplyFontSize(row.toggle.text)
    row.toggle.text:SetPoint("CENTER")
    row.toggle:SetScript("OnClick", function(self)
        local zone = self:GetParent().zone
        if not zone then return end
        ZoneLevelGuideDB.expanded[zone.name] = (not ZoneLevelGuideDB.expanded[zone.name]) or nil
        RefreshList()
    end)

    if row.RegisterForClicks then row:RegisterForClicks("LeftButtonUp", "RightButtonUp") end
    row:SetScript("OnClick", function(self, button)
        if button == "RightButton" then
            if self.quest and (Chains.IsEditor() or HasGuess(self.quest)) then
                GameTooltip:Hide()
                menuMode = "after"
                OpenChainMenu(self, self.quest)
            end
        elseif self.quest then
            OnQuestClicked(self.quest, IsControlKeyDown and IsControlKeyDown())
        elseif self.zone then
            OnZoneClicked(self.zone)
        end
    end)
    row:SetScript("OnEnter", function(self)
        if self.quest then
            ShowQuestTooltip(self, self.quest)
        elseif self.zone then
            ShowZoneTooltip(self, self.zone)
        end
    end)
    row:SetScript("OnLeave", function() GameTooltip:Hide() end)

    rowPool[index] = row
    return row
end

local function DrawZoneRow(row, zone, level)
    row.zone, row.quest = zone, nil
    local style = Style()
    local styled = Styled()
    local expanded = ZoneLevelGuideDB.expanded[zone.name]
    local quests = zone.zones or QuestsIn(zone.name, zone.window, level)
    row.guide:Hide()

    local indent = 4
    if #quests > 0 then
        if styled then
            row.toggle.text:SetText(expanded and "\226\136\146" or "+")
            row.toggle.text:SetTextColor(RGB(expanded and style.titleColor or style.faint))
        else
            row.toggle.text:SetText(expanded and "-" or "+")
            row.toggle.text:SetTextColor(1, 0.82, 0)
        end
        row.toggle:Show()
        indent = 18
    else
        row.toggle:Hide()
    end

    local count = #quests > 0 and tostring(#quests) or ""
    if zone.gathered then
        row.meta:SetText(("|cff999999%s|r"):format(count))
        ShowIf(row.fill, styled and expanded)
        if styled and expanded then row.fill:SetColorTexture(RGB(style.selected)) end
        row.hl:SetColorTexture(1, 1, 1, styled and 0.06 or 0.12)
    elseif styled then
        local span = ("%d\226\128\147%d"):format(zone.minLevel, zone.maxLevel)
        row.meta:SetText(#quests > 0
            and ("|cff%s%s|r  |cff%s%s|r"):format(style.faint, count, style.span, span)
            or ("|cff%s%s|r"):format(style.span, span))
        ShowIf(row.fill, expanded)
        if expanded then row.fill:SetColorTexture(RGB(style.selected)) end
        row.hl:SetColorTexture(1, 1, 1, 0.06)
    else
        row.meta:SetText(#quests > 0 and ("|cff999999%s|r"):format(count) or "")
        row.fill:Hide()
        row.hl:SetColorTexture(1, 1, 1, 0.12)
    end
    row.meta:Show()

    local metaWidth = math.ceil((row.meta.GetStringWidth and row.meta:GetStringWidth()) or 0) + 6
    row.text:ClearAllPoints()
    row.text:SetPoint("LEFT", indent, 0)
    row.text:SetWidth(math.max(1, (row:GetWidth() or 220) - indent - 4 - metaWidth))
    if styled or zone.gathered then
        row.text:SetText(zone.name)
    else
        row.text:SetText(("%s (%d-%d)"):format(zone.name, zone.minLevel, zone.maxLevel))
    end
    if zone.holiday then
        row.text:SetTextColor(1, 0.5, 0.1)
    elseif zone.class then
        local color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[zone.class]
        if color then row.text:SetTextColor(color.r, color.g, color.b) else row.text:SetTextColor(1, 1, 1) end
    elseif zone.profession then
        row.text:SetTextColor(0.8, 0.8, 0.8)
    elseif zone.zones then
        row.text:SetTextColor(BucketColor("trivial"))
    else
        row.text:SetTextColor(BucketColor(ZoneBucket(zone, level)))
    end
    row:SetAlpha(1)
end

local function DrawQuestRow(row, q, level, under)
    row.quest, row.zone = q, nil
    row.toggle:Hide()
    row.fill:Hide()
    row.meta:Hide()
    local styled = Styled()

    local left = 26
    if styled then
        row.guide:ClearAllPoints()
        row.guide:SetPoint("TOPLEFT", 15, 0)
        row.guide:SetPoint("BOTTOMLEFT", 15, 0)
        row.guide:SetColorTexture(RGB(Style().divider or Style().edge or Style().faint))
        row.guide:Show()
        left = 27
        row.hl:SetColorTexture(1, 1, 1, 0.06)
    else
        row.guide:Hide()
        row.hl:SetColorTexture(1, 1, 1, 0.12)
    end

    local status = QuestStatus(q.id)
    local closed = Chains.Instead(q, q.id)
        or not Chains.DuringNow(q)
        or Chains.BreadcrumbSpent(q, q.id)
    -- A quest without a level (a book hand-in, whose danger depends on where
    -- the book is found) shows no bracket rather than a question mark.
    -- A legacy reward's quest level is the client's filler, not a danger, and
    -- so is a holiday quest's.
    local levelText = (q.level and not q.legacy and not Holiday.NoLevel(q) and tostring(q.level) or "") .. (q.group and "+" or "")
    if levelText ~= "" then levelText = "[" .. levelText .. "] " end
    local mark = status == "active" and "\194\187 " or ""
    row.text:ClearAllPoints()
    row.text:SetPoint("LEFT", left, 0)
    row.text:SetWidth(math.max(1, (row:GetWidth() or 220) - left - 4))
    local tags = ""
    if q.after then
        tags = tags .. " |cff999999(chain)|r"
    elseif HasGuess(q) then
        tags = tags .. " |cffff8040(chain?)|r"
    end
    if q.needs or q.needsQuest then tags = tags .. " |cff999999(needs)|r" end
    if q.instead then tags = tags .. " |cff999999(either)|r" end
    if q.repeatable then tags = tags .. " |cff999999(repeatable)|r" end
    if q.class and not (under and under.class) then tags = tags .. (" |cff999999(%s)|r"):format(Class.Tag(q.class)) end
    if q.profession and not (under and under.name == q.profession) then
        tags = tags .. (" |cff999999(%s)|r"):format(q.profession)
    end
    -- Above your skill: what it asks for, right after the title.
    local skillGap = Skills.Gap(q)
    local skillText = skillGap > 0 and (" [%d]"):format(Skills.Required(q)) or ""
    local levelsToGo, minLevel = LevelsToGo(q, level)
    if levelsToGo > 0 and status ~= "done" then tags = tags .. (" |cffff8040(from level %d)|r"):format(minLevel) end
    if q.classic then tags = tags .. " |cff999999(preliminary)|r" end
    if q.legacy then tags = tags .. (" |cff999999(legacy %d)|r"):format(q.legacy) end
    -- A search shows quests the zones would hide until their chain is reached.
    local need = under and under.search and QuestStatus(q.id) == "open" and Chains.UnmetNeed(q, q.id)
    if need then
        local first = AllQuests()[need]
        tags = tags .. (" |cff999999(after %s)|r"):format(first and first.title or ("quest " .. need))
    end
    -- Under the holiday or the class the zone says more than their name.
    if under and under.gathered then
        tags = tags .. (" |cff999999(%s)|r"):format(q.listZone or q.zone or "?")
    elseif q.holiday then
        tags = tags .. (" |cff999999(%s)|r"):format(q.holiday)
    end
    row.text:SetText(("%s%s%s%s%s%s"):format(mark, q.dungeon and DungeonMark() or "",
        levelText, q.title or ("Quest " .. q.id), skillText, tags))
    if skillGap > 0 or (levelsToGo > 0 and status ~= "done") then
        row.text:SetTextColor(BucketColor("impossible"))
    elseif q.level and not IsBook(q) and not Holiday.NoLevel(q) then
        row.text:SetTextColor(BucketColor(QuestBucket(q.level, level)))
    else
        row.text:SetTextColor(1, 1, 1)
    end
    row:SetAlpha((status == "done" or closed or Skills.Lacks(q)) and DONE_ALPHA or 1)
end

-- Grey zones, those whose levels you are above, cities by their open quests:
-- listed as the rest, gathered under a "Hidden" row at the bottom, or left
-- out. A quest in your log does not keep one in the list: with no margin,
-- that is the only reason a grey zone is there at all. On ns: the main chunk
-- is near 200 locals.
ns.Grey = {
    ORDER = { "show", "group", "hide" },
    LABEL = { show = "Shown", group = "Under Hidden", hide = "Not listed" },
}

function ns.Grey.Mode()
    local mode = ZoneLevelGuideDB and ZoneLevelGuideDB.greyZones
    return ns.Grey.LABEL[mode] and mode or "show"
end

-- Without a mode, the next one in turn.
function ns.Grey.Set(mode)
    if not mode then
        for i, name in ipairs(ns.Grey.ORDER) do
            if name == ns.Grey.Mode() then mode = ns.Grey.ORDER[i % #ns.Grey.ORDER + 1] break end
        end
    end
    ZoneLevelGuideDB.greyZones = mode
    RefreshList()
end

-- Takes the grey zones out of `shown`, and returns them.
function ns.Grey.TakeOut(shown, level)
    local out = {}
    if ns.Grey.Mode() == "show" then return out end
    for i = #shown, 1, -1 do
        local zone = shown[i]
        if ZoneBucket(zone, level) == "trivial" then
            table.insert(out, 1, table.remove(shown, i))
        end
    end
    return out
end

-- The zones the panel shows: in range (with the margin), and not the other
-- faction's own unless that filter is off. One with a quest in your log is
-- shown either way. Nil while the finder is silent.
local function ShownZones(level)
    EnsureZoneScan()
    if not finderZones then return nil end
    local range = ZoneLevelGuideDB.range or DEFAULT_RANGE
    local mine = PlayerSide()
    local shown = {}
    -- A zone with nothing left to do: no quest the list would show that is
    -- not handed in. Only left out with hideEmpty on.
    local function NothingLeft(name, window)
        if not ZoneLevelGuideDB.hideEmpty then return false end
        for _, q in ipairs((QuestsIn(name, window, level))) do
            if QuestStatus(q.id) ~= "done" and not ClosedForGood(q, q.id) then return false end
        end
        return true
    end
    local function HasActive(name, window)
        for id in pairs(ZoneQuests(name)) do
            if QuestStatus(id) == "active" then
                for _, q in ipairs((QuestsIn(name, window, level))) do
                    if QuestStatus(q.id) == "active" then return true end
                end
                return false
            end
        end
        return false
    end
    for _, zone in ipairs(finderZones) do
        local info = ZoneInfo(zone.name)
        local side = info and info.side
        local otherSide = side and mine and side ~= mine
        local window = ZoneLevelGuideDB.hideHigh and { 0, level + QUEST_WINDOW + range } or nil
        if otherSide and info.neutralTown then
            for _, q in ipairs((QuestsIn(zone.name, window, level))) do
                if q.side ~= side and QuestStatus(q.id) ~= "done" then otherSide = false break end
            end
        end
        local inRange = level >= zone.minLevel - range and level <= zone.maxLevel + range
        -- A PvP zone is a place to fight, not to level: shown once it has a quest.
        -- So is one we do not know: the finder files some dungeons with the
        -- zones, and a dungeon's quests are recorded where they are taken.
        -- A new zone shows once a quest has been recorded there.
        local empty = (not info or info.pvp) and not next(ZoneQuests(zone.name))
        local listed = inRange and not empty and not (otherSide and ZoneLevelGuideDB.hideOtherSide)
            and not NothingLeft(zone.name, window)
        if listed or HasActive(zone.name, window) then
            table.insert(shown, { name = zone.name, minLevel = zone.minLevel, maxLevel = zone.maxLevel,
                window = window })
        end
    end

    -- A shared starting zone the finder leaves out (Zephras Isle for a Horde
    -- character) spans the levels of the quests recorded there.
    local listed = {}
    for _, zone in ipairs(finderZones) do listed[NormalName(zone.name)] = true end
    for name, info in pairs(ZONES) do
        if info.shared and not listed[NormalName(name)] then
            local low, high
            for _, q in pairs(ZoneQuests(name)) do
                if q.level and not q.classic then
                    low = math.min(low or q.level, q.level)
                    high = math.max(high or q.level, q.level)
                end
            end
            local window = ZoneLevelGuideDB.hideHigh and { 0, level + QUEST_WINDOW + range } or nil
            if low and level >= low - range and level <= high + range and not NothingLeft(name, window) then
                table.insert(shown, { name = name, minLevel = low, maxLevel = high, window = window })
            end
        end
    end

    table.sort(shown, function(a, b)
        if a.minLevel ~= b.minLevel then return a.minLevel < b.minLevel end
        return a.name < b.name
    end)

    -- Then the cities with a quest not handed in and not too far above you,
    -- each spanning the levels of those quests. Below you there is no limit
    -- of its own: grey quests follow the minimap's "Low Level Quests", as in
    -- the zones.
    local window = { 0, level + QUEST_WINDOW + range }
    local cityNames = {}
    for name, info in pairs(ZONES) do
        if info.city and not (info.side and mine and info.side ~= mine and ZoneLevelGuideDB.hideOtherSide) then
            table.insert(cityNames, name)
        end
    end
    table.sort(cityNames)
    for _, name in ipairs(cityNames) do
        local low, high
        for _, q in ipairs((QuestsIn(name, window, level))) do
            -- Only a quest with a known level can say what the city spans.
            if q.level and not IsBook(q) and QuestStatus(q.id) ~= "done" then
                low = math.min(low or q.level, q.level)
                high = math.max(high or q.level, q.level)
            end
        end
        if low then
            table.insert(shown, { name = name, city = true, window = window, minLevel = low, maxLevel = high })
        end
    end

    local grey = ns.Grey.TakeOut(shown, level)

    -- Your professions' quests from every zone, at the bottom while one of
    -- them is open in your level window; the secondary skills share a group.
    local groups, groupNames = {}, {}
    for name in pairs(Skills.Player() or {}) do
        local group = Skills.Group(name)
        if not groups[group] and next(ZoneQuests(group)) then
            groups[group] = true
            table.insert(groupNames, group)
        end
    end
    table.sort(groupNames, function(a, b)
        if (a == Skills.SECONDARY_GROUP) ~= (b == Skills.SECONDARY_GROUP) then return b == Skills.SECONDARY_GROUP end
        return a < b
    end)
    for _, name in ipairs(groupNames) do
        for _, q in ipairs((QuestsIn(name, window, level))) do
            if QuestStatus(q.id) ~= "done" then
                table.insert(shown, { name = name, gathered = true, profession = true, window = window })
                break
            end
        end
    end

    -- Your class's quests from every zone, at the top while one of them is
    -- not handed in. No level window of its own: a class quest shows once
    -- you can take it, or once the margin reaches it.
    local class = PlayerClass()
    local className = class and (Class.NAME[class] or class)
    if className then
        for _, q in ipairs((QuestsIn(className, nil, level))) do
            if QuestStatus(q.id) ~= "done" then
                table.insert(shown, 1, { name = className, gathered = true, class = class })
                break
            end
        end
    end

    -- A holiday that is on, with a quest not handed in, goes first.
    local holidays = {}
    for _, q in pairs(AllQuests()) do
        if q.holiday then holidays[q.holiday] = true end
    end
    local names = {}
    for name in pairs(holidays) do table.insert(names, name) end
    table.sort(names, function(a, b) return a > b end)
    for _, name in ipairs(names) do
        for _, q in ipairs((QuestsIn(name, window, level))) do
            if QuestStatus(q.id) ~= "done" then
                table.insert(shown, 1, { name = name, holiday = true, gathered = true, window = window })
                break
            end
        end
    end

    if #grey > 0 and ns.Grey.Mode() == "group" then
        table.insert(shown, { name = "Hidden", gathered = true, zones = grey })
    end
    return shown
end

local emptyText = TrackFont(content:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall"))
emptyText:SetPoint("TOPLEFT", 4, -LIST_PAD)
emptyText:SetJustifyH("LEFT")

function RefreshList(levelOverride)
    if not ZoneLevelGuideDB then return end
    local level = levelOverride or (UnitLevel and UnitLevel("player")) or 1
    local range = ZoneLevelGuideDB.range or DEFAULT_RANGE
    rangeLabel:SetText(Styled() and ("Level %d \194\183 margin \194\177%d"):format(level, range)
        or ("Level %d, +/- %d"):format(level, range))
    LayoutPanel()

    local query = frame.Search.Query()
    local zones = not query and ShownZones(level) or nil
    local entries = query and frame.Search.Entries(query, level) or {}
    local function AddZone(zone)
        table.insert(entries, { zone = zone })
        if zone.zones and ZoneLevelGuideDB.expanded[zone.name] then
            for _, inner in ipairs(zone.zones) do AddZone(inner) end
        elseif ZoneLevelGuideDB.expanded[zone.name] then
            local quests = QuestsIn(zone.name, zone.window, level)
            -- A holiday's quests side by side with others in the same zone.
            if zone.holiday then
                table.sort(quests, function(a, b)
                    local az, bz = a.listZone or a.zone or "", b.listZone or b.zone or ""
                    if az ~= bz then return az < bz end
                    return (a.title or "") < (b.title or "")
                end)
            end
            for _, q in ipairs(quests) do
                table.insert(entries, { quest = q, under = zone })
            end
        end
    end
    for _, zone in ipairs(zones or {}) do AddZone(zone) end

    if query then
        emptyText:SetText(("No quest matches \"%s\"."):format(query))
        ShowIf(emptyText, #entries == 0)
    elseif zones == nil then
        emptyText:SetText("The Group Finder has not answered yet.")
        emptyText:Show()
    elseif #zones == 0 then
        emptyText:SetText("No zone fits your level.")
        emptyText:Show()
    else
        emptyText:Hide()
    end

    for pass = 1, 2 do
        local width = ListWidth()
        local y = LIST_PAD
        for i, entry in ipairs(entries) do
            local row = GetOrCreateRow(i)
            row:SetWidth(width)
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -y)
            if entry.zone then DrawZoneRow(row, entry.zone, level) else DrawQuestRow(row, entry.quest, level, entry.under) end
            if entry.faded then row:SetAlpha(math.min(row:GetAlpha() or 1, frame.Search.FADED)) end
            local height = RowHeight(row.text)
            row:SetHeight(height)
            row:Show()
            y = y + height
        end
        for i = #entries + 1, #rowPool do rowPool[i]:Hide() end
        content:SetSize(width, math.max(1, y))
        local visible = scrollFrame:GetHeight() or 0
        if not ShowScrollBar(visible > 0 and y > visible) or pass == 2 then break end
    end
    frame.Collapse.HideBody()
end

ns.RefreshList = RefreshList

local function ApplyLook()
    ApplyStyle()
    ApplyFont()
    RefreshList()
end

local function SetRange(n)
    ZoneLevelGuideDB.range = math.max(0, math.min(15, math.floor(n)))
    RefreshList()
    return ZoneLevelGuideDB.range
end

local function SetStyle(name)
    if not STYLES[name] then return nil end
    ZoneLevelGuideDB.style = name
    ApplyLook()
    return name
end

local function SetFontSize(size)
    ZoneLevelGuideDB.fontSize = math.max(MIN_FONT_SIZE, math.min(MAX_FONT_SIZE, math.floor(size)))
    ApplyLook()
    return ZoneLevelGuideDB.fontSize
end

local function SetBackgroundAlpha(percent)
    percent = math.max(0, math.min(100, math.floor(percent)))
    ZoneLevelGuideDB.bgAlpha = percent / 100
    ApplyLook()
    return percent
end

-- The title bar's own opacity; nil lets it follow the list's again.
function ns.SetBarAlpha(percent)
    ZoneLevelGuideDB.barAlpha = percent and math.max(0, math.min(100, math.floor(percent))) / 100 or nil
    ApplyLook()
end

function ns.BarAlphaText()
    local own = ZoneLevelGuideDB.barAlpha
    return own and ("%d%% opaque"):format(math.floor(own * 100 + 0.5)) or "as the list"
end

-- /... baralpha <n>, or "list" to follow the list. False when it is neither.
function ns.BarAlphaCommand(arg)
    local n = tonumber(arg)
    if not n and arg ~= "list" then return false end
    ns.SetBarAlpha(n)
    return true
end

local function Close()
    frame:Hide()
    ZoneLevelGuideDB.shown = false
end

closeBtn:SetScript("OnClick", Close)
plainClose:SetScript("OnClick", Close)
plusBtn:SetScript("OnClick", function() SetRange((ZoneLevelGuideDB.range or DEFAULT_RANGE) + 1) end)
minusBtn:SetScript("OnClick", function() SetRange((ZoneLevelGuideDB.range or DEFAULT_RANGE) - 1) end)
plainPlus:SetScript("OnClick", function() SetRange((ZoneLevelGuideDB.range or DEFAULT_RANGE) + 1) end)
plainMinus:SetScript("OnClick", function() SetRange((ZoneLevelGuideDB.range or DEFAULT_RANGE) - 1) end)

-- ------------------------------------------------------------
-- Docking
--
-- The panels of DungeonLevelGuide, TurnInQueue and ZoneLevelGuide snap
-- together when one is dropped within SNAP pixels of another's edge, and
-- then move as one: the upper (or left) panel carries the one below (or to
-- its right) by anchoring it. Dragging a docked panel pulls it loose, taking
-- anything docked under it along.
--
-- Nothing about the docking is saved -- SavedVariables do not come back in
-- the beta -- but the client's own layout memory puts each panel back where
-- it was, so shortly after login a panel that stands edge to edge with
-- another is docked again. (Copied between the three addons, which cannot
-- share a file.)
-- ------------------------------------------------------------

-- One table rather than a dozen locals: the main chunk of a WoW addon may
-- hold no more than 200, and DungeonLevelGuide is close to that.
local Dock = {
    FRAMES = { "DungeonLevelGuideFrame", "TurnInQueueFrame", "ZoneLevelGuideFrame" },
    SNAP = 12,
    GAP = 4,
    REDOCK_TOLERANCE = 2,
}

function Dock.Edges(f)
    if not (f and f.GetLeft) then return nil end
    local left, right, top, bottom = f:GetLeft(), f:GetRight(), f:GetTop(), f:GetBottom()
    if left and right and top and bottom then return left, right, top, bottom end
    return nil
end

-- The panel `f` is anchored to, when it is one of the docking panels.
function Dock.Parent(f)
    local _, relativeTo = f:GetPoint(1)
    if not relativeTo then return nil end
    for _, name in ipairs(Dock.FRAMES) do
        if relativeTo == _G[name] then return relativeTo end
    end
    return nil
end

-- Whether `f` hangs, directly or further down a chain, from `other`.
function Dock.CarriedBy(f, other)
    local current = f
    for _ = 1, #Dock.FRAMES do
        current = Dock.Parent(current)
        if not current then return false end
        if current == other then return true end
    end
    return false
end

function Dock.Attach(child, parent, side)
    child:ClearAllPoints()
    if side == "below" then
        child:SetPoint("TOPLEFT", parent, "BOTTOMLEFT", 0, -Dock.GAP)
    else
        child:SetPoint("TOPLEFT", parent, "TOPRIGHT", Dock.GAP, 0)
    end
end

-- Pins `f` where it stands, to the screen instead of to a panel.
function Dock.Detach(f)
    local left, _, top = Dock.Edges(f)
    if not left then return end
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left, top)
end

-- Joins `f` to a panel whose edge it lies along. `f` below or right of the
-- other hangs from it; above or left, the other hangs from `f` -- unless the
-- other already hangs from something, which it then stays with.
function Dock.Try(f, tolerance)
    local fl, fr, ft, fb = Dock.Edges(f)
    if not fl then return false end
    local reach = tolerance + Dock.GAP
    for _, name in ipairs(Dock.FRAMES) do
        local other = _G[name]
        if other and other ~= f and other:IsShown() then
            local ol, oright, ot, ob = Dock.Edges(other)
            if ol then
                local sideBySideX = fl < oright and ol < fr
                local sideBySideY = fb < ot and ob < ft
                if sideBySideX and math.abs(ft - ob) <= reach and not Dock.CarriedBy(other, f) then
                    Dock.Attach(f, other, "below")
                    return true
                elseif sideBySideY and math.abs(fl - oright) <= reach and not Dock.CarriedBy(other, f) then
                    Dock.Attach(f, other, "right")
                    return true
                elseif sideBySideX and math.abs(fb - ot) <= reach
                    and not Dock.Parent(other) and not Dock.CarriedBy(f, other) then
                    Dock.Attach(other, f, "below")
                    return true
                elseif sideBySideY and math.abs(fr - ol) <= reach
                    and not Dock.Parent(other) and not Dock.CarriedBy(f, other) then
                    Dock.Attach(other, f, "right")
                    return true
                end
            end
        end
    end
    return false
end

function Dock.BeginDrag(f)
    if Dock.Parent(f) then Dock.Detach(f) end
    f:StartMoving()
end

function Dock.EndDrag(f)
    f:StopMovingOrSizing()
    if f:GetFrameLevel() < 300 then f:SetFrameLevel(300) end
    Dock.Try(f, Dock.SNAP)
end

-- Sizing by hand rather than with StartSizing, so the corner can stop at
-- another panel's right or bottom edge on its way past it.
function Dock.SnapSize(f, width, height)
    local left, _, top = Dock.Edges(f)
    if not left then return width, height end
    local right, bottom = left + width, top - height
    local bestX, bestY = Dock.SNAP, Dock.SNAP
    for _, name in ipairs(Dock.FRAMES) do
        local other = _G[name]
        if other and other ~= f and other:IsShown() and not Dock.CarriedBy(other, f) then
            local _, oright, _, obottom = Dock.Edges(other)
            if oright then
                if math.abs(right - oright) <= bestX then
                    bestX = math.abs(right - oright)
                    width = oright - left
                end
                if math.abs(bottom - obottom) <= bestY then
                    bestY = math.abs(bottom - obottom)
                    height = top - obottom
                end
            end
        end
    end
    return width, height
end

function Dock.Bounds(f)
    local minW, minH, maxW, maxH
    if f.GetResizeBounds then
        minW, minH, maxW, maxH = f:GetResizeBounds()
    elseif f.GetMinResize then
        minW, minH = f:GetMinResize()
        maxW, maxH = f:GetMaxResize()
    end
    local function limit(v) return (v and v > 0) and v or math.huge end
    return minW or 0, minH or 0, limit(maxW), limit(maxH)
end

function Dock.BeginSize(f, grip)
    if not Dock.Parent(f) then Dock.Detach(f) end
    local scale = f:GetEffectiveScale()
    local x0, y0 = GetCursorPosition()
    local w0, h0 = f:GetWidth(), f:GetHeight()
    local minW, minH, maxW, maxH = Dock.Bounds(f)
    grip:SetScript("OnUpdate", function()
        local x, y = GetCursorPosition()
        local w, h = Dock.SnapSize(f, w0 + (x - x0) / scale, h0 - (y - y0) / scale)
        f:SetSize(math.max(minW, math.min(maxW, w)), math.max(minH, math.min(maxH, h)))
    end)
end

function Dock.EndSize(grip)
    grip:SetScript("OnUpdate", nil)
end

-- After login, once the client has put the panels back.
function Dock.RedockSoon(f)
    if C_Timer and C_Timer.After then
        C_Timer.After(1, function() Dock.Try(f, Dock.REDOCK_TOLERANCE) end)
    end
end

titleBar:SetScript("OnDragStart", function() Dock.BeginDrag(frame) end)
titleBar:SetScript("OnDragStop", function()
    Dock.EndDrag(frame)
    if frame.SetUserPlaced then frame:SetUserPlaced(true) end
    ns.Layouts.Own()
    SavePosition()
end)
-- ------------------------------------------------------------
-- Collapse
--
-- Folds the panel up to its title bar, like Blizzard's quest tracker. What
-- is below the title is hidden rather than clipped, so nothing folded away
-- can be clicked; a redraw that shows something again is undone by
-- HideBody. (Copied between the three addons.)
-- ------------------------------------------------------------

function frame.Collapse.HideBody()
    if not (ZoneLevelGuideDB and ZoneLevelGuideDB.collapsed) then return end
    for _, child in ipairs({ frame:GetChildren() }) do
        if child ~= titleBar and child:IsShown() then
            child:Hide()
            frame.Collapse.hidden[child] = true
        end
    end
    for _, region in ipairs({ frame:GetRegions() }) do
        if region:GetObjectType() == "FontString" and region:IsShown() then
            region:Hide()
            frame.Collapse.hidden[region] = true
        end
    end
end

-- The resize bounds would otherwise stop the panel at its minimum height.
function frame.Collapse.SetMinHeight(height)
    if frame.GetResizeBounds then
        local minW, _, maxW, maxH = frame:GetResizeBounds()
        frame:SetResizeBounds(minW, height, maxW, maxH)
    elseif frame.SetMinResize then
        frame:SetMinResize((frame:GetMinResize()), height)
    end
end

function frame.Collapse.Apply()
    local db = ZoneLevelGuideDB
    if not db then return end
    frame.Collapse.Paint()
    ApplyBackground()
    if not frame.Collapse.minHeight then
        local _, minHeight = Dock.Bounds(frame)
        frame.Collapse.minHeight = minHeight
    end
    local barHeight = titleBar:GetHeight()
    if db.collapsed then
        -- Anchored by its top-left corner, so it folds upward.
        if not Dock.Parent(frame) then Dock.Detach(frame) end
        local height = frame:GetHeight() or 0
        if height > barHeight + 20 then db.expandedHeight = height end
        frame.Collapse.SetMinHeight(barHeight)
        frame.Collapse.HideBody()
        frame:SetHeight(barHeight)
    elseif frame.Collapse.folded then
        if not Dock.Parent(frame) then Dock.Detach(frame) end
        for region in pairs(frame.Collapse.hidden) do region:Show() end
        frame.Collapse.hidden = {}
        frame.Collapse.SetMinHeight(frame.Collapse.minHeight)
        frame:SetHeight(db.expandedHeight or (db.size and db.size.height) or 320)
    end
    frame.Collapse.folded = db.collapsed and true or false
end

frame.Collapse.button:SetScript("OnClick", function()
    ZoneLevelGuideDB.collapsed = not ZoneLevelGuideDB.collapsed or nil
    frame.Collapse.Apply()
    RefreshList()
end)

resizeGrip:SetScript("OnMouseDown", function() Dock.BeginSize(frame, resizeGrip) end)
resizeGrip:SetScript("OnMouseUp", function()
    Dock.EndSize(resizeGrip)
    if frame.SetUserPlaced then frame:SetUserPlaced(true) end
    ns.Layouts.Own()
    SaveSize()
    RefreshList()
end)
frame:SetScript("OnSizeChanged", function() RefreshList() end)

-- ------------------------------------------------------------
-- Options > AddOns
-- ------------------------------------------------------------

local settingsCategory

-- A group's heading on the options page, with a line out to the edge. Returns
-- where the group's first row goes. (Copied between the three addons.)
function ns.OptionsHeading(page, y, text)
    local label = page:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    label:SetPoint("TOPLEFT", 14, y - 6)
    label:SetText(text)
    local line = page:CreateTexture(nil, "ARTWORK")
    line:SetColorTexture(1, 0.82, 0, 0.25)
    line:SetHeight(1)
    line:SetPoint("LEFT", label, "RIGHT", 8, 0)
    line:SetPoint("RIGHT", page, "RIGHT", -16, 0)
    page.headings = page.headings or {}
    table.insert(page.headings, label)
    return y - 24
end

-- The options page scrolls when it is taller than the window. The controls
-- go on the returned body, and `build` returns how far down they reach.
-- (Copied between the three addons.)
function ns.OptionsScroll(page, name, build)
    local scroll = CreateFrame("ScrollFrame", name, page, "UIPanelScrollFrameTemplate")
    scroll.scrollBarHideable = true
    scroll:SetPoint("TOPLEFT", 0, -4)
    scroll:SetPoint("BOTTOMRIGHT", -28, 4)
    local body = CreateFrame("Frame", nil, scroll)
    body:Hide()
    body:SetSize(600, 600)
    scroll:SetScrollChild(body)
    page.body = body
    body:SetHeight(-build(body))

    -- The open lists would be cut off at the scroll frame's edge, so they
    -- belong to the page, and close when it scrolls.
    local lists = { body.styleDropdown.list, body.layoutDropdown.list }
    for _, list in ipairs(lists) do
        list:SetParent(page)
        list:SetFrameStrata("FULLSCREEN_DIALOG")
    end
    scroll:HookScript("OnVerticalScroll", function()
        for _, list in ipairs(lists) do list:Hide() end
    end)

    local function Fit()
        local width, height = scroll:GetWidth() or 0, scroll:GetHeight() or 0
        if width > 0 then body:SetWidth(width) end
        local bar = _G[name .. "ScrollBar"]
        if bar then
            if body:GetHeight() > height + 1 then bar:Show() else bar:Hide() end
        end
    end
    scroll:HookScript("OnSizeChanged", Fit)
    page:SetScript("OnShow", function() body:Show(); Fit() end)
    page:SetScript("OnHide", function() body:Hide() end)
    return body
end

local function BuildSettingsPage(page)
    local heading = page:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    heading:SetPoint("TOPLEFT", 16, -16)
    heading:SetText("Zone Level Guide")
    local hint = page:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    hint:SetPoint("LEFT", heading, "RIGHT", 12, -1)
    hint:SetText("Settings are saved per character.")

    local boxes = {}
    local y = -40
    local function Checkbox(key, label)
        local box = CreateFrame("CheckButton", "ZoneLevelGuideSettings" .. key .. "Check", page,
            "UICheckButtonTemplate")
        box:SetPoint("TOPLEFT", 10, y)
        box:SetSize(24, 24)
        local text = page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        text:SetPoint("LEFT", box, "RIGHT", 2, 0)
        text:SetText(label)
        box:SetScript("OnClick", function(self)
            ZoneLevelGuideDB[key] = self:GetChecked() and true or false
            if key == "shown" then ShowIf(frame, ZoneLevelGuideDB.shown) end
            if key == "hideInRaid" then ns.RaidHide.Apply() end
            if key == "questCount" then ns.UpdateTitle() end
            RefreshList()
        end)
        boxes[key] = box
        page[key] = box
        page[key .. "Label"] = text
        y = y - 23
    end

    y = ns.OptionsHeading(page, y, "Panel")
    Checkbox("shown", "Show the zone list")
    Checkbox("hideInRaid", "Hide the zone list in a raid group")
    Checkbox("questCount", "Show how many quests are in your log (12/40) in the title bar")
    Checkbox("openMap", "Open the map when you click a zone or quest (can cause blocked-action errors)")

    y = ns.OptionsHeading(page, y, "Quests")
    Checkbox("hideOtherSide", "Hide the other faction's own zones and quests")
    Checkbox("hideDone", "Hide recorded quests you have handed in")
    Checkbox("hideHigh", "Hide quests more than 5 levels above you")
    Checkbox("hideProfession", "Hide quests for professions you don't have")
    Checkbox("hideAboveSkill", "Hide profession quests above your skill (otherwise red, up to 10 above)")

    y = ns.OptionsHeading(page, y, "Quest chains")
    Checkbox("hideChainSteps", "Hide chain steps until the quest before is done (always, without chain help)")
    Checkbox("chainHelp", "Help find quest chains: show every quest, and mark ones that may follow another")

    -- `x` is where the row starts: the look has two columns.
    local function Stepper(key, x, top, step, get, set)
        local label = page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        label:SetPoint("TOPLEFT", x, top)
        page[key] = label
        local minus = CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
        minus:SetSize(24, 20)
        minus:SetText("-")
        minus:SetPoint("TOPLEFT", x + 186, top + 5)
        minus:SetScript("OnClick", function() set(get() - step); page.refresh() end)
        local plus = CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
        plus:SetSize(24, 20)
        plus:SetText("+")
        plus:SetPoint("LEFT", minus, "RIGHT", 4, 0)
        plus:SetScript("OnClick", function() set(get() + step); page.refresh() end)
    end

    y = ns.OptionsHeading(page, y, "Zones")
    Checkbox("hideEmpty", "Hide zones with no quests left for you")
    Stepper("rangeLabel", 14, y - 6, 1, function() return ZoneLevelGuideDB.range or DEFAULT_RANGE end, SetRange)
    page.greyLabel = page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    page.greyLabel:SetPoint("TOPLEFT", 14, y - 30)
    page.greyLabel:SetText("Grey zones (you are above their levels)")
    page.greyButton = CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
    page.greyButton:SetSize(170, 20)
    page.greyButton:SetPoint("LEFT", page.greyLabel, "RIGHT", 10, 0)
    page.greyButton:SetScript("OnClick", function() ns.Grey.Set(); page.refresh() end)
    y = y - 50

    y = ns.OptionsHeading(page, y, "Look")
    local styleLabel = page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    styleLabel:SetPoint("TOPLEFT", 14, y - 6)
    styleLabel:SetText("Style")
    page.styleDropdown = StyleDropdown(page, 58, y - 1, function(name)
        SetStyle(name)
        page.refresh()
    end)
    Stepper("fontLabel", 14, y - 30, 1, FontSize, SetFontSize)
    Stepper("alphaLabel", 310, y - 6, 5, function() return (ZoneLevelGuideDB.bgAlpha or 0.75) * 100 end,
        SetBackgroundAlpha)
    Stepper("barAlphaLabel", 310, y - 30, 5,
        function() return (ZoneLevelGuideDB.barAlpha or ZoneLevelGuideDB.bgAlpha or 0.75) * 100 end, ns.SetBarAlpha)
    ns.Layouts.Controls(page, page.fontLabel)

    function page.refresh()
        for key, box in pairs(boxes) do box:SetChecked(ZoneLevelGuideDB[key] and true or false) end
        -- The Controller UI keeps the map closed whatever the box says.
        local bar = GamepadMainActionBarFrame
        local controller = (GamepadCinematicSkipButton or (bar and bar.IsShown and bar:IsShown())) and true or false
        -- Hidden rather than disabled: the Controller UI's cursor still lands on a
        -- disabled button, and clicking it froze the game.
        page.openMap:SetShown(not controller)
        page.openMapLabel:SetText(controller and "Open the map on a click -- not with the Controller UI"
            or "Open the map when you click a zone or quest (can cause blocked-action errors)")
        page.openMapLabel:SetTextColor(controller and 0.5 or 1, controller and 0.5 or 1, controller and 0.5 or 1)
        page.styleDropdown.Refresh(ZoneLevelGuideDB.style)
        page.greyButton:SetText(ns.Grey.LABEL[ns.Grey.Mode()])
        page.rangeLabel:SetText(("Levels beyond a zone's range: %d"):format(
            ZoneLevelGuideDB.range or DEFAULT_RANGE))
        page.fontLabel:SetText(("Text size: %d"):format(FontSize()))
        page.alphaLabel:SetText(("Background: %d%% opaque"):format(
            math.floor((ZoneLevelGuideDB.bgAlpha or 0.75) * 100 + 0.5)))
        page.barAlphaLabel:SetText("Title bar: " .. ns.BarAlphaText())
    end
    return y - 80
end

local function RegisterSettingsPage()
    if settingsCategory then return end
    local page = CreateFrame("Frame")
    -- A new frame starts shown, so the panel showing it the first time is no
    -- change and OnShow, which fills in the values, would not run.
    page:Hide()
    page.name = "Zone Level Guide"
    -- Built now rather than in OnShow: creating the controls while the panel
    -- was showing the page froze the game with the Controller UI.
    local body = ns.OptionsScroll(page, "ZoneLevelGuideSettingsScroll", BuildSettingsPage)
    body:SetScript("OnShow", function(self)
        self.refresh()
    end)
    if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
        local ok, category = pcall(Settings.RegisterCanvasLayoutCategory, page, page.name)
        if ok and category then
            pcall(Settings.RegisterAddOnCategory, category)
            settingsCategory = category
            return
        end
    end
    if InterfaceOptions_AddCategory then
        pcall(InterfaceOptions_AddCategory, page)
        settingsCategory = page
    end
end

-- ------------------------------------------------------------
-- Events
-- ------------------------------------------------------------

local eventFrame = CreateFrame("Frame")

-- One pcall each: RegisterEvent throws on a name the client does not know.
local EVENTS = {
    "ADDON_LOADED", "PLAYER_LOGOUT", "PLAYER_ENTERING_WORLD", "PLAYER_LEVEL_UP",
    "QUEST_DETAIL", "QUEST_ACCEPTED", "QUEST_TURNED_IN", "QUEST_REMOVED",
    "QUEST_COMPLETE", "QUEST_GREETING", "GOSSIP_SHOW", "QUEST_ACCEPT_CONFIRM",
    "LFG_LIST_AVAILABILITY_UPDATE", "LFG_UPDATE", "LFG_LOCK_INFO_RECEIVED",
    "MINIMAP_UPDATE_TRACKING", "SKILL_LINES_CHANGED", "CALENDAR_UPDATE_EVENT_LIST",
    "QUEST_LOG_UPDATE",
}
for _, event in ipairs(EVENTS) do
    pcall(eventFrame.RegisterEvent, eventFrame, event)
end

local LFG_EVENTS = { LFG_LIST_AVAILABILITY_UPDATE = true, LFG_UPDATE = true, LFG_LOCK_INFO_RECEIVED = true }

eventFrame:SetScript("OnEvent", function(_, event, ...)
    if event == "QUEST_LOG_UPDATE" then
        ns.UpdateTitle()
        ns.FillTexts()
        return
    end
    if event == "ADDON_LOADED" then
        if ... ~= ADDON_NAME then return end
        EnsureDB()
        -- Friends.lua: on once, so a friend who turns it off keeps it off.
        if ns.FRIENDS and not ZoneLevelGuideDB.friendsChainHelp then
            ZoneLevelGuideDB.chainHelp, ZoneLevelGuideDB.friendsChainHelp = true, true
            print(PREFIX .. "Help find quest chains is on: right-click a quest marked (chain?) to answer. /zlg chains turns it off.")
        end
        QuestsChanged()
        RestoreFrame()
        ns.Layouts.Remember()
        ApplyLook()
        RegisterSettingsPage()
    elseif event == "PLAYER_LOGOUT" then
        -- A panel moves when the one it hangs from is dragged or resized.
        if ZoneLevelGuideDB then SavePosition() end
    elseif event == "CALENDAR_UPDATE_EVENT_LIST" then
        Holiday.checked = {}
        QuestsChanged()
        RefreshList()
    elseif event == "PLAYER_ENTERING_WORLD" or LFG_EVENTS[event] then
        -- The calendar has no events until it has been opened once.
        if event == "PLAYER_ENTERING_WORLD" and C_Calendar and C_Calendar.OpenCalendar then
            pcall(C_Calendar.OpenCalendar)
        end
        ScanZones()
        RefreshList()
        if event == "PLAYER_ENTERING_WORLD" then Dock.RedockSoon(frame) end
    elseif event == "PLAYER_LEVEL_UP" then
        RefreshList(tonumber((...)))
    elseif event == "QUEST_DETAIL" then
        CatchGiver()
    elseif event == "QUEST_COMPLETE" then
        CatchHandIn()
    elseif event == "QUEST_GREETING" or event == "GOSSIP_SHOW" then
        MenuOpened()
    elseif event == "QUEST_ACCEPT_CONFIRM" then
        CatchSharedEscort()
    elseif event == "QUEST_TURNED_IN" then
        RecordHandIn((...))
        RefreshList()
    elseif event == "QUEST_ACCEPTED" then
        -- Classic passes (logIndex, questID), the modern client (questID).
        local first, second = ...
        if RecordQuest(type(second) == "number" and second or first) then RefreshList() end
    else
        RefreshList()
    end
end)

-- ------------------------------------------------------------
-- Slash commands
-- ------------------------------------------------------------

-- What a recording says that the harvested data did not: fields that differ
-- and fields it adds. A seeded record came from DungeonLevelGuide's list,
-- which is Classic's data, so this is where Forever turns out different.
local PLACE_TOLERANCE = 1.5

local function News(known, q)
    local news = {}
    if q.giver and known.giver and q.giver ~= known.giver then
        table.insert(news, ("giver was %s"):format(known.giver))
    end
    if q.level and known.level and q.level ~= known.level then
        table.insert(news, ("level was %d"):format(known.level))
    end
    if q.zone and known.zone and NormalName(q.zone) ~= NormalName(known.zone) then
        table.insert(news, ("zone was %s"):format(known.zone))
    elseif q.x and q.y and known.x and known.y
        and (math.abs(q.x - known.x) > PLACE_TOLERANCE or math.abs(q.y - known.y) > PLACE_TOLERANCE) then
        table.insert(news, ("place was %.0f, %.0f"):format(known.x, known.y))
    end
    for _, field in ipairs({ "giver", "level", "x" }) do
        if q[field] ~= nil and known[field] == nil then
            table.insert(news, ("adds %s"):format(field == "x" and "place" or field))
        end
    end
    return news
end

local function QuestReport()
    local session, harvested = 0, 0
    for _ in pairs(ZoneLevelGuideDB.quests) do session = session + 1 end
    for _ in pairs(ns.RECORDED_QUESTS or {}) do harvested = harvested + 1 end
    local classicData = ns.CLASSIC_QUESTS or {}
    print((PREFIX .. "%d quest%s recorded on this account, %d shipped with the addon."):format(
        session, session == 1 and "" or "s", harvested))
    local ids = {}
    for id in pairs(ZoneLevelGuideDB.quests) do table.insert(ids, id) end
    table.sort(ids)
    for _, id in ipairs(ids) do
        local q = ZoneLevelGuideDB.quests[id]
        local known = (ns.RECORDED_QUESTS and ns.RECORDED_QUESTS[id]) or classicData[id]
        if q.zone == nil then
            -- Only a note typed in this session.
            print(("  %d %s -- notes only%s%s%s"):format(id, (known and known.title) or "?",
                q.after and (", after " .. q.after) or "",
                q.needsQuest and (", unlocked by " .. table.concat(Chains.NeedsQuests(q), " and ")) or "",
                q.needs and (", needs: " .. q.needs) or ""))
        else
            local verdict = "|cff33ff33new|r"
            if known then
                local news = News(known, q)
                verdict = #news > 0 and ("|cffffd100news: %s|r"):format(table.concat(news, ", "))
                    or (known.classic and "|cff33ff33matches Classic|r" or "|cff999999known|r")
            end
            print(("  %d [%s] %s -- %s, %s%s -- %s"):format(id, tostring(q.level or "?"), q.title or "?",
                q.giver or "no giver", q.zone or "?",
                (q.x and q.y) and (" (%.1f, %.1f)"):format(q.x, q.y) or "", verdict))
        end
    end
end

SLASH_ZONELEVELGUIDE1 = "/zlg"
SlashCmdList["ZONELEVELGUIDE"] = function(input)
    local raw = (input or ""):gsub("^%s+", ""):gsub("%s+$", "")
    local msg = raw:lower()
    local cmd, arg = msg:match("^(%S*)%s*(.-)$")
    local rawArg = raw:match("^%S*%s*(.-)$") or ""

    if cmd == "" then
        ZoneLevelGuideDB.shown = not frame:IsShown()
        ShowIf(frame, ZoneLevelGuideDB.shown)
        if ZoneLevelGuideDB.shown then RefreshList() end
    elseif cmd == "range" and tonumber(arg) then
        print((PREFIX .. "zones up to %d levels beyond their range."):format(SetRange(tonumber(arg))))
    elseif cmd == "faction" then
        ZoneLevelGuideDB.hideOtherSide = not ZoneLevelGuideDB.hideOtherSide
        RefreshList()
        print(PREFIX .. (ZoneLevelGuideDB.hideOtherSide and "hiding the other faction's own zones."
            or "showing every zone, both factions'."))
    elseif cmd == "high" then
        ZoneLevelGuideDB.hideHigh = not ZoneLevelGuideDB.hideHigh
        RefreshList()
        print(PREFIX .. (ZoneLevelGuideDB.hideHigh and "hiding quests more than 5 levels above you."
            or "showing every quest in a zone, whatever its level."))
    elseif cmd == "profession" then
        ZoneLevelGuideDB.hideProfession = not ZoneLevelGuideDB.hideProfession
        RefreshList()
        print(PREFIX .. (ZoneLevelGuideDB.hideProfession and "hiding quests for professions you don't have."
            or "showing quests for professions you don't have, dimmed."))
    elseif cmd == "skill" then
        ZoneLevelGuideDB.hideAboveSkill = not ZoneLevelGuideDB.hideAboveSkill
        RefreshList()
        print(PREFIX .. (ZoneLevelGuideDB.hideAboveSkill and "hiding profession quests above your skill."
            or "showing profession quests up to 10 points above your skill, in red."))
    elseif cmd == "steps" then
        ZoneLevelGuideDB.hideChainSteps = not ZoneLevelGuideDB.hideChainSteps
        RefreshList()
        print(PREFIX .. (ZoneLevelGuideDB.hideChainSteps
            and "showing only the next step of each chain."
            or (Chains.Helps() and "showing every step of a chain."
                or "showing every step of a chain once chain help is on (/zlg chains).")))
    elseif cmd == "chains" then
        ZoneLevelGuideDB.chainHelp = not ZoneLevelGuideDB.chainHelp
        RefreshList()
        print(PREFIX .. (ZoneLevelGuideDB.chainHelp
            and "showing every quest and marking ones that may be part of a chain -- right-click one to answer."
            or "no longer marking possible chains; quests whose earlier steps aren't done are hidden."))
    elseif ns.EDITOR_COMMANDS and ns.EDITOR_COMMANDS[cmd] then
        ns.EDITOR_COMMANDS[cmd](rawArg)
        RefreshList()
    elseif cmd == "map" then
        ZoneLevelGuideDB.openMap = not ZoneLevelGuideDB.openMap
        print(PREFIX .. (ZoneLevelGuideDB.openMap and "a click opens the map."
            or "a click only sets the pin; open the map yourself."))
    elseif cmd == "empty" then
        ZoneLevelGuideDB.hideEmpty = not ZoneLevelGuideDB.hideEmpty
        RefreshList()
        print(PREFIX .. (ZoneLevelGuideDB.hideEmpty and "hiding zones with no quests left for you."
            or "showing every zone in range, with quests or not."))
    elseif cmd == "done" then
        ZoneLevelGuideDB.hideDone = not ZoneLevelGuideDB.hideDone
        RefreshList()
        print(PREFIX .. (ZoneLevelGuideDB.hideDone and "hiding quests you have handed in."
            or "showing quests you have handed in, dimmed."))
    elseif cmd == "style" then
        if SetStyle(arg) then
            print((PREFIX .. "style: %s."):format(STYLES[arg].label))
        else
            print((PREFIX .. "usage: /zlg style %s (now: %s)"):format(
                table.concat(STYLE_ORDER, "|"), ZoneLevelGuideDB.style or DEFAULT_STYLE))
        end
    elseif cmd == "font" and tonumber(arg) then
        print((PREFIX .. "font size %d."):format(SetFontSize(tonumber(arg))))
    elseif cmd == "alpha" and tonumber(arg) then
        print((PREFIX .. "background %d%% opaque."):format(SetBackgroundAlpha(tonumber(arg))))
    elseif cmd == "baralpha" and ns.BarAlphaCommand(arg) then
        print(PREFIX .. "title bar background: " .. ns.BarAlphaText() .. ".")
    elseif cmd == "grey" and (arg == "" or ns.Grey.LABEL[arg]) then
        ns.Grey.Set(arg ~= "" and arg or nil)
        print(PREFIX .. "grey zones: " .. ns.Grey.LABEL[ns.Grey.Mode()] .. ".")
    elseif cmd == "quests" then
        QuestReport()
    elseif cmd == "after" then
        -- /zlg after <previous>  or  /zlg after <quest> <previous>
        local first, second = arg:match("^(%d+)%s*(%d*)$")
        local questID, previous = nil, tonumber(first)
        if second and second ~= "" then questID, previous = tonumber(first), tonumber(second) end
        local id, q = AnnotationTarget(questID)
        if not (id and previous) then
            print(PREFIX .. "usage: /zlg after <previous questID> -- for the quest you took last,")
            print(PREFIX .. "   or: /zlg after <questID> <previous questID>")
        else
            q.after, q.afterTitle = previous, QuestTitle(previous)
            QuestsChanged()
            RefreshList()
            print((PREFIX .. "%s comes after %s."):format(QuestTitle(id), q.afterTitle))
        end
    elseif cmd == "needs" then
        -- /zlg needs <text>  or  /zlg needs <questID> <text>
        local questID, text = rawArg:match("^(%d+)%s+(.+)$")
        if not questID then text = rawArg end
        local id, q = AnnotationTarget(tonumber(questID))
        if not id or text == "" then
            print(PREFIX .. "usage: /zlg needs <text> -- for the quest you took last,")
            print(PREFIX .. "   or: /zlg needs <questID> <text>")
        else
            q.needs = text
            QuestsChanged()
            RefreshList()
            print((PREFIX .. "%s needs: %s"):format(QuestTitle(id), text))
        end
    elseif cmd == "position" then
        ns.Layouts.Command(arg)
    elseif cmd == "reset" then
        ZoneLevelGuideDB.point = nil
        ZoneLevelGuideDB.size = { width = DEFAULTS.size.width, height = DEFAULTS.size.height }
        if frame.SetUserPlaced then frame:SetUserPlaced(false) end
        RestoreFrame()
        print(PREFIX .. "position and size reset.")
    else
        print("|cff00ff00ZoneLevelGuide|r commands:")
        print("  /zlg              - show or hide the panel")
        print("  /zlg range <n>    - also show zones up to n levels beyond their range")
        print("  /zlg faction      - show or hide the other faction's own zones")
        print("  /zlg done         - show or hide recorded quests you have handed in")
        print("  /zlg empty        - show or hide zones with no quests left for you")
        print("  /zlg grey <mode>  - zones whose levels you are above: show, group (under Hidden) or hide")
        print("  /zlg map          - open the map on a click, or only set the pin")
        print("  /zlg high         - show or hide quests more than 5 levels above you")
        print("  /zlg profession   - show or hide quests for professions you don't have")
        print("  /zlg steps        - show only the next step of each chain, or every step")
        print("  /zlg chains       - help find quest chains: mark quests that may follow another")
        print("  /zlg quests       - list the quests recorded on this account")
        print("  /zlg after <id>   - the quest you took last comes after quest <id>")
        print("  /zlg needs <text> - what the quest you took last needs, e.g. an item")
        print("  /zlg style <name> - blizzard, flat, warm, elvui, details, pfui or minimal")
        print("  /zlg font <n>     - text size, 6-24")
        print("  /zlg alpha <n>    - how opaque the background is, 0-100")
        print("  /zlg baralpha <n> - the same for the title bar alone; list = as the list")
        print("  /zlg reset        - reset position and size")
    end
end
