---@class XIVBar
local XIVBar = select(2, ...);
local _G = _G;
local xb = XIVBar;
local L = XIVBar.L;
local compat = xb.compat or {}

-- Mists shares load_modules_classic.xml with TBC. Weapon skills do not exist there,
-- nor on Retail, so the module is not registered on those clients.
if not (compat.features and compat.features.weaponSkills and compat.features.weaponSkills.available) then
    return
end

-- Skill line IDs from Forever SkillsFrame.lua (WEAPON_SKILL_LINES) and
-- PaperDollFrameConstants.lua. Defense is 95. Classic feral combat is 134;
-- Forever's shapeshift weapon skill is 3014.
local WEAPON_SKILL_IDS = {
    [43] = true,   -- Swords
    [44] = true,   -- Axes
    [45] = true,   -- Bows
    [46] = true,   -- Guns
    [54] = true,   -- Maces
    [55] = true,   -- Two-Handed Swords
    [95] = true,   -- Defense
    [134] = true,  -- Feral Combat
    [136] = true,  -- Staves
    [160] = true,  -- Two-Handed Maces
    [162] = true,  -- Unarmed
    [172] = true,  -- Two-Handed Axes
    [173] = true,  -- Daggers
    [176] = true,  -- Thrown
    [226] = true,  -- Crossbows
    [228] = true,  -- Wands
    [229] = true,  -- Polearms
    [473] = true,  -- Fist Weapons
    [3014] = true, -- Feral Combat (Forever)
}

local DEFENSE_SKILL_ID = 95
local UNARMED_SKILL_ID = 162
local FIST_SKILL_ID = 473
local FERAL_SKILL_IDS = {
    [134] = true,
    [3014] = true,
}

-- ItemWeaponSubclass values from ItemConstantsDocumentation.lua, mapped the
-- same way as WEAPON_SUBCLASS_TO_SKILL_ID in PaperDollFrameStats.lua.
local SUBCLASS_TO_SKILL = {
    [0] = 44,   -- Axe1H
    [1] = 172,  -- Axe2H
    [2] = 45,   -- Bows
    [3] = 46,   -- Guns
    [4] = 54,   -- Mace1H
    [5] = 160,  -- Mace2H
    [6] = 229,  -- Polearm
    [7] = 43,   -- Sword1H
    [8] = 55,   -- Sword2H
    [10] = 136, -- Staff
    [13] = 162, -- Unarmed / fist weapons
    [15] = 173, -- Dagger
    [16] = 176, -- Thrown
    [18] = 226, -- Crossbow
    [19] = 228, -- Wand
}

local WEAPON_CLASS_ID = 2
local FISHING_POLE_SUBCLASS = 20
local NAME_LIMIT = 20

-- STAT_CATEGORY_WEAPON_SKILLS exists on Forever only (BlizzardInterfaceResources
-- forever). Vanilla 1.15 and TBC 2.5 have no global for the skill header, so
-- those clients still match the localized names below.
local WEAPON_HEADERS = {
    ["Weapon Skills"] = true,
    ["Compétences d'armes"] = true,
    ["Compétences d’armes"] = true,
    ["Waffenfertigkeiten"] = true,
    ["Habilidades con armas"] = true,
    ["Perícias com Armas"] = true,
    ["Оружейные навыки"] = true,
    ["武器技能"] = true,
    ["무기 숙련"] = true,
}

if type(STAT_CATEGORY_WEAPON_SKILLS) == "string" and STAT_CATEGORY_WEAPON_SKILLS ~= "" then
    WEAPON_HEADERS[STAT_CATEGORY_WEAPON_SKILLS] = true
end

local UNARMED_NAMES = {
    ["Unarmed"] = true,
    ["Mains nues"] = true,
    ["Unbewaffnet"] = true,
    ["Sin armas"] = true,
    ["Combate Desarmado"] = true,
    ["Desarmado"] = true,
    ["Рукопашный бой"] = true,
    ["徒手战斗"] = true,
    ["徒手戰鬥"] = true,
    ["맨손 전투"] = true,
}

