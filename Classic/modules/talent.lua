---@class XIVBar
local XIVBar = select(2, ...)
local _G = _G
local xb = XIVBar
local L = XIVBar.L
local compat = XIVBar.compat or {}

local TalentModule = xb:NewModule("TalentModule", 'AceEvent-3.0')
  local GetSpecializationInfo = GetSpecializationInfo or GetTalentTabInfo
  local GetSpecialization = GetSpecialization or GetPrimaryTalentTree

  local IsAddOnLoaded = (compat and compat.IsAddOnLoaded) or (C_AddOns and C_AddOns.IsAddOnLoaded) or _G.IsAddOnLoaded
  local isVanilla = compat.isClassicOrTBC or compat.isForever

-- Classic Era still has the legacy talent globals. Forever 1.60.1 does not.
-- C_SpecializationInfo.GetSpecializationInfo inserts role and primaryStat
-- before pointsSpent, so the fallback remaps to the GetTalentTabInfo order.
local function GetTalentTabCount()
    if GetNumTalentTabs then
        return GetNumTalentTabs()
    end
    if C_SpecializationInfo and C_SpecializationInfo.GetNumSpecializationsForClassID then
        local classID = select(3, UnitClass("player"))
        return C_SpecializationInfo.GetNumSpecializationsForClassID(classID) or 0
    end
    return 0
end

local function GetTalentTabInfoCompat(index, isInspect, isPet, groupIndex)
    if GetTalentTabInfo then
        return GetTalentTabInfo(index, isInspect, isPet, groupIndex)
    end
    if not (C_SpecializationInfo and C_SpecializationInfo.GetSpecializationInfo) then
        return nil
    end
    local specId, name, description, icon, _, _, pointsSpent, background, previewPointsSpent, isUnlocked =
        C_SpecializationInfo.GetSpecializationInfo(index, isInspect or false, isPet or false, nil, nil, groupIndex)
    return specId, name, description, icon, pointsSpent, background, previewPointsSpent, isUnlocked
end

local function GetTalentGroupCount()
    -- Forever's talent frame unlocks the second build with GetNumSpecGroups.
    -- GetNumTalentGroups is not provided on Camelot.
    if compat.isForever and GetNumSpecGroups then
        return GetNumSpecGroups() or 1
    end
    if GetNumTalentGroups then
        return GetNumTalentGroups()
    end
    return 1
end

-- Forever spends points on C_Traits groups inside one class tree.
-- GetSpecializationInfo.pointsSpent stays 0, so the classic tab scan never
-- finds a name. Each dual-spec build has its own combat config.
local function GetForeverGroupSpec(groupIndex)
    if not (C_SpecializationInfo and C_ClassTalents and C_Traits
        and C_SpecializationInfo.GetSpecialization
        and C_SpecializationInfo.GetSpecializationInfo
        and C_SpecializationInfo.GetCombatConfigIDForSpecGroup
        and C_ClassTalents.GetTraitTreeForSpec
        and C_Traits.GetGroupDisplayInfoByTreeID
        and C_Traits.GetGroupCurrencyInfo) then
        return nil
    end

    local specIndex = C_SpecializationInfo.GetSpecialization()
    if not specIndex then
        return "Not set", 1
    end
    local specId = C_SpecializationInfo.GetSpecializationInfo(specIndex)
    if not specId or specId == 0 then
        return "Not set", 1
    end
    local treeID = C_ClassTalents.GetTraitTreeForSpec(specId)
    if not treeID then
        return "Not set", 1
    end
    local displayInfos = C_Traits.GetGroupDisplayInfoByTreeID(treeID)
    if not displayInfos or #displayInfos == 0 then
        return "Not set", 1
    end

    local groupIDs = {}
    for i, displayInfo in ipairs(displayInfos) do
        groupIDs[i] = displayInfo.groupID
    end

    local spentByGroup = {}
    local configID = C_SpecializationInfo.GetCombatConfigIDForSpecGroup(groupIndex)
    if configID then
        local groupInfos = C_Traits.GetGroupCurrencyInfo(configID, groupIDs)
        if groupInfos then
            for _, groupInfo in ipairs(groupInfos) do
                local currencyInfo = groupInfo.currencyInfos and groupInfo.currencyInfos[1]
                if currencyInfo then
                    spentByGroup[groupInfo.traitNodeGroupID] = currencyInfo.spent or 0
                end
            end
        end
    end

    local name = "Not set"
    local activeTab = 1
    local highestPoints = 0
    for i, displayInfo in ipairs(displayInfos) do
        local spent = spentByGroup[displayInfo.groupID] or 0
        if spent > highestPoints and displayInfo.displayName and displayInfo.displayName ~= "" then
            highestPoints = spent
            name = displayInfo.displayName
            activeTab = i
        end
    end
    return name, activeTab
end

