---@class XIVBar
local XIVBar = select(2, ...);
local xb = XIVBar;
local L = XIVBar.L;
local compat = xb.compat

local TravelModule = xb:NewModule("TravelModule", 'AceEvent-3.0')

local function SupportsMagePorts()
    return compat.features and compat.features.travel and compat.features.travel.magePortals
        and xb.constants.playerClass == 'MAGE'
end

local function SupportsSecondaryPorts()
    return compat.features and compat.features.travel and compat.features.travel.secondaryPorts
end

-- Era and Forever only have these class teleports. Order halls stay in Core travel.
local CLASS_PORT_SPELL = {
    DRUID = 18960, -- Teleport: Moonglade
    SHAMAN = 556, -- Astral Recall
}

-- Classic Era still has the item globals. Forever 1.60.1 only exposes C_Item.
local function IsUsableItemCompat(itemID)
    if IsUsableItem then
        return IsUsableItem(itemID)
    end
    if C_Item and C_Item.IsUsableItem then
        return C_Item.IsUsableItem(itemID)
    end
    return false
end

local function ItemOwned(itemID)
    if C_Item and C_Item.GetItemCount then
        return (C_Item.GetItemCount(itemID) or 0) > 0
    end
    if GetItemCount then
        return (GetItemCount(itemID) or 0) > 0
    end
    return false
end

function TravelModule:GetName()
    return L["TRAVEL"];
end

function TravelModule:OnInitialize()
    self.hearthstones = {
        184871, -- Dark Portal
        6948 -- Hearthstone
    }
    self.mageButtons = {}
    self.extraPadding = (xb.constants.popupPadding * 3)
    self.optionTextExtra = 4

    local profile = xb.db and xb.db.profile
    if profile and profile.hideAdditionalTooltipText == nil then
        profile.hideAdditionalTooltipText = true
    end
end

function TravelModule:OnEnable()
    if self.hearthFrame == nil then
        self.hearthFrame = CreateFrame('FRAME', nil, xb:GetFrame('bar'))
        xb:RegisterFrame('travelFrame', self.hearthFrame)
    end
    self.hearthFrame:Show()
    self:CreateFrames()
    self:RegisterFrameEvents()
    self:Refresh()
end

function TravelModule:OnDisable()
    self.hearthFrame:Hide()
    self:UnregisterEvent('SPELLS_CHANGED')
    self:UnregisterEvent('BAG_UPDATE_DELAYED')
    self:UnregisterEvent('HEARTHSTONE_BOUND')
    if self.mageTooltipTimer then
        self.mageTooltipTimer:Cancel()
        self.mageTooltipTimer = nil
    end
    if self.portTooltipTimer then
        self.portTooltipTimer:Cancel()
        self.portTooltipTimer = nil
    end
    if self.hearthTooltipTimer then
        self.hearthTooltipTimer:Cancel()
        self.hearthTooltipTimer = nil
    end
end

function TravelModule:CreateFrames()
    self.hearthButton = self.hearthButton or
                            CreateFrame('BUTTON', 'hearthButton', self.hearthFrame, 'SecureActionButtonTemplate')
    self.hearthIcon = self.hearthIcon or self.hearthButton:CreateTexture(nil, 'OVERLAY')
    self.hearthText = self.hearthText or self.hearthButton:CreateFontString(nil, 'OVERLAY')

    self.mageButton = self.mageButton or
                        CreateFrame('BUTTON', 'mageButton', self.hearthFrame, 'SecureActionButtonTemplate')
    self.mageIcon = self.mageIcon or self.mageButton:CreateTexture(nil, 'OVERLAY')
    self.mageText = self.mageText or self.mageButton:CreateFontString(nil, 'OVERLAY')

    self.portButton = self.portButton or
                        CreateFrame('BUTTON', 'portButton', self.hearthFrame, 'SecureActionButtonTemplate')
    self.portIcon = self.portIcon or self.portButton:CreateTexture(nil, 'OVERLAY')
    self.portText = self.portText or self.portButton:CreateFontString(nil, 'OVERLAY')

    local magePopupTemplate
    if TooltipBackdropTemplateMixin then
        magePopupTemplate = "TooltipBackdropTemplate"
    elseif BackdropTemplateMixin then
        magePopupTemplate = "BackdropTemplate"
    end
    self.magePopup = self.magePopup or
                         CreateFrame('BUTTON', 'magePopup', self.mageButton, magePopupTemplate)
    self.magePopup:SetFrameStrata("TOOLTIP")
    xb:RegisterMouseoverHoldFrame(self.magePopup, true)

    if TooltipBackdropTemplateMixin then
        self.magePopup.layoutType = GameTooltip.layoutType
        NineSlicePanelMixin.OnLoad(self.magePopup.NineSlice)

        if GameTooltip.layoutType then
            local nineSlice = self.magePopup.NineSlice
            local tooltipNineSlice = GameTooltip.NineSlice

            if nineSlice.SetCenterColor and tooltipNineSlice.GetCenterColor then
                nineSlice:SetCenterColor(tooltipNineSlice:GetCenterColor())
            end
            if nineSlice.SetBorderColor and tooltipNineSlice.GetBorderColor then
                nineSlice:SetBorderColor(tooltipNineSlice:GetBorderColor())
            end
        end
    else
        local backdrop = GameTooltip.GetBackdrop and GameTooltip:GetBackdrop()
        if backdrop then
            self.magePopup:SetBackdrop(backdrop)
            self.magePopup:SetBackdropColor(GameTooltip:GetBackdropColor())
            self.magePopup:SetBackdropBorderColor(GameTooltip:GetBackdropBorderColor())
        end
    end
