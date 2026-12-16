---@class XIVBar
local XIVBar = select(2, ...);
local _G = _G;
local xb = XIVBar;
local L = XIVBar.L;

local ExperienceModule = xb:NewModule("ExperienceModule", "AceEvent-3.0")

local function GetMaxLevel()
    if _G.GetMaxPlayerLevel then
        return _G.GetMaxPlayerLevel()
    end
    if _G.GetMaxLevelForExpansionLevel and _G.GetExpansionLevel then
        return GetMaxLevelForExpansionLevel(GetExpansionLevel())
    end
    return MAX_PLAYER_LEVEL or 60
end

local function IsUsableAnchor(frame)
    return frame and frame:IsVisible() and frame:GetWidth() > 0
end

function ExperienceModule:GetName()
    return POWER_TYPE_EXPERIENCE;
end

function ExperienceModule:OnInitialize()
    self.oldXp = nil
    self.lastXp = 0
    self.killsRemaining = 0
    self.xpGained = 0
end

function ExperienceModule:OnEnable()
    if self.experienceFrame == nil then
        self.experienceFrame = CreateFrame("FRAME", nil, xb:GetFrame("bar"))
        xb:RegisterFrame("experienceFrame", self.experienceFrame)
    end

    self.experienceFrame:Show()
    self:CreateFrames()
    self:RegisterFrameEvents()
    self:Refresh()
end

function ExperienceModule:OnDisable()
    if self.experienceFrame then
        self.experienceFrame:Hide()
        self.experienceFrame:SetWidth(0)
    end
    self:UnregisterEvent("PLAYER_XP_UPDATE")
    self:UnregisterEvent("PLAYER_LEVEL_UP")
    self:UnregisterMessage("XIVBar_ReputationFrameUpdated")
    self:UnregisterMessage("XIVBar_FrameHide")
    self:UnregisterMessage("XIVBar_FrameShow")
end

function ExperienceModule:IsXpShown()
    xb.constants.playerLevel = UnitLevel("player")
    local maxLevel = GetMaxLevel()
    local effectiveMaxLevel = (_G.GetMaxLevelForPlayerExpansion and GetMaxLevelForPlayerExpansion()) or maxLevel
    local xpLocked = IsXPUserDisabled() or (UnitXPMax("player") or 0) <= 0
    return xb.constants.playerLevel < effectiveMaxLevel and not xpLocked
end

function ExperienceModule:HideFrame()
    if not self.experienceFrame then
        return
    end
    self.experienceFrame:Hide()
    self.experienceFrame:SetWidth(0)
end

function ExperienceModule:Refresh()
    local db = xb.db.profile
    if self.experienceFrame == nil then
        return
    end
    if not db.modules.experience.enabled then
        self:Disable()
        return
    end

    if InCombatLockdown() then
        if self:IsXpShown() and self.xpBar then
            self.xpBar:SetMinMaxValues(0, UnitXPMax("player"))
            self.xpBar:SetValue(UnitXP("player"))
            self.xpText:SetFont(xb:GetFont(db.text.fontSize))
            self.xpText:SetTextColor(xb:GetColor("normal"))
            self.xpText:SetText(string.upper(LEVEL .. " " .. UnitLevel("player") .. " " .. UnitClass("player")))
        end
        return
    end

    if not self:IsXpShown() then
        self:HideFrame()
        return
    end

    local iconSize = db.text.fontSize + db.general.barPadding
    local textHeight = floor((xb:GetHeight() - 4) / 2)
    local barHeight = (iconSize - textHeight - 2)
    if barHeight < 2 then
        barHeight = 2
    end
    local barYOffset = floor((xb:GetHeight() - iconSize) / 2)
    if barYOffset < 0 then
        barYOffset = 0
    end

    self.xpIcon:SetTexture(xb.constants.mediaPath .. "datatexts\\exp")
    self.xpIcon:SetSize(iconSize, iconSize)
    self.xpIcon:ClearAllPoints()
    self.xpIcon:SetPoint("LEFT")
    self.xpIcon:SetVertexColor(xb:GetColor("normal"))

    self.xpText:SetFont(xb:GetFont(db.text.fontSize))
    self.xpText:SetTextColor(xb:GetColor("normal"))
    self.xpText:SetText(string.upper(LEVEL .. " " .. UnitLevel("player") .. " " .. UnitClass("player")))
    self.xpText:ClearAllPoints()
    self.xpText:SetPoint("TOPLEFT", self.xpIcon, "TOPRIGHT", 5, 0)

    self.xpBar:SetStatusBarTexture("Interface/BUTTONS/WHITE8X8")
    if db.modules.experience.xpBarCC then
        local rPerc, gPerc, bPerc = xb:GetClassColors()
        self.xpBar:SetStatusBarColor(rPerc, gPerc, bPerc, 1)
    else
        self.xpBar:SetStatusBarColor(xb:GetColor("normal"))
    end
    self.xpBar:SetMinMaxValues(0, UnitXPMax("player"))
    self.xpBar:SetValue(UnitXP("player"))
    self.xpBar:SetSize(self.xpText:GetStringWidth(), barHeight)
    self.xpBar:ClearAllPoints()
    self.xpBar:SetPoint("BOTTOMLEFT", self.experienceFrame, "BOTTOMLEFT", iconSize + 5, barYOffset)

    self.xpBarBg:SetAllPoints()
    self.xpBarBg:SetColorTexture(db.color.inactive.r, db.color.inactive.g, db.color.inactive.b, db.color.inactive.a)

    self.experienceFrame:SetSize(iconSize + self.xpText:GetStringWidth() + 5, xb:GetHeight())
    self.experienceFrame:Show()

    self:Anchor()