local function GetActiveTalentGroupCompat()
    if GetActiveTalentGroup then
        return GetActiveTalentGroup()
    end
    if C_SpecializationInfo and C_SpecializationInfo.GetActiveSpecGroup then
        return C_SpecializationInfo.GetActiveSpecGroup()
    end
    return 1
end

  function TalentModule:GetName()
      return TALENTS
  end

function TalentModule:dump(o)
    if type(o) == 'table' then
        local s = '{ '
        for k, v in pairs(o) do
            if type(k) ~= 'number' then
                k = '"' .. k .. '"'
            end
            s = s .. '[' .. k .. '] = ' .. self:dump(v) .. ','
        end
        return s .. '} '
    else
        return tostring(o)
    end
end

-- Skin Support for ElvUI/TukUI
-- Make sure to disable "Tooltip" in the Skins section of ElvUI together with
-- unchecking "Use ElvUI for tooltips" in XIV options to not have ElvUI fuck with tooltips
function TalentModule:SkinFrame(frame, name)
    if self.useElvUI then
        if frame.StripTextures then
            frame:StripTextures()
        end
        if frame.SetTemplate then
            frame:SetTemplate("Transparent")
        end

        local close = _G[name .. "CloseButton"] or frame.CloseButton
        if close and close.SetAlpha then
            if _G.ElvUI then
                _G.ElvUI[1]:GetModule('Skins'):HandleCloseButton(close)
            end

            if _G.Tukui and _G.Tukui[1] and _G.Tukui[1].SkinCloseButton then
                _G.Tukui[1].SkinCloseButton(close)
            end
            close:SetAlpha(1)
        end
    end
end

function TalentModule:OnInitialize()
    self.currentSpecID = 0
    self.currentLootSpecID = 0
    self.specCoords = {
        [1] = {0.00, 0.25, 0, 1},
        [2] = {0.25, 0.50, 0, 1},
        [3] = {0.50, 0.75, 0, 1},
        [4] = {0.75, 1.00, 0, 1}
    }
    self.extraPadding = (xb.constants.popupPadding * 3)
    self.optionTextExtra = 4
    self.specButtons = {}
    self.lootSpecButtons = {}
    self.classIcon = xb.constants.mediaPath .. 'spec\\' .. xb.constants.playerClass
    self.useElvUI = xb.db.profile.general.useElvUI and (IsAddOnLoaded('ElvUI') or IsAddOnLoaded('Tukui'))
end

function TalentModule:OnEnable()
    if not xb.db.profile.modules.talent.enabled then
        self:Disable()
        return
    end

    if isVanilla then
        local highestPoints = 0
        for i = 1, GetTalentTabCount() do
            local _, _, _, _, pointsSpent = GetTalentTabInfoCompat(i)
            pointsSpent = tonumber(pointsSpent) or 0
            if pointsSpent > highestPoints then
                highestPoints = pointsSpent
                self.currentSpecID = i
            end
        end
    else
        self.currentSpecID = GetSpecialization()
        self.currentLootSpecID = GetLootSpecialization()
    end

    if self.currentSpecID == 5 then
        self:Disable()
        return
    end

    if self.talentFrame == nil then
        self.talentFrame = CreateFrame("FRAME", "talentFrame", xb:GetFrame('bar'))
        xb:RegisterFrame('talentFrame', self.talentFrame)
    end
    self.talentFrame:Show()

    self:CreateTalentFrames()
    self:RegisterFrameEvents()
    self:Refresh()
end

function TalentModule:OnDisable()
    if self.talentFrame and self.talentFrame:IsVisible() then
        self.talentFrame:Hide()
    end
    self:UnregisterEvent('TRADE_SKILL_UPDATE')
    self:UnregisterEvent('SPELLS_CHANGED')
    self:UnregisterEvent('UNIT_SPELLCAST_STOP')

    if isVanilla then
        self:UnregisterEvent('ACTIVE_PLAYER_SPECIALIZATION_CHANGED')
        self:UnregisterEvent('ACTIVE_TALENT_GROUP_CHANGED')
        self:UnregisterEvent('CONFIRM_TALENT_WIPE')
        self:UnregisterEvent('PLAYER_TALENT_UPDATE')
    else
        self:UnregisterEvent('PLAYER_SPECIALIZATION_CHANGED')
        self:UnregisterEvent('ACTIVE_TALENT_GROUP_CHANGED')
        self:UnregisterEvent('PLAYER_LOOT_SPEC_UPDATED')
    end
end