end

function TravelModule:RegisterFrameEvents()
    self:RegisterEvent('SPELLS_CHANGED', 'Refresh')
    self:RegisterEvent('BAG_UPDATE_DELAYED', 'Refresh')
    self:RegisterEvent('HEARTHSTONE_BOUND', 'Refresh')
    self.hearthButton:EnableMouse(true)
    self.hearthButton:RegisterForClicks('AnyUp')
    -- Mouse-up clicks are dropped when ActionButtonUseKeyDown is on and the
    -- click is not flagged as a secure mouse press.
    self.hearthButton:SetAttribute("useOnKeyDown", false)
    self:BindHearthAction()

    self.hearthButton:SetScript('OnEnter', function()
        TravelModule:SetHearthColor()
        if not InCombatLockdown() then
            self:ShowHearthTooltip()
        end
    end)

    self.hearthButton:SetScript('OnLeave', function()
        TravelModule:SetHearthColor()
        if self.hearthTooltipTimer then
            self.hearthTooltipTimer:Cancel()
            self.hearthTooltipTimer = nil
        end
        GameTooltip:Hide()
    end)

    self.mageButton:EnableMouse(true)
    self.mageButton:RegisterForClicks("AnyUp", "AnyDown")
    self.mageButton:SetAttribute('*type1', 'macro')
    self.mageButton:SetAttribute('*type2', 'mageFunction')

    self.magePopup:EnableMouse(true)
    self.magePopup:RegisterForClicks('RightButtonUp')

    self.mageButton.mageFunction = self.mageButton.mageFunction or function()
        if TravelModule.magePopup:IsVisible() then
            xb:HidePopup(TravelModule.magePopup)
            self:ShowMageTooltip()
        else
            TravelModule:CreateMagePopup()
            xb:ShowPopup(TravelModule.magePopup)
            GameTooltip:Hide()
        end
    end

    self.magePopup:SetScript('OnClick', function(popupFrame, button)
        if button == 'RightButton' then xb:HidePopup(popupFrame) end
    end)

    self.mageButton:SetScript('OnEnter', function()
        self:SetMageColor()
        if not InCombatLockdown() then
            self:ShowMageTooltip()
        end
    end)

    self.mageButton:SetScript('OnLeave', function()
        self:SetMageColor()
        if self.mageTooltipTimer then
            self.mageTooltipTimer:Cancel()
            self.mageTooltipTimer = nil
        end
        GameTooltip:Hide()
    end)

    self.portButton:EnableMouse(true)
    self.portButton:RegisterForClicks("AnyUp", "AnyDown")
    self.portButton:SetAttribute('*type1', 'macro')

    self.portButton:SetScript('OnEnter', function()
        self:SetPortColor()
        if not InCombatLockdown() then
            self:ShowPortTooltip()
        end
    end)

    self.portButton:SetScript('OnLeave', function()
        self:SetPortColor()
        if self.portTooltipTimer then
            self.portTooltipTimer:Cancel()
            self.portTooltipTimer = nil
        end
        GameTooltip:Hide()
    end)
end

