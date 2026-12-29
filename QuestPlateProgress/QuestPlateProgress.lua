-- QuestPlateProgress -- shows quest progress on the nameplates of mobs you
-- still need, e.g. "Kill 5/8" or "Cirrusfly Wing 3/10".
--
-- The client already knows which objectives a unit counts towards: it lists
-- them in the unit's tooltip. So each nameplate's unit is read the way its
-- tooltip would be, and the unfinished objectives go on the plate.

local ADDON_NAME, ns = ...

local DEFAULTS = {
    enabled = true,
    showParty = false,
    inDungeons = true,
    fontSize = 15,
    -- where the first line's middle sits, in pixels right of and above the
    -- middle of the health bar; further lines go on away from the bar
    x = 0,
    y = -16,
}
local MIN_FONT_SIZE, MAX_FONT_SIZE = 6, 24
local REFRESH_DELAY = 0.2 -- seconds; progress changes arrive in bursts
local SCAN_TOOLTIP = "QuestPlateProgressScanTooltip"
local QUEST_OBJECTIVE_LINE = 8 -- Enum.TooltipDataLineType.QuestObjective
local QUEST_TITLE_LINE = 17     -- Enum.TooltipDataLineType.QuestTitle
local QUEST_PLAYER_LINE = 18    -- Enum.TooltipDataLineType.QuestPlayer

local MAX_PLATES = 40
local plates = {} -- unit token -> the plate's text frame
local units = {}  -- unit tokens with a nameplate right now
local dirty = false
local sinceRefresh = 0

local function Msg(fmt, ...)
    print("|cff7fbf7fQuestPlateProgress|r: " .. string.format(fmt, ...))
end

-- Inside instances the client can hand out tooltip text as a secret value:
-- it may be passed on but not read.
local function IsSecret(value)
    if issecretvalue then return issecretvalue(value) == true end
    if type(value) ~= "string" then return false end
    return not pcall(function() return value == "" end)
end

-- "Pesky Cirrusfly slain: 5/8", " - Cirrusfly Wing: 3/10" or the modern
-- "5/8 Pesky Cirrusfly slain". Returns the name, done and needed.
local function ParseObjective(text)
    if type(text) ~= "string" or IsSecret(text) then return nil end
    text = text:gsub("^%s*%-%s*", ""):gsub("^%s+", ""):gsub("%s+$", "")
    local name, done, needed = text:match("^(.-):%s*(%d+)%s*/%s*(%d+)$")
    if not name then
        done, needed, name = text:match("^(%d+)%s*/%s*(%d+)%s+(.+)$")
    end
    if not name or name == "" then return nil end
    name = name:gsub("%s+slain$", "")
    return name, tonumber(done), tonumber(needed)
end

-- Some clients leave a line's text in its args until they are surfaced.
local function LineText(line)
    if line.leftText ~= nil then return line.leftText end
    for _, arg in ipairs(line.args or {}) do
        if arg.field == "leftText" then return arg.stringVal end
    end
    return nil
end

local function LineType(line)
    if line.type ~= nil then return line.type end
    for _, arg in ipairs(line.args or {}) do
        if arg.field == "type" then return arg.intVal end
    end
    return nil
end

-- The unit's tooltip lines, from the tooltip data API when the client has it
-- and from a hidden tooltip otherwise. Each is { text, objective }, where
-- objective is true or false when the client says and nil when it does not.
local scanTooltip
local function TooltipLines(unit)
    if C_TooltipInfo and C_TooltipInfo.GetUnit then
        local ok, data = pcall(C_TooltipInfo.GetUnit, unit)
        if ok and data and data.lines then
            local lines = {}
            for i, line in ipairs(data.lines) do
                if i > 1 then
                    local lineType = LineType(line)
                    local objective
                    if lineType ~= nil then objective = lineType == QUEST_OBJECTIVE_LINE end
                    table.insert(lines, { text = LineText(line), type = lineType, objective = objective })
                end
            end
            return lines
        end
    end
    if not scanTooltip then
        scanTooltip = CreateFrame("GameTooltip", SCAN_TOOLTIP, nil, "GameTooltipTemplate")
    end
    scanTooltip:SetOwner(WorldFrame, "ANCHOR_NONE")
    local ok = pcall(scanTooltip.SetUnit, scanTooltip, unit)
    local lines = {}
    if ok then
        for i = 2, scanTooltip:NumLines() or 0 do
            local left = _G[SCAN_TOOLTIP .. "TextLeft" .. i]
            table.insert(lines, { text = left and left:GetText() })
        end
    end
    scanTooltip:Hide()
    return lines