local function GetVanillaActiveSpec()
    local active = GetActiveTalentGroupCompat()
    if compat.isForever then
        local name, activeTab = GetForeverGroupSpec(active)
        if name then
            return active, name, activeTab
        end
    end

    local highestPoints1, name1, activeTab1 = 0, "", 1
    local highestPoints2, name2, activeTab2 = 0, "", 1

    local numSpecs = GetTalentGroupCount()

    for i = 1, GetTalentTabCount() do
        local _, name, _, _, pointsSpent = GetTalentTabInfoCompat(i, false, false, 1)
        pointsSpent = tonumber(pointsSpent) or 0
        if pointsSpent > highestPoints1 then
            highestPoints1 = pointsSpent
            name1 = name or "Unknown"
            activeTab1 = i
        end
    end

    if numSpecs > 1 then
        for i = 1, GetTalentTabCount() do
            local _, name, _, _, pointsSpent = GetTalentTabInfoCompat(i, false, false, 2)
            pointsSpent = tonumber(pointsSpent) or 0
            if pointsSpent > highestPoints2 then
                highestPoints2 = pointsSpent
                name2 = name or "Unknown"
                activeTab2 = i
            end
        end
    end

    local name = "Not set"
    local activeTab = 1
    if active == 1 and highestPoints1 > 0 then
        name = name1
        activeTab = activeTab1
    elseif active == 2 and highestPoints2 > 0 then
        name = name2
        activeTab = activeTab2
    end

    return active, name, activeTab
end

function TalentModule:Refresh()
    if InCombatLockdown() then
        return
    end

    local db = xb.db.profile
    if self.talentFrame == nil then
        return
    end
    if not db.modules.talent.enabled then
        self:Disable()
        return
    end

    local iconSize = db.text.fontSize + db.general.barPadding
    local textHeight = db.text.fontSize

    if isVanilla then
        local active, name, activeTab = GetVanillaActiveSpec()
        self.currentSpecID = active

        self.specIcon:SetTexture(self.classIcon)
        if name == "Not set" then
            self.specIcon:SetTexCoord(unpack(self.specCoords[1]))
        else
            self.specIcon:SetTexCoord(unpack(self.specCoords[activeTab]))
        end

        self.specIcon:SetSize(iconSize, iconSize)
        self.specIcon:ClearAllPoints()
        self.specIcon:SetPoint('LEFT')
        self.specIcon:SetVertexColor(xb:GetColor('normal'))

        self.specText:SetFont(xb:GetFont(textHeight))
        self.specText:SetTextColor(xb:GetColor('normal'))
        self.specText:SetText(string.upper(name or ""))
        self.specText:ClearAllPoints()
        self.specText:SetPoint('LEFT', self.specIcon, 'RIGHT', 5, 0)
        self.specText:Show()
    else
        self.currentSpecID = GetSpecialization()
        self.currentLootSpecID = GetLootSpecialization()

        local _, name = GetSpecializationInfo(self.currentSpecID)

        self.specIcon:SetTexture(self.classIcon)
        self.specIcon:SetTexCoord(unpack(self.specCoords[self.currentSpecID]))
        self.specIcon:SetSize(iconSize, iconSize)
        self.specIcon:ClearAllPoints()
        self.specIcon:SetPoint('LEFT')
        self.specIcon:SetVertexColor(xb:GetColor('normal'))

        self.specText:SetFont(xb:GetFont(textHeight))
        self.specText:SetTextColor(xb:GetColor('normal'))
        self.specText:SetText(string.upper(name or ""))
        self.specText:ClearAllPoints()
        self.specText:SetPoint('LEFT', self.specIcon, 'RIGHT', 5, 0)

        self.lootSpecButtons[0].icon:SetTexture(self.classIcon)
        self.lootSpecButtons[0].icon:SetTexCoord(unpack(self.specCoords[self.currentSpecID]))

        self.specText:Show()
    end

    self.specFrame:SetSize(iconSize + self.specText:GetWidth() + 5, xb:GetHeight())
    self.specFrame:ClearAllPoints()
    self.specFrame:SetPoint('LEFT')

    if self.specFrame:GetWidth() < db.modules.talent.minWidth then
        self.specFrame:SetWidth(db.modules.talent.minWidth)
    end

    self.talentFrame:SetSize(self.specFrame:GetWidth(), xb:GetHeight())

    if xb:ApplyModuleFreePlacement('talent', self.talentFrame) then
        self:CreateSpecPopup()
        if not isVanilla then
            self:CreateLootSpecPopup()
        end
        return
    end

    local relativeAnchorPoint = 'LEFT'
    local xOffset = db.general.moduleSpacing
    local anchorFrame = xb:GetFrame('clockFrame')

    if anchorFrame and anchorFrame:IsVisible() then
        self.talentFrame:ClearAllPoints()
        self.talentFrame:SetPoint('RIGHT', anchorFrame, relativeAnchorPoint, -(xOffset), 0)
    else
        local tradeskillFrame = xb:GetFrame('tradeskillFrame')
        local currencyFrame = xb:GetFrame('currencyFrame')

        if tradeskillFrame and tradeskillFrame:IsVisible() then
            anchorFrame = tradeskillFrame
        elseif currencyFrame and currencyFrame:IsVisible() then
            anchorFrame = currencyFrame
        else
            relativeAnchorPoint = 'RIGHT'
            xOffset = 0
            anchorFrame = xb:GetFrame('bar')
        end

        self.talentFrame:ClearAllPoints()
        self.talentFrame:SetPoint('RIGHT', anchorFrame, relativeAnchorPoint, -(xOffset), 0)
    end

    self:CreateSpecPopup()
    if not isVanilla then
        self:CreateLootSpecPopup()
    end