function TravelModule:FormatCooldown(cdTime)
    if type(cdTime) ~= "number" or cdTime <= 0 then return L["READY"] end
    local hours = string.format("%02.f", math.floor(cdTime / 3600))
    local minutes = string.format("%02.f", math.floor(cdTime / 60 - (hours * 60)))
    local seconds = string.format("%02.f", math.floor(cdTime - (hours * 3600) - (minutes * 60)))
    local retString = ''
    if tonumber(hours) ~= 0 then retString = hours .. ':' end
    if tonumber(minutes) ~= 0 or tonumber(hours) ~= 0 then
        retString = retString .. minutes .. ':'
    end
    return retString .. seconds
end

function TravelModule:GetFavoriteMageSpell()
    local favorite = xb.db and xb.db.char and xb.db.char.magePortItem
    local spell = xb.MagePortals:FindKnownSpell(favorite and favorite.spellId)
    if spell then
        return spell
    end
    return xb.MagePortals:GetFirstKnown()
end

local function PaintSpellButton(button, text, icon, spell, hideText, db)
    if button:IsMouseOver() then
        text:SetTextColor(unpack(xb:HoverColors()))
        if hideText then
            icon:SetVertexColor(unpack(xb:HoverColors()))
        end
    elseif spell then
        icon:SetVertexColor(xb:GetColor('normal'))
        text:SetTextColor(xb:GetColor('normal'))
    else
        icon:SetVertexColor(db.color.inactive.r, db.color.inactive.g,
                            db.color.inactive.b, db.color.inactive.a)
        text:SetTextColor(db.color.inactive.r, db.color.inactive.g,
                          db.color.inactive.b, db.color.inactive.a)
    end
end

function TravelModule:SetMageColor()
    if InCombatLockdown() then return end
    if not self.mageButton then return end

    local db = xb.db.profile
    local spell = self:GetFavoriteMageSpell()
    if spell then
        self.mageButton:SetAttribute("macrotext", "/cast " .. spell.name)
    end
    PaintSpellButton(self.mageButton, self.mageText, self.mageIcon, spell, db.hideMagePortText, db)
end

