---@class XIVBar
local XIVBar = select(2, ...);
local _G = _G;
local xb = XIVBar;
local L = XIVBar.L;

local ClockModule = xb:NewModule("ClockModule", 'AceEvent-3.0')

local GetNumDayEvents = C_Calendar.GetNumDayEvents
local GetHolidayInfo = C_Calendar.GetHolidayInfo
local GetCurrentCalendarTime = C_DateAndTime.GetCurrentCalendarTime

local DEFAULT_REST_ICON_X_OFFSET = 17
local DEFAULT_REST_ICON_Y_OFFSET = 10
local PREVIEW_ICON_SIZE = 18
-- PlayerFrame.xml PlayerRestLoop. One loop is 1.5s; slowed for a calmer clock pace.
local REST_FLIPBOOK_ATLAS = "UI-HUD-UnitFrame-Player-Rest-Flipbook"
local REST_FLIPBOOK_DURATION = 3.0
local CUSTOM_FLIPBOOK_DURATION = 3.6
local CUSTOM_FLIPBOOK_ROWS = 4
local CUSTOM_FLIPBOOK_COLS = 8
local CUSTOM_FLIPBOOK_FRAMES = 32
local REST_MEDIA = "datatexts\\rest\\"

local function GetMonochromeRestPreviewRGB()
    local clockDb = xb.db.profile.modules.clock
    local r, g, b
    if clockDb.restIconUseCustomColor then
        if clockDb.restIconUseClassColor then
            r, g, b = xb:GetClassColors()
        else
            local c = clockDb.restIconColor or { r = 1, g = 1, b = 1 }
            r, g, b = c.r, c.g, c.b
        end
    else
        r, g, b = xb:GetColor('normal')
    end
    return floor((r or 1) * 255 + 0.5), floor((g or 1) * 255 + 0.5), floor((b or 1) * 255 + 0.5)
end

local function UnsnapTexture(tex)
    if tex.SetSnapToPixelGrid then
        tex:SetSnapToPixelGrid(false)
    end
    if tex.SetTexelSnappingBias then
        tex:SetTexelSnappingBias(0)
    end
end

local function FormatMonochromeRestPreview(fillPath, outlinePath, label)
    local r, g, b = GetMonochromeRestPreviewRGB()
    local size = PREVIEW_ICON_SIZE
    local fill = string.format("|T%s:%d:%d:0:0:64:64:0:64:0:64:%d:%d:%d|t",
        fillPath, size, size, r, g, b)
    if not outlinePath then
        return fill .. " " .. label
    end
    -- The outline texture is already dark. Pull the tinted fill back over it.
    return string.format("|T%s:%d:%d:0:0|t|T%s:%d:%d:%d:0:64:64:0:64:0:64:%d:%d:%d|t %s",
        outlinePath, size, size, fillPath, size, size, -size, r, g, b, label)
end

local function GetBlizzardRestIconMarkup()
    if C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo("UI-HUD-UnitFrame-PlayerPortrait-Rest") then
        return string.format("|A:UI-HUD-UnitFrame-PlayerPortrait-Rest:%d:%d:0:0|a",
            PREVIEW_ICON_SIZE, PREVIEW_ICON_SIZE)
    end
    return string.format("|TInterface\\CharacterFrame\\UI-StateIcon:%d:%d:0:0:64:64:3:29:3:25|t",
        PREVIEW_ICON_SIZE, PREVIEW_ICON_SIZE)
end

local function SnapToEvenPixel(value)
    local snapped = floor((value or 0) + 0.5)
    if snapped < 1 then
        snapped = 1
    end
    if snapped % 2 ~= 0 then
        snapped = snapped + 1
    end
    return snapped
end

local function RestIconOutlineEnabled()
    return xb.db.profile.modules.clock.restIconOutline ~= false
end

local function RestIconOptionsDisabled()
    return not xb.db.profile.modules.clock.showRestIcon
end

local function NativeRestFlipbookSupported()
    if not xb.compat.features.clock or not xb.compat.features.clock.restFlipbook then
        return false
    end
    return C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(REST_FLIPBOOK_ATLAS) ~= nil
end

function ClockModule:ShouldAnimateRestIcon()
    local clockDb = xb.db.profile.modules.clock
    if clockDb.restIconAnimate == false then
        return false
    end
    local mode = clockDb.restIconTextureMode or "default"
    return mode == "default" or mode == "crescent"
end

function ClockModule:EnsureRestFlipbook()
    if self.restFlipbook or not self.restIconFrame then
        return
    end

    local frame = CreateFrame("Frame", nil, self.restIconFrame)
    frame:SetAllPoints(self.restIconFrame)
    frame:EnableMouse(false)
    frame:Hide()

    local outline = frame:CreateTexture(nil, "OVERLAY")
    outline:SetDrawLayer("OVERLAY", 6)
    outline:Hide()
    UnsnapTexture(outline)

    local tex = frame:CreateTexture(nil, "OVERLAY")
    tex:SetDrawLayer("OVERLAY", 7)
    UnsnapTexture(tex)

    local anim = frame:CreateAnimationGroup()
    anim:SetLooping("REPEAT")
    if anim.SetToFinalAlpha then
        anim:SetToFinalAlpha(true)
    end

    local function MakeFlip(target)
        local flip = anim:CreateAnimation("FlipBook")
        flip:SetTarget(target)
        flip:SetDuration(REST_FLIPBOOK_DURATION)
        flip:SetOrder(1)
        if flip.SetSmoothing then
            flip:SetSmoothing("NONE")
        end
        flip:SetFlipBookFrameWidth(0)
        flip:SetFlipBookFrameHeight(0)
        return flip
    end

    local outlineFlip = MakeFlip(outline)
    local flip = MakeFlip(tex)

    frame:SetScript("OnShow", function()
        anim:Play()
    end)
    frame:SetScript("OnHide", function()
        anim:Stop()
    end)

    frame.texture = tex
    frame.outline = outline
    frame.anim = anim
    frame.flip = flip
    frame.outlineFlip = outlineFlip
    self.restFlipbook = frame
end