end

function TalentModule:CreateTalentFrames()
    self.specFrame = self.specFrame or CreateFrame('BUTTON', nil, self.talentFrame, 'SecureActionButtonTemplate')
    self.specIcon = self.specIcon or self.specFrame:CreateTexture(nil, 'OVERLAY')
    self.specText = self.specText or self.specFrame:CreateFontString(nil, 'OVERLAY')

    local template = (TooltipBackdropTemplateMixin and "TooltipBackdropTemplate") or
                         (BackdropTemplateMixin and "BackdropTemplate")
    self.specPopup = self.specPopup or CreateFrame('BUTTON', 'SpecPopup', self.specFrame, template)
    self.specPopup:SetFrameStrata('TOOLTIP')
    xb:RegisterMouseoverHoldFrame(self.specPopup, true)

    if not isVanilla then
        self.lootSpecPopup = self.lootSpecPopup or CreateFrame('BUTTON', 'LootPopup', self.specFrame, template)
        self.lootSpecPopup:SetFrameStrata('TOOLTIP')
        xb:RegisterMouseoverHoldFrame(self.lootSpecPopup, true)
    end

    if TooltipBackdropTemplateMixin then
        self.specPopup.layoutType = GameTooltip.layoutType
        NineSlicePanelMixin.OnLoad(self.specPopup.NineSlice)

        if GameTooltip.layoutType then
            self.specPopup.NineSlice:SetCenterColor(GameTooltip.NineSlice:GetCenterColor())
            self.specPopup.NineSlice:SetBorderColor(GameTooltip.NineSlice:GetBorderColor())
        end

        if not isVanilla then
            self.lootSpecPopup.layoutType = GameTooltip.layoutType
            NineSlicePanelMixin.OnLoad(self.lootSpecPopup.NineSlice)

            if GameTooltip.layoutType then
                self.lootSpecPopup.NineSlice:SetCenterColor(GameTooltip.NineSlice:GetCenterColor())
                self.lootSpecPopup.NineSlice:SetBorderColor(GameTooltip.NineSlice:GetBorderColor())
            end
        end
    else
        local backdrop = GameTooltip:GetBackdrop()
        if backdrop and (not self.useElvUI) then
            self.specPopup:SetBackdrop(backdrop)
            self.specPopup:SetBackdropColor(GameTooltip:GetBackdropColor())
            self.specPopup:SetBackdropBorderColor(GameTooltip:GetBackdropBorderColor())
            if not isVanilla then
                self.lootSpecPopup:SetBackdrop(backdrop)
                self.lootSpecPopup:SetBackdropColor(GameTooltip:GetBackdropColor())
                self.lootSpecPopup:SetBackdropBorderColor(GameTooltip:GetBackdropBorderColor())
            end
        end
    end

    self:CreateSpecPopup()
    if not isVanilla then
        self:CreateLootSpecPopup()
    end
end

function TalentModule:RegisterFrameEvents()
    if isVanilla then
        self:RegisterEvent('ACTIVE_PLAYER_SPECIALIZATION_CHANGED', 'Refresh')
        self:RegisterEvent('ACTIVE_TALENT_GROUP_CHANGED', 'Refresh')
        self:RegisterEvent('CONFIRM_TALENT_WIPE', 'Refresh')
        self:RegisterEvent('PLAYER_TALENT_UPDATE', 'Refresh')
    else
        self:RegisterEvent('PLAYER_SPECIALIZATION_CHANGED', 'Refresh')
        self:RegisterEvent('ACTIVE_TALENT_GROUP_CHANGED', 'Refresh')
        self:RegisterEvent('PLAYER_LOOT_SPEC_UPDATED', 'Refresh')
    end

    self.specFrame:EnableMouse(true)
    self.specFrame:RegisterForClicks('AnyUp')

    self.specFrame:SetScript('OnEnter', function()
        if InCombatLockdown() then
            return
        end
        self.specText:SetTextColor(unpack(xb:HoverColors()))
        if xb.db.profile.modules.talent.showTooltip and xb:ShouldShowTooltip() then
            if (not self.specPopup:IsVisible()) or (self.lootSpecPopup and not self.lootSpecPopup:IsVisible()) then
                self:ShowTooltip()
            end
        end
    end)

    self.specFrame:SetScript('OnLeave', function()
        if InCombatLockdown() then
            return
        end
        self.specText:SetTextColor(xb:GetColor('normal'))
        if xb.db.profile.modules.talent.showTooltip then
            GameTooltip:Hide()
        end
    end)

    self.specFrame:SetScript('OnClick', function(_, button)
        if InCombatLockdown() then
            return
        end

        if button == 'LeftButton' then
            if self:GetTalentLockText() ~= nil then
                if xb.db.profile.modules.talent.showTooltip and xb:ShouldShowTooltip() then
                    self:ShowTooltip()
                end
                return
            end
            if not self.specPopup:IsVisible() then
                if self.lootSpecPopup then
                    xb:HidePopup(self.lootSpecPopup)
                end
                self:CreateSpecPopup()
                xb:ShowPopup(self.specPopup)
            else
                xb:HidePopup(self.specPopup)
                if xb.db.profile.modules.talent.showTooltip and xb:ShouldShowTooltip() then
                    self:ShowTooltip()
                end
            end
        elseif button == 'RightButton' and self.lootSpecPopup then
            if not self.lootSpecPopup:IsVisible() then
                xb:HidePopup(self.specPopup)
                self:CreateLootSpecPopup()
                xb:ShowPopup(self.lootSpecPopup)
            else
                xb:HidePopup(self.lootSpecPopup)
                if xb.db.profile.modules.talent.showTooltip and xb:ShouldShowTooltip() then
                    self:ShowTooltip()
                end
            end
        end
    end)

    self:RegisterMessage('XIVBar_FrameHide', function(_, name)
        if name == 'clockFrame' then
            self:Refresh()
        end
    end)

    self:RegisterMessage('XIVBar_FrameShow', function(_, name)
        if name == 'clockFrame' then
            self:Refresh()
        end
    end)