function TravelModule:CreateMagePopup()
    if not self.magePopup then return end

    local db = xb.db.profile
    local teleports, portals = xb.MagePortals:GetKnownSpells()

    self.mageOptionString = self.mageOptionString or
                                self.magePopup:CreateFontString(nil, 'OVERLAY')
    self.mageOptionString:SetFont(xb:GetFont(db.text.fontSize + self.optionTextExtra))
    local r, g, b, _ = unpack(xb:HoverColors())
    self.mageOptionString:SetTextColor(r, g, b, 1)
    self.mageOptionString:SetText(L["MAGE_PORTALS"])
    self.mageOptionString:SetPoint('TOP', 0, -(xb.constants.popupPadding))
    self.mageOptionString:SetPoint('CENTER')

    self.mageTeleportHeader = self.mageTeleportHeader or
                                  self.magePopup:CreateFontString(nil, 'OVERLAY')
    self.magePortalHeader = self.magePortalHeader or
                                self.magePopup:CreateFontString(nil, 'OVERLAY')

    local function styleHeader(header, text)
        header:SetFont(xb:GetFont(db.text.fontSize))
        header:SetTextColor(r, g, b, 1)
        header:SetText(text)
        header:Show()
    end

    if #teleports > 0 then
        styleHeader(self.mageTeleportHeader, L["MAGE_TELEPORTS"])
    else
        self.mageTeleportHeader:Hide()
    end
    if #portals > 0 then
        styleHeader(self.magePortalHeader, L["MAGE_PORTAL_SPELLS"])
    else
        self.magePortalHeader:Hide()
    end

    local popupWidth = self.magePopup:GetWidth()
    local popupHeight = xb.constants.popupPadding + db.text.fontSize + self.optionTextExtra
    local changedWidth = false
    local favorite = self:GetFavoriteMageSpell()
    local favoriteId = favorite and favorite.spellId

    if not self.mageButtons then self.mageButtons = {} end
    for _, button in pairs(self.mageButtons) do
        button.isSettable = false
        button:Hide()
    end

    local function ensureMageButton(spell)
        local button = self.mageButtons[spell.spellId]
        if button == nil then
            button = CreateFrame('BUTTON', nil, self.magePopup)
            local buttonText = button:CreateFontString(nil, 'OVERLAY')
            buttonText:SetFont(xb:GetFont(db.text.fontSize))
            buttonText:SetTextColor(xb:GetColor('normal'))
            buttonText:SetPoint('LEFT')
            button.textField = buttonText
            button.icon = button:CreateTexture(nil, 'OVERLAY')

            button:EnableMouse(true)
            button:RegisterForClicks('LeftButtonUp')
            button:SetScript('OnEnter', function()
                buttonText:SetTextColor(unpack(xb:HoverColors()))
            end)
            button:SetScript('OnLeave', function()
                buttonText:SetTextColor(xb:GetColor('normal'))
            end)
            button:SetScript('OnClick', function(clickedButton)
                xb.db.char.magePortItem = { spellId = clickedButton.spellId }
                xb:HidePopup(TravelModule.magePopup)
                TravelModule:Refresh()
            end)
            self.mageButtons[spell.spellId] = button
        end

        button.spellId = spell.spellId
        button.isSettable = true
        local label = spell.name
        if favoriteId == spell.spellId then
            label = label .. " |cffffffff(" .. L["SELECTED"] .. ")|r"
        end
        button.textField:SetText(label)
        local iconSize = db.text.fontSize
        local iconPad = db.general.barPadding
        button.icon:SetSize(iconSize, iconSize)
        button.icon:ClearAllPoints()
        button.icon:SetPoint('LEFT')
        button.textField:ClearAllPoints()
        local rowWidth = button.textField:GetStringWidth()
        if spell.icon then
            button.icon:SetTexture(spell.icon)
            button.icon:Show()
            button.textField:SetPoint('LEFT', button.icon, 'RIGHT', iconPad, 0)
            rowWidth = iconSize + iconPad + rowWidth
        else
            button.icon:Hide()
            button.textField:SetPoint('LEFT')
        end
        button:SetSize(rowWidth, db.text.fontSize)
        button:Show()
        if rowWidth > popupWidth then
            popupWidth = rowWidth
            changedWidth = true
        end
        return button
    end

    for i = 1, #teleports do
        ensureMageButton(teleports[i])
    end
    for i = 1, #portals do
        ensureMageButton(portals[i])
    end

    local function addHeader(header)
        if not header:IsShown() then return end
        header:ClearAllPoints()
        header:SetPoint('LEFT', xb.constants.popupPadding, 0)
        header:SetPoint('TOP', 0, -(popupHeight + xb.constants.popupPadding))
        header:SetPoint('RIGHT')
        popupHeight = popupHeight + xb.constants.popupPadding + db.text.fontSize
        local headerWidth = header:GetStringWidth()
        if headerWidth > popupWidth then
            popupWidth = headerWidth
            changedWidth = true
        end
    end

    local function addSpellButtons(list)
        for i = 1, #list do
            local button = self.mageButtons[list[i].spellId]
            if button and button.isSettable then
                button:ClearAllPoints()
                button:SetPoint('LEFT', xb.constants.popupPadding, 0)
                button:SetPoint('TOP', 0, -(popupHeight + xb.constants.popupPadding))
                button:SetPoint('RIGHT')
                popupHeight = popupHeight + xb.constants.popupPadding + db.text.fontSize
            end
        end
    end

    local headers = {
        teleport = self.mageTeleportHeader,
        portal = self.magePortalHeader,
    }
    local categories = xb.MagePortals:GetSortedKnownCategories()
    for i = 1, #categories do
        addHeader(headers[categories[i].kind])
        addSpellButtons(categories[i].list)
    end

    if changedWidth then popupWidth = popupWidth + self.extraPadding end

    if popupWidth < self.mageButton:GetWidth() then
        popupWidth = self.mageButton:GetWidth()
    end

    if popupWidth < (self.mageOptionString:GetStringWidth() + self.extraPadding) then
        popupWidth = (self.mageOptionString:GetStringWidth() + self.extraPadding)
    end
    self.magePopup:SetSize(popupWidth, popupHeight + xb.constants.popupPadding)
end

local function KeepTooltipOpen(holder, timerField, keepOpen, refresh)
    if holder[timerField] then
        return
    end
    holder[timerField] = C_Timer.NewTicker(1, function()
        if keepOpen() then
            refresh()
        elseif holder[timerField] then
            holder[timerField]:Cancel()
            holder[timerField] = nil
        end
    end)
end