local FERAL_NAMES = {
    ["Feral Combat"] = true,
    ["Combat farouche"] = true,
    ["Wilder Kampf"] = true,
    ["Combate Feral"] = true,
    ["Combate feral"] = true,
    ["Бой зверя"] = true,
    ["野性战斗"] = true,
    ["野性戰鬥"] = true,
    ["야성 전투"] = true,
}

local WeaponSkillsModule = xb:NewModule("WeaponSkillsModule", "AceEvent-3.0")

local function UsesSkillInfo()
    return C_SkillInfo and C_SkillInfo.GetNumSkillLines and C_SkillInfo.GetSkillLineInfo
end

local function SkillLineCount()
    if UsesSkillInfo() then
        return C_SkillInfo.GetNumSkillLines() or 0
    end
    if GetNumSkillLines then
        return GetNumSkillLines() or 0
    end
    return 0
end

local function ReadSkillLine(index)
    if UsesSkillInfo() then
        local info = C_SkillInfo.GetSkillLineInfo(index)
        if not info or type(info.name) ~= "string" or info.name == "" then
            return nil
        end
        return {
            name = info.name,
            isHeader = info.isHeader and true or false,
            isExpanded = not info.isCollapsed,
            rank = info.rank or 0,
            modifier = info.modifier or 0,
            maxRank = info.maxRank or 0,
            skillID = info.skillID,
        }
    end

    if not GetSkillLineInfo then
        return nil
    end

    local name, isHeader, isExpanded, rank, _, modifier, maxRank = GetSkillLineInfo(index)
    if type(name) ~= "string" or name == "" then
        return nil
    end
    return {
        name = name,
        isHeader = isHeader and true or false,
        isExpanded = isExpanded and true or false,
        rank = rank or 0,
        modifier = modifier or 0,
        maxRank = maxRank or 0,
    }
end

local function ExpandHeader(index)
    if UsesSkillInfo() and C_SkillInfo.ExpandSkillHeader then
        C_SkillInfo.ExpandSkillHeader(index)
    elseif ExpandSkillHeader then
        ExpandSkillHeader(index)
    end
end

local function CollapseHeader(index)
    if UsesSkillInfo() and C_SkillInfo.CollapseSkillHeader then
        C_SkillInfo.CollapseSkillHeader(index)
    elseif CollapseSkillHeader then
        CollapseSkillHeader(index)
    end
end

local function IsWeaponHeader(name)
    if type(name) ~= "string" then
        return false
    end
    if WEAPON_HEADERS[name] then
        return true
    end
    local trimmed = string.match(name, "^%s*(.-)%s*$")
    return trimmed ~= nil and WEAPON_HEADERS[trimmed] == true
end

local function DefenseName()
    -- Same text on Vanilla, TBC, and Forever. The category global is the
    -- paper-doll label; the rating name is the fallback when it is absent.
    if type(STAT_CATEGORY_DEFENSE) == "string" and STAT_CATEGORY_DEFENSE ~= "" then
        return STAT_CATEGORY_DEFENSE
    end
    if type(COMBAT_RATING_NAME2) == "string" and COMBAT_RATING_NAME2 ~= "" then
        return COMBAT_RATING_NAME2
    end
    return nil
end

local function IsDefense(skill)
    if skill.skillID == DEFENSE_SKILL_ID then
        return true
    end
    local defense = DefenseName()
    return defense ~= nil and skill.name == defense
end

local function IsUnarmed(skill)
    return skill.skillID == UNARMED_SKILL_ID or UNARMED_NAMES[skill.name] == true
end

local function IsFeral(skill)
    return (skill.skillID and FERAL_SKILL_IDS[skill.skillID]) or FERAL_NAMES[skill.name] == true
end