end

function TalentModule:CreateSpecPopup()
    if isVanilla then
        return self:CreateSpecPopupVanilla()
    end

    return self:CreateSpecPopupProgression()
end

function TalentModule:CreateSpecPopupProgression()
    if not self.specPopup then
        return
    end

    local db = xb.db.profile
    local iconSize = db.text.fontSize + db.general.barPadding
    self.specOptionString = self.specOptionString or self.specPopup:CreateFontString(nil, 'OVERLAY')
    self.specOptionString:SetFont(xb:GetFont(db.text.fontSize + self.optionTextExtra))
    local r, g, b, _ = unpack(xb:HoverColors())
    self.specOptionString:SetTextColor(r, g, b, 1)
    self.specOptionString:SetText(L["SET_SPECIALIZATION"])
    self.specOptionString:SetPoint('TOP', 0, -(xb.constants.popupPadding))
    self.specOptionString:SetPoint('CENTER')

    local popupWidth = self.specPopup:GetWidth()
    local popupHeight = xb.constants.popupPadding + db.text.fontSize + self.optionTextExtra
    local changedWidth = false
    for i = 1, GetNumSpecializations() do
        if self.specButtons[i] == nil then
            local _, name = GetSpecializationInfo(i)
            local button = CreateFrame('BUTTON', nil, self.specPopup)
            local buttonText = button:CreateFontString(nil, 'OVERLAY')
            local buttonIcon = button:CreateTexture(nil, 'OVERLAY')

            buttonIcon:SetTexture(self.classIcon)
            buttonIcon:SetTexCoord(unpack(self.specCoords[i]))
            buttonIcon:SetSize(iconSize, iconSize)
            buttonIcon:SetPoint('LEFT')
            buttonIcon:SetVertexColor(xb:GetColor('normal'))

            buttonText:SetFont(xb:GetFont(db.text.fontSize))
            buttonText:SetTextColor(xb:GetColor('normal'))
            buttonText:SetText(name)
            buttonText:SetPoint('LEFT', buttonIcon, 'RIGHT', 5, 0)
            local textWidth = iconSize + 5 + buttonText:GetStringWidth()

            button:SetID(i)
            button:SetSize(textWidth, iconSize)
            button.isSettable = true

            button:EnableMouse(true)
            button:RegisterForClicks('AnyUp')

            button:SetScript('OnEnter', function()
                buttonText:SetTextColor(r, g, b, 1)
            end)

            button:SetScript('OnLeave', function()
                buttonText:SetTextColor(xb:GetColor('normal'))
            end)

            button:SetScript('OnClick', function(clickedButton, mouseButton)
                if InCombatLockdown() then
                    return
                end
                if mouseButton == 'LeftButton' then
                    SetSpecialization(clickedButton:GetID())
                end
                TalentModule.specPopup:Hide()
            end)

            self.specButtons[i] = button

            if textWidth > popupWidth then
                popupWidth = textWidth
                changedWidth = true
            end
        end
    end

    for _, button in pairs(self.specButtons) do
        if button.isSettable then
            button:SetPoint('LEFT', xb.constants.popupPadding, 0)
            button:SetPoint('TOP', 0, -(popupHeight + xb.constants.popupPadding))
            button:SetPoint('RIGHT')
            popupHeight = popupHeight + xb.constants.popupPadding + db.text.fontSize
        else
            button:Hide()
        end
    end
    if changedWidth then
        popupWidth = popupWidth + self.extraPadding
    end

    if popupWidth < self.specFrame:GetWidth() then
        popupWidth = self.specFrame:GetWidth()
    end

    if popupWidth < (self.specOptionString:GetStringWidth() + self.extraPadding) then
        popupWidth = (self.specOptionString:GetStringWidth() + self.extraPadding)
    end
    self.specPopup:SetSize(popupWidth, popupHeight + xb.constants.popupPadding)

    self.specPopup:ClearAllPoints()
    self.specPopup:SetPoint(db.general.barPosition, self.specFrame, xb.miniTextPosition, 0, 0)
    self:SkinFrame(self.specPopup, "SpecToolTip")
    self.specPopup:Hide()