function TravelModule:ShowMageTooltip()
    if not self.mageButton then return end
    if self.magePopup and self.magePopup:IsVisible() then return end

    if not xb:ShouldShowTooltip() then
        GameTooltip:Hide()
        return
    end

    GameTooltip:SetOwner(self.mageButton, 'ANCHOR_' .. xb.miniTextPosition)
    GameTooltip:ClearLines()
    local r, g, b, _ = unpack(xb:HoverColors())
    GameTooltip:AddLine("|cFFFFFFFF[|r" .. L["MAGE_PORTALS"] .. "|cFFFFFFFF]|r", r, g, b)
    GameTooltip:AddLine(" ")

    local favorite = self:GetFavoriteMageSpell()
    if favorite then
        local cdString = self:FormatCooldown(xb.MagePortals:GetCooldownRemaining(favorite.spellId))
        local favoriteLabel = xb.MagePortals:FormatIconLabel(favorite.icon, favorite.name, xb.db.profile.text.fontSize)
        if not xb.db.profile.hideAdditionalTooltipText then
            favoriteLabel = favoriteLabel .. " |cffffffff(" .. L["SELECTED"] .. ")|r"
        end
        GameTooltip:AddDoubleLine(favoriteLabel, cdString, r, g, b, 1, 1, 1)
    end

    local onCooldown = xb.MagePortals:GetOnCooldownSpells(favorite and favorite.spellId)
    for i = 1, #onCooldown do
        local spell = onCooldown[i]
        local label = xb.MagePortals:FormatIconLabel(spell.icon, spell.name, xb.db.profile.text.fontSize)
        GameTooltip:AddDoubleLine(label, self:FormatCooldown(spell.remaining), r, g, b, 1, 1, 1)
    end

    if favorite then
        GameTooltip:AddLine(" ")
        GameTooltip:AddDoubleLine('<' .. L["LEFT_CLICK"] .. '>', xb.MagePortals:FormatIconLabel(favorite.icon, favorite.name, xb.db.profile.text.fontSize), r, g, b, 1, 1, 1)
        GameTooltip:AddDoubleLine('<' .. L["RIGHT_CLICK"] .. '>', L["CHANGE_MAGE_PORT_OPTION"], r, g, b, 1, 1, 1)
    end
    GameTooltip:Show()

    KeepTooltipOpen(self, "mageTooltipTimer", function()
        return GameTooltip:IsOwned(self.mageButton) and not (self.magePopup and self.magePopup:IsVisible())
    end, function() self:ShowMageTooltip() end)
end

local HEARTH_SPELL_ID = 8690
local HEARTH_ITEM_ID = 6948

local function IsPlainNumber(value)
    return type(value) == "number" and not (issecretvalue and issecretvalue(value))
end

local function RemainingFromStart(startTime, duration, ignoreGcd)
    if not IsPlainNumber(startTime) or not IsPlainNumber(duration) then
        return 0
    end
    if ignoreGcd and duration <= 2 then
        return 0
    end
    if duration > 0 then
        return math.max(0, startTime + duration - GetTime())
    end
    return 0
end

local function ItemCooldownRemaining(itemID)
    local startTime, duration
    if C_Container and C_Container.GetItemCooldown then
        startTime, duration = C_Container.GetItemCooldown(itemID)
    elseif GetItemCooldown then
        startTime, duration = GetItemCooldown(itemID)
    end
    return RemainingFromStart(startTime, duration, false)
end

local function SpellCooldownRemaining(spellID)
    local startTime, duration
    if C_Spell and C_Spell.GetSpellCooldown then
        local info, extra = C_Spell.GetSpellCooldown(spellID)
        if type(info) == "table" then
            startTime = info.startTime
            duration = info.duration
        else
            startTime, duration = info, extra
        end
    elseif GetSpellCooldown then
        startTime, duration = GetSpellCooldown(spellID)
    end
    return RemainingFromStart(startTime, duration, true)
end

function TravelModule:GetHearthCooldownRemaining()
    local itemRemaining = ItemCooldownRemaining(HEARTH_ITEM_ID)
    local spellRemaining = SpellCooldownRemaining(HEARTH_SPELL_ID)
    if itemRemaining > spellRemaining then
        return itemRemaining
    end
    return spellRemaining
end

function TravelModule:ShowHearthTooltip()
    if not self.hearthButton then return end

    if not xb:ShouldShowTooltip() then
        GameTooltip:Hide()
        return
    end

    GameTooltip:SetOwner(self.hearthButton, 'ANCHOR_' .. xb.miniTextPosition)
    GameTooltip:ClearLines()
    local r, g, b, _ = unpack(xb:HoverColors())
    GameTooltip:AddLine("|cFFFFFFFF[|r" .. L["TRAVEL_COOLDOWNS"] .. "|cFFFFFFFF]|r", r, g, b)
    GameTooltip:AddLine(" ")

    local label = L["HEARTHSTONE"]
    if not xb.db.profile.hideAdditionalTooltipText then
        label = label .. " |cffffffff(" .. GetBindLocation() .. ")|r"
    end
    GameTooltip:AddDoubleLine(label, self:FormatCooldown(self:GetHearthCooldownRemaining()), r, g, b, 1, 1, 1)
    GameTooltip:Show()

    KeepTooltipOpen(self, "hearthTooltipTimer", function()
        return GameTooltip:IsOwned(self.hearthButton)
    end, function() self:ShowHearthTooltip() end)