end

-- An NPC you cannot attack, such as one a quest sends you to speak with.
-- Unknown counts as attackable.
local function IsFriendly(unit)
    if not UnitCanAttack then return false end
    local ok, canAttack = pcall(UnitCanAttack, "player", unit)
    return ok and canAttack == false
end

-- The objectives on this unit that are not finished yet, one per line.
-- An objective for the unit itself is shown as "Kill 5/8", or "Talk 0/1" on
-- one you cannot attack, since the plate already carries the name.
--
-- In a group the tooltip names each member doing the quest, with that
-- member's objectives under the name. Yours come first; the others' only
-- with showParty, greyed and named.
local PARTY_COLOR = "|cffb0b0b0"

-- A name line as a bare lower-case name: no colour codes, realm or padding.
local function PlainName(text)
    if type(text) ~= "string" or IsSecret(text) then return nil end
    text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", "")
    text = text:gsub("^%s+", ""):gsub("%s+$", ""):gsub("%-.*$", "")
    if text == "" then return nil end
    return text:lower()
end

-- Objectives often name the mob in plural: "Kobold Workers" for a
-- "Kobold Worker", "Wolves" for a "Wolf".
local function IsUnitObjective(name, unitName)
    if not unitName then return false end
    name, unitName = name:lower(), unitName:lower()
    if name == unitName then return true end
    local stem, last = unitName:match("^(.-)(%a?)$")
    return name == unitName .. "s" or name == unitName .. "es"
        or (last == "y" and name == stem .. "ies")
        or (last == "f" and name == stem .. "ves")
        or (unitName:sub(-2) == "fe" and name == unitName:sub(1, -3) .. "ves")
        or (unitName:sub(-3) == "man" and name == unitName:sub(1, -4) .. "men")
end

-- Inside dungeons every line's text is secret: it can be shown but not read.
-- The line types still say which lines are objectives, so those go on the
-- plate as the tooltip has them, finished or not. Whose they are is hidden
-- too (names, quest IDs and GUIDs alike), but how many members a quest lists
-- is not. A quest the whole group has, or the only quest on a unit the game
-- says is yours: the first member is taken to be you, unless the game says
-- the unit has nothing to do with your quests. A quest only some have: each
-- member's lines go on the plate with the name, since one of them may be you;
-- the first name in white when the unit is yours, the rest greyed.
-- Whether the unit belongs to one of your own quests: true, false, or nil
-- when the game will not say (no API, or a secret answer).
local function RelatedToYou(unit)
    if C_QuestLog and C_QuestLog.UnitIsRelatedToActiveQuest then
        local ok, related = pcall(C_QuestLog.UnitIsRelatedToActiveQuest, unit)
        if ok and not IsSecret(related) and type(related) == "boolean" then return related end
    end
    if C_QuestLog and C_QuestLog.GetNumQuestLogEntries then
        local ok, _, quests = pcall(C_QuestLog.GetNumQuestLogEntries)
        if ok and not IsSecret(quests) and quests == 0 then return false end
    end
    return nil
end

-- How many are in your group, you included; nil when the game will not say.
local function GroupSize()
    if not GetNumGroupMembers then return nil end
    local ok, size = pcall(GetNumGroupMembers)
    if not ok or IsSecret(size) or type(size) ~= "number" then return nil end
    return size
end

local function Joined(list)
    local text = list[1]
    for i = 2, #list do text = text .. "\n" .. list[i] end
    return text
end

