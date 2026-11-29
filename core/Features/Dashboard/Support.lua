local CollectorHelper = LibStub("AceAddon-3.0"):GetAddon("CollectorHelper")
local COLORS = CollectorHelper.DASHBOARD_COLORS
local DISCORD_URL = "https://discord.gg/bPewYaEgnV"

StaticPopupDialogs["COLLECTORHELPER_DISCORD_INVITE"] = {
    text = "Join the CollectorHelper Discord community. Press Ctrl+C to copy the invite link.",
    button1 = CLOSE,
    hasEditBox = true,
    editBoxWidth = 260,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
    OnShow = function(dialog, url)
        local editBox = dialog.GetEditBox and dialog:GetEditBox() or dialog.editBox
        editBox:SetText(url)
        editBox:SetAutoFocus(true)
        editBox:HighlightText()
    end,
    OnHide = function(dialog)
        local editBox = dialog.GetEditBox and dialog:GetEditBox() or dialog.editBox
        editBox:SetText("")
        editBox:ClearFocus()
    end,
}

function CollectorHelper:InitDashboardSupport(page, context)
    self:CreateDashboardLabel(page, "SUPPORT COLLECTORHELPER", "GameFontNormalLarge",
        { "TOPLEFT", page, "TOPLEFT", 0, -4 }, COLORS.text)
    self:CreateDashboardLabel(page,
        "Have a question, found an issue, or want to share feedback? Join the community on Discord.",
        "GameFontHighlight", { "TOPLEFT", page, "TOPLEFT", 0, -30 }, COLORS.muted)

    local card = self:CreateDashboardBackdrop(page, nil, context.contentWidth, 190,
        { "TOPLEFT", page, "TOPLEFT", 0, -72 }, COLORS.panel)
    local icon = card:CreateTexture(nil, "ARTWORK")
    icon:SetSize(48, 48)
    icon:SetPoint("TOPLEFT", card, "TOPLEFT", 20, -22)
    icon:SetTexture("Interface\\Icons\\INV_Misc_GroupLooking")

    self:CreateDashboardLabel(card, "Join our Discord", "GameFontNormalLarge",
        { "TOPLEFT", icon, "TOPRIGHT", 14, -2 }, COLORS.text)
    local description = self:CreateDashboardLabel(card,
        "Get help with the addon, report problems, and talk with other collectors.",
        "GameFontHighlight", { "TOPLEFT", icon, "BOTTOMLEFT", 0, -18 }, COLORS.muted)
    description:SetWidth(context.contentWidth - 68)
    description:SetJustifyH("LEFT")

    local button = CreateFrame("Button", nil, card, "BackdropTemplate")
    button:SetSize(160, 34)
    button:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 20, 18)
    button:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    button:SetBackdropColor(unpack(COLORS.panelRaised))
    button:SetBackdropBorderColor(unpack(COLORS.border))
    local buttonLabel = self:CreateDashboardLabel(button, "Join Discord", "GameFontNormal",
        { "CENTER", button, "CENTER", 0, 0 }, COLORS.text)
    button:SetScript("OnEnter", function(widget)
        widget:SetBackdropColor(unpack(COLORS.panelHover))
        widget:SetBackdropBorderColor(unpack(COLORS.accent))
        buttonLabel:SetTextColor(unpack(COLORS.accent))
    end)
    button:SetScript("OnLeave", function(widget)
        widget:SetBackdropColor(unpack(COLORS.panelRaised))
        widget:SetBackdropBorderColor(unpack(COLORS.border))
        buttonLabel:SetTextColor(unpack(COLORS.text))
    end)
    button:SetScript("OnClick", function()
        StaticPopup_Show("COLLECTORHELPER_DISCORD_INVITE", nil, nil, DISCORD_URL)
    end)

    return function(width)
        card:SetWidth(width)
        description:SetWidth(width - 68)
    end
end