function ClockModule:ConfigureRestFlipbook(mode, size, r, g, b, a)
    self:EnsureRestFlipbook()
    local frame = self.restFlipbook
    if not frame then
        return false
    end

    local useNative = (mode == "default") and NativeRestFlipbookSupported()
    local key = useNative and "native" or (mode == "crescent" and "crescent" or "zzz")
    if frame.modeKey ~= key then
        local wasPlaying = frame.anim:IsPlaying()
        if wasPlaying then
            frame.anim:Stop()
        end

        local function ApplyFlipGrid(flipAnim, rows, cols, frames, duration)
            flipAnim:SetDuration(duration)
            flipAnim:SetFlipBookRows(rows)
            flipAnim:SetFlipBookColumns(cols)
            flipAnim:SetFlipBookFrames(frames)
        end

        if useNative then
            frame.texture:SetAtlas(REST_FLIPBOOK_ATLAS)
            if frame.texture.SetDesaturated then
                frame.texture:SetDesaturated(true)
            end
            frame.outline:Hide()
            ApplyFlipGrid(frame.flip, 7, 6, 42, REST_FLIPBOOK_DURATION)
        else
            local base = REST_MEDIA .. ((mode == "crescent") and "rest_moon_flipbook" or "rest_zzz_flipbook")
            frame.texture:SetTexture(xb.constants.mediaPath .. base .. "_fill", nil, nil, "TRILINEAR")
            frame.texture:SetTexCoord(0, 1, 0, 1)
            frame.outline:SetTexture(xb.constants.mediaPath .. base .. "_outline", nil, nil, "TRILINEAR")
            frame.outline:SetTexCoord(0, 1, 0, 1)
            if frame.texture.SetDesaturated then
                frame.texture:SetDesaturated(false)
            end
            if frame.outline.SetDesaturated then
                frame.outline:SetDesaturated(false)
            end
            ApplyFlipGrid(frame.flip, CUSTOM_FLIPBOOK_ROWS, CUSTOM_FLIPBOOK_COLS, CUSTOM_FLIPBOOK_FRAMES, CUSTOM_FLIPBOOK_DURATION)
            ApplyFlipGrid(frame.outlineFlip, CUSTOM_FLIPBOOK_ROWS, CUSTOM_FLIPBOOK_COLS, CUSTOM_FLIPBOOK_FRAMES, CUSTOM_FLIPBOOK_DURATION)
        end

        frame.modeKey = key
        if wasPlaying or frame:IsShown() then
            frame.anim:Play()
        end
    end

    frame.outline:SetShown((not useNative) and RestIconOutlineEnabled())

    frame.texture:ClearAllPoints()
    frame.outline:ClearAllPoints()
    if useNative then
        -- Atlas cells include transparent margins. Blizzard draws the texture at
        -- 1.5x the 20px loop frame; the 5px lift is EllesmereUI's clock nudge.
        local nudge = floor(size * 5 / 16 + 0.5)
        local art = floor(size * 1.5 + 0.5)
        frame.texture:SetSize(art, art)
        frame.texture:SetPoint("CENTER", frame, "CENTER", 0, nudge)
    else
        frame.texture:SetSize(size, size)
        frame.texture:SetPoint("CENTER", frame, "CENTER", 0, 0)
        frame.outline:SetSize(size, size)
        frame.outline:SetPoint("CENTER", frame, "CENTER", 0, 0)
        frame.outline:SetVertexColor(1, 1, 1, a or 1)
    end
    frame.texture:SetVertexColor(r or 1, g or 1, b or 1, a or 1)
    return true
end

function ClockModule:SetRestFlipbookShown(shown)
    if not self.restFlipbook then
        return
    end
    self.restFlipbook:SetShown(shown and true or false)
end

function ClockModule:ApplyRestIconTexture()
    if not self.restIcon or not self.restIconFrame then return end
    local mode = xb.db.profile.modules.clock.restIconTextureMode or "default"
    local custom = xb.db.profile.modules.clock.restIconCustomTexture
    local size = xb.db.profile.modules.clock.restIconSize or 24
    local useCustomColor = xb.db.profile.modules.clock.restIconUseCustomColor
    local useClassColor = xb.db.profile.modules.clock.restIconUseClassColor
    local color = xb.db.profile.modules.clock.restIconColor or { r = 1, g = 1, b = 1, a = 1 }
    local animate = self:ShouldAnimateRestIcon()
    local elvuiRestIcons = nil
    ---@diagnostic disable-next-line: undefined-field
    if _G.ElvUI and _G.ElvUI[1] and _G.ElvUI[1].Media and _G.ElvUI[1].Media.RestIcons then
        ---@diagnostic disable-next-line: undefined-field
        elvuiRestIcons = _G.ElvUI[1].Media.RestIcons
    end

    local isMonochromeIcon = false
    if self.restIconOutline then
        self.restIconOutline:Hide()
    end
    if mode == "custom" and custom and custom:match("%S") then
        self.restIcon:SetTexture(custom)
        self.restIcon:SetTexCoord(0, 1, 0, 1)
        self.restIcon:SetSize(size, size)
        self.restIcon:Show()
    elseif mode == "crescent" then
        isMonochromeIcon = true
        self.restIcon:SetTexture(xb.constants.mediaPath .. REST_MEDIA .. "rest_moon_fill", nil, nil, "TRILINEAR")
        self.restIcon:SetTexCoord(0, 1, 0, 1)
        self.restIcon:SetSize(size, size)
        self.restIcon:Show()
        if RestIconOutlineEnabled() then
            self:ShowRestIconOutline(REST_MEDIA .. "rest_moon_outline", size)
        end
    elseif mode == "blizzard" then
        -- Blizzard icon: modern atlas then classic fallback texture
        if self.restIcon.SetAtlas and self.restIcon:SetAtlas("UI-HUD-UnitFrame-PlayerPortrait-Rest") then
            self.restIcon:SetSize(size, size)
            self.restIcon:SetTexCoord(0, 1, 0, 1)
        else
            self.restIcon:SetTexture("Interface\\CharacterFrame\\UI-StateIcon")
            self.restIcon:SetTexCoord(0, 0.5, 0, 0.421875)
            self.restIcon:SetSize(size, size)
        end
        self.restIcon:Show()
    elseif elvuiRestIcons and elvuiRestIcons[mode] then
        self.restIcon:SetTexture(elvuiRestIcons[mode])
        self.restIcon:SetTexCoord(0, 1, 0, 1)
        self.restIcon:SetSize(size, size)
        self.restIcon:Show()
    else
        -- default: built-in monochrome white stacked ZZZ icon
        isMonochromeIcon = true
        self.restIcon:SetTexture(xb.constants.mediaPath .. REST_MEDIA .. "rest_zzz_fill", nil, nil, "TRILINEAR")
        self.restIcon:SetTexCoord(0, 1, 0, 1)
        self.restIcon:SetSize(size, size)
        self.restIcon:Show()
        if RestIconOutlineEnabled() then
            self:ShowRestIconOutline(REST_MEDIA .. "rest_zzz_outline", size)
        end
    end

    if self.restIcon.SetSnapToPixelGrid then
        self.restIcon:SetSnapToPixelGrid(false)
    end
    if self.restIcon.SetTexelSnappingBias then
        self.restIcon:SetTexelSnappingBias(0)
    end

    local r, g, b, a
    if useCustomColor then
        r, g, b = color.r or 1, color.g or 1, color.b or 1
        a = color.a or 1
        if useClassColor then
            r, g, b = xb:GetClassColors()
        end
        self.restIcon:SetVertexColor(r, g, b, a)
        if self.restIcon.SetDesaturated then
            self.restIcon:SetDesaturated(not isMonochromeIcon)
        end
    else
        if isMonochromeIcon then
            r, g, b, a = xb:GetColor('normal')
            self.restIcon:SetVertexColor(r, g, b, a)
        else
            r, g, b, a = 1, 1, 1, 1
            self.restIcon:SetVertexColor(1, 1, 1, 1)
        end
        if self.restIcon.SetDesaturated then
            self.restIcon:SetDesaturated(false)
        end
    end

    self.restIconFrame:SetSize(size, size)

    if self.restIconOutline and self.restIconOutline:IsShown() then
        self.restIconOutline:SetVertexColor(1, 1, 1, a or 1)
    end

    if animate then
        if self:ConfigureRestFlipbook(mode, size, r, g, b, a) then
            self.restIcon:Hide()
            if self.restIconOutline then
                self.restIconOutline:Hide()
            end
        end
    else
        self:SetRestFlipbookShown(false)
    end