end

function TalentModule:CreateSpecPopupVanilla()
    if not self.specPopup then
        return
    end

    for _, button in pairs(self.specButtons) do
        if button then
            button:Hide()
            button:SetParent(nil)
        end
    end
    wipe(self.specButtons)

    local db = xb.db.profile
    local iconSize = db.text.fontSize + db.general.barPadding
    self.specOptionString = self.specOptionString or self.specPopup:CreateFontString(nil, 'OVERLAY')
    self.specOptionString:SetFont(xb:GetFont(db.text.fontSize + self.optionTextExtra))
    local r, g, b, _ = unpack(xb:HoverColors())
    self.specOptionString:SetTextColor(r, g, b, 1)
    self.specOptionString:SetText(L["SET_SPECIALIZATION"])
    self.specOptionString:SetPoint('TOP', 0, -(xb.constants.popupPadding))
    self.specOptionString:SetPoint('CENTER')

    local popupWidth = self.specPopup:GetWidth()
    local popupHeight = xb.constants.popupPadding + db.text.fontSize + self.optionTextExtra
    local changedWidth = false

    local numSpecs = GetTalentGroupCount()
    for i = 1, numSpecs do
        local name, activeTab
        if compat.isForever then
            name, activeTab = GetForeverGroupSpec(i)
        end
        if not name then
            name = "Not set"
            activeTab = 1
            local highestPoints = 0
            for tabIndex = 1, GetTalentTabCount() do
                local _, specName, _, _, pointsSpent = GetTalentTabInfoCompat(tabIndex, false, false, i)
                pointsSpent = tonumber(pointsSpent) or 0
                if pointsSpent > highestPoints then
                    highestPoints = pointsSpent
                    name = specName or "Not set"
                    activeTab = tabIndex
                end
            end
        end

        local button = CreateFrame('BUTTON', nil, self.specPopup)
        local buttonText = button:CreateFontString(nil, 'OVERLAY')
        local buttonIcon = button:CreateTexture(nil, 'OVERLAY')

        buttonIcon:SetTexture(self.classIcon)
        if name == "Not set" then
            buttonIcon:SetTexCoord(unpack(self.specCoords[1]))
        else
            buttonIcon:SetTexCoord(unpack(self.specCoords[activeTab]))
        end
        buttonIcon:SetSize(iconSize, iconSize)
        buttonIcon:SetPoint('LEFT')
        buttonIcon:SetVertexColor(xb:GetColor('normal'))

        buttonText:SetFont(xb:GetFont(db.text.fontSize))
        buttonText:SetTextColor(xb:GetColor('normal'))
        buttonText:SetText(name)
        buttonText:SetPoint('LEFT', buttonIcon, 'RIGHT', 5, 0)
        local textWidth = iconSize + 5 + buttonText:GetStringWidth()

        button:SetID(i)
        button:SetSize(textWidth, iconSize)
        button.isSettable = true

        button:EnableMouse(true)
        button:RegisterForClicks('AnyUp')

        button:SetScript('OnEnter', function()
            buttonText:SetTextColor(r, g, b, 1)
        end)

        button:SetScript('OnLeave', function()
            buttonText:SetTextColor(xb:GetColor('normal'))
        end)

        button:SetScript('OnClick', function(_, clickButton)
            if InCombatLockdown() then
                return
            end
            if clickButton == 'LeftButton' then
                if SetActiveTalentGroup then
                    SetActiveTalentGroup(i)
                elseif SetActiveSpecGroup then
                    SetActiveSpecGroup(i)
                elseif C_SpecializationInfo and C_SpecializationInfo.SetActiveSpecGroup then
                    C_SpecializationInfo.SetActiveSpecGroup(i)
                end
            end
            TalentModule.specPopup:Hide()
        end)

        self.specButtons[i] = button

        if textWidth > popupWidth then
            popupWidth = textWidth
            changedWidth = true
        end
    end

    for _, button in pairs(self.specButtons) do
        if button.isSettable then
            button:SetPoint('LEFT', xb.constants.popupPadding, 0)
            button:SetPoint('TOP', 0, -(popupHeight + xb.constants.popupPadding))
            button:SetPoint('RIGHT')
            popupHeight = popupHeight + xb.constants.popupPadding + db.text.fontSize
        else
            button:Hide()
        end
    end

    if changedWidth then
        popupWidth = popupWidth + self.extraPadding
    end

    if popupWidth < self.specFrame:GetWidth() then
        popupWidth = self.specFrame:GetWidth()
    end

    if popupWidth < (self.specOptionString:GetStringWidth() + self.extraPadding) then
        popupWidth = (self.specOptionString:GetStringWidth() + self.extraPadding)
    end

    self.specPopup:SetSize(popupWidth, popupHeight + xb.constants.popupPadding)

    self.specPopup:ClearAllPoints()
    self.specPopup:SetPoint(db.general.barPosition, self.specFrame, xb.miniTextPosition, 0, 0)
    self:SkinFrame(self.specPopup, "SpecToolTip")
    self.specPopup:Hide()
