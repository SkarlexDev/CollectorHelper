local CollectorHelper = LibStub("AceAddon-3.0"):GetAddon("CollectorHelper")
local COLORS = CollectorHelper.DASHBOARD_COLORS

function CollectorHelper:CreateDashboardBackdrop(parent, name, width, height, point, color)
    local frame = CreateFrame("Frame", name, parent, "BackdropTemplate")
    frame:SetSize(width, height)
    frame:SetPoint(point[1], point[2], point[3], point[4], point[5])
    frame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    frame:SetBackdropColor(unpack(color or COLORS.panel))
    frame:SetBackdropBorderColor(unpack(COLORS.border))
    return frame
end

function CollectorHelper:CreateDashboardLabel(parent, text, font, point, color)
    local label = parent:CreateFontString(nil, "OVERLAY", font or "GameFontNormal")
    label:SetPoint(point[1], point[2], point[3], point[4], point[5])
    label:SetText(text)
    if color then
        label:SetTextColor(unpack(color))
    end
    return label
end

function CollectorHelper:CreateDashboardCard(parent, x, y, width, height, iconPath, title, description, onClick)
    local card = CreateFrame("Button", nil, parent, "BackdropTemplate")
    card:SetSize(width, height)
    card:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    card:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    card:SetBackdropColor(unpack(COLORS.panel))
    card:SetBackdropBorderColor(unpack(COLORS.border))

    local icon = card:CreateTexture(nil, "ARTWORK")
    icon:SetSize(34, 34)
    icon:SetPoint("LEFT", 13, 0)
    icon:SetTexture(iconPath)

    local titleText = self:CreateDashboardLabel(card, title, "GameFontNormal",
        { "TOPLEFT", icon, "TOPRIGHT", 11, 0 }, COLORS.text)
    titleText:SetWidth(math.max(width - 72, 1))
    titleText:SetJustifyH("LEFT")

    local descriptionText = self:CreateDashboardLabel(card, description, "GameFontHighlightSmall",
        { "TOPLEFT", titleText, "BOTTOMLEFT", 0, -5 }, COLORS.muted)
    descriptionText:SetWidth(math.max(width - 72, 1))
    descriptionText:SetJustifyH("LEFT")
    descriptionText:SetWordWrap(true)

    card:SetScript("OnEnter", function(widget)
        widget:SetBackdropColor(unpack(COLORS.panelHover))
        widget:SetBackdropBorderColor(unpack(COLORS.accent))
    end)
    card:SetScript("OnLeave", function(widget)
        widget:SetBackdropColor(unpack(COLORS.panel))
        widget:SetBackdropBorderColor(unpack(COLORS.border))
    end)
    card:SetScript("OnClick", onClick)
    card.titleText = titleText
    card.descriptionText = descriptionText
    return card
end