local function ProgressText(unit)
    local mine, named, party = {}, {}, {}
    local unitName = UnitName and UnitName(unit)
    if IsSecret(unitName) then unitName = nil end
    local me = PlainName(UnitName and UnitName("player"))
    local own = IsFriendly(unit) and "Talk %d/%d" or "Kill %d/%d"
    local yours, who = true, nil
    -- the current quest's members whose names are hidden, each with its lines
    local hidden, member = {}, nil
    local related
    local lines = TooltipLines(unit)
    local quests = 0
    for _, line in ipairs(lines) do
        if line.type == QUEST_TITLE_LINE then quests = quests + 1 end
    end

    local function Grey(name, text) return PARTY_COLOR .. name .. ": " .. text .. "|r" end
    local function Flush()
        if #hidden == 0 then return end
        local size = GroupSize()
        if related == nil then related = RelatedToYou(unit) end
        -- The tooltip may leave members out, but a unit with one quest that
        -- the game says is yours has you under it.
        local whole = size == nil or size <= 1 or #hidden >= size or (quests <= 1 and related == true)
        for i, m in ipairs(hidden) do
            for _, text in ipairs(m.lines) do
                if not whole then
                    -- You come first under a quest you have, so the first
                    -- name is white when the unit is yours; the name stays.
                    -- A quest with one name beside others is more likely
                    -- someone else's that made the unit yours, so it stays grey.
                    if i == 1 and related == true and #hidden >= 2 then
                        table.insert(named, m.who .. ": " .. text)
                    else
                        table.insert(named, Grey(m.who, text))
                    end
                elseif i == 1 and related ~= false then
                    table.insert(mine, text)
                elseif QuestPlateProgressDB.showParty then
                    table.insert(party, Grey(m.who, text))
                end
            end
        end
        hidden, member = {}, nil
    end

    for _, line in ipairs(lines) do
        if line.type == QUEST_TITLE_LINE then
            Flush()
            yours, who = true, nil
        elseif line.type == QUEST_PLAYER_LINE then
            if IsSecret(line.text) then
                member = { who = line.text, lines = {} }
                table.insert(hidden, member)
            else
                member = nil
                local name = PlainName(line.text)
                -- Forever names you with your surname too: "Tziera Rootmender".
                yours = name and me and (name == me or name:sub(1, #me + 1) == me .. " ") or false
                who = name and line.text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("%-.*$", "") or "?"
            end
        elseif line.objective == true and IsSecret(line.text) then
            if member then
                table.insert(member.lines, line.text)
            else
                table.insert(mine, line.text)
            end
        elseif line.objective ~= false then
            local name, done, needed = ParseObjective(line.text)
            if name and done and needed and done < needed then
                local text = IsUnitObjective(name, unitName) and own:format(done, needed)
                    or ("%s %d/%d"):format(name, done, needed)
                if yours then
                    table.insert(mine, text)
                elseif QuestPlateProgressDB.showParty then
                    table.insert(party, Grey(who, text))
                end
            end
        end
    end
    Flush()
    for _, text in ipairs(named) do table.insert(mine, text) end
    for _, text in ipairs(party) do table.insert(mine, text) end
    if #mine == 0 then return nil, 0 end
    return Joined(mine), #mine
end

local function PlateFor(unit)
    if not (C_NamePlate and C_NamePlate.GetNamePlateForUnit) then return nil end
    -- A forbidden plate (friendly ones inside instances) comes back as nil.
    local ok, plate = pcall(C_NamePlate.GetNamePlateForUnit, unit)
    if ok then return plate end
    return nil
end

-- The plate's frame reaches well above what is drawn, so the text is placed
-- from the middle of the health bar. The first line stays where it was put
-- however many lines follow: below the bar they grow downwards, above it
-- upwards. Without a bar to find, the plate itself stands in.
local function Part(frame, key)
    local part = type(frame) == "table" and frame[key]
    if type(part) == "table" then return part end
    return nil
end

local function Anchor(plate)
    local unitFrame = Part(plate, "UnitFrame")
    return Part(unitFrame, "healthBar") or Part(unitFrame, "HealthBarsContainer") or plate
end

-- A font file set directly has only its own letters, so a Cyrillic name came
-- out as boxes. A family lets the client pick the file by the letters, which
-- also works for the text it keeps secret in dungeons. One per text size.
local ALPHABETS = {
    { "korean", "Fonts\\2002.TTF" },
    { "simplifiedchinese", "Fonts\\ARKai_T.ttf" },
    { "traditionalchinese", "Fonts\\bLEI00D.ttf" },
    { "russian", "Fonts\\FRIZQT___CYR.TTF" },
}
local families = {}

local function FontFamily(romanFile, size)
    if families[size] ~= nil then return families[size] end
    families[size] = false
    if CreateFontFamily then
        local members = { { alphabet = "roman", file = romanFile, height = size, flags = "OUTLINE" } }
        for _, a in ipairs(ALPHABETS) do
            table.insert(members, { alphabet = a[1], file = a[2], height = size, flags = "OUTLINE" })
        end
        local ok, family = pcall(CreateFontFamily, "QuestPlateProgressFont" .. size, members)
        if ok and family then families[size] = family end
    end
    return families[size]
end

local function ApplyFont(holder)
    local size = QuestPlateProgressDB.fontSize
    if holder.fontSize == size then return end
    holder.fontSize = size
    local family = FontFamily(holder.fontFile, size)
    if not (family and pcall(holder.text.SetFontObject, holder.text, family)) then
        holder.text:SetFont(holder.fontFile, size, "OUTLINE")
    end
    -- The font object brings its own.
    holder.text:SetTextColor(1, 0.82, 0)
    holder.text:SetJustifyH("CENTER")
    holder.text:SetShadowColor(0, 0, 0, 1)
    holder.text:SetShadowOffset(1, -1)
end

local function ApplyLook(holder)
    ApplyFont(holder)
    holder.text:ClearAllPoints()
    local halfLine = QuestPlateProgressDB.fontSize / 2
    local y = QuestPlateProgressDB.y
    if y > 0 then
        holder.text:SetPoint("BOTTOM", Anchor(holder:GetParent()), "CENTER", QuestPlateProgressDB.x, y - halfLine)
    else
        holder.text:SetPoint("TOP", Anchor(holder:GetParent()), "CENTER", QuestPlateProgressDB.x, y + halfLine)
    end
end

local function Holder(plate)
    if plate.questPlateProgress then return plate.questPlateProgress end
    local holder = CreateFrame("Frame", nil, plate)
    holder:SetAllPoints()
    holder.text = holder:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    holder.fontFile = holder.text:GetFont() or "Fonts\\FRIZQT__.TTF"
    ApplyLook(holder)
    plate.questPlateProgress = holder
    return holder
end

local function Clear(unit)
    local holder = plates[unit]
    if holder then holder:Hide() end
    plates[unit] = nil
end

-- In a dungeon or raid, where the game hides the tooltip text.
local function InDungeon()
    if not IsInInstance then return false end
    local inside, kind = IsInInstance()
    return inside and (kind == "party" or kind == "raid") or false
end

local function Update(unit)
    if not QuestPlateProgressDB.enabled then return Clear(unit) end
    if not QuestPlateProgressDB.inDungeons and InDungeon() then return Clear(unit) end
    local plate = PlateFor(unit)
    if not plate then return Clear(unit) end
    -- the count decides: a secret text cannot be tested
    local text, count = ProgressText(unit)
    if count == 0 then return Clear(unit) end
    local holder = Holder(plate)
    ApplyLook(holder)
    holder.text:SetText(text)
    holder:Show()
    plates[unit] = holder
end

-- The units come from the nameplate events; after a login or reload the
-- plates already up never announced themselves, so those are looked for too.
local function UpdateAll()
    if UnitExists then
        for i = 1, MAX_PLATES do
            local unit = "nameplate" .. i
            if UnitExists(unit) then units[unit] = true end
        end
    end
    for unit in pairs(units) do Update(unit) end
end

local function RestyleAll()
    for _, holder in pairs(plates) do ApplyLook(holder) end
end

ns.ParseObjective = ParseObjective

-- ------------------------------------------------------------
-- Settings
-- ------------------------------------------------------------

local function SetEnabled(on)
    QuestPlateProgressDB.enabled = on and true or false
    UpdateAll()
end

local function SetShowParty(on)
    QuestPlateProgressDB.showParty = on and true or false
    UpdateAll()
end

local function SetInDungeons(on)
    QuestPlateProgressDB.inDungeons = on and true or false
    UpdateAll()
end

local function SetFontSize(size)
    size = math.floor(tonumber(size) or DEFAULTS.fontSize)
    QuestPlateProgressDB.fontSize = math.max(MIN_FONT_SIZE, math.min(MAX_FONT_SIZE, size))
    RestyleAll()
end

local function SetX(pixels)
    QuestPlateProgressDB.x = math.floor(tonumber(pixels) or DEFAULTS.x)
    RestyleAll()
end

local function SetY(pixels)
    QuestPlateProgressDB.y = math.floor(tonumber(pixels) or DEFAULTS.y)
    RestyleAll()
end

-- Options > AddOns: the same switches as the slash commands, built the first
-- time the page is shown.
local settingsCategory

local function BuildSettingsPage(page)
    local heading = page:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    heading:SetPoint("TOPLEFT", 16, -16)
    heading:SetText("Quest Plate Progress")

    local box = CreateFrame("CheckButton", "QuestPlateProgressSettingsEnabledCheck", page, "UICheckButtonTemplate")
    box:SetPoint("TOPLEFT", 10, -48)
    box:SetSize(24, 24)
    local label = page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    label:SetPoint("LEFT", box, "RIGHT", 2, 0)
    label:SetText("Show quest progress on nameplates")
    box:SetScript("OnClick", function(self) SetEnabled(self:GetChecked()) end)
    page.enabled = box

    local partyBox = CreateFrame("CheckButton", "QuestPlateProgressSettingsPartyCheck", page, "UICheckButtonTemplate")
    partyBox:SetPoint("TOPLEFT", 10, -70)
    partyBox:SetSize(24, 24)
    local partyLabel = page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    partyLabel:SetPoint("LEFT", partyBox, "RIGHT", 2, 0)
    partyLabel:SetText("Also show party members' progress, greyed")
    partyBox:SetScript("OnClick", function(self) SetShowParty(self:GetChecked()) end)
    page.showParty = partyBox

    local dungeonBox = CreateFrame("CheckButton", "QuestPlateProgressSettingsDungeonCheck", page, "UICheckButtonTemplate")
    dungeonBox:SetPoint("TOPLEFT", 10, -92)
    dungeonBox:SetSize(24, 24)
    local dungeonLabel = page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    dungeonLabel:SetPoint("LEFT", dungeonBox, "RIGHT", 2, 0)
    dungeonLabel:SetText("Also show in dungeons and raids")
    dungeonBox:SetScript("OnClick", function(self) SetInDungeons(self:GetChecked()) end)
    page.inDungeons = dungeonBox
    local dungeonNote = page:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    dungeonNote:SetPoint("TOPLEFT", dungeonLabel, "BOTTOMLEFT", 0, -4)
    dungeonNote:SetWidth(460)
    dungeonNote:SetJustifyH("LEFT")
    dungeonNote:SetText("On by default. In dungeons and raids the game does not tell addons whose quest a line "
        .. "belongs to, so in a group the addon has to guess and may sometimes get it wrong. Untick to hide the "
        .. "progress there.")

    local function Stepper(key, y, step, get, set)
        local text = page:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        text:SetPoint("TOPLEFT", 14, y)
        page[key] = text
        local minus = CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
        minus:SetSize(24, 20)
        minus:SetText("-")
        minus:SetPoint("TOPLEFT", 200, y + 5)
        minus:SetScript("OnClick", function() set(get() - step); page.refresh() end)
        local plus = CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
        plus:SetSize(24, 20)
        plus:SetText("+")
        plus:SetPoint("LEFT", minus, "RIGHT", 4, 0)
        plus:SetScript("OnClick", function() set(get() + step); page.refresh() end)
    end
    Stepper("sizeLabel", -152, 1, function() return QuestPlateProgressDB.fontSize end, SetFontSize)
    Stepper("xLabel", -176, 2, function() return QuestPlateProgressDB.x end, SetX)
    Stepper("yLabel", -200, 2, function() return QuestPlateProgressDB.y end, SetY)

    local reset = CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
    reset:SetSize(120, 22)
    reset:SetPoint("TOPLEFT", 14, -228)
    reset:SetText("Default placement")
    reset:SetScript("OnClick", function() SetX(DEFAULTS.x); SetY(DEFAULTS.y); page.refresh() end)

    function page.refresh()
        page.enabled:SetChecked(QuestPlateProgressDB.enabled and true or false)
        page.showParty:SetChecked(QuestPlateProgressDB.showParty and true or false)
        page.inDungeons:SetChecked(QuestPlateProgressDB.inDungeons and true or false)
        page.sizeLabel:SetText(("Text size: %d"):format(QuestPlateProgressDB.fontSize))
        page.xLabel:SetText(("Right of the middle: %d"):format(QuestPlateProgressDB.x))
        page.yLabel:SetText(("Above the middle: %d"):format(QuestPlateProgressDB.y))
    end
end

local function RegisterSettingsPage()
    if settingsCategory then return end
    local page = CreateFrame("Frame")
    -- A new frame starts shown, so the panel showing it the first time is no
    -- change and OnShow, which fills in the values, would not run.
    page:Hide()
    page.name = "Quest Plate Progress"
    -- Built now rather than in OnShow: creating the controls while the panel
    -- was showing the page froze the game with the Controller UI.
    BuildSettingsPage(page)
    page:SetScript("OnShow", function(self)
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

local function OpenSettings()
    if settingsCategory and Settings and Settings.OpenToCategory and settingsCategory.GetID then
        pcall(Settings.OpenToCategory, settingsCategory:GetID())
    elseif settingsCategory and InterfaceOptionsFrame_OpenToCategory then
        pcall(InterfaceOptionsFrame_OpenToCategory, settingsCategory)
    else
        Msg("no options window in this client; use the slash commands.")
    end
end

-- ------------------------------------------------------------
-- Events
-- ------------------------------------------------------------

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
for _, event in ipairs({
    "PLAYER_ENTERING_WORLD", "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED",
    "QUEST_LOG_UPDATE", "UNIT_QUEST_LOG_CHANGED",
}) do
    pcall(events.RegisterEvent, events, event)
end

events:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 ~= ADDON_NAME then return end
        QuestPlateProgressDB = QuestPlateProgressDB or {}
        for key, value in pairs(DEFAULTS) do
            if QuestPlateProgressDB[key] == nil then QuestPlateProgressDB[key] = value end
        end
        QuestPlateProgressDB.offsetY, QuestPlateProgressDB.offset, QuestPlateProgressDB.position = nil, nil, nil
        RegisterSettingsPage()
    elseif not QuestPlateProgressDB then
        return
    elseif event == "NAME_PLATE_UNIT_ADDED" then
        units[arg1] = true
        Update(arg1)
        -- Right after a plate appears the tooltip may not have its quest
        -- lines yet; look again shortly.
        dirty = true
    elseif event == "NAME_PLATE_UNIT_REMOVED" then
        units[arg1] = nil
        Clear(arg1)
    else
        dirty = true
    end
end)

events:SetScript("OnUpdate", function(_, elapsed)
    if not dirty then return end
    sinceRefresh = sinceRefresh + (elapsed or 0)
    if sinceRefresh < REFRESH_DELAY then return end
    sinceRefresh, dirty = 0, false
    if QuestPlateProgressDB then UpdateAll() end
end)

-- Copy window. Chat cannot be selected, so reports go in a multi-line EditBox
-- that opens with everything highlighted. The same window as in EventLogger.
local copyFrame, copyBox, copyTitle

local function BuildCopyFrame()
    copyFrame = CreateFrame("Frame", "QuestPlateProgressCopyFrame", UIParent)
    copyFrame:SetSize(620, 440)
    copyFrame:SetPoint("CENTER")
    copyFrame:SetMovable(true)
    copyFrame:SetClampedToScreen(true)
    copyFrame:SetFrameStrata("DIALOG")

    local backdrop = copyFrame:CreateTexture(nil, "BACKGROUND")
    backdrop:SetAllPoints()
    backdrop:SetColorTexture(0, 0, 0, 0.9)

    local edge = copyFrame:CreateTexture(nil, "BORDER")
    edge:SetPoint("TOPLEFT", -1, 1)
    edge:SetPoint("BOTTOMRIGHT", 1, -1)
    edge:SetColorTexture(1, 1, 1, 0.2)

    local bar = CreateFrame("Frame", nil, copyFrame)
    bar:SetPoint("TOPLEFT")
    bar:SetPoint("TOPRIGHT")
    bar:SetHeight(24)
    bar:EnableMouse(true)
    bar:RegisterForDrag("LeftButton")
    bar:SetScript("OnDragStart", function() copyFrame:StartMoving() end)
    bar:SetScript("OnDragStop", function() copyFrame:StopMovingOrSizing() end)

    copyTitle = bar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    copyTitle:SetPoint("LEFT", 8, 0)

    local close = CreateFrame("Button", nil, copyFrame, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -2, -2)
    close:SetScript("OnClick", function() copyFrame:Hide() end)

    local hint = copyFrame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    hint:SetPoint("BOTTOMLEFT", 10, 6)
    hint:SetText("Everything is selected already -- Ctrl+C copies, Esc closes.")

    local scroll = CreateFrame("ScrollFrame", "QuestPlateProgressCopyScroll", copyFrame,
        "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 10, -28)
    scroll:SetPoint("BOTTOMRIGHT", -30, 24)

    copyBox = CreateFrame("EditBox", nil, scroll)
    copyBox:SetMultiLine(true)
    copyBox:SetAutoFocus(false)
    copyBox:SetFontObject("ChatFontNormal")
    copyBox:SetWidth(560)
    copyBox:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
        copyFrame:Hide()
    end)
    scroll:SetScrollChild(copyBox)
end

local function ShowCopyText(heading, lines)
    local ok = pcall(function()
        if not copyFrame then BuildCopyFrame() end
        copyTitle:SetText(heading)
        copyBox:SetText(table.concat(lines, "\n"))
        copyBox:SetCursorPosition(0)
        copyBox:HighlightText()
        copyFrame:Show()
        copyBox:SetFocus()
    end)
    if not ok then
        for _, line in ipairs(lines) do print(line) end
    end
    return ok
end

-- What the addon sees for one unit, in the copy window and kept in the saved
-- variables so it can be read outside the game after a /reload.
local function Describe(value)
    if IsSecret(value) then return "<secret>" end
    -- Escaped so colour codes show up instead of colouring the line.
    return (tostring(value):gsub("|", "||"))
end

local function Fields(value, depth)
    if IsSecret(value) then return "<secret>" end
    if type(value) ~= "table" then return Describe(value) end
    if depth >= 3 then return "{...}" end
    local keys = {}
    for k in pairs(value) do
        if type(value[k]) ~= "function" then table.insert(keys, k) end
    end
    table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
    local parts = {}
    for _, k in ipairs(keys) do
        table.insert(parts, tostring(k) .. "=" .. Fields(value[k], depth + 1))
    end
    return "{" .. table.concat(parts, ", ") .. "}"
end

-- The quest log's own view of each objective, which may stay readable in
-- dungeons where the tooltip does not.
local function QuestLogState()
    local out = {}
    if not (GetNumQuestLogEntries and GetQuestLogTitle) then return out end
    local ok, count = pcall(GetNumQuestLogEntries)
    for i = 1, ok and tonumber(count) or 0 do
        local okTitle, title, _, _, isHeader, _, isComplete, _, questID = pcall(GetQuestLogTitle, i)
        if okTitle and not isHeader then
            local line = ("%s id %s complete %s"):format(Describe(title), Describe(questID), Describe(isComplete))
            if C_QuestLog and C_QuestLog.GetQuestObjectives and type(questID) == "number" then
                local okObj, objectives = pcall(C_QuestLog.GetQuestObjectives, questID)
                line = line .. " objectives " .. Fields(okObj and objectives or nil, 0)
            end
            table.insert(out, line)
        end
    end
    return out
end

local function Debug(unit)
    local report = {}
    local function Add(fmt, ...) table.insert(report, string.format(fmt, ...)) end
    if GetBuildInfo then
        local version, build = GetBuildInfo()
        Add("QuestPlateProgress debug, build %s (%s)", tostring(build), tostring(version))
    end
    Add("player %s", Describe(UnitName and UnitName("player")))
    Add("unit %s, exists %s, name %s", unit, Describe(UnitExists and UnitExists(unit)),
        Describe(UnitName and UnitName(unit)))
    Add("C_TooltipInfo.GetUnit %s, C_NamePlate.GetNamePlateForUnit %s",
        tostring(C_TooltipInfo and C_TooltipInfo.GetUnit ~= nil),
        tostring(C_NamePlate and C_NamePlate.GetNamePlateForUnit ~= nil))
    local plate = PlateFor(unit)
    Add("plate %s, token %s", tostring(plate ~= nil), Describe(plate and plate.namePlateUnitToken))
    local plateUnits = {}
    for token in pairs(units) do table.insert(plateUnits, token) end
    table.sort(plateUnits)
    Add("nameplate units seen: %s", #plateUnits > 0 and table.concat(plateUnits, " ") or "none")
    for i, line in ipairs(TooltipLines(unit)) do
        local name, done, needed = ParseObjective(line.text)
        Add("line %d: type %s, text %s -> %s", i + 1, Describe(line.type), Describe(line.text),
            name and ("%s %s/%s"):format(name, tostring(done), tostring(needed)) or "no objective")
    end
    -- Every field of every line, to find one that still tells a finished
    -- objective apart where the text is hidden.
    if C_TooltipInfo and C_TooltipInfo.GetUnit then
        local ok, data = pcall(C_TooltipInfo.GetUnit, unit)
        for i, line in ipairs(ok and data and data.lines or {}) do
            Add("raw %d: %s", i, Fields(line, 0))
        end
    end
    for _, entry in ipairs(QuestLogState()) do Add("log: %s", entry) end
    local relatedAPI = C_QuestLog and C_QuestLog.UnitIsRelatedToActiveQuest
    local okRelated, related = false, nil
    if relatedAPI then okRelated, related = pcall(relatedAPI, unit) end
    local okCount, _, quests = false, nil, nil
    if C_QuestLog and C_QuestLog.GetNumQuestLogEntries then
        okCount, _, quests = pcall(C_QuestLog.GetNumQuestLogEntries)
    end
    Add("related to your quests: API %s, answer %s; quests in log %s; taken as %s",
        tostring(relatedAPI ~= nil), okRelated and Describe(related) or "error",
        okCount and Describe(quests) or "?", tostring(RelatedToYou(unit)))
    local counts, titleAt = {}, nil
    for i, line in ipairs(TooltipLines(unit)) do
        if line.type == QUEST_TITLE_LINE then
            titleAt = i + 1
            table.insert(counts, { at = titleAt, members = 0 })
        elseif line.type == QUEST_PLAYER_LINE and titleAt then
            counts[#counts].members = counts[#counts].members + 1
        end
    end
    local parts = {}
    for _, c in ipairs(counts) do table.insert(parts, ("line %d: %d"):format(c.at, c.members)) end
    Add("group size %s; members per quest: %s", tostring(GroupSize()),
        #parts > 0 and table.concat(parts, ", ") or "no quests")
    local shown, count = ProgressText(unit)
    Add("shown: %s (%d lines)", Describe(shown), count)
    QuestPlateProgressDB.debug = report
    return report
end

-- ------------------------------------------------------------
-- Slash commands
-- ------------------------------------------------------------

local function Help()
    Msg("commands:")
    print("  /qpp              -- show current state")
    print("  /qpp on | off     -- show or hide the progress text")
    print("  /qpp party on | off -- also show party members' progress")
    print("  /qpp dungeon on | off -- also show in dungeons and raids")
    print("  /qpp size <n>     -- text size, " .. MIN_FONT_SIZE .. "-" .. MAX_FONT_SIZE)
    print("  /qpp move <x> <y> -- pixels from the middle of the health bar; minus is left/down")
    print("  /qpp x <n> | y <n> -- one of the two")
    print("  /qpp center       -- back to the middle")
    print("  /qpp reset        -- default size and placement")
    print("  /qpp options      -- open the options page")
    print("  /qpp debug        -- what it sees on your target (or mouseover)")
end

SLASH_QUESTPLATEPROGRESS1 = "/qpp"
SlashCmdList["QUESTPLATEPROGRESS"] = function(input)
    local cmd, rest = (input or ""):lower():match("^%s*(%S*)%s*(.-)%s*$")
    if cmd == "" then
        Msg("%s | text size %d | moved %d, %d", QuestPlateProgressDB.enabled and "on" or "off",
            QuestPlateProgressDB.fontSize, QuestPlateProgressDB.x, QuestPlateProgressDB.y)
    elseif cmd == "on" or cmd == "off" then
        SetEnabled(cmd == "on")
        Msg(cmd)
    elseif cmd == "party" and (rest == "on" or rest == "off") then
        SetShowParty(rest == "on")
        Msg("party members' progress %s", rest == "on" and "shown" or "hidden")
    elseif cmd == "dungeon" and (rest == "on" or rest == "off") then
        SetInDungeons(rest == "on")
        Msg("progress in dungeons and raids %s", rest == "on" and "shown" or "hidden")
    elseif cmd == "size" and tonumber(rest) then
        SetFontSize(rest)
        Msg("text size %d", QuestPlateProgressDB.fontSize)
    elseif cmd == "move" and rest:match("^%-?%d+%s+%-?%d+$") then
        local x, y = rest:match("^(%-?%d+)%s+(%-?%d+)$")
        SetX(x)
        SetY(y)
        Msg("moved %d, %d", QuestPlateProgressDB.x, QuestPlateProgressDB.y)
    elseif (cmd == "x" or cmd == "y") and tonumber(rest) then
        if cmd == "x" then SetX(rest) else SetY(rest) end
        Msg("moved %d, %d", QuestPlateProgressDB.x, QuestPlateProgressDB.y)
    elseif cmd == "center" or cmd == "centre" then
        SetX(0)
        SetY(0)
        Msg("back in the middle")
    elseif cmd == "reset" then
        SetFontSize(DEFAULTS.fontSize)
        SetX(DEFAULTS.x)
        SetY(DEFAULTS.y)
        Msg("text size %d, moved %d, %d", QuestPlateProgressDB.fontSize, QuestPlateProgressDB.x,
            QuestPlateProgressDB.y)
    elseif cmd == "options" or cmd == "gui" then
        OpenSettings()
    elseif cmd == "debug" then
        local unit = (UnitExists and UnitExists("target")) and "target" or "mouseover"
        if ShowCopyText("QuestPlateProgress debug: " .. unit, Debug(unit)) then
            Msg("debug for %s is in the copy window.", unit)
        end
    else
        Help()
    end
end