end

function ExperienceModule:Anchor()
    if xb:ApplyModuleFreePlacement("experience", self.experienceFrame) then
        return
    end

    local relativeAnchorPoint = "RIGHT"
    local xOffset = xb.db.profile.general.moduleSpacing
    local anchorFrame = xb:GetFrame("reputationFrame")
    if not IsUsableAnchor(anchorFrame) then
        anchorFrame = xb:GetFrame("currencyFrame")
    end
    if not IsUsableAnchor(anchorFrame) then
        anchorFrame = xb:GetFrame("tradeskillFrame")
    end
    if not IsUsableAnchor(anchorFrame) then
        anchorFrame = xb:GetFrame("clockFrame")
    end
    if not IsUsableAnchor(anchorFrame) then
        anchorFrame = xb:GetFrame("bar")
        relativeAnchorPoint = "LEFT"
        xOffset = 0
    end

    self.experienceFrame:ClearAllPoints()
    self.experienceFrame:SetPoint("LEFT", anchorFrame, relativeAnchorPoint, xOffset, 0)
end

function ExperienceModule:CreateFrames()
    self.xpIcon = self.xpIcon or self.experienceFrame:CreateTexture(nil, "OVERLAY")
    self.xpText = self.xpText or self.experienceFrame:CreateFontString(nil, "OVERLAY")
    self.xpBar = self.xpBar or CreateFrame("STATUSBAR", nil, self.experienceFrame)
    self.xpBarBg = self.xpBarBg or self.xpBar:CreateTexture(nil, "BACKGROUND")
end

function ExperienceModule:RegisterFrameEvents()
    self.experienceFrame:EnableMouse(true)
    self.experienceFrame:SetScript("OnEnter", function()
        if InCombatLockdown() then
            return
        end
        self.xpText:SetTextColor(unpack(xb:HoverColors()))
        if xb.db.profile.modules.experience.showTooltip then
            self:ShowTooltip()
        end
    end)
    self.experienceFrame:SetScript("OnLeave", function()
        if InCombatLockdown() then
            return
        end
        self.xpText:SetTextColor(xb:GetColor("normal"))
        if xb.db.profile.modules.experience.showTooltip then
            GameTooltip:Hide()
        end
    end)

    self:RegisterEvent("PLAYER_XP_UPDATE", "XpUpdate")
    self:RegisterEvent("PLAYER_LEVEL_UP", "XpUpdate")

    self:RegisterMessage("XIVBar_ReputationFrameUpdated", "Refresh")
    self:RegisterMessage("XIVBar_FrameHide", function(_, name)
        if name == "reputationFrame" or name == "currencyFrame" or name == "tradeskillFrame" then
            self:Refresh()
        end
    end)
    self:RegisterMessage("XIVBar_FrameShow", function(_, name)
        if name == "reputationFrame" or name == "currencyFrame" or name == "tradeskillFrame" then
            self:Refresh()
        end
    end)
end

