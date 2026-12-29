-- HealerMana -- shows the mana of the healers in your group or raid, so the
-- tank or raid leader can tell whether to wait before the next pull.
--
-- Only members who picked the healer role count, each with a bar of their
-- own. Forever hands out mana -- others' and your own -- as secret values,
-- which an addon may show on a bar or in a text but not compare or add up, so
-- there is no average. The bar's colour comes from the client's own colour
-- curve for the same reason.

local ADDON_NAME, ns = ...

local DEFAULTS = {
    enabled = true,
    locked = false,
    bgAlpha = 0.75,
    textSize = 100, -- percent of the style's own size
    growUp = false, -- more healers make the frame taller upwards rather than downwards
    -- width and height stay nil until the frame is resized
    point = "TOP", relativePoint = "TOP", x = 0, y = -120,
    showDrinking = true, -- a cup on the bar of a healer who is drinking
    barColors = "level", -- "level", "custom", "mana" or "class"; see BAR_COLOR_MODES
    font = "style", -- a key in FONTS, or "lsm:<name>" for a LibSharedMedia font
    barTexture = "default", -- a key in BAR_TEXTURES, or "lsm:<name>"
    -- colorLow, colorMid, colorHigh (custom bar colours) and textColor stay
    -- nil, as hex, until picked: nil is the style's own
}
local MANA = 0 -- Enum.PowerType.Mana
local REFRESH_INTERVAL = 0.25
local LOW, MID = 30, 60 -- percent: below LOW is red, below MID yellow
local PADDING = 8
local MIN_SIZE, MAX_SIZE = 50, 200 -- text size, percent
local MAX_WIDTH, MAX_HEIGHT = 1200, 400
local ROW_GAP = 2
local MANA_BLUE = "0070de" -- a secret percentage without the client's colour curves
local DRINK_ICON = "Interface\\Icons\\INV_Drink_07" -- when the buff's own icon cannot be read

-- ------------------------------------------------------------
-- Styles
--
-- The same seven looks as DungeonLevelGuide, TurnInQueue and
-- ZoneLevelGuide, with the table copied as is from TurnInQueue so the
-- copies stay easy to compare. This frame only uses the fonts, the
-- background, the edges and a few of the colours.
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
    return STYLES[HealerManaDB and HealerManaDB.style] or STYLES[DEFAULT_STYLE]
end

-- true for the looks that bring their own fonts and palette.
local function Styled()
    return Style().body ~= nil
end

local function RGB(hex)
    return tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255,
        tonumber(hex:sub(5, 6), 16) / 255
end

local function Hex(r, g, b)
    local function byte(v) return math.floor(math.max(0, math.min(1, v)) * 255 + 0.5) end
    return string.format("%02x%02x%02x", byte(r), byte(g), byte(b))
end

-- "rrggbb" or "#rrggbb" as lower-case "rrggbb", else nil.
local function ParseHex(text)
    text = (text or ""):gsub("^#", ""):lower()
    if text:match("^%x%x%x%x%x%x$") then return text end
    return nil
end

local function IsSecret(v)
    return issecretvalue ~= nil and issecretvalue(v) == true
end

-- ------------------------------------------------------------
-- Fonts, bar textures and bar colours, picked on their own over the style
--
-- "style" keeps whatever the style brings. LibSharedMedia-3.0 is optional:
-- when another addon has loaded it, its fonts and bar textures are offered
-- too, as "lsm:<name>". It is looked up each time, since the addon that
-- brings it may load after this one.
-- ------------------------------------------------------------

local FONT_ORDER = { "style", "client", "alegreya", "barlow", "cinzel", "ptsans", "sourcesans" }
local FONTS = {
    style = { label = "Style's own" },
    client = { label = "Game default" },
    alegreya = { label = "Alegreya Sans", file = "AlegreyaSans-Regular.ttf" },
    barlow = { label = "Barlow Semi Condensed", file = "BarlowSemiCondensed-Regular.ttf" },
    cinzel = { label = "Cinzel", file = "Cinzel-SemiBold.ttf" },
    ptsans = { label = "PT Sans Narrow", file = "PT_Sans-Narrow-Web-Regular.ttf" },
    sourcesans = { label = "Source Sans 3", file = "SourceSans3-Regular.ttf" },
}

local BAR_TEXTURE_ORDER = { "default", "flat", "raid", "skills" }
local BAR_TEXTURES = {
    default = { label = "Blizzard", path = "Interface\\TargetingFrame\\UI-StatusBar" },
    flat = { label = "Flat", path = "Interface\\Buttons\\WHITE8X8" },
    raid = { label = "Raid frame", path = "Interface\\RaidFrame\\Raid-Bar-Hp-Fill" },
    skills = { label = "Skill bar", path = "Interface\\PaperDollInfoFrame\\UI-Character-Skills-Bar" },
}

local BAR_COLOR_ORDER = { "level", "custom", "mana", "class" }
local BAR_COLOR_MODES = {
    level = { label = "By mana (style's colours)" },
    custom = { label = "By mana (your colours)" },
    mana = { label = "Mana blue" },
    class = { label = "Class colour" },
}

local function LSM()
    return LibStub and LibStub("LibSharedMedia-3.0", true) or nil
end

-- A LibSharedMedia key's name, or nil for a key that is not one.
local function LSMName(key)
    return type(key) == "string" and key:match("^lsm:(.+)$") or nil
end

-- The entries for a picker: the built-in ones in order, then any from
-- LibSharedMedia of `mediaType`, sorted by name.
local function MediaItems(order, builtIn, mediaType)
    local items = {}
    for _, key in ipairs(order) do table.insert(items, { key = key, label = builtIn[key].label }) end
    local lsm = LSM()
    if lsm and lsm.List then
        local ok, names = pcall(lsm.List, lsm, mediaType)
        if ok and type(names) == "table" then
            for _, name in ipairs(names) do table.insert(items, { key = "lsm:" .. name, label = name }) end
        end
    end
    return items
end

local function MediaLabel(key, builtIn)
    if builtIn[key] then return builtIn[key].label end
    return LSMName(key) or "?"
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

