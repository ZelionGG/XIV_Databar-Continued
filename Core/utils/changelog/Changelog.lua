---@class XIVBar
local XIVBar = select(2, ...);
local L = XIVBar.L
local gsub = string.gsub

-- 2.1.11 was a hotfix of 2.1.1, released the same day as 2.1.2.
-- Later versions are major.minor.patch, and each segment is a full integer.
local LEGACY_HOTFIX = {
    ["2.1.11"] = true,
}

local function versionToSortKey(versionString, releaseDate)
    local year, month, day = (releaseDate or ""):match("^(%d+)/(%d+)/(%d+)$")
    local dateKey = (tonumber(year) or 0) * 10000
        + (tonumber(month) or 0) * 100
        + (tonumber(day) or 0)
    local major, minor, patch = (versionString or ""):match("^(%d+)%.(%d+)%.?(%d*)$")
    major = tonumber(major) or 0
    minor = tonumber(minor) or 0
    patch = tonumber(patch) or 0
    local hotfix = 0
    if LEGACY_HOTFIX[versionString] then
        hotfix = patch % 10
        patch = math.floor(patch / 10)
    end
    return dateKey * 10000000
        + major * 1000000
        + minor * 1000
        + patch * 10
        + hotfix
end

function XIVBar:GenerateChangelog()
    self.changelogOptions = {
        type = "group",
        childGroups = "select",
        name = L["CHANGELOG"],
        args = {}
    }

    if not self.Changelog or type(self.Changelog) ~= "table" then return end

    local function orange(string)
        if type(string) ~= "string" then string = tostring(string) end
        string = self:CreateColorString(string, {r = 0.859, g = 0.388, b = 0.203})
        return string
    end

    local function lightblue(string)
        if type(string) ~= "string" then string = tostring(string) end
        string = self:CreateColorString(string, {r = 0.4, g = 0.6, b = 1.0})
        return string
    end

    local function renderChangelogLine(line, color)
        line = gsub(line, "%[[^%[]+%]", color)
        return line
    end

    for _, data in pairs(self.Changelog) do
        if type(data) == "table" and data.version_string and data.release_date then
            local versionString = data.version_string
            local dateString = self:FormatLocalizedDateString(data.release_date)
            local sortKey = versionToSortKey(versionString, data.release_date)

            self.changelogOptions.args[versionString] = {
                order = -sortKey,
                name = versionString,
                type = "group",
                args = {
                    version = {
                        order = 2,
                        type = "description",
                        name = GAME_VERSION_LABEL .. " " .. orange(versionString) ..
                            " - |cffbbbbbb" .. dateString .. "|r",
                        fontSize = "large"
                    }
                }
            }

            local page = self.changelogOptions.args[versionString].args

            local header
            if data.header then
                local headerLocalized = data.header[GetLocale()]
                if headerLocalized ~= nil and (headerLocalized.title ~= nil or headerLocalized.text ~= nil) then
                    header = headerLocalized
                else
                    header = data.header["enUS"]
                end
            end

            if header and (header.title ~= nil or header.text ~= nil) then
                if header.title ~= nil and header.title ~= "" then
                    page.headerHeader = {
                        order = 2.5,
                        type = "header",
                        name = lightblue(header.title)
                    }
                end

                if header.text ~= nil and header.text ~= "" then
                    page.headerText = {
                        order = 2.6,
                        type = "description",
                        name = function()
                            return renderChangelogLine(header.text, lightblue) .. "\n"
                        end,
                        fontSize = "medium"
                    }
                end
            end

            -- Checking localized "Important" category
            local important_localized = {}
            if data.important and data.important[GetLocale()] ~= nil and next(data.important[GetLocale()]) ~= nil then
                important_localized = data.important[GetLocale()]
            elseif data.important then
                important_localized = data.important["enUS"]
            end

            local important = data.important and important_localized
            if important and #important > 0 then
                page.importantHeader = {
                    order = 3,
                    type = "header",
                    name = orange(L["IMPORTANT"])
                }
                page.important = {
                    order = 4,
                    type = "description",
                    name = function()
                        local text = ""
                        for index, line in ipairs(important) do
                            text = text .. index .. ". " ..
                                       renderChangelogLine(line, orange) .. "\n"
                        end
                        return text .. "\n"
                    end,
                    fontSize = "medium"
                }
            end

            -- Checking localized "Bugfix" category
            local bugfix_localized = {}
            if data.bugfix and data.bugfix[GetLocale()] ~= nil and next(data.bugfix[GetLocale()]) ~= nil then
                bugfix_localized = data.bugfix[GetLocale()]
            elseif data.bugfix then
                bugfix_localized = data.bugfix["enUS"]
            end

            local bugfix = data.bugfix and bugfix_localized
            if bugfix and #bugfix > 0 then
                page.bugfixHeader = {
                    order = 9,
                    type = "header",
                    name = orange(L["BUGFIX"]) or orange("Bugfix")
                }
                page.bugfix = {
                    order = 10,
                    type = "description",
                    name = function()
                        local text = ""
                        for index, line in ipairs(bugfix) do
                            text = text .. index .. ". " ..
                                       renderChangelogLine(line, orange) .. "\n"
                        end
                        return text .. "\n"
                    end,
                    fontSize = "medium"
                }
            end

            -- Checking localized "New" category
            local new_localized = {}
            if data.new and data.new[GetLocale()] ~= nil and next(data.new[GetLocale()]) ~= nil then
                new_localized = data.new[GetLocale()]
            elseif data.new then
                new_localized = data.new["enUS"]
            end

            local new = data.new and new_localized
            if new and #new > 0 then
                page.newHeader = {
                    order = 5,
                    type = "header",
                    name = orange(L["NEW"])
                }
                page.new = {
                    order = 6,
                    type = "description",
                    name = function()
                        local text = ""
                        for index, line in ipairs(new) do
                            text = text .. index .. ". " ..
                                       renderChangelogLine(line, orange) .. "\n"
                        end
                        return text .. "\n"
                    end,
                    fontSize = "medium"
                }
            end

            -- Checking localized "Improvment" category
            local improvment_localized = {}
            if data.improvment and data.improvment[GetLocale()] ~= nil and next(data.improvment[GetLocale()]) ~= nil then
                improvment_localized = data.improvment[GetLocale()]
            elseif data.improvment then
                improvment_localized = data.improvment["enUS"]
            end

            local improvment = data.improvment and improvment_localized
            if improvment and #improvment > 0 then
                page.improvmentHeader = {
                    order = 7,
                    type = "header",
                    name = orange(L["IMPROVEMENT"])
                }
                page.improvment = {
                    order = 8,
                    type = "description",
                    name = function()
                        local text = ""
                        for index, line in ipairs(improvment) do
                            text = text .. index .. ". " ..
                                       renderChangelogLine(line, orange) .. "\n"
                        end
                        return text .. "\n"
                    end,
                    fontSize = "medium"
                }
            end
        end
    end
end