function ExperienceModule:ExperienceGains()
    local curXp = UnitXP("player")
    local maxXp = UnitXPMax("player")

    self.oldXp = self.oldXp or curXp
    self.lastXp = self.lastXp or 0
    self.killsRemaining = self.killsRemaining or 0

    if curXp < self.oldXp then
        if self.lastXp > 0 then
            self.killsRemaining = maxXp / self.lastXp
        else
            self.killsRemaining = 0
        end
        self.oldXp = curXp
        self.xpGained = 0
        return self.xpGained, curXp, maxXp, self.killsRemaining
    end

    self.xpGained = curXp - self.oldXp
    if self.xpGained > 0 then
        self.killsRemaining = (maxXp - curXp) / self.xpGained
        self.lastXp = self.xpGained
    end

    self.oldXp = curXp

    return self.xpGained, curXp, maxXp, self.killsRemaining
end

function ExperienceModule:ScheduleXpRefresh(attempt)
    local retryAttempt = attempt or 1
    local maxXp = UnitXPMax("player") or 0

    if maxXp > 0 or retryAttempt >= 10 then
        self:Refresh()
        return
    end

    C_Timer.After(0.1, function()
        if self and self:IsEnabled() then
            self:ScheduleXpRefresh(retryAttempt + 1)
        end
    end)
end

function ExperienceModule:XpUpdate(event)
    self:ExperienceGains()

    if event == "PLAYER_LEVEL_UP" then
        self:ScheduleXpRefresh()
        return
    end

    self:Refresh()
end

function ExperienceModule:ShowTooltip()
    if not xb.db.profile.modules.experience.showTooltip then
        return
    end
    if not xb:ShouldShowTooltip() then
        GameTooltip:Hide()
        return
    end
    if not self:IsXpShown() then
        return
    end

    local r, g, b, _ = unpack(xb:HoverColors())
    local curXp = UnitXP("player")
    local maxXp = UnitXPMax("player")
    local rested = GetXPExhaustion()

    GameTooltip:SetOwner(self.experienceFrame, "ANCHOR_" .. xb.miniTextPosition)
    GameTooltip:AddLine("|cFFFFFFFF[|r" .. POWER_TYPE_EXPERIENCE .. "|cFFFFFFFF]|r", r, g, b)
    GameTooltip:AddLine(" ")
    GameTooltip:AddDoubleLine(XP .. ":",
        string.format("%d / %d (%d%%)", curXp, maxXp, floor((curXp / maxXp) * 100)), r, g, b, 1, 1, 1)
    GameTooltip:AddDoubleLine(L["REMAINING"] .. ":",
        string.format("%d (%d%%)", (maxXp - curXp), floor(((maxXp - curXp) / maxXp) * 100)), r, g, b, 1, 1, 1)
    if self.killsRemaining then
        GameTooltip:AddDoubleLine(L["KILLS_TO_LEVEL"] .. ":",
            "~" .. string.format("%d", math.ceil(self.killsRemaining)), r, g, b, 1, 1, 1)
    end
    if self.lastXp then
        GameTooltip:AddDoubleLine(L["LAST_XP_GAIN"] .. ":",
            string.format("%d", self.lastXp), r, g, b, 1, 1, 1)
    end
    if rested then
        GameTooltip:AddDoubleLine(L["RESTED"] .. ":",
            string.format("+%d (%d%%)", rested, floor((rested / maxXp) * 100)), r, g, b, 1, 1, 1)
    end
    GameTooltip:Show()
end

function ExperienceModule:GetDefaultOptions()
    return "experience", {
        enabled = true,
        xpBarCC = false,
        showTooltip = true,
    }
end

function ExperienceModule:GetConfig()
    return {
        name = self:GetName(),
        type = "group",
        args = {
            enable = {
                name = ENABLE,
                order = 0,
                type = "toggle",
                get = function()
                    return xb.db.profile.modules.experience.enabled
                end,
                set = function(_, val)
                    xb.db.profile.modules.experience.enabled = val
                    if val then
                        self:Enable()
                    else
                        self:Disable()
                    end
                end,
                width = "full",
            },
            xpBarCC = {
                name = L["CLASS_COLORS_XP_BAR"],
                order = 1,
                type = "toggle",
                get = function()
                    return xb.db.profile.modules.experience.xpBarCC
                end,
                set = function(_, val)
                    xb.db.profile.modules.experience.xpBarCC = val
                    self:Refresh()
                end,
            },
            showTooltip = {
                name = L["SHOW_TOOLTIPS"],
                order = 2,
                type = "toggle",
                get = function()
                    return xb.db.profile.modules.experience.showTooltip
                end,
                set = function(_, val)
                    xb.db.profile.modules.experience.showTooltip = val
                    self:Refresh()
                end,
            },
        },
    }
end
