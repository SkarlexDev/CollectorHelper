local CollectorHelper = LibStub("AceAddon-3.0"):GetAddon("CollectorHelper")
local SKLib = assert(_G.SKLib, "CollectorHelper requires SKLib")
local COLORS = CollectorHelper.DASHBOARD_COLORS
local TOGGLE_WIDTH = 38
local TOGGLE_RIGHT_INSET = 24
local DESCRIPTION_WIDTH_OFFSET = 16 + TOGGLE_WIDTH + TOGGLE_RIGHT_INSET + 16

function CollectorHelper:InitDashboardPreferences(page, context)
    self:CreateDashboardLabel(page, "Your collection, your rules", "GameFontNormalLarge",
        { "TOPLEFT", page, "TOPLEFT", 0, -4 }, COLORS.text)
    self:CreateDashboardLabel(page,
        "Settings save automatically. These options change how collection data is shown and used.",
        "GameFontHighlight", { "TOPLEFT", page, "TOPLEFT", 0, -30 }, COLORS.muted)

    local switches = {
        {
            key = "hideMerchantOwned",
            label = "Hide collected items",
            description = "In merchant lists, already-owned collectibles have their icon, name, and price hidden (supported merchant layouts may hide the whole row). Turn this off to browse owned items too; it does not change saved collection data.",
            onChanged = function()
                if MerchantFrame and MerchantFrame:IsShown() then
                    self:UpdateShop()
                end
            end,
        },
        {
            key = "softCollect",
            label = "Soft collection",
            description = "For transmog, counts an appearance as collected when any source for that appearance is known, instead of requiring this exact item variant. This changes merchant ownership checks only; it does not unlock appearances or change recipe and housing tracking.",
            onChanged = function()
                if MerchantFrame and MerchantFrame:IsShown() then
                    self:UpdateShop()
                end
            end,
        },
        {
            key = "showCostFrame",
            label = "Merchant cost panel",
            description = "Shows CollectorHelper's themed panel beside the merchant: remaining costs, recipe sync, housing controls, and merchant actions. It appears only while a merchant is open; when collapsed, a small CH tab beside the merchant tabs reopens it.",
            onChanged = function(enabled)
                if self.merchantFrameCost then
                    self:SetMerchantPanelShown(enabled)
                end
            end,
        },
        {
            key = "showMinimapButton",
            label = "Minimap button",
            description = "Shows the CollectorHelper launcher near your minimap. Left-click opens the dashboard, right-click opens Preferences, and you can drag the icon to reposition it.",
            onChanged = function()
                self:UpdateMinimapButtonVisibility()
            end,
        },
    }

    local refreshers = {}
    local rows = {}
    local descriptions = {}
    for index, setting in ipairs(switches) do
        local settingKey = setting.key
        local title = setting.label
        local descriptionText = setting.description
        local onChanged = setting.onChanged
        local row = self:CreateDashboardBackdrop(page, nil, context.contentWidth, 92,
            { "TOPLEFT", page, "TOPLEFT", 0, -72 - (index - 1) * 100 }, COLORS.panel)
        rows[#rows + 1] = row
        self:CreateDashboardLabel(row, title, "GameFontNormal",
            { "TOPLEFT", row, "TOPLEFT", 16, -14 }, COLORS.text)
        local description = self:CreateDashboardLabel(row, descriptionText, "GameFontHighlightSmall",
            { "TOPLEFT", row, "TOPLEFT", 16, -36 }, COLORS.muted)
        description:SetWidth(math.max(context.contentWidth - DESCRIPTION_WIDTH_OFFSET, 1))
        description:SetJustifyH("LEFT")
        description:SetWordWrap(true)
        descriptions[#descriptions + 1] = description

        local toggleRow, refreshToggle = SKLib.UI:ToggleBuilder({
            parent = row,
            width = TOGGLE_WIDTH,
            height = 20,
            point = { "RIGHT", row, "RIGHT", -TOGGLE_RIGHT_INSET, 0 },
            switchWidth = TOGGLE_WIDTH,
            switchRightInset = 0,
            label = "",
            labelRightPadding = 0,
            getValue = function() return settings[settingKey] == true end,
            onValueChanged = function(enabled)
                settings[settingKey] = enabled
                self.db.settings = settings
                onChanged(enabled)
            end,
            switchOnColor = COLORS.accent,
            thumbOnColor = COLORS.text,
            switchOffColor = COLORS.background,
            thumbOffColor = COLORS.muted,
            background = COLORS.panelRaised,
            border = COLORS.border,
        })
        refreshers[#refreshers + 1] = refreshToggle
        refreshToggle()
    end

    self.dashboardSettingRefreshers = refreshers
    return function(width)
        for index, row in ipairs(rows) do
            row:SetWidth(width)
            descriptions[index]:SetWidth(math.max(width - DESCRIPTION_WIDTH_OFFSET, 1))
        end
    end
end