end

function TalentModule:CreateLootSpecPopup()
    if not self.lootSpecPopup then
        return
    end

    local db = xb.db.profile
    local iconSize = db.text.fontSize + db.general.barPadding
    self.lootSpecOptionString = self.lootSpecOptionString or self.lootSpecPopup:CreateFontString(nil, 'OVERLAY')
    self.lootSpecOptionString:SetFont(xb:GetFont(db.text.fontSize + self.optionTextExtra))
    local r, g, b, _ = unpack(xb:HoverColors())
    self.lootSpecOptionString:SetTextColor(r, g, b, 1)
    self.lootSpecOptionString:SetText(L["SET_LOOT_SPECIALIZATION"])
    self.lootSpecOptionString:SetPoint('TOP', 0, -(xb.constants.popupPadding))
    self.lootSpecOptionString:SetPoint('CENTER')

    local popupWidth = self.lootSpecPopup:GetWidth()
    local popupHeight = xb.constants.popupPadding + db.text.fontSize + self.optionTextExtra
    local changedWidth = false
    for i = 0, GetNumSpecializations() do
        if self.lootSpecButtons[i] == nil then
            local specId = i
            local name
            if i == 0 then
                name = L["CURRENT_SPECIALIZATION"]
                specId = self.currentSpecID
            else
                local _, specName = GetSpecializationInfo(i)
                name = specName
            end
            local button = CreateFrame('BUTTON', nil, self.lootSpecPopup)
            local buttonText = button:CreateFontString(nil, 'OVERLAY')
            local buttonIcon = button:CreateTexture(nil, 'OVERLAY')

            buttonIcon:SetTexture(self.classIcon)
            buttonIcon:SetTexCoord(unpack(self.specCoords[specId]))
            buttonIcon:SetSize(iconSize, iconSize)
            buttonIcon:SetPoint('LEFT')
            buttonIcon:SetVertexColor(xb:GetColor('normal'))

            buttonText:SetFont(xb:GetFont(db.text.fontSize))
            buttonText:SetTextColor(xb:GetColor('normal'))
            buttonText:SetText(name)
            buttonText:SetPoint('LEFT', buttonIcon, 'RIGHT', 5, 0)
            local textWidth = iconSize + 5 + buttonText:GetStringWidth()

            button:SetID(i)
            button:SetSize(textWidth, iconSize)
            button.isSettable = true
            button.text = buttonText
            button.icon = buttonIcon

            button:EnableMouse(true)
            button:RegisterForClicks('AnyUp')

            button:SetScript('OnEnter', function()
                buttonText:SetTextColor(r, g, b, 1)
            end)

            button:SetScript('OnLeave', function()
                buttonText:SetTextColor(xb:GetColor('normal'))
            end)

            button:SetScript('OnClick', function(clickedButton, clickButton)
                if InCombatLockdown() then
                    return
                end
                if clickButton == 'LeftButton' then
                    local id
                    if clickedButton:GetID() ~= 0 then
                        id = GetSpecializationInfo(clickedButton:GetID())
                    else
                        id = GetSpecializationInfo(GetSpecialization())
                    end
                    SetLootSpecialization(id)
                end
                TalentModule.lootSpecPopup:Hide()
            end)

            self.lootSpecButtons[i] = button

            if textWidth > popupWidth then
                popupWidth = textWidth
                changedWidth = true
            end
        end
    end

    for _, button in pairs(self.lootSpecButtons) do
        if button.isSettable then
            button:SetPoint('LEFT', xb.constants.popupPadding, 0)
            button:SetPoint('TOP', 0, -(popupHeight + xb.constants.popupPadding))
            button:SetPoint('RIGHT')
            popupHeight = popupHeight + xb.constants.popupPadding + db.text.fontSize
        else
            button:Hide()
        end
    end
    if changedWidth then
        popupWidth = popupWidth + self.extraPadding
    end

    if popupWidth < self.specFrame:GetWidth() then
        popupWidth = self.specFrame:GetWidth()
    end

    if popupWidth < (self.lootSpecOptionString:GetStringWidth() + self.extraPadding) then
        popupWidth = (self.lootSpecOptionString:GetStringWidth() + self.extraPadding)
    end
    self.lootSpecPopup:SetSize(popupWidth, popupHeight + xb.constants.popupPadding)

    self.lootSpecPopup:ClearAllPoints()
    self.lootSpecPopup:SetPoint(db.general.barPosition, self.specFrame, xb.miniTextPosition, 0, 0)
    self:SkinFrame(self.lootSpecPopup, "LootSpecToolTip")
    self.lootSpecPopup:Hide()