end

local function KnownSpell(spellId)
    local spellBook = _G.C_SpellBook
    if spellBook and spellBook.IsSpellInSpellBook and spellBook.IsSpellInSpellBook(spellId) then
        return true
    end
    return IsPlayerSpell and IsPlayerSpell(spellId)
end

local function KnownHearthSpell()
    return KnownSpell(HEARTH_SPELL_ID)
end

local function SpellNameAndIcon(spellId)
    local name, icon
    if C_Spell and C_Spell.GetSpellInfo then
        local info = C_Spell.GetSpellInfo(spellId)
        if type(info) == "table" then
            name = info.name
            icon = info.iconID
        end
    end
    if not name and C_Spell and C_Spell.GetSpellName then
        name = C_Spell.GetSpellName(spellId)
    end
    if not icon and C_Spell and C_Spell.GetSpellTexture then
        icon = C_Spell.GetSpellTexture(spellId)
    end
    if not name and GetSpellInfo then
        local info, _, texture = GetSpellInfo(spellId)
        if type(info) == "table" then
            name = info.name
            icon = icon or info.iconID
        else
            name = info
            icon = icon or texture
        end
    end
    if name and not icon and GetSpellTexture then
        icon = GetSpellTexture(spellId)
    end
    return name, icon
end

local function HearthSpellName()
    return SpellNameAndIcon(HEARTH_SPELL_ID)
end

function TravelModule:GetClassPort()
    if not SupportsSecondaryPorts() then
        return nil
    end
    local spellId = CLASS_PORT_SPELL[xb.constants.playerClass]
    if not spellId or not KnownSpell(spellId) then
        return nil
    end
    local name = SpellNameAndIcon(spellId)
    if not name then
        return nil
    end
    return { spellId = spellId, name = name }
end

function TravelModule:SetPortColor()
    if InCombatLockdown() then return end
    if not self.portButton then return end

    local db = xb.db.profile
    local spell = self:GetClassPort()
    if spell then
        self.portButton:SetAttribute("macrotext", "/cast " .. spell.name)
    end
    PaintSpellButton(self.portButton, self.portText, self.portIcon, spell, db.hidePortText, db)
end

function TravelModule:ShowPortTooltip()
    local spell = self:GetClassPort()
    if not self.portButton or not spell then return end

    if not xb:ShouldShowTooltip() then
        GameTooltip:Hide()
        return
    end

    GameTooltip:SetOwner(self.portButton, 'ANCHOR_' .. xb.miniTextPosition)
    GameTooltip:ClearLines()
    local r, g, b, _ = unpack(xb:HoverColors())
    local cooldown = self:FormatCooldown(SpellCooldownRemaining(spell.spellId))
    GameTooltip:AddDoubleLine(spell.name, cooldown, r, g, b, 1, 1, 1)
    GameTooltip:Show()

    KeepTooltipOpen(self, "portTooltipTimer", function()
        return GameTooltip:IsOwned(self.portButton)
    end, function() self:ShowPortTooltip() end)
end