end

function ClockModule:ShowRestIconOutline(path, size)
    local outline = self.restIconOutline
    if not outline then
        return
    end
    outline:SetTexture(xb.constants.mediaPath .. path, nil, nil, "TRILINEAR")
    outline:SetTexCoord(0, 1, 0, 1)
    outline:SetSize(size, size)
    if outline.SetDesaturated then
        outline:SetDesaturated(false)
    end
    outline:Show()
end

local function GetServerTimeString(optFormat, calendarTime)
    local hour, minute = GetGameTime()
    if calendarTime then
        local constructedServerTime = time({
            year = calendarTime and calendarTime.year or 1970,
            month = calendarTime and calendarTime.month or 1,
            day = calendarTime and calendarTime.monthDay or 2,
            hour = calendarTime and calendarTime.hour or hour,
            min = calendarTime and calendarTime.min or 0,
            sec = 0
        })
        return date(ClockModule.timeFormats[optFormat], constructedServerTime)
    end
    local constructedServerTime = time({
        year = 1970,
        month = 1,
        day = 2,
        hour = hour,
        min = minute,
        sec = 0
    })
    return date(ClockModule.timeFormats[optFormat], constructedServerTime)
end

local function formatDateAndTime(dateText, timeText)
    if not dateText then
        return timeText
    end
    if not timeText then
        return dateText
    end
    if COMMUNITIES_CALENDAR_EVENT_FORMAT then
        return string.format(COMMUNITIES_CALENDAR_EVENT_FORMAT, dateText, timeText)
    end
    return dateText .. " " .. timeText
end

local function FormatCalendarDateTime(calendarTime)
    if not calendarTime then
        return nil
    end

    local timeFormat = xb.db.profile.modules.clock.timeFormat
    local dateText = xb:FormatLocalizedDate(calendarTime.monthDay, calendarTime.month)
    local timeText = GetServerTimeString(timeFormat, calendarTime)
    return formatDateAndTime(dateText, timeText)
end

local function FormatTimestampDateTime(timestamp)
    if not timestamp then
        return nil
    end

    local timeFormat = xb.db.profile.modules.clock.timeFormat
    local truncated = math.ceil(timestamp / 60) * 60
    local d = date("*t", truncated)
    local dateText = xb:FormatLocalizedDate(d.day, d.month)
    local timeText = date(ClockModule.timeFormats[timeFormat], truncated)
    return formatDateAndTime(dateText, timeText)
end

local function FormatLockoutResetDateTime(resetAt)
    if not resetAt or resetAt <= 0 then
        return nil
    end
    return FormatTimestampDateTime(resetAt)
end

local function formatLockoutLabel(entry)
    local difficultyName = entry.difficultyName
    if difficultyName and difficultyName ~= "" then
        return string.format("%s (%s)", entry.name, difficultyName)
    end
    return entry.name
end

local function getDifficultySortOrder(entry)
    local orderById = {
        [7] = 0,
        [17] = 0,
        [1] = 1,
        [3] = 1,
        [4] = 1,
        [14] = 1,
        [2] = 2,
        [5] = 2,
        [6] = 2,
        [15] = 2,
        [8] = 3,
        [16] = 3,
        [23] = 3,
    }
    local difficultyId = entry.difficultyId
    if difficultyId and orderById[difficultyId] then
        return orderById[difficultyId]
    end

    local difficultyName = entry.difficultyName and string.lower(entry.difficultyName) or ""
    if difficultyName:find("mythic", 1, true) or difficultyName:find("mythique", 1, true) then
        return 3
    end
    if difficultyName:find("heroic", 1, true) or difficultyName:find("héroïque", 1, true)
        or difficultyName:find("heroique", 1, true) then
        return 2
    end
    if difficultyName:find("normal", 1, true) then
        return 1
    end
    if difficultyName:find("looking for raid", 1, true) or difficultyName:find("recherche", 1, true) then
        return 0
    end
    return 99
end

local function sortLockouts(a, b)
    local nameA = a.name or ""
    local nameB = b.name or ""
    if nameA ~= nameB then
        return nameA < nameB
    end

    local orderA = getDifficultySortOrder(a)
    local orderB = getDifficultySortOrder(b)
    if orderA ~= orderB then
        return orderA < orderB
    end

    return formatLockoutLabel(a) < formatLockoutLabel(b)
end