end

function TalentModule:GetTalentLockText()
    local micro = _G.TalentMicroButton
    if not micro or not micro.IsEnabled then
        return nil
    end
    if micro.UpdateMicroButton then
        micro:UpdateMicroButton()
    end
    if micro:IsEnabled() then
        return nil
    end
    if micro.minLevel and _G.FEATURE_BECOMES_AVAILABLE_AT_LEVEL then
        return format(_G.FEATURE_BECOMES_AVAILABLE_AT_LEVEL, micro.minLevel)
    end
    local tip = micro.disabledTooltip
    if type(tip) == "function" then
        tip = tip(micro)
    end
    if type(tip) == "string" then
        return tip
    end
    return ""
end

function TalentModule:ShowTooltip()
    if not xb.db.profile.modules.talent.showTooltip then
        return
    end
    if not xb:ShouldShowTooltip() then
        GameTooltip:Hide()
        return
    end

    local r, g, b, _ = unpack(xb:HoverColors())
    local lockText = self:GetTalentLockText()
    if lockText ~= nil then
        GameTooltip:SetOwner(self.talentFrame, 'ANCHOR_' .. xb.miniTextPosition)
        GameTooltip:ClearLines()
        GameTooltip:AddLine("|cFFFFFFFF[|r" .. SPECIALIZATION .. "|cFFFFFFFF]|r", r, g, b)
        if lockText ~= "" then
            GameTooltip:AddLine(" ")
            local color = _G.RED_FONT_COLOR
            if color then
                GameTooltip:AddLine(lockText, color.r, color.g, color.b, true)
            else
                GameTooltip:AddLine(lockText, 1, 0.1, 0.1, true)
            end
        end
        GameTooltip:Show()
        return
    end

    local name = ''
    if not isVanilla then
        if self.currentLootSpecID == 0 and GetSpecializationInfo then
            name = select(2, GetSpecializationInfo(self.currentSpecID)) or ''
        elseif GetSpecializationInfoByID then
            name = select(2, GetSpecializationInfoByID(self.currentLootSpecID)) or ''
        end
    end

    GameTooltip:SetOwner(self.talentFrame, 'ANCHOR_' .. xb.miniTextPosition)
    GameTooltip:ClearLines()
    GameTooltip:AddLine("|cFFFFFFFF[|r" .. SPECIALIZATION .. "|cFFFFFFFF]|r", r, g, b)
    GameTooltip:AddLine(" ")
    if not isVanilla then
        GameTooltip:AddDoubleLine(L["CURRENT_LOOT_SPECIALIZATION"], "|cFFFFFFFF" .. name .. "|r", r, g, b, 1, 1, 1)
        GameTooltip:AddLine(" ")
    end
    GameTooltip:AddDoubleLine('<' .. L["LEFT_CLICK"] .. '>', L["SET_SPECIALIZATION"], r, g, b, 1, 1, 1)
    if not isVanilla then
        GameTooltip:AddDoubleLine('<' .. L["RIGHT_CLICK"] .. '>', L["SET_LOOT_SPECIALIZATION"], r, g, b, 1, 1, 1)
    end
    GameTooltip:Show()
end

function TalentModule:GetDefaultOptions()
    return 'talent', {
        enabled = true,
        showTooltip = true,
        minWidth = 50
    }
end

function TalentModule:GetConfig()
    return {
        name = self:GetName(),
        type = "group",
        args = {
            enable = {
                name = ENABLE,
                order = 0,
                type = "toggle",
                get = function()
                    return xb.db.profile.modules.talent.enabled
                end,
                set = function(_, val)
                    xb.db.profile.modules.talent.enabled = val
                    if val then
                        self:Enable()
                    else
                        self:Disable()
                    end
                end
            },
            showTooltip = {
                name = L["SHOW_TOOLTIPS"],
                order = 2,
                type = "toggle",
                get = function()
                    return xb.db.profile.modules.talent.showTooltip
                end,
                set = function(_, val)
                    xb.db.profile.modules.talent.showTooltip = val
                    self:Refresh()
                end
            },
            minWidth = {
                name = L["TALENT_MINIMUM_WIDTH"],
                type = 'range',
                order = 3,
                min = 10,
                max = 200,
                step = 10,
                get = function()
                    return xb.db.profile.modules.talent.minWidth
                end,
                set = function(_, val)
                    xb.db.profile.modules.talent.minWidth = val
                    self:Refresh()
                end
            }
        }
    }
end