local function FindByName(skills, name)
    if type(name) ~= "string" or name == "" then
        return nil
    end
    for _, skill in ipairs(skills) do
        if skill.name == name then
            return skill
        end
    end
    return nil
end

local function FindByID(skills, skillID)
    if type(skillID) ~= "number" then
        return nil
    end
    for _, skill in ipairs(skills) do
        if skill.skillID == skillID then
            return skill
        end
    end
    return nil
end

local function ItemWeaponInfo(itemID)
    if not itemID then
        return nil
    end

    if C_Item and C_Item.GetItemInfoInstant then
        local _, _, subType, _, _, classID, subclassID = C_Item.GetItemInfoInstant(itemID)
        if classID ~= nil then
            return classID, subclassID, subType
        end
    end

    if GetItemInfo then
        local _, _, _, _, _, _, subType, _, _, _, _, classID, subclassID = GetItemInfo(itemID)
        return classID, subclassID, subType
    end

    return nil
end

local function NamesMatch(skillName, subType)
    if type(skillName) ~= "string" or type(subType) ~= "string" then
        return false
    end
    if skillName == "" or subType == "" then
        return false
    end
    return string.find(subType, skillName, 1, true) ~= nil
        or string.find(skillName, subType, 1, true) ~= nil
end

local function MatchItemSkill(skills, itemID)
    local classID, subclassID, subType = ItemWeaponInfo(itemID)
    if classID ~= nil and classID ~= WEAPON_CLASS_ID then
        return nil
    end
    if subclassID == FISHING_POLE_SUBCLASS then
        return nil
    end

    local mappedID = subclassID and SUBCLASS_TO_SKILL[subclassID]
    if mappedID then
        local byID = FindByID(skills, mappedID)
        if byID then
            return byID
        end
        if subclassID == 13 then
            local fist = FindByID(skills, FIST_SKILL_ID)
            if fist then
                return fist
            end
        end
    end

    if type(subType) ~= "string" then
        return nil
    end

    local best
    for _, skill in ipairs(skills) do
        if not IsDefense(skill) and not IsFeral(skill) and NamesMatch(skill.name, subType) then
            if not best or string.len(skill.name) > string.len(best.name) then
                best = skill
            end
        end
    end
    return best
end

local function FormatRank(skill)
    local text
    if skill.modifier ~= 0 then
        text = string.format("%d%+d / %d", skill.rank, skill.modifier, skill.maxRank)
    else
        text = string.format("%d / %d", skill.rank, skill.maxRank)
    end
    if skill.maxRank > 0 then
        local percent = math.floor(((skill.rank + skill.modifier) / skill.maxRank) * 100)
        text = string.format("%s (%d%%)", text, percent)
    end
    return text
end

local function Truncate(name)
    if type(name) ~= "string" then
        return ""
    end
    if string.len(name) > NAME_LIMIT then
        return string.sub(name, 1, NAME_LIMIT) .. "..."
    end
    return name
end

function WeaponSkillsModule:IsFeatureAvailable()
    return compat.features
        and compat.features.weaponSkills
        and compat.features.weaponSkills.available
        and true
        or false
end

function WeaponSkillsModule:GetName()
    return L["WEAPON_SKILLS"]
end

function WeaponSkillsModule:OnInitialize()
    self.snapshot = nil
    self.snapshotReady = false
    self.skills = {}
    self.reading = false
end

function WeaponSkillsModule:CharDB()
    xb.db.char.modules = xb.db.char.modules or {}
    xb.db.char.modules.weaponSkills = xb.db.char.modules.weaponSkills or {}
    return xb.db.char.modules.weaponSkills
end