-- A picker: a button naming the current choice that opens a list of them
-- all. Built from plain buttons because the client's own menu API has
-- changed between versions, and which one Forever has is unknown.
--
-- `Items()` gives the entries as { key, label }, asked again each time the
-- list opens, so LibSharedMedia entries added later show up. `LabelOf(key)`
-- names the current one on the button. Long lists wrap into columns.
local ROWS_PER_COLUMN = 20
local function ListDropdown(parent, x, y, width, Items, LabelOf, onPick)
    local dropdown = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    dropdown:SetSize(width, 20)
    dropdown:SetPoint("TOPLEFT", x, y)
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
    list.buttons = {}
    local current

    local function Paint()
        for _, item in ipairs(list.buttons) do
            if item:IsShown() and item.key == current then
                item.text:SetTextColor(1, 0.82, 0)
            else
                item.text:SetTextColor(0.9, 0.9, 0.9)
            end
        end
    end

    local function Fill()
        local items = Items()
        for i, entry in ipairs(items) do
            local item = list.buttons[i]
            if not item then
                item = CreateFrame("Button", nil, list)
                item:SetSize(width - 8, 18)
                local glow = item:CreateTexture(nil, "HIGHLIGHT")
                glow:SetAllPoints()
                glow:SetColorTexture(1, 1, 1, 0.12)
                item.text = item:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                item.text:SetPoint("LEFT", 6, 0)
                item.text:SetPoint("RIGHT", -2, 0)
                item.text:SetJustifyH("LEFT")
                item:SetScript("OnClick", function(self)
                    list:Hide()
                    onPick(self.key)
                end)
                list.buttons[i] = item
            end
            local column, row = math.floor((i - 1) / ROWS_PER_COLUMN), (i - 1) % ROWS_PER_COLUMN
            item:ClearAllPoints()
            item:SetPoint("TOPLEFT", 4 + column * (width - 4), -4 - row * 18)
            item.key = entry.key
            item.text:SetText(entry.label)
            item:Show()
        end
        for i = #items + 1, #list.buttons do list.buttons[i]:Hide() end
        local columns = math.max(1, math.ceil(#items / ROWS_PER_COLUMN))
        local rows = math.min(#items, ROWS_PER_COLUMN)
        list:SetSize(columns * (width - 4) + 4, rows * 18 + 8)
        Paint()
    end

    dropdown:SetScript("OnClick", function()
        if list:IsShown() then
            list:Hide()
        else
            Fill()
            list:Show()
        end
    end)
    dropdown:SetScript("OnHide", function() list:Hide() end)

    -- The current choice in gold, as the client marks a selected entry.
    function dropdown.Refresh(key)
        current = key
        dropdown:SetText(LabelOf(key))
        Paint()
    end

    return dropdown
end

-- The style picker, alphabetical by what the reader sees, not in STYLE_ORDER.
local function StyleDropdown(parent, x, y, onPick)
    local function Items()
        local items = {}
        for _, name in ipairs(STYLE_ORDER) do table.insert(items, { key = name, label = STYLES[name].label }) end
        table.sort(items, function(a, b) return a.label:lower() < b.label:lower() end)
        return items
    end
    local function LabelOf(key) return (STYLES[key] or STYLES[DEFAULT_STYLE]).label end
    return ListDropdown(parent, x, y, 150, Items, LabelOf, onPick)
end

local function Msg(fmt, ...)
    print("|cff7fbf7fHealerMana|r: " .. string.format(fmt, ...))
end

-- The colours the text needs, as |cff codes: the style's own, or for
-- "blizzard" the plain ones the frame had before styles.
-- With "your colours" picked, the bar's three levels are the player's own.
local function Colors()
    local style = Style()
    local c
    if not Styled() then
        c = { low = "ff4040", mid = "ffd040", high = "40ff40", dim = "909090", alert = "ff8080" }
    else
        local d = style.difficulty
        c = { low = d.impossible, mid = d.difficult, high = d.standard, dim = style.dim,
            alert = d.verydifficult, text = style.text }
    end
    local db = HealerManaDB
    if db and db.barColors == "custom" then
        c.low, c.mid, c.high = db.colorLow or c.low, db.colorMid or c.mid, db.colorHigh or c.high
    end
    return c
end

-- The unit's class colour as r, g, b, or nil when the client will not say.
local function ClassColor(unit)
    local ok, _, class = pcall(UnitClass, unit or "player")
    if not ok or class == nil or IsSecret(class) then return nil end
    local colors = CUSTOM_CLASS_COLORS or RAID_CLASS_COLORS
    local cc = colors and colors[class]
    if not cc then return nil end
    return cc.r, cc.g, cc.b
end

-- ------------------------------------------------------------
-- Drinking
--
-- A healer drinks out of combat, where the client usually hands out auras
-- as plain values. One it keeps secret is left alone: no cup rather than an
-- error. The buff is known by its spell ID or by its name in the client's
-- own language, taken from those same spells, with the buff's name in the
-- client languages as a last resort.
--
-- TODO: check these IDs against Forever's own drink buffs in game, e.g.
-- with /dump C_UnitAuras.GetAuraDataByIndex("player", 1, "HELPFUL") while
-- drinking, and add any that are missing.
-- ------------------------------------------------------------

local DRINK_SPELL_IDS = { 430, 431, 432, 1133, 1135, 1137, 22734, 27089, 43183, 57073 }
-- "Drink" as the clients name the buff: enUS, deDE, frFR, esES/esMX/ptBR,
-- itIT, ruRU, koKR, zhCN/zhTW. Unchecked in game, hence only the fallback.
local DRINK_NAMES = { "Drink", "Food & Drink", "Refreshment", "Trinken", "Boisson", "Beber",
    "Bere", "Питье", "Питьё", "음료", "喝水" }
local DRINK_IDS = {}
for _, id in ipairs(DRINK_SPELL_IDS) do DRINK_IDS[id] = true end

local function SpellName(id)
    if C_Spell and C_Spell.GetSpellName then
        local ok, name = pcall(C_Spell.GetSpellName, id)
        if ok then return name end
    end
    if GetSpellInfo then
        local ok, name = pcall(GetSpellInfo, id)
        if ok then return name end
    end
    return nil
end

-- Built once every spell has answered; until then asked again, since the
-- client may not know a spell's name the first time it is asked.
local drinkNames
local function DrinkNames()
    if drinkNames then return drinkNames end
    local names, complete = {}, true
    for _, name in ipairs(DRINK_NAMES) do names[name] = true end
    for _, id in ipairs(DRINK_SPELL_IDS) do
        local name = SpellName(id)
        if type(name) == "string" and not IsSecret(name) then
            names[name] = true
        else
            complete = false
        end
    end
    if complete then drinkNames = names end
    return names
end

local function AuraByIndex(unit, i)
    if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
        return C_UnitAuras.GetAuraDataByIndex(unit, i, "HELPFUL")
    end
    if UnitBuff then
        local name, icon, _, _, _, expirationTime, _, _, _, spellId = UnitBuff(unit, i)
        if name then return { name = name, icon = icon, expirationTime = expirationTime, spellId = spellId } end
    end
    return nil
end

-- true, the buff when `unit` is drinking, then how it was known: "id", or
-- "name" when only the name matched.
local function Drinking(unit)
    local names = DrinkNames()
    for i = 1, 40 do
        local aura = AuraByIndex(unit, i)
        if not aura then return false end
        local id, name = aura.spellId, aura.name
        if id ~= nil and not IsSecret(id) and DRINK_IDS[id] then return true, aura, "id" end
        if name ~= nil and not IsSecret(name) and names[name] then return true, aura, "name" end
    end
    return false
end

-- /hm drink check: whether your own buffs count as drinking and how, with
-- every buff listed, so a missing drink can be added by its ID.
local function CheckDrinking()
    local ok, drinking, _, how = pcall(Drinking, "player")
    if not ok then
        print("|cff7fbf7fHealerMana|r: could not read your buffs: " .. tostring(drinking))
        return
    end
    print("|cff7fbf7fHealerMana|r: " .. (drinking and ("drinking, known by its " .. how .. ".")
        or "not drinking, as far as the addon can tell."))
    for i = 1, 40 do
        local okAura, aura = pcall(AuraByIndex, "player", i)
        if not (okAura and aura) then break end
        local name = IsSecret(aura.name) and "<secret>" or tostring(aura.name)
        local id = IsSecret(aura.spellId) and "<secret>" or tostring(aura.spellId)
        print(("  %s #%s"):format(name, id))
    end
end

local function GroupUnits()
    local units = {}
    if IsInRaid and IsInRaid() then
        for i = 1, GetNumGroupMembers() do table.insert(units, "raid" .. i) end
    elseif IsInGroup and IsInGroup() then
        table.insert(units, "player")
        for i = 1, GetNumGroupMembers() - 1 do table.insert(units, "party" .. i) end
    end
    return units
end

-- An error is said once in the chat, not four times a second; the frame
-- goes on with what it could read.
local reported = {}
local function Report(err)
    err = tostring(err)
    if reported[err] then return end
    reported[err] = true
    print("|cff33ff99HealerMana|r: could not read the group: " .. err)
end
ns.Report = Report

-- A member with the healer role as { name, unit, percent, secret, dead,
-- offline }, or nil. percent is 0-100, and nil when unknown, e.g. a druid in
-- a shapeshift form on a client that still hands out plain numbers.
local function ReadHealer(unit)
    if not (UnitExists(unit) and UnitGroupRolesAssigned(unit) == "HEALER") then return nil end
    local h = { name = UnitName(unit) or "?", unit = unit }
    if UnitIsConnected and not UnitIsConnected(unit) then
        h.offline = true
    elseif UnitIsDeadOrGhost and UnitIsDeadOrGhost(unit) then
        h.dead = true
    elseif UnitPowerPercent and CurveConstants and CurveConstants.ScaleTo100 then
        h.percent = UnitPowerPercent(unit, MANA, false, CurveConstants.ScaleTo100)
        h.secret = issecretvalue ~= nil and issecretvalue(h.percent) or false
    else
        local max = UnitPowerMax(unit, MANA) or 0
        if max > 0 then h.percent = 100 * (UnitPower(unit, MANA) or 0) / max end
    end
    -- Nobody drinks in combat, and there Forever keeps auras secret: reading
    -- them throws "Auras cannot be accessed when secret", so they are left be.
    local inCombat = InCombatLockdown and InCombatLockdown()
    if HealerManaDB.showDrinking and not (h.offline or h.dead or inCombat) then
        local ok, drinking, aura = pcall(Drinking, unit)
        if ok then
            h.drinking = drinking
            if drinking then
                h.drinkIcon = aura.icon
                -- When the drink runs out, as GetTime(); 0 or a secret is
                -- no time, and the cup shows without one.
                local ends = aura.expirationTime
                if type(ends) == "number" and not IsSecret(ends) and ends > 0 then h.drinkEnds = ends end
            end
        elseif not tostring(drinking):find("secret", 1, true) then
            Report(drinking)
        end
    end
    return h
end

-- Every member with the healer role. One the client will not answer for
-- shows as "?" rather than leaving the frame empty.
local function Healers()
    if ns.testHealers then return ns.testHealers() end
    local healers = {}
    if not UnitGroupRolesAssigned then return healers end
    for _, unit in ipairs(GroupUnits()) do
        local ok, h = pcall(ReadHealer, unit)
        if not ok then
            Report(h)
            h = { name = (pcall(UnitName, unit) and UnitName(unit)) or unit }
        end
        if h then table.insert(healers, h) end
    end
    return healers
end
ns.Healers = Healers

local function Paint(hex, text)
    return "|cff" .. hex .. text .. "|r"
end

-- For a plain number: red below LOW, yellow below MID, else green.
local function LevelHex(percent)
    local c = Colors()
    return percent < LOW and c.low or percent < MID and c.mid or c.high
end

-- The same three colours for a secret percentage, through the client's own
-- colour curve, which may look at it where the addon may not. Nil without
-- curves. Rebuilt when the style changes.
local manaCurve
local function CurveColor(unit)
    if manaCurve == nil then
        local ok, curve = pcall(function()
            local c, curve = Colors(), C_CurveUtil.CreateColorCurve()
            if curve.SetType and Enum and Enum.LuaCurveType and Enum.LuaCurveType.Step then
                curve:SetType(Enum.LuaCurveType.Step)
            end
            curve:AddPoint(0, CreateColor(RGB(c.low)))
            curve:AddPoint(LOW / 100, CreateColor(RGB(c.mid)))
            curve:AddPoint(MID / 100, CreateColor(RGB(c.high)))
            return curve
        end)
        manaCurve = ok and curve or false
    end
    if not manaCurve then return nil end
    local ok, color = pcall(UnitPowerPercent, unit, MANA, false, manaCurve)
    return ok and color or nil
end

local frame = CreateFrame("Frame", "HealerManaFrame", UIParent)
frame:SetSize(200, 24)
frame:SetMovable(true)
frame:SetClampedToScreen(true)
frame:SetFrameStrata("MEDIUM")
frame:Hide()

local background = frame:CreateTexture(nil, "BACKGROUND")
background:SetAllPoints()
local edges = MakeEdges(frame, 0)
local outline = MakeEdges(frame, 3)
local accentLine = frame:CreateTexture(nil, "ARTWORK")
accentLine:SetPoint("TOPLEFT")
accentLine:SetPoint("TOPRIGHT")
accentLine:SetHeight(2)

-- Shown instead of the bars when no one has the healer role.
local label = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
label:SetPoint("CENTER")
label:SetJustifyH("CENTER")
local baseFile, baseSize, baseFlags = label:GetFont()
ns.frame, ns.label, ns.background = frame, label, background

-- One bar per healer, made as they are needed: the name on the left, the
-- mana on the right.
local rows = {}
ns.rows = rows
local rowCount = 1

-- The frame keeps one width, so it does not jump as the mana changes. The
-- smallest it can be is measured on these in the style's font, and only grows
-- if a name turns out wider still. A secret percentage cannot be measured,
-- so the widest one stands in for it.
local ruler = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
ruler:Hide()
local WIDEST = {
    "Healer mana: no healer role",
    "Wwwwwwwwwwww  100%",
}
local textWidth, textHeight, valueWidth = 0, 0, 0

local function Measure()
    textWidth, textHeight = 0, 0
    for _, text in ipairs(WIDEST) do
        ruler:SetText(text)
        textWidth = math.max(textWidth, ruler:GetStringWidth() or 0)
        textHeight = math.max(textHeight, ruler:GetStringHeight() or 0)
    end
    ruler:SetText("100%")
    valueWidth = ruler:GetStringWidth() or 0
end

-- The style's font when it loads, else the client's: a font file the client
-- cannot read makes SetFont answer false rather than throw.
--
-- A font picked on its own goes over the style's: one of ours, the game's,
-- or one from LibSharedMedia. The style's file and the game's are the
-- fallbacks, in that order.
local function FontChoice()
    local style = Style()
    local key = HealerManaDB.font or "style"
    local lsmName = LSMName(key)
    if lsmName then
        local lsm = LSM()
        local ok, file = false, nil
        if lsm then ok, file = pcall(lsm.Fetch, lsm, "font", lsmName, true) end
        if ok and file then return file, 0 end
    elseif key == "client" then
        return nil, 0
    elseif FONTS[key] and FONTS[key].file then
        return FONT_DIR .. FONTS[key].file, 2
    end
    if style.body then return FONT_DIR .. style.body, style.sizeBoost or 0 end
    return nil, 0
end

-- Returns the file and size that were set.
local function StyleText(text)
    local style = Style()
    local scale = (HealerManaDB.textSize or 100) / 100
    local file, boost = FontChoice()
    local size = math.floor(((baseSize or 12) + boost) * scale + 0.5)
    local ok, set = false, false
    if file then ok, set = pcall(text.SetFont, text, file, size, baseFlags or "") end
    if not ok or set == false then
        file, size = baseFile, math.floor((baseSize or 12) * scale + 0.5)
        pcall(text.SetFont, text, file, size, baseFlags)
    end
    local hex = HealerManaDB.textColor or style.text
    if hex then text:SetTextColor(RGB(hex)) else text:SetTextColor(1, 1, 1) end
    return file, size
end

-- A font file set directly has only its own letters, and Barlow, Cinzel and
-- the game's have no Cyrillic. The names get a family, where the client picks
-- the file by the letters. One per file and size.
local ALPHABETS = {
    { "korean", "Fonts\\2002.TTF" },
    { "simplifiedchinese", "Fonts\\ARKai_T.ttf" },
    { "traditionalchinese", "Fonts\\bLEI00D.ttf" },
    { "russian", "Fonts\\FRIZQT___CYR.TTF" },
}
local HAS_CYRILLIC = {
    [FONT_DIR .. "AlegreyaSans-Regular.ttf"] = true,
    [FONT_DIR .. "PT_Sans-Narrow-Web-Regular.ttf"] = true,
    [FONT_DIR .. "SourceSans3-Regular.ttf"] = true,
}
local families, familyCount = {}, 0

local function FontFamily(file, size)
    if not (CreateFontFamily and file) then return nil end
    local key = file .. "|" .. size
    if families[key] == nil then
        families[key] = false
        familyCount = familyCount + 1
        local flags = baseFlags or ""
        local members = { { alphabet = "roman", file = file, height = size, flags = flags } }
        for _, a in ipairs(ALPHABETS) do
            local own = a[1] == "russian" and HAS_CYRILLIC[file]
            table.insert(members, { alphabet = a[1], file = own and file or a[2], height = size, flags = flags })
        end
        local ok, family = pcall(CreateFontFamily, "HealerManaFont" .. familyCount, members)
        if ok and family then families[key] = family end
    end
    return families[key] or nil
end

local function StyleName(row, file, size)
    local family = FontFamily(file, size)
    if family and row.nameFamily ~= family then
        row.nameFamily = pcall(row.name.SetFontObject, row.name, family) and family or nil
        -- The font object brings its own.
        row.name:SetJustifyH("LEFT")
        row.name:SetShadowColor(0, 0, 0, 1)
        row.name:SetShadowOffset(1, -1)
    end
    if not family or row.nameFamily ~= family then
        row.nameFamily = nil
        StyleText(row.name)
        return
    end
    local hex = HealerManaDB.textColor or Style().text
    if hex then row.name:SetTextColor(RGB(hex)) else row.name:SetTextColor(1, 1, 1) end
end

local function BarTexture()
    local key = HealerManaDB.barTexture or "default"
    local lsmName = LSMName(key)
    if lsmName then
        local lsm = LSM()
        if lsm then
            local ok, path = pcall(lsm.Fetch, lsm, "statusbar", lsmName, true)
            if ok and path then return path end
        end
    end
    return (BAR_TEXTURES[key] or BAR_TEXTURES.default).path
end

local function StyleRow(row)
    local style = Style()
    StyleName(row, StyleText(row.value))
    if row.drinkTime then
        local file, size = row.value:GetFont()
        if not (file and pcall(row.drinkTime.SetFont, row.drinkTime, file, (size or 12) * 0.95, "OUTLINE")) then
            pcall(row.drinkTime.SetFont, row.drinkTime, baseFile, (baseSize or 12) * 0.95, "OUTLINE")
        end
        row.drinkTime:SetTextColor(1, 1, 1)
    end
    row:SetStatusBarTexture(BarTexture())
    local r, g, b = 0.1, 0.1, 0.1
    if style.xpTrack then r, g, b = RGB(style.xpTrack) end
    row.track:SetColorTexture(r, g, b, 0.9)
end

local function Row(i)
    if rows[i] then return rows[i] end
    local row = CreateFrame("StatusBar", nil, frame)
    row:SetMinMaxValues(0, 100)
    -- The cup for a healer who is drinking, between the name and the mana.
    row.drink = row:CreateTexture(nil, "OVERLAY")
    row.drink:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    row.drink:Hide()
    -- The seconds the drink has left, on the cup.
    row.drinkTime = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.drinkTime:SetPoint("CENTER", row.drink, "CENTER", 0, 0)
    row.drinkTime:Hide()
    row.track = row:CreateTexture(nil, "BACKGROUND")
    row.track:SetAllPoints()
    row.name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.name:SetPoint("LEFT", 4, 0)
    row.name:SetJustifyH("LEFT")
    row.value = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.value:SetPoint("RIGHT", -4, 0)
    row.value:SetJustifyH("RIGHT")
    rows[i] = row
    StyleRow(row)
    return row
end

local function RowHeight()
    return textHeight + 4
end

-- Top down in the group's order, whichever way the frame grows: that is
-- only which edge of it stays put.
local function Layout()
    for i, row in ipairs(rows) do
        local y = -(PADDING / 2 + (i - 1) * (RowHeight() + ROW_GAP))
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING, y)
        row:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -PADDING, y)
        row:SetHeight(RowHeight())
        -- Left of the widest the mana can be, so it does not move with it.
        local iconSize = math.max(8, RowHeight()) -- as tall as the bar
        row.drink:SetSize(iconSize, iconSize)
        row.drink:ClearAllPoints()
        row.drink:SetPoint("RIGHT", row, "RIGHT", -(4 + valueWidth + 4), 0)
    end
end

-- The room the cup takes on a bar, when it is turned on.
local function DrinkWidth()
    return HealerManaDB.showDrinking and (RowHeight() + 4) or 0
end

local function ApplyStyle()
    local style = Style()
    local r, g, b = 0, 0, 0
    if Styled() then r, g, b = RGB(style.bg) end
    background:SetColorTexture(r, g, b, HealerManaDB.bgAlpha * (style.bgScale or 1))
    PaintEdges(edges, style.edge)
    PaintEdges(outline, style.outline)
    if style.accentLine then
        accentLine:SetColorTexture(RGB(style.accentLine))
        accentLine:Show()
    else
        accentLine:Hide()
    end
    StyleText(label)
    StyleText(ruler)
    for _, row in ipairs(rows) do StyleRow(row) end
    manaCurve = nil
    Measure()
end

local function Place()
    local db = HealerManaDB
    frame:ClearAllPoints()
    frame:SetPoint(db.point, UIParent, db.relativePoint, db.x, db.y)
end

-- Top left against the bottom left of the screen, so a resize grows the frame
-- right and down from where it stands; growing upwards, its bottom left.
local function SavePosition()
    local db = HealerManaDB
    local left = frame:GetLeft()
    local edge = db.growUp and frame:GetBottom() or frame:GetTop()
    if not (left and edge) then return end
    db.point, db.relativePoint, db.x, db.y = db.growUp and "BOTTOMLEFT" or "TOPLEFT", "BOTTOMLEFT", left, edge
end

-- Changing the direction keeps the frame where it stands.
local function SetGrowUp(up)
    HealerManaDB.growUp = up and true or false
    SavePosition()
    Place()
end

-- The text, or the bars, are the smallest the frame can be.
local function MinSize()
    return textWidth + 2 * PADDING, rowCount * RowHeight() + (rowCount - 1) * ROW_GAP + PADDING
end

local function ApplySize()
    local minW, minH = MinSize()
    frame:SetSize(math.max(minW, HealerManaDB.width or 0), math.max(minH, HealerManaDB.height or 0))
end

local resizeGrip = CreateFrame("Button", nil, frame)
resizeGrip:SetSize(12, 12)
resizeGrip:EnableMouse(true)
resizeGrip.tex = resizeGrip:CreateTexture(nil, "OVERLAY")
resizeGrip.tex:SetAllPoints()
resizeGrip.tex:SetTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
ns.resizeGrip = resizeGrip

-- In the corner the frame grows towards.
local function PlaceGrip()
    resizeGrip:ClearAllPoints()
    if HealerManaDB.growUp then
        resizeGrip:SetPoint("TOPRIGHT", -1, -1)
    else
        resizeGrip:SetPoint("BOTTOMRIGHT", -1, 1)
    end
end

-- Sized by hand from the cursor, as in TurnInQueue, rather than with
-- StartSizing, whose bounds API differs between clients.
resizeGrip:SetScript("OnMouseDown", function()
    if HealerManaDB.locked then return end
    SavePosition()
    Place()
    local scale = frame:GetEffectiveScale()
    local x0, y0 = GetCursorPosition()
    local w0, h0 = frame:GetWidth(), frame:GetHeight()
    resizeGrip:SetScript("OnUpdate", function()
        local x, y = GetCursorPosition()
        HealerManaDB.width = math.min(MAX_WIDTH, w0 + (x - x0) / scale)
        local dy = (y - y0) / scale
        HealerManaDB.height = math.min(MAX_HEIGHT, h0 + (HealerManaDB.growUp and dy or -dy))
        ApplySize()
    end)
end)
resizeGrip:SetScript("OnMouseUp", function()
    resizeGrip:SetScript("OnUpdate", nil)
    -- What it ended up as: the cursor may have gone past the text's size.
    HealerManaDB.width, HealerManaDB.height = frame:GetWidth(), frame:GetHeight()
end)

-- One healer's bar. A secret percentage goes straight to the bar and the
-- text, which may show it; only a plain one is looked at here.
local function PaintDrink(row, h)
    if not (HealerManaDB.showDrinking and h.drinking) then
        row.drink:Hide()
        row.drinkTime:Hide()
        return
    end
    local left = h.drinkEnds and math.floor(h.drinkEnds - GetTime()) -- as the buff shows it
    if left and left > 0 then
        row.drinkTime:SetText(left)
        row.drinkTime:Show()
    else
        row.drinkTime:Hide()
    end
    -- The buff's own icon may be one the client keeps secret; a texture
    -- may still show it, and if not, the cup stands in.
    if not (h.drinkIcon and pcall(row.drink.SetTexture, row.drink, h.drinkIcon)) then
        row.drink:SetTexture(DRINK_ICON)
    end
    row.drink:Show()
end

-- The bar's colour by the mode picked: by mana level (the style's colours
-- or the player's own, through Colors()), mana blue, or the class colour.
local function PaintBar(row, h)
    local mode = HealerManaDB.barColors or "level"
    if mode == "mana" then
        row:SetStatusBarColor(RGB(MANA_BLUE))
        return
    end
    if mode == "class" then
        local r, g, b = ClassColor(h.unit)
        if r then row:SetStatusBarColor(r, g, b) else row:SetStatusBarColor(RGB(MANA_BLUE)) end
        return
    end
    local color = h.secret and h.unit and CurveColor(h.unit)
    if color then
        row:SetStatusBarColor(color:GetRGB())
    elseif h.secret then
        row:SetStatusBarColor(RGB(MANA_BLUE))
    else
        row:SetStatusBarColor(RGB(LevelHex(h.percent)))
    end
end

local function PaintRow(row, h)
    local c = Colors()
    row:Show()
    row.name:SetText(h.name)
    PaintDrink(row, h)
    if h.offline or h.dead or h.percent == nil then
        row:SetValue(0)
        row.value:SetText(h.offline and Paint(c.dim, "offline") or h.dead and Paint(c.alert, "dead")
            or Paint(c.dim, "?"))
        return
    end
    row:SetValue(h.percent)
    row.value:SetFormattedText("%.0f%%", h.percent)
    PaintBar(row, h)
end

-- What the bars look like in a group, for placing the frame outside one.
-- The second one drinks, so the cup can be seen and made room for.
local SAMPLE = { { name = "Healer", percent = 80 }, { name = "Healer", percent = 45, drinking = true } }

-- Unlocked, the frame also shows outside a group, so it can be put in place,
-- looking as it does in one so it can be sized to that. How to lock it is in
-- the tooltip, not the text, which would make it wider than it needs to be.
local function Refresh()
    if not HealerManaDB then return end
    local inGroup = (IsInGroup and IsInGroup()) or ns.testHealers ~= nil
    local show = HealerManaDB.enabled and (inGroup or not HealerManaDB.locked)
    frame:SetShown(show)
    if not show then return end
    resizeGrip:SetShown(not HealerManaDB.locked)
    PlaceGrip()
    local healers = SAMPLE
    if inGroup then
        local ok, found = pcall(Healers)
        if not ok then Report(found) end
        healers = ok and found or {}
    end
    if #healers == 0 then
        label:SetText(Paint(Colors().dim, "Healer mana: no healer role"))
        label:Show()
        textWidth = math.max(textWidth, label:GetStringWidth() or 0)
    else
        label:Hide()
    end
    for i, h in ipairs(healers) do
        local row = Row(i)
        local ok, err = pcall(PaintRow, row, h)
        if not ok then Report(err) end
        textWidth = math.max(textWidth, (row.name:GetStringWidth() or 0) + valueWidth + DrinkWidth() + 3 * PADDING)
    end
    for i = #healers + 1, #rows do rows[i]:Hide() end
    rowCount = math.max(1, #healers)
    Layout()
    ApplySize()
end
ns.Refresh = Refresh

-- nil for a name that is not a style.
local function SetStyle(name)
    if not STYLES[name] then return nil end
    HealerManaDB.style = name
    ApplyStyle()
    Refresh()
    return name
end

-- `percent` of the style's own size, clamped; nil for no number.
local function SetTextSize(percent)
    percent = tonumber(percent)
    if not percent then return nil end
    percent = math.floor(math.max(MIN_SIZE, math.min(MAX_SIZE, percent)) + 0.5)
    HealerManaDB.textSize = percent
    ApplyStyle()
    Refresh()
    return percent
end

-- A key in FONTS or "lsm:<name>"; nil for one that is neither.
local function SetFontChoice(key)
    if not (FONTS[key] or LSMName(key)) then return nil end
    HealerManaDB.font = key
    ApplyStyle()
    Refresh()
    return key
end

local function SetBarTexture(key)
    if not (BAR_TEXTURES[key] or LSMName(key)) then return nil end
    HealerManaDB.barTexture = key
    ApplyStyle()
    Refresh()
    return key
end

local function SetBarColors(mode)
    if not BAR_COLOR_MODES[mode] then return nil end
    HealerManaDB.barColors = mode
    ApplyStyle() -- the colour curve is built from Colors()
    Refresh()
    return mode
end

-- `which` is "low", "mid", "high" or "text"; nil `hex` goes back to the
-- style's. Picking a bar colour turns on "your colours".
local COLOR_KEYS = { low = "colorLow", mid = "colorMid", high = "colorHigh", text = "textColor" }
local function SetColor(which, hex)
    local key = COLOR_KEYS[which]
    if not key then return nil end
    HealerManaDB[key] = hex
    if hex and which ~= "text" then HealerManaDB.barColors = "custom" end
    ApplyStyle()
    Refresh()
    return which
end

local function ResetColors()
    for _, key in pairs(COLOR_KEYS) do HealerManaDB[key] = nil end
    if HealerManaDB.barColors == "custom" then HealerManaDB.barColors = "level" end
    ApplyStyle()
    Refresh()
end

-- The colour a swatch shows: the player's, else what the style would use.
local function CurrentColor(which)
    local key = COLOR_KEYS[which]
    if HealerManaDB[key] then return HealerManaDB[key] end
    if which == "text" then return Style().text or "ffffff" end
    return Colors()[which]
end

-- The client's colour picker, which has two APIs: SetupColorPickerAndShow on
-- newer clients, the fields on the frame itself on older ones. False when
-- neither works, so the caller can point to /hm color instead.
local function OpenColorPicker(hex, onPick, onCancel)
    if not ColorPickerFrame then return false end
    local r, g, b = RGB(hex)
    local function Picked()
        local nr, ng, nb = ColorPickerFrame:GetColorRGB()
        onPick(Hex(nr, ng, nb))
    end
    local function Cancelled() onCancel() end
    local ok = pcall(function()
        if ColorPickerFrame.SetupColorPickerAndShow then
            ColorPickerFrame:SetupColorPickerAndShow({
                r = r, g = g, b = b, hasOpacity = false,
                swatchFunc = Picked, cancelFunc = Cancelled,
            })
        else
            ColorPickerFrame.hasOpacity = false
            ColorPickerFrame.previousValues = { r, g, b }
            ColorPickerFrame.func = Picked
            ColorPickerFrame.cancelFunc = Cancelled
            ColorPickerFrame:SetColorRGB(r, g, b)
            ColorPickerFrame:Hide() -- so OnShow runs again
            ColorPickerFrame:Show()
        end
    end)
    return ok
end

-- The room for the cup is kept whether anyone drinks or not, so the frame
-- does not change size; turned off, the frame is measured again without it.
local function SetShowDrinking(on)
    HealerManaDB.showDrinking = on and true or false
    ApplyStyle()
    Refresh()
end

frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", function()
    if not HealerManaDB.locked then frame:StartMoving() end
end)
frame:SetScript("OnDragStop", function()
    frame:StopMovingOrSizing()
    SavePosition()
end)

-- The bars name every healer already; unlocked, the tooltip says how to
-- place the frame.
frame:SetScript("OnEnter", function()
    if HealerManaDB.locked then return end
    GameTooltip:SetOwner(frame, "ANCHOR_BOTTOM")
    GameTooltip:AddLine("Drag to move, drag the corner to resize.", 0.8, 0.8, 0.8)
    GameTooltip:AddLine("/hm lock when done; it then only shows in a group.", 0.8, 0.8, 0.8)
    GameTooltip:Show()
end)
frame:SetScript("OnLeave", function() GameTooltip:Hide() end)

local sinceRefresh = 0
frame:SetScript("OnUpdate", function(_, elapsed)
    sinceRefresh = sinceRefresh + elapsed
    if sinceRefresh < REFRESH_INTERVAL then return end
    sinceRefresh = 0
    Refresh()
end)

-- ------------------------------------------------------------
-- Options > AddOns
--
-- Built and registered when the addon loads, as in the other addons: the
-- page is hidden before it is registered, or the panel's first showing is
-- no change and OnShow never fills it in.
-- ------------------------------------------------------------

local function BuildSettingsPage(page)
    local heading = page:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    heading:SetPoint("TOPLEFT", 16, -16)
    heading:SetText("Healer Mana")

    local boxes = {}
    local function Checkbox(key, text, y, onClick)
        local box = CreateFrame("CheckButton", "HealerManaSettings" .. key .. "Check", page,
            "UICheckButtonTemplate")
        box:SetPoint("TOPLEFT", 10, y)
        box:SetSize(24, 24)
        local caption = page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        caption:SetPoint("LEFT", box, "RIGHT", 2, 0)
        caption:SetText(text)
        box:SetScript("OnClick", function(self)
            HealerManaDB[key] = self:GetChecked() and true or false
            if onClick then onClick() end
            Refresh()
        end)
        boxes[key] = box
    end

    Checkbox("enabled", "Show healer mana", -48)
    Checkbox("locked", "Lock in place (then it only shows in a group)", -74)
    Checkbox("growUp", "Grow upwards with more healers (else downwards)", -100, function()
        SetGrowUp(HealerManaDB.growUp)
    end)
    Checkbox("showDrinking", "Show a cup on the bar of a healer who is drinking", -126, function()
        SetShowDrinking(HealerManaDB.showDrinking)
    end)

    local function Label(text, y)
        local fs = page:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        fs:SetPoint("TOPLEFT", 14, y)
        fs:SetText(text)
        return fs
    end
    local PICKER_X, PICKER_WIDTH = 110, 190

    Label("Style", -164)
    page.styleDropdown = StyleDropdown(page, PICKER_X, -159, function(name)
        SetStyle(name)
        page.refresh()
    end)

    -- OptionsSliderTemplate names its labels $parentLow/$parentHigh/$parentText;
    -- newer clients also hand them out as .Low/.High/.Text.
    local sliderName = "HealerManaTextSizeSlider"
    local slider = CreateFrame("Slider", sliderName, page, "OptionsSliderTemplate")
    slider:SetPoint("TOPLEFT", 18, -212)
    slider:SetWidth(200)
    slider:SetMinMaxValues(MIN_SIZE, MAX_SIZE)
    slider:SetValueStep(10)
    if slider.SetObeyStepOnDrag then slider:SetObeyStepOnDrag(true) end
    local low = slider.Low or _G[sliderName .. "Low"]
    local high = slider.High or _G[sliderName .. "High"]
    slider.label = slider.Text or _G[sliderName .. "Text"]
    if low then low:SetText(MIN_SIZE .. "%") end
    if high then high:SetText(MAX_SIZE .. "%") end
    -- Setting the value from refresh fires this too; a value that already
    -- matches the setting is left alone.
    slider:SetScript("OnValueChanged", function(_, value)
        local percent = math.floor(value + 0.5)
        if percent ~= HealerManaDB.textSize then SetTextSize(percent) end
        if slider.label then slider.label:SetText(("Text size: %d%%"):format(HealerManaDB.textSize)) end
    end)
    page.textSizeSlider = slider

    Label("Font", -252)
    page.fontDropdown = ListDropdown(page, PICKER_X, -247, PICKER_WIDTH,
        function() return MediaItems(FONT_ORDER, FONTS, "font") end,
        function(key) return MediaLabel(key, FONTS) end,
        function(key)
            SetFontChoice(key)
            page.refresh()
        end)

    Label("Bar texture", -282)
    page.textureDropdown = ListDropdown(page, PICKER_X, -277, PICKER_WIDTH,
        function() return MediaItems(BAR_TEXTURE_ORDER, BAR_TEXTURES, "statusbar") end,
        function(key) return MediaLabel(key, BAR_TEXTURES) end,
        function(key)
            SetBarTexture(key)
            page.refresh()
        end)

    Label("Bar colour", -312)
    page.barColorDropdown = ListDropdown(page, PICKER_X, -307, PICKER_WIDTH,
        function()
            local items = {}
            for _, key in ipairs(BAR_COLOR_ORDER) do
                table.insert(items, { key = key, label = BAR_COLOR_MODES[key].label })
            end
            return items
        end,
        function(key) return (BAR_COLOR_MODES[key] or BAR_COLOR_MODES.level).label end,
        function(key)
            SetBarColors(key)
            page.refresh()
        end)

    -- A square of each colour; a click opens the client's colour picker.
    -- Cancelling it puts back what was there before.
    Label("Colours", -342)
    local swatches = {}
    local SWATCHES = {
        { which = "low", text = "Low" }, { which = "mid", text = "Mid" },
        { which = "high", text = "High" }, { which = "text", text = "Text" },
    }
    for i, entry in ipairs(SWATCHES) do
        local swatch = CreateFrame("Button", nil, page)
        swatch:SetSize(16, 16)
        swatch:SetPoint("TOPLEFT", PICKER_X + (i - 1) * 62, -340)
        swatch.fill = swatch:CreateTexture(nil, "ARTWORK")
        swatch.fill:SetAllPoints()
        for _, edge in ipairs(MakeEdges(swatch, 1)) do edge:SetColorTexture(1, 1, 1, 0.5) end
        local caption = page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        caption:SetPoint("LEFT", swatch, "RIGHT", 4, 0)
        caption:SetText(entry.text)
        swatch:SetScript("OnClick", function()
            local key = COLOR_KEYS[entry.which]
            local before, beforeMode = HealerManaDB[key], HealerManaDB.barColors
            local opened = OpenColorPicker(CurrentColor(entry.which), function(hex)
                SetColor(entry.which, hex)
                page.refresh()
            end, function()
                HealerManaDB[key], HealerManaDB.barColors = before, beforeMode
                ApplyStyle()
                Refresh()
                page.refresh()
            end)
            if not opened then
                Msg("the colour picker would not open here; use /hm color %s <rrggbb>.", entry.which)
            end
        end)
        swatches[entry.which] = swatch
    end
    local reset = CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
    reset:SetSize(110, 20)
    reset:SetPoint("TOPLEFT", PICKER_X + 4 * 62, -338)
    reset:SetText("Reset colours")
    reset:SetScript("OnClick", function()
        ResetColors()
        page.refresh()
    end)

    local hint = page:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    hint:SetPoint("TOPLEFT", 14, -380)
    hint:SetText("Unlocked, drag the corner to resize. Settings are saved per character.")

    function page.refresh()
        for key, box in pairs(boxes) do box:SetChecked(HealerManaDB[key] and true or false) end
        page.styleDropdown.Refresh(HealerManaDB.style)
        page.fontDropdown.Refresh(HealerManaDB.font)
        page.textureDropdown.Refresh(HealerManaDB.barTexture)
        page.barColorDropdown.Refresh(HealerManaDB.barColors)
        for which, swatch in pairs(swatches) do swatch.fill:SetColorTexture(RGB(CurrentColor(which))) end
        slider:SetValue(HealerManaDB.textSize)
        if slider.label then slider.label:SetText(("Text size: %d%%"):format(HealerManaDB.textSize)) end
    end
end

local settingsRegistered = false
local function RegisterSettingsPage()
    if settingsRegistered then return end
    settingsRegistered = true
    local page = CreateFrame("Frame")
    page:Hide()
    page.name = "Healer Mana"
    BuildSettingsPage(page)
    page:SetScript("OnShow", function(self) self.refresh() end)
    ns.settingsPage = page

    if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
        local ok, category = pcall(Settings.RegisterCanvasLayoutCategory, page, page.name)
        if ok and category then
            pcall(Settings.RegisterAddOnCategory, category)
            return
        end
    end
    if InterfaceOptions_AddCategory then pcall(InterfaceOptions_AddCategory, page) end
end

local function Help()
    Msg("commands:")
    print("  /hm on | off       -- show or hide the frame")
    print("  /hm unlock         -- show the frame outside a group so it can be dragged")
    print("  /hm lock           -- fix it in place; it then only shows in a group")
    print("  /hm reset          -- move it back to the top of the screen, at its smallest")
    print("  /hm grow up | down -- which way more healers make the frame grow")
    print("  /hm style <name>   -- " .. table.concat(STYLE_ORDER, ", "))
    print(("  /hm size <%d-%d>   -- text size in percent"):format(MIN_SIZE, MAX_SIZE))
    print("  /hm font <name>    -- " .. table.concat(FONT_ORDER, ", "))
    print("  /hm texture <name> -- " .. table.concat(BAR_TEXTURE_ORDER, ", "))
    print("  /hm bar <mode>     -- " .. table.concat(BAR_COLOR_ORDER, ", "))
    print("  /hm color low | mid | high | text <rrggbb> -- your own colours; /hm color reset")
    print("  /hm drink on | off -- a cup on the bar of a healer who is drinking")
    print("  /hm drink check    -- whether your own buffs count as drinking, and each buff's ID")
    if ns.ToggleTest then
        print("  /hm test [1-5]     -- fake healers with draining mana, to try it solo")
        print("  /hm test dead | offline -- toggle the last fake healer's state")
    end
end

SLASH_HEALERMANA1 = "/healermana"
SLASH_HEALERMANA2 = "/hm"

SlashCmdList.HEALERMANA = function(input)
    local cmd, arg, arg2 = string.match(input or "", "^%s*(%S*)%s*(%S*)%s*(%S*)")
    cmd, arg, arg2 = string.lower(cmd or ""), string.lower(arg or ""), string.lower(arg2 or "")
    local db = HealerManaDB
    if cmd == "on" then
        db.enabled = true
        Msg("on.")
    elseif cmd == "off" then
        db.enabled = false
        Msg("off.")
    elseif cmd == "lock" then
        db.locked = true
        Msg("locked.")
    elseif cmd == "unlock" then
        db.locked = false
        db.enabled = true
        Msg("unlocked -- drag the frame, then /hm lock.")
    elseif cmd == "reset" then
        for _, k in ipairs({ "point", "relativePoint", "x", "y" }) do db[k] = DEFAULTS[k] end
        db.width, db.height = nil, nil
        ApplySize()
        Place()
        -- Growing upwards, it is held by its bottom edge from here on.
        SavePosition()
        Place()
        Msg("position and size reset.")
    elseif cmd == "grow" and (arg == "up" or arg == "down") then
        SetGrowUp(arg == "up")
        Msg("grows %s.", arg == "up" and "upwards" or "downwards")
    elseif cmd == "grow" then
        Msg("grows %s; /hm grow up | down.", db.growUp and "upwards" or "downwards")
    elseif cmd == "size" then
        local percent = SetTextSize(arg)
        if percent then
            Msg("text size: %d%%.", percent)
        else
            Msg("text size is %d%%; /hm size <%d-%d>.", db.textSize, MIN_SIZE, MAX_SIZE)
        end
    elseif cmd == "test" and ns.ToggleTest then
        ns.ToggleTest(arg)
    elseif cmd == "font" then
        if SetFontChoice(arg) then
            Msg("font: %s.", FONTS[arg].label)
        else
            Msg("fonts: %s (LibSharedMedia fonts in the options).", table.concat(FONT_ORDER, ", "))
        end
    elseif cmd == "texture" then
        if SetBarTexture(arg) then
            Msg("bar texture: %s.", BAR_TEXTURES[arg].label)
        else
            Msg("bar textures: %s (LibSharedMedia ones in the options).", table.concat(BAR_TEXTURE_ORDER, ", "))
        end
    elseif cmd == "bar" then
        if SetBarColors(arg) then
            Msg("bar colour: %s.", BAR_COLOR_MODES[arg].label)
        else
            Msg("bar colours: %s.", table.concat(BAR_COLOR_ORDER, ", "))
        end
    elseif cmd == "color" or cmd == "colour" then
        if arg == "reset" then
            ResetColors()
            Msg("colours back to the style's.")
        elseif COLOR_KEYS[arg] and ParseHex(arg2) then
            SetColor(arg, ParseHex(arg2))
            Msg("%s colour: |cff%s%s|r.", arg, ParseHex(arg2), ParseHex(arg2))
        else
            Msg("/hm color low | mid | high | text <rrggbb>, or /hm color reset.")
        end
    elseif cmd == "drink" and arg == "check" then
        CheckDrinking()
    elseif cmd == "drink" and (arg == "on" or arg == "off") then
        SetShowDrinking(arg == "on")
        Msg("drinking cup %s.", arg)
    elseif cmd == "drink" then
        Msg("drinking cup is %s; /hm drink on | off | check.", db.showDrinking and "on" or "off")
    elseif cmd == "style" then
        if SetStyle(arg) then
            Msg("style: %s.", STYLES[arg].label)
        else
            Msg("styles: %s.", table.concat(STYLE_ORDER, ", "))
        end
    else
        Msg("%s, %s, style %s.", db.enabled and "on" or "off", db.locked and "locked" or "unlocked",
            Style().label)
        Help()
    end
    Refresh()
end

local function EnsureDB()
    HealerManaDB = HealerManaDB or {}
    for k, v in pairs(DEFAULTS) do
        if HealerManaDB[k] == nil then HealerManaDB[k] = v end
    end
    if not STYLES[HealerManaDB.style] then HealerManaDB.style = DEFAULT_STYLE end
    local db = HealerManaDB
    if not (FONTS[db.font] or LSMName(db.font)) then db.font = DEFAULTS.font end
    if not (BAR_TEXTURES[db.barTexture] or LSMName(db.barTexture)) then db.barTexture = DEFAULTS.barTexture end
    if not BAR_COLOR_MODES[db.barColors] then db.barColors = DEFAULTS.barColors end
    for _, key in pairs(COLOR_KEYS) do
        if db[key] ~= nil and not ParseHex(db[key]) then db[key] = nil end
    end
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("GROUP_ROSTER_UPDATE")
events:SetScript("OnEvent", function(_, event, loaded)
    if event == "ADDON_LOADED" then
        if loaded ~= ADDON_NAME then return end
        EnsureDB()
        RegisterSettingsPage()
    elseif event == "PLAYER_LOGIN" then
        EnsureDB()
        Place()
        ApplyStyle()
    end
    Refresh()
end)
