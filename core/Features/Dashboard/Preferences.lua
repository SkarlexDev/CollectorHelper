local CollectorHelper = LibStub("AceAddon-3.0"):GetAddon("CollectorHelper")
local COLORS = CollectorHelper.DASHBOARD_COLORS

function CollectorHelper:InitDashboardPreferences(page, context)
    self:CreateDashboardLabel(page, "Your collection, your rules", "GameFontNormalLarge",
        { "TOPLEFT", page, "TOPLEFT", 0, -4 }, COLORS.text)
    self:CreateDashboardLabel(page,
        "Settings save automatically. These options change how collection data is shown and used.",
        "GameFontHighlight", { "TOPLEFT", page, "TOPLEFT", 0, -30 }, COLORS.muted)

    local switches = {
        {
            "hideMerchantOwned",
            "Hide collected items",
            "In merchant lists, already-owned collectibles have their icon, name, and price hidden (supported merchant layouts may hide the whole row). Turn this off to browse owned items too; it does not change saved collection data.",
        },
        {
            "softCollect",
            "Soft collection",
            "For transmog, counts an appearance as collected when any source for that appearance is known, instead of requiring this exact item variant. This changes merchant ownership checks only; it does not unlock appearances or change recipe and housing tracking.",
        },
        {
            "showCostFrame",
            "Merchant cost panel",
            "Shows CollectorHelper's themed panel beside the merchant: remaining costs, recipe sync, housing controls, and merchant actions. It appears only while a merchant is open; when collapsed, a small CH tab beside the merchant tabs reopens it.",
        },
        {
            "showMinimapButton",
            "Minimap button",
            "Shows the CollectorHelper launcher near your minimap. Left-click opens the dashboard, right-click opens Preferences, and you can drag the icon to reposition it.",
        },
    }

    local refreshers = {}
    local rows = {}
    local descriptions = {}
    for index, setting in ipairs(switches) do
        local settingKey, title, descriptionText = setting[1], setting[2], setting[3]
        local row = self:CreateDashboardBackdrop(page, nil, context.contentWidth, 92,
            { "TOPLEFT", page, "TOPLEFT", 0, -72 - (index - 1) * 100 }, COLORS.panel)
        rows[#rows + 1] = row
        self:CreateDashboardLabel(row, title, "GameFontNormal",
            { "TOPLEFT", row, "TOPLEFT", 16, -14 }, COLORS.text)
        local description = self:CreateDashboardLabel(row, descriptionText, "GameFontHighlightSmall",
            { "TOPLEFT", row, "TOPLEFT", 16, -36 }, COLORS.muted)
        description:SetWidth(math.max(context.contentWidth - 166, 1))
        description:SetJustifyH("LEFT")
        description:SetWordWrap(true)
        descriptions[#descriptions + 1] = description

        local toggle = CreateFrame("Button", nil, row, "BackdropTemplate")
        toggle:SetSize(104, 32)
        toggle:SetPoint("RIGHT", row, "RIGHT", -14, 0)
        toggle:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
            insets = { left = 1, right = 1, top = 1, bottom = 1 },
        })
        toggle:SetBackdropBorderColor(unpack(COLORS.border))

        local toggleLabel = self:CreateDashboardLabel(toggle, "", "GameFontNormal",
            { "CENTER", toggle, "CENTER", 0, 0 }, COLORS.text)
        local function RefreshToggle()
            local enabled = settings[settingKey] == true
            toggle:SetBackdropColor(unpack(enabled and COLORS.green or COLORS.panelHover))
            toggleLabel:SetText(enabled and "ENABLED" or "DISABLED")
        end
        refreshers[#refreshers + 1] = RefreshToggle

        toggle:SetScript("OnClick", function()
            settings[settingKey] = not settings[settingKey]
            self.db.settings = settings
            RefreshToggle()
            if settingKey == "showCostFrame" and self.merchantFrameCost then
                self:SetMerchantPanelShown(settings.showCostFrame)
            end
            if settingKey == "showMinimapButton" then
                self:UpdateMinimapButtonVisibility()
            end
            if (settingKey == "hideMerchantOwned" or settingKey == "softCollect")
                and MerchantFrame and MerchantFrame:IsShown() then
                self:UpdateShop()
            end
        end)
        toggle:SetScript("OnEnter", function()
            toggle:SetBackdropBorderColor(unpack(COLORS.accent))
        end)
        toggle:SetScript("OnLeave", function()
            toggle:SetBackdropBorderColor(unpack(COLORS.border))
        end)
        RefreshToggle()
    end

    self.dashboardSettingRefreshers = refreshers
    return function(width)
        for index, row in ipairs(rows) do
            row:SetWidth(width)
            descriptions[index]:SetWidth(math.max(width - 166, 1))
        end
    end
end
