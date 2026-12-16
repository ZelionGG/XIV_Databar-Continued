---@class XIVBar
local XIVBar = select(2, ...);
local _G = _G;
local xb = XIVBar;
local L = XIVBar.L;
local compat = xb.compat
local features = compat.features and compat.features.microMenu or {}
local IsAddOnLoaded = C_AddOns.IsAddOnLoaded

local MenuModule = xb:NewModule("MenuModule", 'AceEvent-3.0')

function MenuModule:GetName()
    return L["MICROMENU"];
end

local TitleIconVersion_Small = Enum.TitleIconVersion and Enum.TitleIconVersion.Small

function MenuModule:OnInitialize()
    self.LTip = LibStub('LibQTip-2.0')
    self.mediaFolder = xb.constants.mediaPath .. 'microbar\\'
    self.icons = {}
    self.modifiers = {SHIFT_KEY_TEXT, ALT_KEY_TEXT, CTRL_KEY_TEXT}
    self.frames = {}
    self.text = {}
    self.bgTexture = {}
    self.functions = {}
    self.guildMotd = nil
    self.menuWidth = 0
    self.iconSize = xb:GetHeight();
    self:CreateClickFunctions()
    self.socialIcons = {
        CLNT = {
            text = ''
        },
        BSAp = {
            text = BNET_CLIENT_APP
        },
        App = {
            text = BNET_CLIENT_APP
        },
        W3 = {
            text = 'Warcraft 3 Reforged'
        },
        WoW = {
            text = CINEMATIC_NAME_1
        },
        GRY = {
            text = 'Warcraft Arclight Rumble'
        },
        S1 = {
            text = 'Starcraft Remastered'
        },
        S2 = {
            text = 'Starcraft 2'
        },
        OSI = {
            text = 'Diablo II: Resurrected'
        },
        D3 = {
            text = 'Diablo 3'
        },
        Fen = {
            text = 'Diablo 4'
        },
        ANBS = {
            text = 'Diablo Immortal'
        },
        WTCG = {
            text = 'Hearthstone'
        },
        Hero = {
            text = 'Heroes of the Storm'
        },
        Pro = {
            text = 'Overwatch'
        },
        DST2 = {
            text = 'Destiny 2'
        },
        VIPR = {
            text = 'Call of Duty: BO4'
        },
        ODIN = {
            text = 'Call of Duty: MW'
        },
        LAZR = {
            text = 'Call of Duty: MW2'
        },
        AUKS = {
            text = 'Call of Duty: MW2'
        },
        ZEUS = {
            text = 'Call of Duty: BOCW'
        },
        FORE = {
            text = 'Call of Duty: Vanguard'
        },
        RTRO = {
            text = 'Blizzard Arcade Collection'
        },
        WLBY = {
            text = 'Crash Bandicoot 4'
        }
    }

    local buttonEntries = {
        { key = 'menu',   binding = 'TOGGLEGAMEMENU',         label = MAINMENU_BUTTON },
        { key = 'chat',   binding = 'TOGGLECHATMENU',         label = CHAT_MENU },
        { key = 'guild',  binding = 'TOGGLEGUILD',            label = GUILD },
        { key = 'social', binding = 'TOGGLESOCIAL',           label = SOCIAL_LABEL },
        { key = 'char',   binding = 'TOGGLECHARACTER0',       label = CHARACTER_BUTTON },
        { key = 'spell',  binding = 'TOGGLESPELLBOOK',        label = SPELLBOOK },
        { key = 'talent', binding = 'TOGGLETALENTS',          label = TALENTS_BUTTON },
        { key = 'legacy', binding = 'TOGGLELEGACYSYSTEM',     label = _G.LEGACY_BUTTON or "Legacy", feature = features.legacy },
        { key = 'ach',    binding = 'TOGGLEACHIEVEMENT',      label = ACHIEVEMENTS,        feature = features.achievements },
        { key = 'quest',  binding = 'TOGGLEQUESTLOG',         label = QUEST_LOG },
        { key = 'lfg',    binding = 'TOGGLEGROUPFINDER',      label = DUNGEONS_BUTTON },
        { key = 'journal',binding = 'TOGGLEENCOUNTERJOURNAL', label = ADVENTURE_JOURNAL,   feature = features.journal },
        { key = 'pvp',    binding = 'TOGGLECHARACTER4',       label = PLAYER_V_PLAYER },
        { key = 'pet',    binding = 'TOGGLECOLLECTIONS',      label = COLLECTIONS,         feature = features.pet },
        { key = 'shop',   binding = 'TOGGLESTORE',            label = BLIZZARD_STORE,      feature = features.shop },
        { key = 'help',   binding = 'TOGGLEHELP',             label = HELP_BUTTON },
    }

    self.buttonInfo = {}
    for _, info in ipairs(buttonEntries) do
        if info.feature == nil or info.feature then
            table.insert(self.buttonInfo, info)
        end
    end

    -- Build helpers
    self.buttonOrder = {}
    self.buttonInfoByKey = {}
    for _, info in ipairs(self.buttonInfo) do
        self.buttonOrder[#self.buttonOrder+1] = info.key
        self.buttonInfoByKey[info.key] = info
    end
end

-- Skin Support for ElvUI/TukUI
-- Make sure to disable "Tooltip" in the Skins section of ElvUI together with
-- unchecking "Use ElvUI for tooltips" in XIV options to not have ElvUI fuck with tooltips
function MenuModule:SkinFrame(frame, name)
    if xb.db.profile.general.useElvUI and (IsAddOnLoaded('ElvUI') or IsAddOnLoaded('Tukui')) then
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

function MenuModule:GetExternalActionBarManagerName()
    return xb.addons.GetExternalActionBarManagerName()
end

function MenuModule:HasExternalActionBarManager()
    return xb.addons.HasExternalActionBarManager()
end

function MenuModule:ToggleBlizzardMicroMenu(force)
    local hide = xb.db.profile.modules.microMenu.disableBlizzardMicroMenu
    if force ~= nil then
        hide = force
    end

    if InCombatLockdown() then
        self:RegisterEvent('PLAYER_REGEN_ENABLED', function()
            self:ToggleBlizzardMicroMenu(force)
            self:UnregisterEvent('PLAYER_REGEN_ENABLED')
        end)
        return
    end

    if self:HasExternalActionBarManager() then
        hide = false
    end

    self.hiddenByXIV = self.hiddenByXIV or {}

    local frames = {
        _G.MicroMenuContainer,
        _G.MainMenuBarMicroButtons,
        _G.MicroButtonAndBagsBar,
    }

    for _, frame in ipairs(frames) do
        if frame then
            if hide then
                if frame:IsShown() then
                    frame:Hide()
                    self.hiddenByXIV[frame] = true
                end
            else
                if self.hiddenByXIV[frame] then
                    frame:Show()
                    self.hiddenByXIV[frame] = nil
                end
            end
        end
    end

    local keepQueueStatus = xb.db.profile.modules.microMenu.keepQueueStatusIcon
    local queueButton = _G.QueueStatusButton
    if queueButton then
        if not self.queueStatusOriginalParent then
            self.queueStatusOriginalParent = queueButton:GetParent()
            self.queueStatusOriginalPoint = {queueButton:GetPoint(1)}
        end
        if hide and keepQueueStatus then
            if not self.queueStatusOriginalParent then
                self.queueStatusOriginalParent = queueButton:GetParent()
                self.queueStatusOriginalPoint = {queueButton:GetPoint(1)}
            end

            local left, bottom = queueButton:GetLeft(), queueButton:GetBottom()

            queueButton:SetParent(UIParent)
            queueButton:ClearAllPoints()
            if left and bottom then
                queueButton:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", left, bottom)
            elseif self.queueStatusOriginalPoint and self.queueStatusOriginalPoint[1] then
                queueButton:SetPoint(unpack(self.queueStatusOriginalPoint))
            end
        elseif hide and not keepQueueStatus then
            if self.queueStatusOriginalParent then
                queueButton:SetParent(self.queueStatusOriginalParent)
                if self.queueStatusOriginalPoint and self.queueStatusOriginalPoint[1] then
                    queueButton:ClearAllPoints()
                    queueButton:SetPoint(unpack(self.queueStatusOriginalPoint))
                end
            end
            queueButton:Hide()
        elseif not hide and self.queueStatusOriginalParent then
            queueButton:SetParent(self.queueStatusOriginalParent)
            if self.queueStatusOriginalPoint and self.queueStatusOriginalPoint[1] then
                queueButton:ClearAllPoints()
                queueButton:SetPoint(unpack(self.queueStatusOriginalPoint))
            end
        end
    end
end

function MenuModule:OnEnable()
    if not xb.db.profile.modules.microMenu.enabled then
        return;
    end
    if self.microMenuFrame == nil then
        self.microMenuFrame = CreateFrame("FRAME", L["MICROMENU"], xb:GetFrame('bar'))
        xb:RegisterFrame('microMenuFrame', self.microMenuFrame)
    end

    self.microMenuFrame:Show()
    self:ToggleBlizzardMicroMenu()

    if not self.frames.menu then
        self:CreateFrames()
        self:RegisterFrameEvents()
        self:CreateIcons()
    end
    xb:Refresh()
end

function MenuModule:OnDisable()
    self.microMenuFrame:Hide()
    self:ToggleBlizzardMicroMenu(false)
    self:UnregisterFrameEvents()
    xb:Refresh()
end

function MenuModule:Refresh()
    if not xb.db.profile.modules.microMenu.enabled then
        self:Disable();
        return;
    end

    self:ToggleBlizzardMicroMenu()

    if not next(self.frames) then return end

    if InCombatLockdown() then
        self:RegisterEvent('PLAYER_REGEN_ENABLED', function()
            self:Refresh()
            self:UnregisterEvent('PLAYER_REGEN_ENABLED')
        end)
        return
    end

    self:ApplyCombatState()

    -- get the user's designated modifier for the social and guild tooltip hover function
    self.modifier = self.modifiers[xb.db.profile.modules.microMenu.modifierTooltip]

    self.iconSize = xb:GetHeight()

    local mm = xb.db.profile.modules.microMenu
    local totalWidth, prev = 0, nil
    for _, key in ipairs(self.buttonOrder) do
        local frame = self.frames[key]
        if frame then
            self:IconDefaults(key)
            if not prev then
                frame:SetPoint("LEFT", mm.iconSpacing, 0)
                totalWidth = totalWidth + frame:GetWidth() + mm.iconSpacing
            else
                local spacing = (prev == self.frames.menu) and mm.mainMenuSpacing or mm.iconSpacing
                frame:SetPoint("LEFT", prev, "RIGHT", spacing, 0)
                totalWidth = totalWidth + frame:GetWidth() + spacing
            end
            prev = frame
        end
    end

    if not xb:ApplyModuleFreePlacement('microMenu', self.microMenuFrame) then
        self.microMenuFrame:ClearAllPoints()
        self.microMenuFrame:SetPoint("LEFT", xb.db.profile.general.barPadding, 0)
    end

    self.microMenuFrame:SetSize(totalWidth, xb:GetHeight())

    for name, frame in pairs(self.text) do
        frame:SetFont(xb:GetFont(xb.db.profile.text.smallFontSize))
        frame:SetPoint('CENTER', self.frames[name], xb.miniTextPosition)
        self.bgTexture[name]:SetColorTexture(xb:GetColor('barColor'))
        self.bgTexture[name]:SetPoint('CENTER', frame, 'CENTER')
        if xb.db.profile.modules.microMenu.hideSocialText then
            frame:Hide()
        else
            frame:Show()
        end
    end

    self:UpdateFriendText()
    self:UpdateGuildText()
end

function MenuModule:UpdateMenu()
    for _, frame in pairs(self.frames) do
        frame:Hide()
    end
    self:UnregisterFrameEvents()
    self:CreateFrames()
    self:CreateIcons()
    self:RegisterFrameEvents()
end

function MenuModule:ResolveSecureButtonAction(key, frame)
    local action = self.secureActions and self.secureActions[key]
    if not action or not frame then
        return nil
    end

    if action.macro then
        frame:SetAttribute('*macrotext1', action.macro)
        frame:SetAttribute('*clickbutton1', nil)
        return 'macro'
    end

    local micro = action.resolveMicro and action.resolveMicro() or action.micro
    frame:SetAttribute('*macrotext1', nil)
    frame:SetAttribute('*clickbutton1', micro)

    if micro then
        return 'click'
    end

    return nil
end

function MenuModule:CreateFrames()
    local parentFrame = xb:GetFrame('microMenuFrame')
    local mm = xb.db.profile.modules.microMenu
    self.actionTypes = {}
    self.secureActions = {}
    local buttons = {
        {
            key = 'menu',
            frameName = 'XIVBar_MenuButton',
        },
        {
            key = 'chat', frameName = 'XIVBar_ChatButton', template = 'SecureActionButtonTemplate,SecureHandlerStateTemplate',
            micro = ChatFrameMenuButton,
        },
        {
            key = 'guild', frameName = 'XIVBar_GuildButton', template = 'SecureActionButtonTemplate,SecureHandlerStateTemplate',
            micro = GuildMicroButton,
            extra = function(frame)
                self.text.guild = frame:CreateFontString(nil, 'OVERLAY')
                self.bgTexture.guild = frame:CreateTexture(nil, 'OVERLAY')
            end
        },
        {
            key = 'social', frameName = 'XIVBar_SocialButton', template = 'SecureActionButtonTemplate,SecureHandlerStateTemplate',
            micro = FriendsMicroButton,
            extra = function(frame)
                self.text.social = frame:CreateFontString(nil, 'OVERLAY')
                self.bgTexture.social = frame:CreateTexture(nil, 'OVERLAY')
            end
        },
        {
            key = 'char', frameName = 'XIVBar_CharacterButton', template = 'SecureActionButtonTemplate,SecureHandlerStateTemplate',
            micro = CharacterMicroButton,
        },
        {
            key = 'spell', frameName = 'XIVBar_SpellButton', template = 'SecureActionButtonTemplate,SecureHandlerStateTemplate',
            micro = SpellbookMicroButton,
        },
        {
            key = 'talent', frameName = 'XIVBar_TalentButton', template = 'SecureActionButtonTemplate,SecureHandlerStateTemplate',
            -- Forever's TalentMicroButton stays disabled until a talent point is earned,
            -- so a secure click on it does nothing. Open the talent frame directly.
            micro = not compat.isForever and TalentMicroButton or nil,
        },
        {
            key = 'legacy', frameName = 'XIVBar_LegacyButton', template = 'SecureActionButtonTemplate,SecureHandlerStateTemplate',
            resolveMicro = function()
                return _G.LegacyMicroButton
            end,
        },
        {
            key = 'ach', frameName = 'XIVBar_AchievementButton', template = 'SecureActionButtonTemplate,SecureHandlerStateTemplate',
            micro = AchievementMicroButton,
        },
        {
            key = 'quest', frameName = 'XIVBar_QuestButton', template = 'SecureActionButtonTemplate,SecureHandlerStateTemplate',
            micro = QuestLogMicroButton,
        },
        {
            key = 'lfg', frameName = 'XIVBar_LFGButton', template = 'SecureActionButtonTemplate,SecureHandlerStateTemplate',
            resolveMicro = compat.isForever and function()
                return _G.LFDMicroButton
            end or nil,
            macro = not compat.isForever and compat.GetMicroButtonMacro and compat.GetMicroButtonMacro('lfg') or nil,
        },
        --[[ {
            key = 'lfg', frameName = 'XIVBar_LFGButton', template = 'SecureActionButtonTemplate,SecureHandlerStateTemplate',
            macro = "/click LFGMinimapFrame\n/click LFGParentFrameTab1",
        }, ]]
        {
            key = 'journal', frameName = 'XIVBar_JournalButton', template = 'SecureActionButtonTemplate,SecureHandlerStateTemplate',
            -- EJMicroButton:OnClick returns immediately unless CanShowEncounterJournal().
            micro = not compat.isForever and EJMicroButton or nil,
        },
        {
            key = 'pvp', frameName = 'XIVBar_PVPButton', template = 'SecureActionButtonTemplate,SecureHandlerStateTemplate',
            macro = compat.GetMicroButtonMacro and compat.GetMicroButtonMacro('pvp') or nil,
        },
        {
            key = 'pet', frameName = 'XIVBar_PetButton', template = 'SecureActionButtonTemplate,SecureHandlerStateTemplate',
            micro = CollectionsMicroButton,
        },
        {
            key = 'shop', frameName = 'XIVBar_ShopButton', template = 'SecureActionButtonTemplate,SecureHandlerStateTemplate',
            micro = StoreMicroButton,
        },
        {
            key = 'help', frameName = 'XIVBar_HelpButton', template = 'SecureActionButtonTemplate,SecureHandlerStateTemplate',
            micro = HelpMicroButton,
        },
    }

    for _, cfg in ipairs(buttons) do
        -- buttonInfoByKey only contains buttons this flavor actually supports.
        local enabled = mm[cfg.key] and self.buttonInfoByKey[cfg.key]
        if enabled then
            local frame = CreateFrame('BUTTON', cfg.frameName or cfg.key, parentFrame, cfg.template)
            self.frames[cfg.key] = frame
            self.secureActions[cfg.key] = {
                macro = cfg.macro,
                micro = cfg.micro,
                resolveMicro = cfg.resolveMicro,
            }

            local actionType = self:ResolveSecureButtonAction(cfg.key, frame)

            frame:SetAttribute('useOnKeyDown', false)
            if cfg.setup then cfg.setup(frame) end
            if cfg.extra then cfg.extra(frame) end

            if actionType then
                frame:SetAttribute('*type1', actionType)
                frame:EnableMouse(true)
                self.actionTypes[cfg.key] = actionType
                if not mm.combatEn then
                    RegisterStateDriver(frame, 'combatlock', '[combat] combat; nocombat')
                    frame:SetAttribute('_onstate-combatlock', string.format([[if newstate == 'combat' then
                            self:SetAttribute('*type1', nil)
                            self:EnableMouse(false)
                        else
                            self:SetAttribute('*type1', '%s')
                            self:EnableMouse(true)
                        end]], actionType))
                else
                    UnregisterStateDriver(frame, 'combatlock')
                end
            end

            parentFrame = frame
        else
            if self.frames[cfg.key] then
                self.frames[cfg.key] = nil
            end
            if self.secureActions[cfg.key] then
                self.secureActions[cfg.key] = nil
            end
            if cfg.key == 'guild' then
                self.text.guild = nil
                self.bgTexture.guild = nil
            elseif cfg.key == 'social' then
                self.text.social = nil
                self.bgTexture.social = nil
            end
        end
    end

    -- Sélection d'onglet sécurisée pour Spell/Talent via PlayerSpellsMicroButton.
    -- Forever opens those frames itself (spellbookOnly / ToggleClassTalentFrame).
    -- Tab 1 is ClassSpecializations, not talents, so forcing it closes the talent view.
    if not compat.isForever and self.frames.spell then
        self.frames.spell:HookScript('PostClick', function()
            self.playerSpellsTargetTab = 3 -- Spellbook
        end)
    end
    if not compat.isForever and self.frames.talent then
        self.frames.talent:HookScript('PostClick', function()
            self.playerSpellsTargetTab = 1 -- Talents
        end)
    end
    if not compat.isForever and not self.playerSpellsHooked and PlayerSpellsFrame and PlayerSpellsFrame.HookScript then
        self.playerSpellsHooked = true
        PlayerSpellsFrame:HookScript('OnShow', function()
            local tab = self.playerSpellsTargetTab
            if tab and PlayerSpellsFrame.SetTab then
                PlayerSpellsFrame:SetTab(tab)
            end
        end)
    end

    self:ApplyCombatState()
end

function MenuModule:ApplyCombatState()
    local mm = xb.db.profile.modules.microMenu
    if InCombatLockdown() then
        self:RegisterEvent('PLAYER_REGEN_ENABLED', function()
            self:ApplyCombatState()
            self:UnregisterEvent('PLAYER_REGEN_ENABLED')
        end)
        return
    end

    for name, frame in pairs(self.frames) do
        local actionType = self:ResolveSecureButtonAction(name, frame)
        self.actionTypes[name] = actionType
        if frame and actionType then
            if not mm.combatEn then
                RegisterStateDriver(frame, 'combatlock', '[combat] combat; nocombat')
                frame:SetAttribute('_onstate-combatlock', string.format([[if newstate == 'combat' then
                        self:SetAttribute('*type1', nil)
                        self:EnableMouse(false)
                    elseif self:GetAttribute('featureLocked') then
                        self:SetAttribute('*type1', nil)
                        self:EnableMouse(true)
                    else
                        self:SetAttribute('*type1', '%s')
                        self:EnableMouse(true)
                    end]], actionType))
            else
                UnregisterStateDriver(frame, 'combatlock')
                frame:SetAttribute('*type1', actionType)
                frame:EnableMouse(true)
            end
        elseif frame then
            UnregisterStateDriver(frame, 'combatlock')
            frame:SetAttribute('*type1', nil)
            frame:EnableMouse(true)
        end
    end
end

function MenuModule:CreateIcons()
    for name, frame in pairs(self.frames) do
        if frame['Click'] ~= nil then -- Odd way of checking if it's a button
            self.icons[name] = frame:CreateTexture(nil, "OVERLAY")
            self.icons[name]:SetTexture(self.mediaFolder .. name)
        end
    end
end

function MenuModule:IconDefaults(name)
    if self.frames[name] == nil then
        return;
    end
    if self.frames[name]['Click'] ~= nil then
        self.frames[name]:SetSize(self.iconSize, self.iconSize)
    else
        self.frames[name]:SetSize(floor(self.iconSize / 3), self.iconSize)
    end

    if self.icons[name] == nil then
        return;
    end
    self.icons[name]:SetPoint('CENTER')
    self.icons[name]:SetSize(self.iconSize, self.iconSize)
    self.icons[name]:SetVertexColor(xb:GetColor('normal'))
    if name == "talent" or name == "legacy" or name == "shop" then
        self:ApplyMicroButtonLock(name, false)
    end
end

-- Talents, Legacy and the Shop stay disabled until Blizzard's own micro button
-- enables them. Reuse that state instead of guessing a level.
function MenuModule:GetMicroButtonLockText(name)
    local micro
    if name == "talent" then
        micro = _G.TalentMicroButton
    elseif name == "legacy" then
        micro = _G.LegacyMicroButton
    elseif name == "shop" then
        micro = _G.StoreMicroButton
    end
    if not micro or not micro.IsEnabled then
        return nil
    end
    -- Do not call UpdateMicroButton. Classic StoreMicroButtonMixin calls
    -- C_StorePublic.IsDisabledByParentalControls, which is not in the Classic
    -- C_StorePublic API, and the mixin Show()/Hide()s Blizzard buttons.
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

function MenuModule:ApplyMicroButtonLock(name, hovering)
    local lockText = self:GetMicroButtonLockText(name)
    local locked = lockText ~= nil
    local icon = self.icons[name]
    if icon then
        if icon.SetDesaturated then
            icon:SetDesaturated(locked)
        elseif icon.SetDesaturation then
            icon:SetDesaturation(locked and 1 or 0)
        end
        if locked then
            -- Flat microbar icons barely show SetDesaturated, and the default
            -- normal color is already grey, so darken it instead.
            local r, g, b, a = xb:GetColor('normal')
            local shade = 0.55
            icon:SetVertexColor(r * shade, g * shade, b * shade, a or 1)
        elseif hovering then
            icon:SetVertexColor(unpack(xb:HoverColors()))
        else
            icon:SetVertexColor(xb:GetColor('normal'))
        end
    end

    local frame = self.frames[name]
    if frame and not InCombatLockdown() then
        if locked then
            frame:SetAttribute("featureLocked", true)
            frame:SetAttribute("*type1", nil)
        elseif frame:GetAttribute("featureLocked") then
            frame:SetAttribute("featureLocked", nil)
            local actionType = self.actionTypes and self.actionTypes[name]
            if actionType then
                frame:SetAttribute("*type1", actionType)
            end
        end
    end
    return lockText
end

function MenuModule:UpdateLockedMicroButtons()
    if InCombatLockdown() then
        self:RegisterEvent("PLAYER_REGEN_ENABLED", function()
            self:UpdateLockedMicroButtons()
            self:UnregisterEvent("PLAYER_REGEN_ENABLED")
        end)
    end
    self:ApplyMicroButtonLock("talent", false)
    self:ApplyMicroButtonLock("legacy", false)
    if features.shop then
        self:ApplyMicroButtonLock("shop", false)
    end
end

function MenuModule:RegisterFrameEvents()
    for name, frame in pairs(self.frames) do
        frame:EnableMouse(true)

        if frame['Click'] ~= nil then
            frame:RegisterForClicks("AnyUp")
            -- Forever: a tainted OnClick on a SecureActionButton that already
            -- clicks a Blizzard micro button taints ToggleCharacter, then
            -- CharacterFrame:OnHide errors on secret health values.
            -- Other Classic clients still need the Lua handler. Secure /click
            -- forwarding does not reliably open LFG, PvP, or the character panel.
            local skipTaintedClick = compat.isForever and self.actionTypes[name]
            if self.functions[name] ~= nil and not skipTaintedClick then
                frame:SetScript('OnClick', self.functions[name])
            end
        end

        if name == 'guild' then
            local leaveFunc = self:DefaultLeave(name)
            frame:SetScript("OnEnter", self:GuildHover(self:DefaultHover(name)))
            frame:SetScript("OnLeave", function()
                GameTooltip:Hide()
                leaveFunc()
            end)
        elseif name == 'social' then
            local leaveFunc = self:DefaultLeave(name)
            frame:SetScript("OnEnter", self:SocialHover(self:DefaultHover(name)))
            frame:SetScript("OnLeave", leaveFunc)
        else
            frame:SetScript("OnEnter", self:DefaultHover(name))
            frame:SetScript("OnLeave", self:DefaultLeave(name))
        end
    end

    self:RegisterEvent('GUILD_ROSTER_UPDATE', 'UpdateGuildText')
    self:RegisterEvent('CHAT_MSG_GUILD', 'UpdateGuildText')
    self:RegisterEvent('BN_FRIEND_ACCOUNT_ONLINE', 'UpdateFriendText')
    self:RegisterEvent('BN_FRIEND_ACCOUNT_OFFLINE', 'UpdateFriendText')
    self:RegisterEvent('FRIENDLIST_UPDATE', 'UpdateFriendText')
    self:RegisterEvent('PLAYER_LEVEL_CHANGED', 'UpdateLockedMicroButtons')
    self:RegisterEvent('PLAYER_TALENT_UPDATE', 'UpdateLockedMicroButtons')
    if compat.isForever then
        self:RegisterEvent('MAJOR_FACTION_RENOWN_LEVEL_CHANGED', 'UpdateLockedMicroButtons')
    end
    if features.shop then
        self:RegisterEvent('STORE_STATUS_CHANGED', 'UpdateLockedMicroButtons')
    end
end

function MenuModule:UnregisterFrameEvents()
    self:UnregisterEvent('GUILD_ROSTER_UPDATE')
    self:UnregisterEvent('CHAT_MSG_GUILD')
    self:UnregisterEvent('BN_FRIEND_ACCOUNT_ONLINE')
    self:UnregisterEvent('BN_FRIEND_ACCOUNT_OFFLINE')
    self:UnregisterEvent('FRIENDLIST_UPDATE')
    self:UnregisterEvent('PLAYER_LEVEL_CHANGED')
    self:UnregisterEvent('PLAYER_TALENT_UPDATE')
    if compat.isForever then
        self:UnregisterEvent('MAJOR_FACTION_RENOWN_LEVEL_CHANGED')
    end
    if features.shop then
        self:UnregisterEvent('STORE_STATUS_CHANGED')
    end
end

function MenuModule:UpdateGuildMOTD(_, motd)
    if type(motd) == 'string' and motd ~= '' then
        self.guildMotd = motd
    end
end

-- called on refresh, guild related events and profile changes to social text
function MenuModule:UpdateGuildText(event)
    local db = xb.db.profile.modules.microMenu -- shortcut to access profile variables

    if not self.text.guild or not self.bgTexture.guild then
        return
    end

    -- if the guild icon is disabled, don't do anything
    if not db.guild then
        return
    end

    -- if guild icon is enabled but player is not in a guild, hide everything related to guild text
    if not IsInGuild() then
        self.text.guild:Hide()
        self.bgTexture.guild:Hide()
        return
    end

    if db.hideSocialText or not db.guild then
        return
    end -- don't do anything if social text or the guild icon are not displayed

    if event == 'GUILD_ROSTER_UPDATE' and not InCombatLockdown() then
        local motd = GetGuildRosterMOTD()
        self.guildMotd = type(motd) == 'string' and motd or nil
    end

    if not InCombatLockdown() then
        C_GuildInfo.GuildRoster() -- requests an update to guild roster information from blizzbois
    end

    -- get the number of online guild members and set social text to that number
    local _, onlineMembers = GetNumGuildMembers()
    self.text.guild:SetText(onlineMembers)

    local osTopBottom
    -- databar is at the bottom, take the social text offset
    if xb.db.profile.general.barPosition == 'BOTTOM' then
        osTopBottom = db.osSocialText
        -- databar is at the top, inverse the social text offset
    elseif xb.db.profile.general.barPosition == 'TOP' then
        osTopBottom = -db.osSocialText
    end

    -- apply social text position depending on whether the databar is at the top/bottom
    self.text.guild:SetPoint('CENTER', 0, osTopBottom)
    self.bgTexture.guild:SetPoint('CENTER', self.text.guild)
    -- player is in a guild, show everything related to guild text
    self.text.guild:Show()
    self.bgTexture.guild:Show()
end

-- called on refresh, friend related events and profile changes to social text
function MenuModule:UpdateFriendText()
    local db = xb.db.profile.modules.microMenu -- shortcut to access profile variables
    if db.hideSocialText or not db.social then
        return
    end -- don't do anything if social text or the social icon are not displayed

    -- get bnet and regular friends that are online, add them together and set social text to that number
    local _, bnOnlineMembers, _, _ = BNGetNumFriends()
    local friendsOnline = C_FriendList.GetNumOnlineFriends()
    local totalFriends = bnOnlineMembers + friendsOnline
    self.text.social:SetText(totalFriends)

    local osTopBottom
    -- databar is at the bottom, take the social text offset
    if xb.db.profile.general.barPosition == 'BOTTOM' then
        osTopBottom = db.osSocialText
        -- databar is at the top, inverse the social text offset
    elseif xb.db.profile.general.barPosition == 'TOP' then
        osTopBottom = -db.osSocialText
    end

    -- apply social text position depending on whether the databar is at the top/bottom
    self.text.social:SetPoint('CENTER', 0, osTopBottom)
    self.bgTexture.social:SetPoint('CENTER', self.text.social)
end

function MenuModule:DefaultHover(name)
    return function()
        if (not xb.db.profile.modules.microMenu.combatEn) and InCombatLockdown() then
            return;
        end
        if self.icons[name] ~= nil then
            if name == "talent" or name == "legacy" or name == "shop" then
                self:ApplyMicroButtonLock(name, true)
            else
                self.icons[name]:SetVertexColor(unpack(xb:HoverColors()))
            end
            self.tipHover = (name == 'social')
            self.gtipHover = (name == 'guild')
        end
        self:ShowButtonTooltip(name)
    end
end

function MenuModule:DefaultLeave(name)
    return function()
        if (not xb.db.profile.modules.microMenu.combatEn) and InCombatLockdown() then
            return;
        end
        if self.icons[name] ~= nil then
            if name == "talent" or name == "legacy" or name == "shop" then
                self:ApplyMicroButtonLock(name, false)
            else
                self.icons[name]:SetVertexColor(xb:GetColor('normal'))
            end
        end
        GameTooltip:Hide()
    end
end

function MenuModule:GetButtonTooltipText(name)
    local info = (self.buttonInfoByKey and self.buttonInfoByKey[name]) or (self.buttonInfo and self.buttonInfo[name])
    if not info or not info.label then return nil end
    local label, binding = info.label, info.binding

    if binding then
        local key1, key2 = GetBindingKey(binding)
        local keys = {}
        if key1 and key1 ~= '' then keys[#keys+1] = GetBindingText(key1, nil, false) end
        if key2 and key2 ~= '' then keys[#keys+1] = GetBindingText(key2, nil, false) end
        if #keys > 0 then
            return string.format('|cFFFFFFFF%s|r |cFFFFD200(%s)|r', label, table.concat(keys, ' / '))
        end
    end

    return string.format('|cFFFFFFFF%s|r', label)
end

function MenuModule:ShowButtonTooltip(name)
    if name == 'social' or name == 'guild' then
        return
    end
    if not xb:ShouldShowTooltip() then
        GameTooltip:Hide()
        return
    end

    local frame = self.frames[name]
    if not frame then
        return
    end

    -- Specific tooltip for the Menu item
    if name == 'menu' then
        local r, g, b = unpack(xb:HoverColors())
        local info = self.buttonInfoByKey and self.buttonInfoByKey[name]
        local keyText
        if info and info.binding and xb.db.profile.modules.microMenu.showAccessibilityTooltips then
            local k1, k2 = GetBindingKey(info.binding)
            local keys = {}
            if k1 and k1 ~= '' then keys[#keys+1] = GetBindingText(k1, nil, false) end
            if k2 and k2 ~= '' then keys[#keys+1] = GetBindingText(k2, nil, false) end
            if #keys > 0 then
                keyText = table.concat(keys, ' / ')
            end
        end

        GameTooltip:SetOwner(frame, 'ANCHOR_' .. xb.miniTextPosition)
        GameTooltip:ClearLines()
        local header = '|cFFFFFFFF[|r' .. MAINMENU_BUTTON .. '|cFFFFFFFF]|r'
        if keyText then
            header = header .. ' |cFFFFD200(' .. keyText .. ')|r'
        end
        GameTooltip:AddLine(header, r, g, b)
        GameTooltip:AddLine(' ')
        GameTooltip:AddDoubleLine('<' .. L["LEFT_CLICK"] .. '>', '|cFFFFFFFF' .. MAINMENU_BUTTON .. '|r', r, g, b, 1, 1, 1)
        GameTooltip:AddDoubleLine('<' .. L["RIGHT_CLICK"] .. '>', '|cFFFFFFFF' .. ADDONS .. '|r', r, g, b, 1, 1, 1)
        GameTooltip:AddDoubleLine('<' .. SHIFT_KEY_TEXT .. '+' .. L["RIGHT_CLICK"] .. '>', '|cFFFFFFFF' .. RELOADUI .. '|r', r, g, b, 1, 1, 1)
        GameTooltip:Show()
        return
    end

    local lockText = self:GetMicroButtonLockText(name)
    local showLock = lockText and lockText ~= ""
    local showAccessibility = xb.db.profile.modules.microMenu.showAccessibilityTooltips
    if not showAccessibility and not showLock then
        return
    end

    local text = showAccessibility and self:GetButtonTooltipText(name)
    if not text and not showLock then
        return
    end
    GameTooltip:SetOwner(frame, 'ANCHOR_' .. xb.miniTextPosition)
    GameTooltip:ClearLines()
    if text then
        GameTooltip:AddLine(text)
    end
    if showLock then
        local color = _G.RED_FONT_COLOR
        if color then
            GameTooltip:AddLine(lockText, color.r, color.g, color.b, true)
        else
            GameTooltip:AddLine(lockText, 1, 0.1, 0.1, true)
        end
    end
    GameTooltip:Show()
end

-- Forever has no player-facing realms. Battle.net reports the internal shard
-- ("CAMWOW EU5 Realm 5 PvE" / "CAMWOWEU5Realm5PvE"); the tooltip shows the
-- ruleset suffix instead. Other WoW versions keep their realm name.
local function ForeverStyle(style)
    if not style or style == "" then
        return nil
    end
    local key = style:upper():gsub("%s+", "")
    if key == "PVE" then return "PvE" end
    if key == "PVP" then return "PvP" end
    if key == "RP" then return "RP" end
    if key == "RPPVP" then return "RP PvP" end
end

local function IsCamwowShard(name)
    if not name then
        return false
    end
    local upper = name:upper()
    return (upper:find("CAMWOW", 1, true) or upper:find("CAZMWOW", 1, true)) and upper:find("REALM", 1, true)
end

-- FriendsFrame uses wowProjectID, not the realm string, to decide the game icon.
-- Same project as this Forever client, or a project id Retail/Classic do not define.
local function IsKnownWowProject(projectId)
    return projectId == WOW_PROJECT_MAINLINE
        or projectId == WOW_PROJECT_CLASSIC
        or projectId == WOW_PROJECT_BURNING_CRUSADE_CLASSIC
        or projectId == WOW_PROJECT_WRATH_CLASSIC
        or projectId == _G.WOW_PROJECT_CATACLYSM_CLASSIC
        or projectId == _G.WOW_PROJECT_MISTS_CLASSIC
        or projectId == _G.WOW_PROJECT_WOWLABS
end

local function IsForeverGameAccount(gameAccount)
    local client = gameAccount.clientProgram
    if client ~= BNET_CLIENT_WOW and client ~= "WoW" then
        return false
    end
    if compat.isForever and gameAccount.wowProjectID == WOW_PROJECT_ID then
        return true
    end
    return gameAccount.wowProjectID and not IsKnownWowProject(gameAccount.wowProjectID)
end

local function GetForeverPlaystyle(realmName, realmDisplayName)
    if IsCamwowShard(realmDisplayName) then
        local style = ForeverStyle(realmDisplayName:match("[Rr][Ee][Aa][Ll][Mm]%s+%d+%s+(.+)$"))
        if style then
            return style
        end
    end

    if IsCamwowShard(realmName) then
        local upper = realmName:upper()
        local key = upper:match("REALM%d+(RPPVP)$")
            or upper:match("REALM%d+(PVE)$")
            or upper:match("REALM%d+(PVP)$")
            or upper:match("REALM%d+(RP)$")
        return ForeverStyle(key)
    end
end

-- Same gold used for the realm or playstyle. The character name uses the class color.
local FRIEND_NAME_COLOR = "ffecd672"

local function ClassFileFromLocalizedName(className)
    if not className or className == "" then
        return nil
    end
    local lists = {LOCALIZED_CLASS_NAMES_MALE, LOCALIZED_CLASS_NAMES_FEMALE}
    for _, list in ipairs(lists) do
        if list then
            for classFile, localized in pairs(list) do
                if localized == className then
                    return classFile
                end
            end
        end
    end
end

local function ColorLevel(level)
    if not level or level <= 0 then
        return nil
    end
    local color
    if NameplateLevelFrameMixin then
        -- Forever loads this mixin with the nameplate cutoffs. Other classic flavors do not define it.
        local diff = level - UnitEffectiveLevel("player")
        color = NameplateLevelFrameMixin:GetDifficultyColor(diff)
    else
        -- Unit level color. Classic Era only has GetQuestDifficultyColor, which its unit frames use.
        color = (GetCreatureDifficultyColor or GetQuestDifficultyColor)(level)
    end
    if not color then
        return tostring(level)
    end
    local r = math.floor((color.r or 1) * 255 + 0.5)
    local g = math.floor((color.g or 1) * 255 + 0.5)
    local b = math.floor((color.b or 1) * 255 + 0.5)
    return string.format("|cff%02x%02x%02x%s|r", r, g, b, level)
end

local function ColorFriendName(name, classFile, level)
    local shown = name or L["NO_INFO"]
    local classColor = classFile and RAID_CLASS_COLORS[classFile]
    local colorHex = classColor and classColor.colorStr or FRIEND_NAME_COLOR
    local coloredName = "|c" .. colorHex .. shown .. "|r"
    local coloredLevel = ColorLevel(level)
    if coloredLevel then
        return coloredLevel .. " " .. coloredName
    end
    return coloredName
end

function MenuModule:SocialHover(hoverFunc)
    return function()
        -- get out of here if showTooltips in the options is set to false
        if not xb.db.profile.modules.microMenu.showTooltips then
            hoverFunc()
            return
        end
        if not xb:ShouldShowTooltip() then
            self.tipHover = false
            hoverFunc()
            return
        end

        -- determines whether SHIFT/ALT/CTRL has been pressed based on the user's designated modifier
        local modifierFunc = IsShiftKeyDown
        if self.modifier == "ALT" then
            modifierFunc = IsAltKeyDown
        elseif self.modifier == "CONTROL" then
            modifierFunc = IsControlKeyDown
        end

        -- if the social tooltip already exists, deletus fetus it
        if self.LTip:IsAcquiredTooltip("SocialToolTip") then
            local existingTooltip = self.LTip:AcquireTooltip("SocialToolTip", 2, "LEFT", "RIGHT")
            self.LTip:ReleaseTooltip(existingTooltip)
        end

        -- declare our LTip tooltip with 2 columns and mouse interaction when hovering/leaving/updating the tooltip
        local tooltip = self.LTip:AcquireTooltip("SocialToolTip", 2, "LEFT", "RIGHT")
        tooltip:EnableMouse(true)
        xb:RegisterMouseoverHoldFrame(tooltip, true)
        tooltip:SetScript("OnEnter", function()
            self.tipHover = true
        end)
        tooltip:SetScript("OnLeave", function()
            self.tipHover = false
        end)
        tooltip:SetScript("OnUpdate", function()
            if not self.tipHover and not self.lineHover then
                self.LTip:ReleaseTooltip(tooltip)
            end
        end)
        MenuModule:SkinFrame(tooltip, "SocialToolTip")

        -- get the amount of bnet and non-bnet online friends as well as the player's faction
        local _, totalBNOnlineFriends = BNGetNumFriends()
        local totalOnlineFriends = C_FriendList.GetNumOnlineFriends()
        local playerFaction = UnitFactionGroup("player")

        -- ties the 'Social' and '<Left-Click>' etc. in the tooltip to the addon's hovercolors
        local r, g, b = unpack(xb:HoverColors())
        local socialKey
        if xb.db.profile.modules.microMenu.showAccessibilityTooltips then
            local info = self.buttonInfoByKey and self.buttonInfoByKey.social
            if info and info.binding then
                local k1, k2 = GetBindingKey(info.binding)
                local keys = {}
                if k1 and k1 ~= '' then keys[#keys+1] = GetBindingText(k1, nil, false) end
                if k2 and k2 ~= '' then keys[#keys+1] = GetBindingText(k2, nil, false) end
                if #keys > 0 then
                    socialKey = '|cFFFFD200(' .. table.concat(keys, ' / ') .. ')|r'
                end
            end
        end

        -- if any friends are online add the [Social] section and an empty line to the tooltip
        if (totalOnlineFriends + totalBNOnlineFriends) > 0 then
            tooltip:SmartAnchorTo(MenuModule.frames.social)
            local headerText = '|cFFFFFFFF[|r' .. SOCIAL_LABEL .. '|cFFFFFFFF]|r'
            if socialKey then
                headerText = headerText .. ' ' .. socialKey
            end
            local headerRow = tooltip:AddHeadingRow(headerText)
            headerRow:SetTextColor(r, g, b, 1)
            tooltip:AddRow(' ', ' ')
        end

        -- executes if there are any online bnet friends
        if totalBNOnlineFriends then
            -- iterate through every bnet friend - get their info and add the friend as an interactable line in the tooltip
            for i = 1, BNGetNumFriends() do
                local friendAccInfo = C_BattleNet.GetFriendAccountInfo(i)
                if friendAccInfo then
                    local gameAccount = friendAccInfo.gameAccountInfo

                    -- executes if the friend is online
                    if gameAccount.isOnline then
                        -- if the friend has no battle tag, set it to 'No Tag'
                        if not friendAccInfo.battleTag then
                            friendAccInfo.battleTag = '[' .. L["NO_TAG"] .. ']'
                        end

                        local foreverIcon = "|T" .. self.mediaFolder .. "social\\forever.tga:16:16:0:0|t"
                        local clientIcon = ''
                        if IsForeverGameAccount(gameAccount) then
                            clientIcon = foreverIcon
                        elseif C_Texture.GetTitleIconTexture then
                            C_Texture.GetTitleIconTexture(gameAccount.clientProgram, TitleIconVersion_Small, function(success, texture)
                                if success then
                                    local fullText = _G.BNet_GetValidatedCharacterNameWithClientEmbeddedTexture(gameAccount.characterName, friendAccInfo.battleTag, texture, 32, 32, 16)
                                    -- Hacky Trick : Extract only the icon part (first part before any character name)
                                    clientIcon = fullText:match("(|T.-|t)")
                                end
                            end)
                        end

                        local charName = gameAccount.characterName -- gets the friend's character name
                        local gameClient = gameAccount.clientProgram -- the application that the friend is online with - can be any game or 'App'/'Mobile'
                        local realmName = gameAccount.realmName or gameAccount.richPresence:match("^.-%-%s*(.+)$") -- gets the realm name the friend's char is on
                        local playstyle = compat.isForever and GetForeverPlaystyle(realmName, gameAccount.realmDisplayName) or nil
                        local displayRealm = playstyle or realmName
                        local faction = gameAccount.factionName -- gets the friend's currently logged in char's faction
                        local zone = gameAccount.areaName or gameAccount.richPresence:match("^(.*)%s%-%s.+$") -- zone name to be displayed when the friend is playing retail WoW
                        local richPresence = gameAccount.richPresence -- rich presence is used here to determine whether a friend logged into WoW is playing classic
                        local isWoW = false -- tracks whether the friend is playing WoW or not, default being that the friend isn't
                        local isClassic = false -- tracks whether the friend is logged into classic or not, default being that the friend isn't
                        local statusIcon = FRIENDS_TEXTURE_ONLINE -- get icon for online friends, might later be changed to afk/dnd icons
                        local socialIcon = clientIcon -- get icon for the friend's application
                        if socialIcon ~= foreverIcon and (GetForeverPlaystyle(realmName, gameAccount.realmDisplayName) or ForeverStyle(displayRealm) or IsCamwowShard(richPresence)) then
                            socialIcon = foreverIcon
                        end
                        local gameName = MenuModule.socialIcons[gameClient].text -- name of the application the friend is currently using - can be any game or 'App'/'Mobile'
                        local note = friendAccInfo.note -- note of the friend, if there is no note it's an empty string
                        local charNameFormat = '' -- format in which the friend's character is displayed - is '' if not playing WoW, 'Char - Realm' or 'FACTION - Char' if playing WoW

                        -- if the friend is afk, set the icon left to the friend's name to afk
                        if friendAccInfo.isAFK or gameAccount.isGameAFK then
                            statusIcon = FRIENDS_TEXTURE_AFK
                        end
                        -- if the friend is set to 'do not disturb', set the icon left to the friend's name to dnd
                        if friendAccInfo.isDND or gameAccount.isGameBusy then
                            statusIcon = FRIENDS_TEXTURE_DND
                        end
                        -- if the friend has a note, color and display it
                        if note ~= '' then
                            note = "(|cffecd672" .. note .. "|r)"
                        end

                        -- if the friend is playing World of Warcraft - note that this is true for both retail and classic. yes, blizzard is retarded.
                        if gameClient == BNET_CLIENT_WOW then
                            isWoW = true
                            -- checks if the friend is logged into classic or retail
                            if richPresence and richPresence:find(L["CLASSIC"]) then
                                isClassic = true
                                -- friend is playing retail WoW and is of the same faction as the player, or faction is nil which for some reason happens sometimes
                            elseif (not faction) or (faction == playerFaction) then
                                charNameFormat = "(" .. ColorFriendName(charName, gameAccount.classFilename, gameAccount.characterLevel) ..
                                    " - |cffecd672" .. (displayRealm or L["NO_INFO"]) .. "|r)"
                                -- friend is playing retail WoW but is playing on the player's opposite faction
                            else
                                local factionColors = {
                                    ['Alliance'] = "ff008ee8",
                                    ['Horde'] = "ffc80000"
                                }
                                local opposingName = ColorFriendName(charName, gameAccount.classFilename, gameAccount.characterLevel)
                                if playstyle then
                                    opposingName = opposingName .. " - |cffecd672" .. playstyle .. "|r"
                                end
                                charNameFormat = "(|c" .. factionColors[faction] .. L[faction] .. "|r - " ..
                                                     opposingName .. ")"
                            end
                        end

                        -- clientsList contains all game related clients a bnet friend can have - being on mobile or just in the app is excluded from this list
                        local clientsList = {BNET_CLIENT_WOW, BNET_CLIENT_SC2, BNET_CLIENT_D3, BNET_CLIENT_FEN,
                                             BNET_CLIENT_WTCG, BNET_CLIENT_HEROES, BNET_CLIENT_OVERWATCH, BNET_CLIENT_SC,
                                             BNET_CLIENT_DESTINY2, BNET_CLIENT_COD, BNET_CLIENT_COD_MW, BNET_CLIENT_COD_MW2,
                                             BNET_CLIENT_COD_BOCW, BNET_CLIENT_WC3}

                        -- set up tooltip line for the friend unless he's not logged into a game and 'hide bnet app friends' is true
                        if tContains(clientsList, gameClient) or not xb.db.profile.modules.microMenu.hideAppContact then
                            -- lineLeft displays status icon, bnet name and the friend's note
                            local lineLeft = string.format("|T%s:16|t|cff82c5ff %s|r %s", statusIcon,
                                friendAccInfo.accountName, note)
                            local lineRight

                            -- friend is not playing wow, format is "GameName [Icon]"
                            if not isWoW then
                                lineRight = string.format("%s %s", gameName, socialIcon)
                                -- friend is playing classic WoW, format is "WoW Classic [Icon]"
                            elseif isClassic then
                                lineRight = string.format("%s %s", richPresence, socialIcon)
                                -- friend is playing retail WoW, format is "(Name-Realm) Zone [Icon]"
                            else
                                lineRight = string.format("%s %s %s", charNameFormat, zone or L["NO_INFO"], socialIcon)
                            end

                            -- add left and right line to the tooltip
                            local lineRow = tooltip:AddRow(lineLeft, lineRight)
                            -- set up mouse events when the player hovers over/clicks on/leaves the friend's line in the tooltip
                            lineRow:SetScript("OnEnter", function()
                                self.lineHover = true
                            end)
                            lineRow:SetScript("OnLeave", function()
                                self.lineHover = false
                            end)
                            lineRow:SetScript("OnMouseUp", function(_, _, button)
                                -- player left clicks on the friend, checks whether a modifier was used or not after
                                if button == "LeftButton" then
                                    -- player pressed SHIFT/ALT/CTRL when left clicking the friend
                                    if modifierFunc() then
                                        -- invite to group / raid if possible
                                        if CanGroupWithAccount(friendAccInfo.bnetAccountID) then
                                            C_PartyInfo.InviteUnit(charName .. "-" .. realmName)
                                            -- InviteToGroup(charName .. "-" .. realmName)
                                        end
                                        -- player did not use a modifier when left clicking on the friend, send a bnet whisper
                                    else
                                        compat.SendBNetWhisper(friendAccInfo.bnetAccountID, friendAccInfo.accountName)
                                    end
                                    -- player right clicked on the friend, send an ingame whisper if the player is not playing classic or of the opposite faction
                                elseif button == "RightButton" then
                                    if (not isClassic and charName and faction == playerFaction) then
                                        ChatFrame_SendTell(charName .. "-" .. realmName)
                                    end
                                end
                            end)
                        end -- optApp
                    end -- isOnline
                end -- friendAccInfo
            end -- for in BNGetNumFriends
        end -- totalBNOnlineFriends

        -- executes if there are any online non-bnet friends
        if totalOnlineFriends then
            -- iterate through every non-bnet friend - get their info and add the friend as an interactable line in the tooltip
            for i = 1, C_FriendList.GetNumFriends() do
                local friendInfo = C_FriendList.GetFriendInfoByIndex(i)

                -- executes if the friend is online
                if friendInfo.connected then
                    local name = friendInfo.name -- friend's character name as 'CharName - RealmName'
                    local level = friendInfo.level -- level of the friend's character
                    local statusIcon = FRIENDS_TEXTURE_ONLINE -- get icon for online friends, might later be changed to afk/dnd icons

                    -- if the friend is afk, set the icon left to the friend's name to afk
                    if friendInfo.afk then
                        statusIcon = FRIENDS_TEXTURE_AFK
                    end
                    -- if the friend is set to 'do not disturb', set the icon left to the friend's name to dnd
                    if friendInfo.dnd then
                        statusIcon = FRIENDS_TEXTURE_DND
                    end

                    -- lineLeft displays status icon, char name, char level, char class
                    local coloredName = ColorFriendName(name, ClassFileFromLocalizedName(friendInfo.className), level)
                    local lineLeft = string.format("|T%s:16|t %s, %s", statusIcon, coloredName, friendInfo.className)
                    -- lineRight displays the area the friend is currently in
                    local lineRight = string.format("%s", friendInfo.area)

                    -- add left and right line to the tooltip
                    local lineRow = tooltip:AddRow(lineLeft, lineRight)
                    -- set up mouse events when the player hovers over/clicks on/leaves the friend's line in the tooltip
                    lineRow:SetScript("OnEnter", function()
                        self.lineHover = true
                    end)
                    lineRow:SetScript("OnLeave", function()
                        self.lineHover = false
                    end)
                    lineRow:SetScript("OnMouseUp", function(_, _, button)
                        -- if there is no realm name in the friend's name, the friend is playing on the same realm as the player
                        if not name:find('%u%U*-%u%U') then
                            local homeRealm = GetRealmName()
                            homeRealm = homeRealm:gsub("%s+", "")
                            name = name .. "-" .. homeRealm
                        end

                        -- player right clicked on the friend, send an ingame whisper
                        if button == "RightButton" then
                            ChatFrame_SendTell(name)
                            -- player SHIFT/ALT/CTRL + left clicked on the friend, attempt to invite to group / raid
                        elseif button == "LeftButton" and modifierFunc() then
                            C_PartyInfo.InviteUnit(name)
                        end
                    end)
                end -- isOnline
            end -- for in GetNumFriends
        end -- totalOnlineFriends

        -- add section under the friends list for (modifiers) + left/right click and what each action does
        tooltip:AddRow(' ', ' ')
        local row1 = tooltip:AddRow('<' .. L["LEFT_CLICK"] .. '>', L["WHISPER_BNET"])
        row1:SetTextColor(r, g, b, 1)
        local row2 = tooltip:AddRow('<' .. self.modifier .. '+' .. L["LEFT_CLICK"] .. '>', CALENDAR_INVITELIST_INVITETORAID)
        row2:SetTextColor(r, g, b, 1)
        local row3 = tooltip:AddRow('<' .. L["RIGHT_CLICK"] .. '>', L["WHISPER_CHARACTER"])
        row3:SetTextColor(r, g, b, 1)
        -- if any bnet or non-bnet friends are online, set the tooltip to show
        if (totalOnlineFriends + totalBNOnlineFriends) > 0 then
            tooltip:Show()
        end
        hoverFunc()
    end
end

function MenuModule:GuildHover(hoverFunc)
    return function()
        -- get out if player is not in a guild
        if not IsInGuild() then
            hoverFunc()
            return
        end
        -- get out if tooltips are disabled
        if not xb.db.profile.modules.microMenu.showTooltips then
            hoverFunc()
            return
        end
        if not xb:ShouldShowTooltip() then
            self.gtipHover = false
            hoverFunc()
            return
        end

        -- determines whether SHIFT/ALT/CTRL has been pressed based on the user's designated modifier
        local modifierFunc = IsShiftKeyDown
        if self.modifier == "ALT" then
            modifierFunc = IsAltKeyDown
        elseif self.modifier == "CONTROL" then
            modifierFunc = IsControlKeyDown
        end

        -- if the guild tooltip already exists, deletus fetus it
        if self.LTip:IsAcquiredTooltip("GuildToolTip") then
            local existingTooltip = self.LTip:AcquireTooltip("GuildToolTip", 2, "LEFT", "RIGHT")
            self.LTip:ReleaseTooltip(existingTooltip)
        end

        -- declare our LTip tooltip with 2 columns and mouse interaction when hovering/leaving/updating the tooltip
        local tooltip = self.LTip:AcquireTooltip("GuildToolTip", 2, "LEFT", "RIGHT")
        tooltip:EnableMouse(true)
        xb:RegisterMouseoverHoldFrame(tooltip, true)
        tooltip:SetScript("OnEnter", function()
            self.gtipHover = true
        end)
        tooltip:SetScript("OnLeave", function()
            self.gtipHover = false
        end)
        tooltip:SetScript("OnUpdate", function()
            if not self.gtipHover and not self.glineHover then
                self.LTip:ReleaseTooltip(tooltip)
            end
        end)
        MenuModule:SkinFrame(tooltip, "GuildToolTip")

        if not InCombatLockdown() then
            C_GuildInfo.GuildRoster() -- requests an update to guild roster information from blizzbois
        end
        tooltip:SmartAnchorTo(MenuModule.frames.guild)

        -- ties the 'Guild' and '<Left-Click>' etc. in the tooltip to the addon's hovercolors
        local r, g, b = unpack(xb:HoverColors())

        -- get guild info and create first tooltip line, left is [Guild], right is GuildName
        local gName = GetGuildInfo('player')
        local headerRow = tooltip:AddHeadingRow('|cFFFFFFFF[|r' .. GUILD .. '|cFFFFFFFF]|r', '|cff00ff00' .. gName .. '|r')
        headerRow:SetTextColor(r, g, b, 1)
        tooltip:AddRow(' ', ' ')

        if xb.db.profile.modules.microMenu.showGMOTD then
            local motd = self.guildMotd
            if type(motd) == 'string' and motd ~= '' then
                tooltip:AddRow('|cff00ff00' .. motd .. '|r', ' ') -- REVISION LATER: shorten guild motd if too long
            end
        end

        local totalGuild, _ = GetNumGuildMembers()
        for i = 0, totalGuild do
            local name, _, _, level, _, zone, note, _, isOnline, status, class, _, _, _, _ =
                GetGuildRosterInfo(i)
            if isOnline then
                local classColor = class and RAID_CLASS_COLORS[class]
                local colorHex = classColor and classColor.colorStr or 'ffffffff'

                local statusText = ''
                if status == 1 then
                    statusText = DEFAULT_AFK_MESSAGE
                elseif status == 2 then
                    statusText = DEFAULT_DND_MESSAGE
                end

                local charName = name and name:match('[^-]+')

                note = note or ''
                zone = zone or L["NO_INFO"]

                if note ~= '' then
                    note = '|cffffffff(|r' .. note .. '|cffffffff)|r'
                end

                local lineLeft = string.format('%s |c%s%s|r %s |cffecd672%s|r',
                    ColorLevel(level) or '',
                    colorHex,
                    charName or name or L["NO_INFO"],
                    statusText or '',
                    note
                )
                local lineRight = string.format("|cffffffff%s|r", zone)
                local lineRow = tooltip:AddRow(lineLeft, lineRight)
                lineRow:SetScript('OnEnter', function()
                    self.glineHover = true
                end)
                lineRow:SetScript('OnLeave', function()
                    self.glineHover = false
                end)
                lineRow:SetScript('OnMouseUp', function(_, _, button)
                    if button == 'LeftButton' then
                        if modifierFunc() then
                            C_PartyInfo.InviteUnit(name)
                        else
                            ChatFrame_OpenChat(SLASH_SMART_WHISPER1 .. ' ' .. name .. ' ')
                        end
                    end
                end)
            end
        end
        -- add section under member list for (modifiers) + left/right click and what each section does
        tooltip:AddRow(' ', ' ')
        local grow1 = tooltip:AddRow('<' .. L["LEFT_CLICK"] .. '>', L["WHISPER_CHARACTER"])
        grow1:SetTextColor(r, g, b, 1)
        local grow2 = tooltip:AddRow('<' .. self.modifier .. '+' .. L["LEFT_CLICK"] .. '>', CALENDAR_INVITELIST_INVITETORAID)
        grow2:SetTextColor(r, g, b, 1)
        tooltip:Show()
        hoverFunc()
    end
end

function MenuModule:CreateClickFunctions()
    if self.functions.menu ~= nil then
        return;
    end

    self.functions.menu = function(_, button)
        if InCombatLockdown() and not xb.db.profile.modules.microMenu.combatEn then
            return;
        end
        if button == "LeftButton" and not InCombatLockdown() then
            ToggleFrame(GameMenuFrame)
        elseif button == "RightButton" then
            if IsShiftKeyDown() then
                C_UI.Reload()
            else
                if InCombatLockdown() then return; end
                ToggleFrame(AddonList)
            end
        end
    end; -- menu

    self.functions.chat = function(_, button)
        if InCombatLockdown() then
            return;
        end
        if button == "LeftButton" then
            if compat and compat.ToggleChatMenu then
                compat.ToggleChatMenu()
            elseif _G.ChatFrameMenuButton and _G.ChatFrameMenuButton.OpenMenu then
                _G.ChatFrameMenuButton:OpenMenu()
            end
        end
    end; -- chat

    self.functions.char = function(_, button)
        if (not xb.db.profile.modules.microMenu.combatEn) and InCombatLockdown() then
            return;
        end
        if button == "LeftButton" then
            ToggleCharacter("PaperDollFrame")
        end
    end; -- char

    self.functions.social = function(_, button)
        if (not xb.db.profile.modules.microMenu.combatEn) and InCombatLockdown() then
            return;
        end
        if button == "LeftButton" and compat and compat.ToggleFriends then
            compat.ToggleFriends()
        end
    end; -- social

    -- GuildMicroButton stays hidden while useClassicGuildUI is set, so a secure
    -- click on it never runs. Same opener as the TOGGLEGUILDTAB binding.
    self.functions.guild = function(_, button)
        if (not xb.db.profile.modules.microMenu.combatEn) and InCombatLockdown() then
            return;
        end
        if button == "LeftButton" and _G.ToggleGuildFrame then
            _G.ToggleGuildFrame()
        end
    end; -- guild

    self.functions.talent = function(_, button)
        if (not xb.db.profile.modules.microMenu.combatEn) and InCombatLockdown() then
            return;
        end
        if button == "LeftButton" and compat and compat.ToggleTalents then
            if self:GetMicroButtonLockText("talent") then
                return
            end
            compat.ToggleTalents()
        end
    end; -- talent

    self.functions.journal = function(_, button)
        if (not xb.db.profile.modules.microMenu.combatEn) and InCombatLockdown() then
            return;
        end
        if button == "LeftButton" and compat and compat.ToggleJournal then
            compat.ToggleJournal()
        end
    end; -- journal

    self.functions.lfg = function(_, button)
        if (not xb.db.profile.modules.microMenu.combatEn) and InCombatLockdown() then
            return;
        end
        if button == "LeftButton" and compat and compat.ToggleLFG then
            compat.ToggleLFG()
        end
    end; -- lfg

    self.functions.pvp = function(_, button)
        if (not xb.db.profile.modules.microMenu.combatEn) and InCombatLockdown() then
            return;
        end
        if button == "LeftButton" and compat and compat.TogglePVP then
            compat.TogglePVP()
        end
    end; -- pvp
end

function MenuModule:GetDefaultOptions()
    return 'microMenu', {
        enabled = true,
        showTooltips = true,
        showAccessibilityTooltips = false,
        disableBlizzardMicroMenu = false,
        keepQueueStatusIcon = false,
        combatEn = false,
        mainMenuSpacing = 2,
        iconSpacing = 2,
        modifierTooltip = 1,
        showGMOTD = false,
        hideSocialText = false,
        osSocialText = 12,
        menu = true,
        chat = true,
        guild = true,
        social = true,
        char = true,
        spell = true,
        talent = true,
        legacy = features.legacy and true or false,
        ach = features.achievements and true or false,
        quest = true,
        lfg = true,
        journal = features.journal and true or false,
        pvp = true,
        pet = features.pet and true or false,
        shop = features.shop and true or false,
        help = true,
        hideAppContact = false
    }
end

function MenuModule:GetConfig()
    return {
        name = self:GetName(),
        type = "group",
        args = {
            enable = {
                name = ENABLE,
                order = 0,
                type = "toggle",
                width = "full",
                get = function()
                    return xb.db.profile.modules.microMenu.enabled;
                end,
                set = function(_, val)
                    xb.db.profile.modules.microMenu.enabled = val
                    if val then
                        self:Enable()
                    else
                        self:Disable()
                    end
                end
            },

            showTooltips = {
                name = L["SHOW_SOCIAL_TOOLTIPS"],
                order = 1,
                type = "toggle",
                get = function()
                    return xb.db.profile.modules.microMenu.showTooltips;
                end,
                set = function(_, val)
                    xb.db.profile.modules.microMenu.showTooltips = val;
                    self:Refresh();
                end
            },

            showAccessibilityTooltips = {
                name = L["SHOW_ACCESSIBILITY_TOOLTIPS"],
                order = 1.25,
                type = "toggle",
                get = function()
                    return xb.db.profile.modules.microMenu.showAccessibilityTooltips;
                end,
                set = function(_, val)
                    xb.db.profile.modules.microMenu.showAccessibilityTooltips = val;
                    self:Refresh();
                end
            },

            blizzardMicroMenu = {
                type = "group",
                name = L["BLIZZARD_MICROMENU"],
                order = 1.5,
                inline = true,
                args = {
                    disableBlizzardMicroMenu = {
                        name = L["DISABLE_BLIZZARD_MICROMENU"],
                        order = 1,
                        type = "toggle",
                        width = "full",
                        disabled = function()
                            return self:HasExternalActionBarManager()
                        end,
                        get = function()
                            return xb.db.profile.modules.microMenu.disableBlizzardMicroMenu
                        end,
                        set = function(_, val)
                            xb.db.profile.modules.microMenu.disableBlizzardMicroMenu = val
                            self:ToggleBlizzardMicroMenu()
                            self:Refresh()
                        end
                    },

                    keepQueueStatusIcon = {
                        name = L["KEEP_QUEUE_STATUS_ICON"],
                        order = 2,
                        type = "toggle",
                        width = "full",
                        disabled = function()
                            return self:HasExternalActionBarManager() or
                                not xb.db.profile.modules.microMenu.disableBlizzardMicroMenu
                        end,
                        get = function()
                            return xb.db.profile.modules.microMenu.keepQueueStatusIcon
                        end,
                        set = function(_, val)
                            xb.db.profile.modules.microMenu.keepQueueStatusIcon = val
                            self:ToggleBlizzardMicroMenu()
                            self:Refresh()
                        end
                    },

                    blizzardMicroMenuDisclaimer = {
                        name = function()
                            local addOnName = self:GetExternalActionBarManagerName()
                            local text = L["BLIZZARD_MICROMENU_DISCLAIMER"]
                            if addOnName then
                                text = string.format(text, addOnName)
                            end
                            return "|TInterface\\DialogFrame\\UI-Dialog-Icon-AlertNew:16:16:0:0|t " .. text
                        end,
                        hidden = function()
                            return not self:HasExternalActionBarManager()
                        end,
                        order = 3,
                        type = "description",
                        width = "full"
                    },
                }
            },

            appFriendsHide = {
                name = L["HIDE_BNET_APP_FRIENDS"],
                type = "toggle",
                order = 2,
                get = function()
                    return xb.db.profile.modules.microMenu.hideAppContact
                end,
                set = function(_, val)
                    xb.db.profile.modules.microMenu.hideAppContact = val;
                    self:Refresh();
                end
            },

            combatEn = {
                name = 'Enable in combat',
                order = 3,
                type = "toggle",
                get = function()
                    return xb.db.profile.modules.microMenu.combatEn;
                end,
                set = function(_, val)
                    xb.db.profile.modules.microMenu.combatEn = val;
                    self:Refresh();
                end
            },

            mainMenuSpacing = {
                name = L["MAIN_MENU_ICON_RIGHT_SPACING"],
                order = 4,
                type = "range",
                min = 2,
                max = 20,
                step = 1,
                get = function()
                    return xb.db.profile.modules.microMenu.mainMenuSpacing;
                end,
                set = function(_, val)
                    xb.db.profile.modules.microMenu.mainMenuSpacing = val;
                    self:Refresh();
                end
            },

            iconSpacing = {
                name = L["ICON_SPACING"],
                order = 5,
                type = "range",
                min = 2,
                max = 20,
                step = 1,
                get = function()
                    return xb.db.profile.modules.microMenu.iconSpacing;
                end,
                set = function(_, val)
                    xb.db.profile.modules.microMenu.iconSpacing = val;
                    self:Refresh();
                end
            },

            showGMOTD = {
                name = L["GMOTD_IN_TOOLTIP"],
                type = "toggle",
                order = 6,
                get = function()
                    return xb.db.profile.modules.microMenu.showGMOTD
                end,
                set = function(_, val)
                    xb.db.profile.modules.microMenu.showGMOTD = val;
                    self:Refresh();
                end
            },

            modifierTooltip = {
                name = L["FRIEND_INVITE_MODIFIER"],
                order = 7,
                type = "select",
                values = {SHIFT_KEY_TEXT, ALT_KEY_TEXT, CTRL_KEY_TEXT},
                style = "dropdown",
                get = function()
                    return xb.db.profile.modules.microMenu.modifierTooltip;
                end,
                set = function(_, val)
                    xb.db.profile.modules.microMenu.modifierTooltip = val;
                    self:Refresh();
                end,
                disabled = function()
                    return not xb.db.profile.modules.microMenu.guild and not xb.db.profile.modules.microMenu.social
                end
            },

            hideSocialText = {
                name = L["HIDE_SOCIAL_TEXT"],
                order = 8,
                type = "toggle",
                get = function()
                    return xb.db.profile.modules.microMenu.hideSocialText;
                end,
                set = function(_, val)
                    xb.db.profile.modules.microMenu.hideSocialText = val;
                    self:Refresh();
                end
            },

            osSocialText = {
                name = L["SOCIAL_TEXT_OFFSET"],
                order = 9,
                type = "range",
                min = 0,
                max = 20,
                step = 1,
                get = function()
                    return xb.db.profile.modules.microMenu.osSocialText
                end,
                set = function(_, val)
                    xb.db.profile.modules.microMenu.osSocialText = val;
                    self:UpdateFriendText();
                end
            },

            buttons = {
                type = 'group',
                name = L["SHOW_HIDE_BUTTONS"],
                order = 10,
                inline = true,
                args = {
                    menu = {
                        name = L["SHOW_MENU_BUTTON"],
                        order = 1,
                        type = "toggle",
                        get = function()
                            return xb.db.profile.modules.microMenu.menu;
                        end,
                        set = function(_, val)
                            xb.db.profile.modules.microMenu.menu = val;
                            self:UpdateMenu();
                            self:Refresh();
                        end
                    },
                    chat = {
                        name = L["SHOW_CHAT_BUTTON"],
                        order = 2,
                        type = "toggle",
                        get = function()
                            return xb.db.profile.modules.microMenu.chat;
                        end,
                        set = function(_, val)
                            xb.db.profile.modules.microMenu.chat = val;
                            self:UpdateMenu();
                            self:Refresh();
                        end
                    },
                    guild = {
                        name = L["SHOW_GUILD_BUTTON"],
                        order = 3,
                        type = "toggle",
                        get = function()
                            return xb.db.profile.modules.microMenu.guild;
                        end,
                        set = function(_, val)
                            xb.db.profile.modules.microMenu.guild = val;
                            self:UpdateMenu();
                            self:Refresh();
                        end
                    },
                    social = {
                        name = L["SHOW_SOCIAL_BUTTON"],
                        order = 4,
                        type = "toggle",
                        get = function()
                            return xb.db.profile.modules.microMenu.social;
                        end,
                        set = function(_, val)
                            xb.db.profile.modules.microMenu.social = val;
                            self:UpdateMenu();
                            self:Refresh();
                        end
                    },
                    char = {
                        name = L["SHOW_CHARACTER_BUTTON"],
                        order = 5,
                        type = "toggle",
                        get = function()
                            return xb.db.profile.modules.microMenu.char;
                        end,
                        set = function(_, val)
                            xb.db.profile.modules.microMenu.char = val;
                            self:UpdateMenu();
                            self:Refresh();
                        end
                    },
                    spell = {
                        name = L["SHOW_SPELLBOOK_BUTTON"],
                        order = 6,
                        type = "toggle",
                        get = function()
                            return xb.db.profile.modules.microMenu.spell;
                        end,
                        set = function(_, val)
                            xb.db.profile.modules.microMenu.spell = val;
                            self:UpdateMenu();
                            self:Refresh();
                        end
                    },
                    talent = {
                        name = L["SHOW_TALENTS_BUTTON"],
                        order = 7,
                        type = "toggle",
                        get = function()
                            return xb.db.profile.modules.microMenu.talent;
                        end,
                        set = function(_, val)
                            xb.db.profile.modules.microMenu.talent = val;
                            self:UpdateMenu();
                            self:Refresh();
                        end
                    },
                    legacy = features.legacy and {
                        name = L["SHOW_LEGACY_BUTTON"],
                        order = 7.5,
                        type = "toggle",
                        get = function()
                            return xb.db.profile.modules.microMenu.legacy;
                        end,
                        set = function(_, val)
                            xb.db.profile.modules.microMenu.legacy = val;
                            self:UpdateMenu();
                            self:Refresh();
                        end
                    } or nil,
                    ach = features.achievements and {
                        name = L["SHOW_ACHIEVEMENTS_BUTTON"],
                        order = 8,
                        type = "toggle",
                        get = function()
                            return xb.db.profile.modules.microMenu.ach;
                        end,
                        set = function(_, val)
                            xb.db.profile.modules.microMenu.ach = val;
                            self:UpdateMenu();
                            self:Refresh();
                        end
                    } or nil,
                    quest = {
                        name = L["SHOW_QUESTS_BUTTON"],
                        order = 9,
                        type = "toggle",
                        get = function()
                            return xb.db.profile.modules.microMenu.quest;
                        end,
                        set = function(_, val)
                            xb.db.profile.modules.microMenu.quest = val;
                            self:UpdateMenu();
                            self:Refresh();
                        end
                    },
                    lfg = {
                        name = L["SHOW_LFG_BUTTON"],
                        order = 10,
                        type = "toggle",
                        get = function()
                            return xb.db.profile.modules.microMenu.lfg;
                        end,
                        set = function(_, val)
                            xb.db.profile.modules.microMenu.lfg = val;
                            self:UpdateMenu();
                            self:Refresh();
                        end
                    },
                    journal = features.journal and {
                        name = L["SHOW_JOURNAL_BUTTON"],
                        order = 11,
                        type = "toggle",
                        get = function()
                            return xb.db.profile.modules.microMenu.journal;
                        end,
                        set = function(_, val)
                            xb.db.profile.modules.microMenu.journal = val;
                            self:UpdateMenu();
                            self:Refresh();
                        end
                    } or nil,
                    pvp = {
                        name = L["SHOW_PVP_BUTTON"],
                        order = 12,
                        type = "toggle",
                        get = function()
                            return xb.db.profile.modules.microMenu.pvp;
                        end,
                        set = function(_, val)
                            xb.db.profile.modules.microMenu.pvp = val;
                            self:UpdateMenu();
                            self:Refresh();
                        end
                    },
                    pet = features.pet and {
                        name = L["SHOW_PETS_BUTTON"],
                        order = 13,
                        type = "toggle",
                        get = function()
                            return xb.db.profile.modules.microMenu.pet;
                        end,
                        set = function(_, val)
                            xb.db.profile.modules.microMenu.pet = val;
                            self:UpdateMenu();
                            self:Refresh();
                        end
                    } or nil,
                    shop = features.shop and {
                        name = L["SHOW_SHOP_BUTTON"],
                        order = 15,
                        type = "toggle",
                        get = function()
                            return xb.db.profile.modules.microMenu.shop;
                        end,
                        set = function(_, val)
                            xb.db.profile.modules.microMenu.shop = val;
                            self:UpdateMenu();
                            self:Refresh();
                        end
                    } or nil,
                    help = {
                        name = L["SHOW_HELP_BUTTON"],
                        order = 16,
                        type = "toggle",
                        get = function()
                            return xb.db.profile.modules.microMenu.help;
                        end,
                        set = function(_, val)
                            xb.db.profile.modules.microMenu.help = val;
                            self:UpdateMenu();
                            self:Refresh();
                        end
                    }
                }
            }
        }
    }
end