local function HearthItemID(hearthstones)
    if C_Container and C_Container.PlayerHasHearthstone then
        local id = C_Container.PlayerHasHearthstone()
        if id and id ~= 0 then
            return id
        end
    end
    for _, id in ipairs(hearthstones) do
        if IsUsableItemCompat(id) or ItemOwned(id) then
            return id
        end
    end
    return hearthstones[#hearthstones]
end

function TravelModule:BindHearthAction()
    local button = self.hearthButton
    local macro = "/use item:" .. HearthItemID(self.hearthstones)
    if KnownHearthSpell() then
        local spellName = HearthSpellName()
        if spellName then
            macro = macro .. "\n/cast " .. spellName
        end
    end
    button:SetAttribute("type", "macro")
    button:SetAttribute("*type1", "macro")
    button:SetAttribute("item", nil)
    button:SetAttribute("macrotext", macro)
    button:SetAttribute("*macrotext1", macro)
end

function TravelModule:SetHearthColor()
    if InCombatLockdown() then
        return;
    end

    self:BindHearthAction()

    if self.hearthButton:IsMouseOver() then
        self.hearthText:SetTextColor(unpack(xb:HoverColors()))
    else
        self.hearthIcon:SetVertexColor(xb:GetColor('normal'))
        self.hearthText:SetTextColor(xb:GetColor('normal'))
    end
end

local function LayoutBarButton(button, text, icon, label, hideText, texture, anchor, db)
    local iconSize = db.text.fontSize + db.general.barPadding
    text:SetFont(xb:GetFont(db.text.fontSize))
    text:SetText(hideText and '' or (label or ''))
    text:SetShown(not hideText)

    local textWidth = hideText and 0 or text:GetWidth()
    local buttonWidth = hideText and iconSize or (textWidth + iconSize + db.general.barPadding)
    button:SetSize(buttonWidth, xb:GetHeight())
    button:ClearAllPoints()
    if anchor then
        button:SetPoint("RIGHT", anchor, "LEFT", -(db.general.barPadding), 0)
    else
        button:SetPoint("RIGHT", button:GetParent(), "RIGHT", 0, 0)
    end

    text:SetPoint("RIGHT")
    icon:SetTexture(texture)
    icon:SetSize(iconSize, iconSize)
    icon:ClearAllPoints()
    if hideText then
        icon:SetPoint("RIGHT", button, "RIGHT", 0, 0)
    else
        icon:SetPoint("RIGHT", text, "LEFT", -(db.general.barPadding), 0)
    end
    button:Show()
    return button:GetWidth()
end

function TravelModule:Refresh()
    if self.hearthFrame == nil then
        return;
    end

    if not xb.db.profile.modules.travel.enabled then
        self:Disable();
        return;
    end

    local db = xb.db.profile
    local supportsMagePorts = SupportsMagePorts()
    local hasMageSpells = supportsMagePorts and xb.MagePortals:HasKnownSpells()
    local classPort = self:GetClassPort()

    if InCombatLockdown() then
        if not db.hideHearthstoneButton then
            self.hearthText:SetText(db.hideHearthstoneText and '' or GetBindLocation())
            self.hearthText:SetShown(not db.hideHearthstoneText)
            self:SetHearthColor()
        end
        if classPort and self.portText then
            self.portText:SetText(db.hidePortText and '' or classPort.name)
            self.portText:SetShown(not db.hidePortText)
            self:SetPortColor()
        end
        if supportsMagePorts and self.mageText then
            local combatMageSpell = self:GetFavoriteMageSpell()
            self.mageText:SetText(db.hideMagePortText and '' or (combatMageSpell and combatMageSpell.name or ''))
            self.mageText:SetShown(not db.hideMagePortText)
            self:SetMageColor()
        end
        return
    end

    local totalWidth = 0
    local anchor = nil
    local media = xb.constants.mediaPath .. 'datatexts\\'

    local function place(button, text, icon, label, hideText, texture)
        local width = LayoutBarButton(button, text, icon, label, hideText, texture, anchor, db)
        if anchor then
            totalWidth = totalWidth + db.general.barPadding
        end
        totalWidth = totalWidth + width
        anchor = button
    end

    if not db.hideHearthstoneButton then
        place(self.hearthButton, self.hearthText, self.hearthIcon, GetBindLocation(),
            db.hideHearthstoneText, media .. 'hearth')
        self:SetHearthColor()
    else
        self.hearthButton:Hide()
        self.hearthText:Hide()
    end

    if classPort and not db.hidePortButton then
        place(self.portButton, self.portText, self.portIcon, classPort.name,
            db.hidePortText, media .. 'garr')
        self:SetPortColor()
    elseif self.portButton then
        self.portButton:Hide()
    end

    if hasMageSpells and not db.hideMagePortButton then
        local mageSpell = self:GetFavoriteMageSpell()
        place(self.mageButton, self.mageText, self.mageIcon, mageSpell and mageSpell.name or '',
            db.hideMagePortText, media .. 'mage_portal')
        self:SetMageColor()
        self:CreateMagePopup()
    elseif self.mageButton then
        self.mageButton:Hide()
        if self.magePopup then self.magePopup:Hide() end
    end

    local popupPoint = 'BOTTOMRIGHT'
    local relPoint = 'TOPRIGHT'
    if db.general.barPosition == 'TOP' then
        popupPoint = 'TOPRIGHT'
        relPoint = 'BOTTOMRIGHT'
    end
    if self.magePopup then
        self.magePopup:ClearAllPoints()
        self.magePopup:SetPoint(popupPoint, self.mageButton, relPoint, 0, 0)
        self.magePopup:Hide()
    end

    if totalWidth <= 0 then
        self.hearthFrame:Hide()
        return
    end

    self.hearthFrame:SetSize(totalWidth + db.general.barPadding, xb:GetHeight())

    if xb:ApplyModuleFreePlacement('travel', self.hearthFrame) then
        self.hearthFrame:Show()
        return
    end

    self.hearthFrame:ClearAllPoints()
    self.hearthFrame:SetPoint("RIGHT", -(db.general.barPadding), 0)
    self.hearthFrame:Show()
end

function TravelModule:GetDefaultOptions()
    return 'travel', {
        enabled = true,
        hideHearthstoneButton = false,
        hideHearthstoneText = false,
        hideAdditionalTooltipText = true,
        hideMagePortButton = false,
        hideMagePortText = false,
        hidePortButton = false,
        hidePortText = false
    }
end

function TravelModule:GetConfig()
    return {
        name = self:GetName(),
        type = "group",
        args = {
            enable = {
                name = ENABLE,
                order = 0,
                type = "toggle",
                get = function()
                    return xb.db.profile.modules.travel.enabled;
                end,
                set = function(_, val)
                    xb.db.profile.modules.travel.enabled = val
                    if val then
                        self:Enable()
                    else
                        self:Disable()
                    end
                end,
                width = "full"
            },
            hideHearthstoneButton = {
                name = L["HIDE_HEARTHSTONE_BUTTON"],
                order = 10,
                type = "toggle",
                get = function()
                    return xb.db.profile.hideHearthstoneButton;
                end,
                set = function(_, val)
                    xb.db.profile.hideHearthstoneButton = val;
                    self:Refresh();
                end,
                width = "2"
            },
            hideHearthstoneText = {
                name = L["HIDE_HEARTHSTONE_TEXT"],
                order = 10.5,
                type = "toggle",
                get = function()
                    return xb.db.profile.hideHearthstoneText;
                end,
                set = function(_, val)
                    xb.db.profile.hideHearthstoneText = val;
                    self:Refresh();
                end,
                disabled = function() return xb.db.profile.hideHearthstoneButton end,
                width = "1"
            },
            hidePortButton = {
                name = L["HIDE_PORT_BUTTON"],
                order = 11,
                type = "toggle",
                hidden = function() return not SupportsSecondaryPorts() end,
                get = function()
                    return xb.db.profile.hidePortButton;
                end,
                set = function(_, val)
                    xb.db.profile.hidePortButton = val;
                    self:Refresh();
                end,
                width = "2"
            },
            hidePortText = {
                name = L["HIDE_PORT_TEXT"],
                order = 11.5,
                type = "toggle",
                hidden = function() return not SupportsSecondaryPorts() end,
                get = function()
                    return xb.db.profile.hidePortText;
                end,
                set = function(_, val)
                    xb.db.profile.hidePortText = val;
                    self:Refresh();
                end,
                disabled = function() return xb.db.profile.hidePortButton end,
                width = "1"
            },
            hideMagePortButton = {
                name = L["HIDE_MAGE_PORT_BUTTON"],
                order = 12,
                type = "toggle",
                hidden = function() return not SupportsMagePorts() end,
                get = function()
                    return xb.db.profile.hideMagePortButton;
                end,
                set = function(_, val)
                    xb.db.profile.hideMagePortButton = val;
                    self:Refresh();
                end,
                width = "2"
            },
            hideMagePortText = {
                name = L["HIDE_MAGE_PORT_TEXT"],
                order = 12.5,
                type = "toggle",
                hidden = function() return not SupportsMagePorts() end,
                get = function()
                    return xb.db.profile.hideMagePortText;
                end,
                set = function(_, val)
                    xb.db.profile.hideMagePortText = val;
                    self:Refresh();
                end,
                disabled = function() return xb.db.profile.hideMagePortButton end,
                width = "1"
            },
            hideAdditionalTooltipText = {
                name = L["HIDE_ADDITIONAL_TOOLTIP_TEXT"],
                desc = L["HIDE_ADDITIONAL_TOOLTIP_TEXT_DESC"],
                order = 15,
                type = "toggle",
                get = function()
                    return xb.db.profile.hideAdditionalTooltipText;
                end,
                set = function(_, val)
                    xb.db.profile.hideAdditionalTooltipText = val;
                    self:Refresh();
                end,
                width = "full"
            }
        }
    }
end