local function formatLockoutDetail(entry)
    local parts = {}
    local opts = xb.db.profile.modules.clock
    if opts.showBossesKilledInLockouts ~= false
        and entry.isRaid and entry.numEncounters and entry.numEncounters > 0 and BOSSES_KILLED then
        parts[#parts + 1] = string.format(BOSSES_KILLED, entry.encounterProgress or 0, entry.numEncounters)
    end
    local resetText = FormatLockoutResetDateTime(entry.resetAt)
    if resetText then
        parts[#parts + 1] = resetText
    end
    return table.concat(parts, " - ")
end

local function collectSavedLockouts()
    local raids = {}
    local dungeons = {}
    if not GetNumSavedInstances or not GetSavedInstanceInfo then
        return raids, dungeons
    end

    for i = 1, GetNumSavedInstances() do
        local name, _, reset, difficultyId, locked, _, _, isRaid, _, difficultyName, numEncounters, encounterProgress =
            GetSavedInstanceInfo(i)
        if locked and name then
            local resetAt
            if reset and reset > 0 and GetServerTime then
                resetAt = math.ceil((GetServerTime() + reset) / 60) * 60
            end
            local entry = {
                name = name,
                isRaid = isRaid,
                difficultyId = difficultyId,
                difficultyName = difficultyName,
                resetAt = resetAt,
                numEncounters = numEncounters,
                encounterProgress = encounterProgress,
            }
            if isRaid then
                raids[#raids + 1] = entry
            else
                dungeons[#dungeons + 1] = entry
            end
        end
    end

    table.sort(raids, sortLockouts)
    table.sort(dungeons, sortLockouts)
    return raids, dungeons
end

function ClockModule:OnLeaveCombat()
    if self.needsResize then
        self.needsResize = false
        self:Refresh()
    end
end

function ClockModule:GetName()
    return TIMEMANAGER_TITLE;
end

function ClockModule:OnInitialize()
    if IsWindowsClient() then
        self.timeFormats = {
            twelveAmPm = '%I:%M %p',
            twelveNoAm = '%I:%M',
            twelveAmNoZero = '%#I:%M %p',
            twelveNoAmNoZero = '%#I:%M',
            twoFour = '%H:%M',
            twoFourNoZero = '%#H:%M'
        }
    else
        self.timeFormats = {
            twelveAmPm = '%I:%M %p',
            twelveNoAm = '%I:%M',
            twelveAmNoZero = '%l:%M %p',
            twelveNoAmNoZero = '%l:%M',
            twoFour = '%R',
            twoFourNoZero = '%k:%M'
        }
    end

    self.exampleTimeFormats = {
        twelveAmPm = '08:00 AM (12 Hour)',
        twelveNoAm = '08:00 (12 Hour)',
        twelveAmNoZero = '8:00 AM (12 Hour)',
        twelveNoAmNoZero = '8:00 (12 Hour)',
        twoFour = '08:00 (24 Hour)',
        twoFourNoZero = '8:00 (24 Hour)'
    }

    self.elapsed = 0

    self.instanceInfoReady = false
    self.cachedLockoutsRaids = {}
    self.cachedLockoutsDungeons = {}

    self.functions = {}
end

function ClockModule:OnEnable()
    if self.clockFrame == nil then
        self.clockFrame = CreateFrame("FRAME", nil, xb:GetFrame('bar'))
        xb:RegisterFrame('clockFrame', self.clockFrame)
    end
    self.clockFrame:Show()
    self.elapsed = 0
    self.needsResize = false
    self:CreateFrames()
    self:CreateClickFunctions()
    self:RegisterFrameEvents()
    self:RegisterEvent("PLAYER_REGEN_ENABLED", "OnLeaveCombat")
    self:RegisterEvent("UPDATE_INSTANCE_INFO", "OnInstanceInfoUpdate")
    self.instanceInfoReady = false
    self.cachedLockoutsRaids = {}
    self.cachedLockoutsDungeons = {}
    if RequestRaidInfo then
        RequestRaidInfo()
    else
        self.instanceInfoReady = true
    end
    self:Refresh()
end

function ClockModule:OnDisable()
    self:UnregisterEvent("PLAYER_REGEN_ENABLED")
    self:UnregisterEvent("UPDATE_INSTANCE_INFO")
    self:UnregisterEvent("PLAYER_UPDATE_RESTING")
    self:UnregisterEvent("PLAYER_ENTERING_WORLD")
    self:SetRestFlipbookShown(false)

    if self.clockFrame then
        self.clockFrame:SetScript("OnUpdate", nil)
        self.clockFrame:Hide()
    end
end

function ClockModule:EnsureFrames()
    if self.framesInitialized then return end
    if self.clockFrame == nil then
        self.clockFrame = CreateFrame("FRAME", nil, xb:GetFrame('bar'))
        xb:RegisterFrame('clockFrame', self.clockFrame)
    end
    self.clockFrame:Show()
    self:CreateFrames()
    self:RegisterFrameEvents()
    self.framesInitialized = true
end

function ClockModule:Refresh()
    local db = xb.db.profile

    if not xb:IsFreePlacementEnabled() and db.modules.clock.enabled ~= true then
        db.modules.clock.enabled = true
    end

    if not db.modules.clock.enabled then
        self:Disable()
        return
    end

    self:EnsureFrames()
    if self.clockFrame == nil then
        return;
    end

    self.clockText:SetFont(xb:GetFont(xb.db.profile.modules.clock.fontSize))
    local dateString
    if xb.db.profile.modules.clock.serverTime then
        dateString = GetServerTimeString(xb.db.profile.modules.clock.timeFormat)
    else
        local clockTime = time()
        dateString = date(ClockModule.timeFormats[xb.db.profile.modules.clock.timeFormat], clockTime)
    end
    self.clockText:SetText(dateString)
    self:SetClockColor()
    self:ApplyRestIconTexture()
    self:UpdateResting()

    if InCombatLockdown() then
        self.needsResize = true
        return
    end

    local clockTextWidth = SnapToEvenPixel(self.clockText:GetStringWidth())
    local clockTextHeight = floor((self.clockText:GetStringHeight() or 0) + 0.5)
    if clockTextHeight < 1 then
        clockTextHeight = 1
    end

    self.clockFrame:SetSize(clockTextWidth, clockTextHeight)
    self.clockFrame:ClearAllPoints()
    self.clockFrame:SetPoint('CENTER')

    self.clockTextFrame:SetSize(clockTextWidth, clockTextHeight)
    self.clockTextFrame:ClearAllPoints()
    self.clockTextFrame:SetPoint('CENTER')

    self.clockText:ClearAllPoints()
    self.clockText:SetPoint('CENTER')

    if self.restIconFrame then
        self.restIconFrame:SetFrameStrata(self.clockFrame:GetFrameStrata())
        self.restIconFrame:SetFrameLevel((self.clockTextFrame:GetFrameLevel() or self.clockFrame:GetFrameLevel()) + 20)
        self.restIconFrame:ClearAllPoints()
        local pos = xb.db.profile.modules.clock.restIconPosition or 'TOPRIGHT'
        local xOff = xb.db.profile.modules.clock.restIconXOffset or 0
        local yOff = xb.db.profile.modules.clock.restIconYOffset or 0
        self.restIconFrame:SetPoint(pos, self.clockFrame, pos, xOff, yOff)
        if self.restFlipbook then
            self.restFlipbook:SetFrameLevel(self.restIconFrame:GetFrameLevel() + 2)
        end
    end

    self.eventText:SetFont(xb:GetFont(xb.db.profile.text.smallFontSize))
    self.eventText:ClearAllPoints()
    self.eventText:SetPoint('CENTER', self.clockText, xb.miniTextPosition)
    if xb.db.profile.modules.clock.hideEventText then
        self.eventText:Hide()
    else
        self.eventText:Show()
    end

    xb:ApplyModuleFreePlacement('clock', self.clockFrame)
end

function ClockModule:CreateFrames()
    self.clockTextFrame = self.clockTextFrame or CreateFrame("BUTTON", nil, self.clockFrame)
    self.clockText = self.clockText or self.clockTextFrame:CreateFontString(nil, "OVERLAY")
    self.eventText = self.eventText or self.clockTextFrame:CreateFontString(nil, "OVERLAY")
    self.restIconFrame = self.restIconFrame or CreateFrame("Frame", nil, self.clockFrame)
    if not self.restIcon then
        self.restIconOutline = self.restIconFrame:CreateTexture(nil, "OVERLAY")
        self.restIconOutline:SetDrawLayer("OVERLAY", 6)
        self.restIconOutline:ClearAllPoints()
        self.restIconOutline:SetPoint("CENTER")
        self.restIconOutline:Hide()
        UnsnapTexture(self.restIconOutline)

        self.restIcon = self.restIconFrame:CreateTexture(nil, "OVERLAY")
        self.restIcon:SetDrawLayer("OVERLAY", 7)
        self.restIcon:ClearAllPoints()
        self.restIcon:SetPoint("CENTER")
    end
    self:ApplyRestIconTexture()
end

function ClockModule:RegisterFrameEvents()

    self.clockTextFrame:EnableMouse(true)
    self.clockTextFrame:RegisterForClicks("AnyUp")

    self.clockFrame:SetScript("OnUpdate", function(_, elapsed)
        ClockModule.elapsed = ClockModule.elapsed + elapsed
        if ClockModule.elapsed >= 1 then
            local dateString
            if xb.db.profile.modules.clock.serverTime then
                dateString = GetServerTimeString(xb.db.profile.modules.clock.timeFormat)
            else
                local clockTime = time()
                dateString = date(ClockModule.timeFormats[xb.db.profile.modules.clock.timeFormat], clockTime)
            end
            ClockModule.clockText:SetText(dateString)

            if not xb.db.profile.modules.clock.hideEventText and C_Calendar and C_Calendar.GetNumPendingInvites then
                local eventInvites = C_Calendar.GetNumPendingInvites()
                if eventInvites > 0 then
                    ClockModule.eventText:SetText(string.format("%s  (|cffffff00%i|r)", L["NEW_EVENT"], eventInvites))
                end
            end

            ClockModule:Refresh()
            ClockModule.elapsed = 0
        end
    end)

    self.clockTextFrame:SetScript('OnEnter', function()
        ClockModule:SetClockColor()
        ClockModule:ShowTooltip()
    end)

    self.clockTextFrame:SetScript('OnLeave', function()
        if InCombatLockdown() then
            return
        end
        ClockModule:SetClockColor()
        GameTooltip:Hide()
    end)

    self.clockTextFrame:SetScript('OnClick', function(_, button)
        if InCombatLockdown() then
            return
        end
        if button == 'LeftButton' then
            if ToggleCalendar and type(ToggleCalendar) == "function" then
                ToggleCalendar()
            end
        elseif button == 'RightButton' then
            if WOW_PROJECT_ID == WOW_PROJECT_MAINLINE then
                ToggleTimeManager()
            else
                ToggleFrame(_G.TimeManagerFrame)
            end
        end
    end)

    self:RegisterEvent("PLAYER_UPDATE_RESTING", "OnRestingUpdate")
    self:RegisterEvent("PLAYER_ENTERING_WORLD", "OnRestingUpdate")
end

function ClockModule:SetClockColor()
    if self.clockTextFrame:IsMouseOver() then
        self.clockText:SetTextColor(unpack(xb:HoverColors()))
    else
        self.clockText:SetTextColor(xb:GetColor('normal'))
    end
end

function ClockModule:RefreshLockoutCache()
    self.cachedLockoutsRaids, self.cachedLockoutsDungeons = collectSavedLockouts()
end

function ClockModule:BuildLockoutTooltip(r, g, b)
    local opts = xb.db.profile.modules.clock
    if not opts.showLockoutsInTooltip then
        return
    end

    if not self.instanceInfoReady then
        return
    end

    local raids = self.cachedLockoutsRaids or {}
    local dungeons = self.cachedLockoutsDungeons or {}
    local hasRaids = #raids > 0
    local hasDungeons = #dungeons > 0

    if not hasRaids and not hasDungeons then
        return
    end

    local sections = {}
    if hasRaids then
        sections[#sections + 1] = { RAIDS, raids }
    end
    if hasDungeons then
        sections[#sections + 1] = { DUNGEONS, dungeons }
    end

    GameTooltip:AddLine(L["CLOCK_LOCKOUTS_HEADER"])

    for i, section in ipairs(sections) do
        GameTooltip:AddLine("-- " .. section[1] .. " --", 1, 0.502, 0)
        for _, entry in ipairs(section[2]) do
            GameTooltip:AddDoubleLine(formatLockoutLabel(entry), formatLockoutDetail(entry), r, g, b, 1, 1, 1)
        end
        if i < #sections then
            GameTooltip:AddLine(" ")
        end
    end

    GameTooltip:AddLine(" ")
end

function ClockModule:ShowTooltip()
    if not xb:ShouldShowTooltip() then
        GameTooltip:Hide()
        return
    end

    GameTooltip:SetOwner(self.clockTextFrame, 'ANCHOR_' .. xb.miniTextPosition, 0, 3)
    GameTooltip:ClearLines()
    local r, g, b, _ = unpack(xb:HoverColors())
    GameTooltip:AddLine("|cFFFFFFFF[|r" .. TIMEMANAGER_TITLE .. "|cFFFFFFFF]|r", r, g, b)
    GameTooltip:AddLine(" ")

    local clockTime
    if xb.db.profile.modules.clock.serverTime then
        clockTime = time()
    else
        clockTime = GetServerTime()
    end

    local realmTime = GetServerTimeString(xb.db.profile.modules.clock.timeFormat)

    GameTooltip:AddDoubleLine(L["LOCAL_TIME"],
        date(self.timeFormats[xb.db.profile.modules.clock.timeFormat], clockTime), r, g, b, 1, 1, 1)
    GameTooltip:AddDoubleLine(L["REALM_TIME"], realmTime, r, g, b, 1, 1, 1)
    GameTooltip:AddLine(" ")

    local today = GetCurrentCalendarTime()
    local day = today.monthDay
    local numDayEvents = GetNumDayEvents(0, day)
    if numDayEvents > 0 then
        GameTooltip:AddLine(EVENTS_LABEL)

        for i = 1, numDayEvents do
            local event = GetHolidayInfo(0, day, i)
            if event then
                local startText = FormatCalendarDateTime(event.startTime)
                local endText = FormatCalendarDateTime(event.endTime)

                if startText and endText then
                    GameTooltip:AddDoubleLine(event.name, startText .. " - " .. endText, r, g, b, 1, 1, 1)
                elseif startText then
                    GameTooltip:AddDoubleLine(event.name, startText, r, g, b, 1, 1, 1)
                else
                    GameTooltip:AddDoubleLine(event.name, "", r, g, b, 1, 1, 1)
                end
            end
        end

        GameTooltip:AddLine(" ")
    end

    if not self.instanceInfoReady and RequestRaidInfo then
        RequestRaidInfo()
    end

    self:BuildLockoutTooltip(r, g, b)

    if ToggleCalendar and type(ToggleCalendar) == "function" then
        GameTooltip:AddDoubleLine('<' .. L["LEFT_CLICK"] .. '>', L["OPEN_CALENDAR"], r, g, b, 1, 1, 1)
    end
    GameTooltip:AddDoubleLine('<' .. L["RIGHT_CLICK"] .. '>', L["OPEN_CLOCK"], r, g, b, 1, 1, 1)
    GameTooltip:Show()
end

function ClockModule:OnInstanceInfoUpdate()
    self.instanceInfoReady = true
    self:RefreshLockoutCache()
    if self.clockTextFrame and GameTooltip:IsOwned(self.clockTextFrame) then
        self:ShowTooltip()
    end
end

function ClockModule:UpdateResting()
    if not self.restIcon or not self.restIconFrame then return end
    if not xb.db.profile.modules.clock.showRestIcon then
        self:SetRestFlipbookShown(false)
        self.restIconFrame:Hide()
        return
    end

    if xb.db.profile.modules.clock.hideRestIconMaxLevel then
        local playerLevel = UnitLevel and UnitLevel("player") or 0
        local maxLevel = nil
        if GetMaxLevelForPlayerExpansion then
            maxLevel = GetMaxLevelForPlayerExpansion()
        elseif GetMaxPlayerLevel then
            maxLevel = GetMaxPlayerLevel()
        end
        if maxLevel and playerLevel >= maxLevel then
            self:SetRestFlipbookShown(false)
            self.restIconFrame:Hide()
            return
        end
    end

    if IsResting and IsResting() then
        self.restIconFrame:Show()
        self:SetRestFlipbookShown(self:ShouldAnimateRestIcon())
    else
        self:SetRestFlipbookShown(false)
        self.restIconFrame:Hide()
    end
end

function ClockModule:OnRestingUpdate()
    self:UpdateResting()
end

function ClockModule:RefreshTooltipIfShown()
    if self.clockTextFrame and GameTooltip:IsOwned(self.clockTextFrame) then
        self:ShowTooltip()
    end
end

function ClockModule:UnregisterFrameEvents()
end

function ClockModule:CreateClickFunctions()
end

function ClockModule:GetDefaultOptions()
    return 'clock', {
        enabled = true,
        timeFormat = 'twelveAmPm',
        fontSize = 20,
        serverTime = false,
        hideEventText = false,
        showLockoutsInTooltip = true,
        showBossesKilledInLockouts = true,
        showRestIcon = true,
        restIconTextureMode = "default",
        restIconAnimate = true,
        restIconCustomTexture = nil,
        hideRestIconMaxLevel = false,
        restIconSize = 20,
        restIconXOffset = DEFAULT_REST_ICON_X_OFFSET,
        restIconYOffset = DEFAULT_REST_ICON_Y_OFFSET,
        restIconPosition = "TOPRIGHT",
        restIconOutline = true,
        restIconUseCustomColor = false,
        restIconUseClassColor = false,
        restIconColor = { r = 1, g = 1, b = 1, a = 1 }
    }
end

function ClockModule:GetConfig()
    return {
        name = self:GetName(),
        type = "group",
        args = {
            enable = {
                name = ENABLE,
                order = 0,
                type = "toggle",
                get = function()
                    return xb.db.profile.modules.clock.enabled
                end,
                set = function(_, val)
                    xb.db.profile.modules.clock.enabled = val
                    if val then
                        self:Enable()
                    else
                        self:Disable()
                    end
                end,
                width = "full",
                disabled = function()
                    return not xb:IsFreePlacementEnabled()
                end,
            },
            useServerTime = {
                name = L["USE_SERVER_TIME"],
                order = 1,
                type = "toggle",
                get = function()
                    return xb.db.profile.modules.clock.serverTime;
                end,
                set = function(_, val)
                    xb.db.profile.modules.clock.serverTime = val;
                end
            },
            hideEventText = {
                name = L["HIDE_EVENT_TEXT"],
                order = 2,
                type = "toggle",
                get = function()
                    return xb.db.profile.modules.clock.hideEventText;
                end,
                set = function(_, val)
                    xb.db.profile.modules.clock.hideEventText = val;
                end
            },
            timeFormat = {
                name = L["TIME_FORMAT"],
                order = 3,
                type = "select",
                values = { -- TODO: WTF is with this not accepting a variable?
                    twelveAmPm = '08:00 AM (12 Hour)',
                    twelveNoAm = '08:00 (12 Hour)',
                    twelveAmNoZero = '8:00 AM (12 Hour)',
                    twelveNoAmNoZero = '8:00 (12 Hour)',
                    twoFour = '08:00 (24 Hour)',
                    twoFourNoZero = '8:00 (24 Hour)'
                },
                style = "dropdown",
                get = function()
                    return xb.db.profile.modules.clock.timeFormat;
                end,
                set = function(_, val)
                    xb.db.profile.modules.clock.timeFormat = val;
                    self:Refresh();
                    self:RefreshTooltipIfShown();
                end
            },
            fontSize = {
                name = FONT_SIZE,
                type = 'range',
                order = 4,
                min = 10,
                max = 40,
                step = 1,
                get = function()
                    return xb.db.profile.modules.clock.fontSize;
                end,
                set = function(_, val)
                    xb.db.profile.modules.clock.fontSize = val;
                    self:Refresh();
                end
            },
            lockoutRow = XIVBar.ColumnRow(4.5, {
                name = L["CLOCK_SHOW_LOCKOUTS"],
                order = 4.5,
                type = "toggle",
                get = function()
                    return xb.db.profile.modules.clock.showLockoutsInTooltip;
                end,
                set = function(_, val)
                    xb.db.profile.modules.clock.showLockoutsInTooltip = val;
                end
            },
            {
                name = L["CLOCK_SHOW_BOSSES_KILLED"],
                order = 4.7,
                type = "toggle",
                get = function()
                    return xb.db.profile.modules.clock.showBossesKilledInLockouts ~= false;
                end,
                set = function(_, val)
                    xb.db.profile.modules.clock.showBossesKilledInLockouts = val;
                    self:RefreshTooltipIfShown();
                end,
                hidden = function()
                    return not xb.db.profile.modules.clock.showLockoutsInTooltip;
                end,
            }),
            restIconHeader = {
                name = L["REST_ICON"],
                order = 5,
                type = "header"
            },
            showRestIcon = {
                name = L["SHOW_REST_ICON"],
                order = 6,
                type = "toggle",
                get = function()
                    return xb.db.profile.modules.clock.showRestIcon;
                end,
                set = function(_, val)
                    xb.db.profile.modules.clock.showRestIcon = val;
                    self:UpdateResting();
                    self:Refresh();
                end,
            },
            hideRestIconMaxLevel = {
                name = L["HIDE_REST_ICON_MAX_LEVEL"],
                order = 7,
                type = "toggle",
                disabled = RestIconOptionsDisabled,
                get = function()
                    return xb.db.profile.modules.clock.hideRestIconMaxLevel;
                end,
                set = function(_, val)
                    xb.db.profile.modules.clock.hideRestIconMaxLevel = val;
                    self:UpdateResting();
                    self:Refresh();
                end,
            },
            restIconSize = {
                name = L["TEXTURE_SIZE"],
                order = 8,
                type = 'range',
                disabled = RestIconOptionsDisabled,
                min = 10,
                max = 64,
                step = 1,
                get = function()
                    return xb.db.profile.modules.clock.restIconSize;
                end,
                set = function(_, val)
                    xb.db.profile.modules.clock.restIconSize = val;
                    self:ApplyRestIconTexture();
                    self:Refresh();
                end,
            },
            restIconPosition = {
                name = L["POSITION"],
                order = 9,
                type = "select",
                disabled = RestIconOptionsDisabled,
                values = {
                    TOPLEFT = "TOPLEFT", TOP = "TOP", TOPRIGHT = "TOPRIGHT",
                    LEFT = "LEFT", CENTER = "CENTER", RIGHT = "RIGHT",
                    BOTTOMLEFT = "BOTTOMLEFT", BOTTOM = "BOTTOM", BOTTOMRIGHT = "BOTTOMRIGHT"
                },
                get = function()
                    return xb.db.profile.modules.clock.restIconPosition;
                end,
                set = function(_, val)
                    xb.db.profile.modules.clock.restIconPosition = val;
                    self:Refresh();
                end,
            },
            restIconXOffset = {
                name = L["X_OFFSET"],
                order = 10,
                type = 'range',
                disabled = RestIconOptionsDisabled,
                min = -100,
                max = 100,
                step = 1,
                get = function()
                    return xb.db.profile.modules.clock.restIconXOffset;
                end,
                set = function(_, val)
                    xb.db.profile.modules.clock.restIconXOffset = val;
                    self:Refresh();
                end,
                width = "double"
            },
            restIconYOffset = {
                name = L["Y_OFFSET"],
                order = 11,
                type = 'range',
                disabled = RestIconOptionsDisabled,
                min = -100,
                max = 100,
                step = 1,
                get = function()
                    return xb.db.profile.modules.clock.restIconYOffset;
                end,
                set = function(_, val)
                    xb.db.profile.modules.clock.restIconYOffset = val;
                    self:Refresh();
                end,
                width = "double"
            },
            resetRestIconOffsets = {
                name = L["RESET_DEFAULT_OFFSETS"],
                order = 11.5,
                type = "execute",
                disabled = function()
                    return RestIconOptionsDisabled()
                        or (xb.db.profile.modules.clock.restIconXOffset == DEFAULT_REST_ICON_X_OFFSET
                            and xb.db.profile.modules.clock.restIconYOffset == DEFAULT_REST_ICON_Y_OFFSET)
                end,
                func = function()
                    xb.db.profile.modules.clock.restIconXOffset = DEFAULT_REST_ICON_X_OFFSET
                    xb.db.profile.modules.clock.restIconYOffset = DEFAULT_REST_ICON_Y_OFFSET
                    self:Refresh()
                end,
            },
            restIconUseCustomColor = {
                name = L["CUSTOM_TEXTURE_COLOR"],
                order = 12,
                type = "toggle",
                disabled = RestIconOptionsDisabled,
                get = function()
                    return xb.db.profile.modules.clock.restIconUseCustomColor;
                end,
                set = function(_, val)
                    xb.db.profile.modules.clock.restIconUseCustomColor = val;
                    self:ApplyRestIconTexture();
                    self:Refresh();
                end,
                width = "full"
            },
            restIconUseClassColor = {
                name = L["USE_CLASS_COLORS"],
                order = 13,
                type = "toggle",
                disabled = RestIconOptionsDisabled,
                get = function()
                    return xb.db.profile.modules.clock.restIconUseClassColor;
                end,
                set = function(_, val)
                    xb.db.profile.modules.clock.restIconUseClassColor = val;
                    self:ApplyRestIconTexture();
                    self:Refresh();
                end,
                hidden = function()
                    return not xb.db.profile.modules.clock.restIconUseCustomColor
                end,
            },
            restIconColor = {
                name = L["COLOR"],
                order = 14,
                type = "color",
                disabled = RestIconOptionsDisabled,
                hasAlpha = true,
                get = function()
                    local c = xb.db.profile.modules.clock.restIconColor
                    if xb.db.profile.modules.clock.restIconUseClassColor then
                        local r, g, b = xb:GetClassColors()
                        return r, g, b, c.a
                    end
                    return c.r, c.g, c.b, c.a
                end,
                set = function(_, r, g, b, a)
                    local current = xb.db.profile.modules.clock.restIconColor or { r = 1, g = 1, b = 1, a = 1 }
                    if xb.db.profile.modules.clock.restIconUseClassColor then
                        xb.db.profile.modules.clock.restIconColor = { r = current.r, g = current.g, b = current.b, a = a }
                    else
                        xb.db.profile.modules.clock.restIconColor = { r = r, g = g, b = b, a = a }
                    end
                    self:ApplyRestIconTexture();
                    self:Refresh();
                end,
                hidden = function()
                    return not xb.db.profile.modules.clock.restIconUseCustomColor
                end,
            },
            restIconTextureMode = {
                name = L["TEXTURE"],
                order = 15,
                type = "select",
                disabled = RestIconOptionsDisabled,
                values = function()
                    local custom = xb.db.profile.modules.clock.restIconCustomTexture
                    local customLabel = L["CUSTOM"]
                    if custom and custom:match("%S") then
                        customLabel = string.format("|T%s:%d:%d:0:0|t %s",
                            custom, PREVIEW_ICON_SIZE, PREVIEW_ICON_SIZE, L["CUSTOM"])
                    end
                    local values = {
                        default = FormatMonochromeRestPreview(
                            xb.constants.mediaPath .. REST_MEDIA .. "rest_zzz_fill",
                            RestIconOutlineEnabled() and (xb.constants.mediaPath .. REST_MEDIA .. "rest_zzz_outline") or nil,
                            L["DEFAULT"]),
                        crescent = FormatMonochromeRestPreview(
                            xb.constants.mediaPath .. REST_MEDIA .. "rest_moon_fill",
                            RestIconOutlineEnabled() and (xb.constants.mediaPath .. REST_MEDIA .. "rest_moon_outline") or nil,
                            L["CRESCENT_ICON"]),
                        blizzard = string.format("%s %s", GetBlizzardRestIconMarkup(), L["BLIZZARD_ICON"]),
                        custom = customLabel
                    }
                    local elvui = _G.ElvUI and _G.ElvUI[1]
                    local icons = elvui and elvui.Media and elvui.Media.RestIcons
                    if icons then
                        for key, tex in pairs(icons) do
                            if tex and elvui and elvui.TextureString then
                                values[key] = elvui:TextureString(tex,
                                    string.format(':%d:%d', PREVIEW_ICON_SIZE, PREVIEW_ICON_SIZE))
                            else
                                values[key] = tex or key
                            end
                        end
                    end
                    return values
                end,
                sorting = function()
                    local sorting = { "default", "crescent", "blizzard", "custom" }
                    local elvui = _G.ElvUI and _G.ElvUI[1]
                    local icons = elvui and elvui.Media and elvui.Media.RestIcons
                    if icons then
                        for key in pairs(icons) do
                            if key ~= "default" and key ~= "crescent" and key ~= "blizzard" and key ~= "custom" then
                                sorting[#sorting + 1] = key
                            end
                        end
                    end
                    return sorting
                end,
                get = function()
                    return xb.db.profile.modules.clock.restIconTextureMode;
                end,
                set = function(_, val)
                    xb.db.profile.modules.clock.restIconTextureMode = val;
                    self:ApplyRestIconTexture();
                    self:UpdateResting();
                    self:Refresh();
                end
            },
            restIconAnimate = {
                name = L["ANIMATE_REST_ICON"],
                order = 15.5,
                type = "toggle",
                disabled = RestIconOptionsDisabled,
                get = function()
                    return xb.db.profile.modules.clock.restIconAnimate ~= false;
                end,
                set = function(_, val)
                    xb.db.profile.modules.clock.restIconAnimate = val;
                    self:ApplyRestIconTexture();
                    self:UpdateResting();
                    self:Refresh();
                end,
                hidden = function()
                    local mode = xb.db.profile.modules.clock.restIconTextureMode or "default"
                    return mode ~= "default" and mode ~= "crescent"
                end,
            },
            restIconOutline = {
                name = L["REST_ICON_OUTLINE"],
                order = 16,
                type = "toggle",
                disabled = RestIconOptionsDisabled,
                get = function()
                    return xb.db.profile.modules.clock.restIconOutline ~= false
                end,
                set = function(_, val)
                    xb.db.profile.modules.clock.restIconOutline = val
                    self:ApplyRestIconTexture()
                    self:UpdateResting()
                    self:Refresh()
                end,
                hidden = function()
                    local mode = xb.db.profile.modules.clock.restIconTextureMode or "default"
                    return mode ~= "default" and mode ~= "crescent"
                end,
            },
            restIconCustomTexture = {
                name = L["CUSTOM_TEXTURE"],
                order = 17,
                type = "input",
                disabled = RestIconOptionsDisabled,
                get = function()
                    return xb.db.profile.modules.clock.restIconCustomTexture;
                end,
                set = function(_, val)
                    local trimmed = (val and val:match("%S")) and val or nil
                    xb.db.profile.modules.clock.restIconCustomTexture = trimmed;
                    self:ApplyRestIconTexture();
                    self:Refresh();
                end,
                hidden = function()
                    return xb.db.profile.modules.clock.restIconTextureMode ~= "custom";
                end
            },
        }
    }
end
