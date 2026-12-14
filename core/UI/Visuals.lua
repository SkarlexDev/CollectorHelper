local CollectorHelper = LibStub("AceAddon-3.0"):GetAddon("CollectorHelper")
local ICONS = CollectorHelper.ICONS
local COLORS = CollectorHelper.DASHBOARD_COLORS

-- Shared visual helpers for modern dashboard pages (rounded cards, section headers, stat cards).

-- Applies rounded corners to a frame using a mask texture. radius in pixels.
local function ApplyRoundedCorners(frame, radius)
    local mask = frame:CreateMaskTexture()
    mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetPoint("TOPLEFT", frame, "TOPLEFT", radius, -radius)
    mask:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -radius, radius)

    local inner = frame:CreateTexture(nil, "ARTWORK")
    inner:SetColorTexture(0, 0, 0, 0)
    inner:SetAllPoints(frame)
    inner:AddMaskTexture(mask)
    frame._chRoundMask = mask
    return mask
end

function CollectorHelper:CreateModernBackdrop(parent, name, width, height, point, color, radius)
    local frame = CreateFrame("Frame", name, parent, "BackdropTemplate")
    frame:SetSize(width, height)
    frame:SetPoint(unpack(point))
    frame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    frame:SetBackdropColor(unpack(color or COLORS.panel))
    frame:SetBackdropBorderColor(unpack(COLORS.border))
    if radius then
        ApplyRoundedCorners(frame, radius)
    end
    return frame
end

-- Section header: title text with an accent stripe on the left.
function CollectorHelper:CreateSectionHeader(parent, title, point, width)
    local stripe = parent:CreateTexture(nil, "ARTWORK")
    stripe:SetWidth(2)
    stripe:SetHeight(18)
    stripe:SetPoint("TOPLEFT", point and point[2] or parent, "TOPLEFT", point and point[3] or 0, point and point[4] or 0)
    stripe:SetColorTexture(unpack(COLORS.accent))

    local label = self:CreateDashboardLabel(parent, title, "GameFontNormal",
        { "LEFT", stripe, "RIGHT", 8, 0 }, COLORS.text)
    label:SetWidth(width or 200)
    label:SetJustifyH("LEFT")
    return stripe, label
end

-- Stat card: value + label + optional progress bar (0-1).
function CollectorHelper:CreateStatCard(parent, x, y, width, height, label, value, icon, accent, progress)
    local card = self:CreateModernBackdrop(parent, nil, width, height, { "TOPLEFT", parent, "TOPLEFT", x, y }, COLORS.panel, 6)
    local stripe = card:CreateTexture(nil, "ARTWORK")
    stripe:SetWidth(2)
    stripe:SetPoint("TOPLEFT", card, "TOPLEFT", 1, -1)
    stripe:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 1, 1)
    stripe:SetColorTexture(unpack(accent or COLORS.accent))

    local iconTex = card:CreateTexture(nil, "ARTWORK")
    iconTex:SetSize(24, 24)
    iconTex:SetPoint("LEFT", card, "LEFT", 16, 0)
    iconTex:SetTexture(icon)

    local valueLabel = self:CreateDashboardLabel(card, value or "0", "GameFontNormalLarge",
        { "TOPLEFT", iconTex, "TOPRIGHT", 10, -4 }, COLORS.text)
    valueLabel:SetWidth(math.max(width - 140, 1))

    local descLabel = self:CreateDashboardLabel(card, label, "GameFontHighlightSmall",
        { "TOPLEFT", valueLabel, "BOTTOMLEFT", 0, -2 }, COLORS.muted)
    descLabel:SetWidth(math.max(width - 140, 1))

    local bar, fill
    if progress then
        bar = self:CreateModernBackdrop(card, nil, width - 32, 6, { "BOTTOMLEFT", card, "BOTTOMLEFT", 16, 10 }, COLORS.background, 3)
        fill = bar:CreateTexture(nil, "ARTWORK")
        fill:SetColorTexture(unpack(accent or COLORS.accent))
        fill:SetPoint("TOPLEFT", bar, "TOPLEFT", 1, -1)
        fill:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", 1, 1)
        fill:SetWidth(math.max(1, (bar:GetWidth() - 2) * progress))
        card.valueLabel = valueLabel
        card.descLabel = descLabel
        card.progressFill = fill
        card.progressBar = bar
    end

    return card
end

-- Quick-action card: icon + title + description + click handler.
function CollectorHelper:CreateDashboardCard2(parent, x, y, width, height, icon, title, desc, onClick, accent)
    local card = self:CreateModernBackdrop(parent, nil, width, height, { "TOPLEFT", parent, "TOPLEFT", x, y }, COLORS.panel, 6)
    local stripe = card:CreateTexture(nil, "ARTWORK")
    stripe:SetWidth(2)
    stripe:SetPoint("TOPLEFT", card, "TOPLEFT", 1, -1)
    stripe:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 1, 1)
    stripe:SetColorTexture(unpack(accent or COLORS.accent))

    local iconTex = card:CreateTexture(nil, "ARTWORK")
    iconTex:SetSize(28, 28)
    iconTex:SetPoint("LEFT", card, "LEFT", 16, 0)
    iconTex:SetTexture(icon)

    local titleLabel = self:CreateDashboardLabel(card, title, "GameFontNormal",
        { "TOPLEFT", iconTex, "TOPRIGHT", 10, -6 }, COLORS.text)
    titleLabel:SetWidth(math.max(width - 80, 1))
    titleLabel:SetJustifyH("LEFT")

    local descLabel = self:CreateDashboardLabel(card, desc, "GameFontHighlightSmall",
        { "TOPLEFT", titleLabel, "BOTTOMLEFT", 0, -3 }, COLORS.muted)
    descLabel:SetWidth(math.max(width - 80, 1))
    descLabel:SetJustifyH("LEFT")
    descLabel:SetWordWrap(true)

    card:SetScript("OnEnter", function(widget)
        widget:SetBackdropColor(unpack(COLORS.panelHover))
        widget:SetBackdropBorderColor(unpack(COLORS.accent))
    end)
    card:SetScript("OnLeave", function(widget)
        widget:SetBackdropColor(unpack(COLORS.panel))
        widget:SetBackdropBorderColor(unpack(COLORS.border))
    end)
    card:SetScript("OnClick", onClick)
    card:EnableMouse(true)

    return card
end