function WeaponSkillsModule:ReadWeaponSkills()
    if self.reading then
        return self.skills or {}
    end

    self.reading = true
    local expandedIndex
    local count = SkillLineCount()
    for index = 1, count do
        local line = ReadSkillLine(index)
        if line and line.isHeader and IsWeaponHeader(line.name) and not line.isExpanded then
            ExpandHeader(index)
            expandedIndex = index
            break
        end
    end

    count = SkillLineCount()
    local skills = {}
    local seen = {}
    local inHeader = false

    local function AddLine(line)
        if not line or line.isHeader then
            return
        end
        local key = line.skillID or ("name:" .. line.name)
        if seen[key] then
            return
        end
        seen[key] = true
        skills[#skills + 1] = line
    end

    for index = 1, count do
        local line = ReadSkillLine(index)
        if line then
            if line.isHeader then
                inHeader = IsWeaponHeader(line.name)
            elseif inHeader then
                AddLine(line)
            end
        end
    end

    -- Classic lines have no skill ID. Forever can list weapon skills outside
    -- the header; those IDs come from SkillsFrame.lua and are added once.
    for index = 1, count do
        local line = ReadSkillLine(index)
        if line and not line.isHeader and line.skillID and WEAPON_SKILL_IDS[line.skillID] then
            AddLine(line)
        end
    end

    if expandedIndex then
        CollapseHeader(expandedIndex)
    end

    self.skills = skills
    self.reading = false
    return skills
end

function WeaponSkillsModule:UpdateSnapshot(skills)
    local nextSnapshot = {}
    for _, skill in ipairs(skills) do
        nextSnapshot[skill.name] = skill.rank
    end

    if not self.snapshotReady then
        if SkillLineCount() > 0 then
            self.snapshot = nextSnapshot
            self.snapshotReady = true
        end
        return
    end

    local db = xb.db.profile.modules.weaponSkills
    if db and db.autoSwitchOnSkillGain and self.snapshot then
        local bestName
        local bestDelta
        local bestIndex
        for index, skill in ipairs(skills) do
            local previous = self.snapshot[skill.name]
            local delta
            if previous == nil then
                delta = skill.rank > 0 and skill.rank or 1
            else
                delta = skill.rank - previous
            end
            if delta > 0 then
                if bestDelta == nil or delta > bestDelta or (delta == bestDelta and index < bestIndex) then
                    bestDelta = delta
                    bestIndex = index
                    bestName = skill.name
                end
            end
        end
        if bestName then
            self:CharDB().lastSkillName = bestName
        end
    end

    self.snapshot = nextSnapshot
end

function WeaponSkillsModule:ResolveEquipped(skills)
    if GetShapeshiftForm and GetShapeshiftForm() ~= 0 then
        local _, classToken = UnitClass("player")
        if classToken == "DRUID" then
            for _, skillID in ipairs({ 3014, 134 }) do
                local skill = FindByID(skills, skillID)
                if skill then
                    return skill
                end
            end
            for _, skill in ipairs(skills) do
                if IsFeral(skill) then
                    return skill
                end
            end
        end
    end

    local slots = { INVSLOT_MAINHAND, INVSLOT_OFFHAND, INVSLOT_RANGED }
    for _, slot in ipairs(slots) do
        if slot and GetInventoryItemID then
            local skill = MatchItemSkill(skills, GetInventoryItemID("player", slot))
            if skill then
                return skill
            end
        end
    end

    for _, skill in ipairs(skills) do
        if IsUnarmed(skill) then
            return skill
        end
    end

    return nil
end

function WeaponSkillsModule:SelectDisplay(skills)
    local db = xb.db.profile.modules.weaponSkills
    local char = self:CharDB()
    if db.autoSwitchOnSkillGain then
        local lastName = char.lastSkillName
        if type(lastName) == "string" and lastName ~= "" then
            local skill = FindByName(skills, lastName)
            if skill then
                return skill
            end
            char.lastSkillName = nil
        end
        return self:ResolveEquipped(skills)
    end

    local pinned = char.pinnedSkillName
    if type(pinned) == "string" and pinned ~= "" then
        local skill = FindByName(skills, pinned)
        if skill then
            return skill
        end
    end

    return self:ResolveEquipped(skills)
end

function WeaponSkillsModule:HideFrame()
    if not self.frame then
        return
    end
    self.frame:SetWidth(0)
    self.frame:Hide()
    self:RefreshVolume()
end

function WeaponSkillsModule:RefreshVolume()
    local volume = xb:GetModule("VolumeModule", true)
    if not volume or not volume.frame or not volume.Refresh or self.refreshingVolume then
        return
    end
    self.refreshingVolume = true
    volume:Refresh()
    self.refreshingVolume = false
end

function WeaponSkillsModule:OnEnable()
    if not self:IsFeatureAvailable() then
        return
    end

    if self.frame == nil then
        self.frame = CreateFrame("FRAME", nil, xb:GetFrame("bar"))
        xb:RegisterFrame("weaponSkillFrame", self.frame)
        self:CreateFrames()
    end

    self.snapshotReady = false
    self.snapshot = nil
    self.frame:Show()
    self:RegisterFrameEvents()
    local skills = self:ReadWeaponSkills()
    self:UpdateSnapshot(skills)
    xb:Refresh()
end

function WeaponSkillsModule:OnDisable()
    self:UnregisterAllEvents()
    self.snapshot = nil
    self.snapshotReady = false
    self:HideFrame()
end

function WeaponSkillsModule:RegisterFrameEvents()
    self:UnregisterAllEvents()
    self:RegisterEvent("SKILL_LINES_CHANGED", "OnSkillLinesChanged")
    self:RegisterEvent("PLAYER_EQUIPMENT_CHANGED", "Refresh")
    self:RegisterEvent("PLAYER_ENTERING_WORLD", "Refresh")
    self:RegisterEvent("UPDATE_SHAPESHIFT_FORM", "Refresh")
end

function WeaponSkillsModule:OnSkillLinesChanged()
    if self.reading or not self:IsFeatureAvailable() then
        return
    end
    local skills = self:ReadWeaponSkills()
    self:UpdateSnapshot(skills)
    self:Refresh(skills)
end

function WeaponSkillsModule:CreateFrames()
    self.barFrame = self.barFrame or CreateFrame("BUTTON", nil, self.frame)
    self.icon = self.icon or self.barFrame:CreateTexture(nil, "OVERLAY")
    self.text = self.text or self.barFrame:CreateFontString(nil, "OVERLAY")
    self.bar = self.bar or CreateFrame("STATUSBAR", nil, self.barFrame)
    self.barBg = self.barBg or self.bar:CreateTexture(nil, "BACKGROUND")

    self.barFrame:EnableMouse(true)
    self.barFrame:RegisterForClicks("LeftButtonUp")
    self.barFrame:SetScript("OnEnter", function()
        self:SetTextColor(true)
        self:ShowTooltip()
    end)
    self.barFrame:SetScript("OnLeave", function()
        self:SetTextColor(false)
        GameTooltip:Hide()
    end)
    self.barFrame:SetScript("OnClick", function()
        self:OpenSkills()
    end)
end

function WeaponSkillsModule:OpenSkills()
    if InCombatLockdown() or not ToggleCharacter then
        return
    end
    if _G.SkillFrame then
        ToggleCharacter("SkillFrame")
    elseif _G.SkillsFrame then
        ToggleCharacter("SkillsFrame")
    end
end

function WeaponSkillsModule:SetTextColor(hover)
    if not self.text then
        return
    end
    if hover then
        self.text:SetTextColor(unpack(xb:HoverColors()))
    else
        self.text:SetTextColor(xb:GetColor("normal"))
    end
end

function WeaponSkillsModule:Anchor()
    if xb:ApplyModuleFreePlacement("weaponSkills", self.frame) then
        return
    end

    local relativeAnchorPoint = "RIGHT"
    local xOffset = xb.db.profile.general.moduleSpacing
    local parentFrame = xb:GetFrame("armorFrame")
    if not xb.db.profile.modules.armor.enabled or not parentFrame or not parentFrame:IsShown() then
        parentFrame = xb:GetFrame("microMenuFrame")
        if not xb.db.profile.modules.microMenu.enabled or not parentFrame then
            parentFrame = xb:GetFrame("bar")
            relativeAnchorPoint = "LEFT"
            xOffset = 0
        end
    end

    self.frame:ClearAllPoints()
    self.frame:SetPoint("LEFT", parentFrame, relativeAnchorPoint, xOffset, 0)
end

function WeaponSkillsModule:Refresh(skills)
    if not self:IsFeatureAvailable() then
        self:HideFrame()
        return
    end

    local db = xb.db.profile.modules.weaponSkills
    if not self.frame or not db or not db.enabled then
        self:HideFrame()
        return
    end

    if type(skills) ~= "table" then
        skills = self:ReadWeaponSkills()
    end
    if not self.snapshotReady then
        self:UpdateSnapshot(skills)
    end
    self.skills = skills

    local display = self:SelectDisplay(skills)
    if not display then
        self:HideFrame()
        return
    end

    local profile = xb.db.profile
    local iconSize = profile.text.fontSize + profile.general.barPadding
    local textHeight = math.floor((xb:GetHeight() - 4) / 2)
    local barHeight = iconSize - textHeight - 2
    if barHeight < 2 then
        barHeight = 2
    end
    local barYOffset = math.floor((xb:GetHeight() - iconSize) / 2)
    if barYOffset < 0 then
        barYOffset = 0
    end

    self.icon:ClearAllPoints()
    self.icon:SetTexture(xb.constants.mediaPath .. "datatexts\\weapon")
    self.icon:SetSize(iconSize, iconSize)
    self.icon:SetPoint("LEFT")
    self.icon:SetVertexColor(xb:GetColor("normal"))

    self.text:SetFont(xb:GetFont(textHeight))
    self.text:SetText(Truncate(display.name))
    self.text:ClearAllPoints()
    self.text:SetPoint("TOPLEFT", self.icon, "TOPRIGHT", 5, 0)
    if self.barFrame:IsMouseOver() then
        self:SetTextColor(true)
    else
        self:SetTextColor(false)
    end

    local effective = display.rank + display.modifier
    local maxRank = display.maxRank
    if maxRank <= 0 then
        self.bar:SetMinMaxValues(0, 1)
        self.bar:SetValue(0)
    else
        if effective < 0 then
            effective = 0
        end
        if effective > maxRank then
            effective = maxRank
        end
        self.bar:SetMinMaxValues(0, maxRank)
        self.bar:SetValue(effective)
    end

    self.bar:SetStatusBarTexture("Interface/BUTTONS/WHITE8X8")
    if db.barClassColor then
        local classR, classG, classB = xb:GetClassColors()
        self.bar:SetStatusBarColor(classR, classG, classB, 1)
    else
        self.bar:SetStatusBarColor(xb:GetColor("normal"))
    end
    self.bar:ClearAllPoints()
    self.bar:SetSize(self.text:GetStringWidth(), barHeight)
    self.bar:SetPoint("BOTTOMLEFT", self.barFrame, "BOTTOMLEFT", iconSize + 5, barYOffset)

    local inactive = profile.color.inactive
    self.barBg:SetAllPoints()
    self.barBg:SetColorTexture(inactive.r, inactive.g, inactive.b, inactive.a)

    self.frame:SetSize(iconSize + self.text:GetStringWidth() + 5, xb:GetHeight())
    self.barFrame:SetAllPoints()
    self.frame:Show()
    self:Anchor()
    self:RefreshVolume()

    if GameTooltip:IsOwned(self.frame) or GameTooltip:IsOwned(self.barFrame) then
        self:ShowTooltip()
    end
end

function WeaponSkillsModule:ShowTooltip()
    if not xb:ShouldShowTooltip() or not self.frame then
        GameTooltip:Hide()
        return
    end

    local skills = self.skills or {}
    local r, g, b = unpack(xb:HoverColors())
    GameTooltip:SetOwner(self.frame, "ANCHOR_" .. xb.miniTextPosition)
    GameTooltip:AddLine("|cFFFFFFFF[|r" .. L["WEAPON_SKILLS"] .. "|cFFFFFFFF]|r", r, g, b)
    GameTooltip:AddLine(" ")

    if #skills == 0 then
        GameTooltip:AddLine(L["EQUIPPED_WEAPON"], 1, 1, 1)
    else
        for _, skill in ipairs(skills) do
            GameTooltip:AddDoubleLine(skill.name, FormatRank(skill), 1, 1, 1, 1, 1, 1)
        end
    end

    GameTooltip:AddLine(" ")
    GameTooltip:AddDoubleLine("<" .. L["LEFT_CLICK"] .. ">", SKILLS or L["WEAPON_SKILLS"], r, g, b, 1, 1, 1)
    GameTooltip:Show()
end

function WeaponSkillsModule:GetDefaultOptions()
    return "weaponSkills", {
        enabled = true,
        barClassColor = false,
        autoSwitchOnSkillGain = false,
    }
end

function WeaponSkillsModule:GetConfig()
    local function SkillValues()
        local values = {
            equipped = L["EQUIPPED_WEAPON"],
        }
        if self:IsFeatureAvailable() then
            for _, skill in ipairs(self:ReadWeaponSkills()) do
                values[skill.name] = skill.name
            end
        end
        return values
    end

    return {
        name = self:GetName(),
        type = "group",
        hidden = function()
            return not self:IsFeatureAvailable()
        end,
        args = {
            enable = {
                name = ENABLE,
                order = 0,
                type = "toggle",
                width = "full",
                get = function()
                    return xb.db.profile.modules.weaponSkills.enabled
                end,
                set = function(_, val)
                    xb.db.profile.modules.weaponSkills.enabled = val
                    if val then
                        self:Enable()
                    else
                        self:Disable()
                    end
                end,
            },
            barClassColor = {
                name = L["CLASS_COLOR_WEAPON_SKILLS"],
                order = 1,
                type = "toggle",
                width = "full",
                get = function()
                    return xb.db.profile.modules.weaponSkills.barClassColor
                end,
                set = function(_, val)
                    xb.db.profile.modules.weaponSkills.barClassColor = val
                    self:Refresh()
                end,
            },
            autoSwitchOnSkillGain = {
                name = L["SHOW_LAST_WEAPON_SKILL"],
                order = 2,
                type = "toggle",
                width = "full",
                get = function()
                    return xb.db.profile.modules.weaponSkills.autoSwitchOnSkillGain
                end,
                set = function(_, val)
                    xb.db.profile.modules.weaponSkills.autoSwitchOnSkillGain = val
                    self:Refresh()
                end,
            },
            pinnedSkill = {
                name = L["TRACKED_WEAPON_SKILL"],
                order = 3,
                type = "select",
                width = "full",
                values = SkillValues,
                sorting = function()
                    local order = { "equipped" }
                    if self:IsFeatureAvailable() then
                        for _, skill in ipairs(self:ReadWeaponSkills()) do
                            order[#order + 1] = skill.name
                        end
                    end
                    return order
                end,
                disabled = function()
                    return xb.db.profile.modules.weaponSkills.autoSwitchOnSkillGain
                end,
                get = function()
                    local pinned = self:CharDB().pinnedSkillName
                    if type(pinned) ~= "string" or pinned == "" then
                        return "equipped"
                    end
                    return pinned
                end,
                set = function(_, val)
                    if val == "equipped" then
                        self:CharDB().pinnedSkillName = nil
                    else
                        self:CharDB().pinnedSkillName = val
                    end
                    self:Refresh()
                end,
            },
        },
    }
end
