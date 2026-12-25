local CollectorHelper = LibStub("AceAddon-3.0"):GetAddon("CollectorHelper")
local ICONS = CollectorHelper.ICONS

local PANEL_WIDTH = 1280
-- Cache frequently used globals for the dashboard window
local math_floor = math.floor
local math_max = math.max
local table_insert = table.insert
local unpack = unpack
local ipairs = ipairs
local pairs = pairs
local PANEL_HEIGHT = 820
local MIN_PANEL_WIDTH = 980
local MIN_PANEL_HEIGHT = 680
local SIDEBAR_WIDTH = 172
local COLORS = CollectorHelper.DASHBOARD_COLORS

-- ============================================================================
-- Visual helpers (modernized: rounded corners, section headers, stat cards)
-- ============================================================================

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

local function CreateModernBackdrop(parent, name, width, height, point, color, radius)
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
local function CreateSectionHeader(parent, title, point, width)
    local stripe = parent:CreateTexture(nil, "ARTWORK")
    stripe:SetWidth(2)
    stripe:SetHeight(18)
    stripe:SetPoint("TOPLEFT", point and point[2] or parent, "TOPLEFT", point and point[3] or 0, point and point[4] or 0)
    stripe:SetColorTexture(unpack(COLORS.accent))

    local label = CollectorHelper:CreateDashboardLabel(parent, title, "GameFontNormal",
        { "LEFT", stripe, "RIGHT", 8, 0 }, COLORS.text)
    label:SetWidth(width or 200)
    label:SetJustifyH("LEFT")
    return stripe, label
end

-- Stat card: value + label + optional progress bar (0-1).
local function CreateStatCard(parent, x, y, width, height, label, value, icon, accent, progress)
    local card = CreateModernBackdrop(parent, nil, width, height, { "TOPLEFT", parent, "TOPLEFT", x, y }, COLORS.panel, 6)
    local stripe = card:CreateTexture(nil, "ARTWORK")
    stripe:SetWidth(2)
    stripe:SetPoint("TOPLEFT", card, "TOPLEFT", 1, -1)
    stripe:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 1, 1)
    stripe:SetColorTexture(unpack(accent or COLORS.accent))

    local iconTex = card:CreateTexture(nil, "ARTWORK")
    iconTex:SetSize(24, 24)
    iconTex:SetPoint("LEFT", card, "LEFT", 16, 0)
    iconTex:SetTexture(icon)

    local valueLabel = CollectorHelper:CreateDashboardLabel(card, value or "0", "GameFontNormalLarge",
        { "TOPLEFT", iconTex, "TOPRIGHT", 10, -4 }, COLORS.text)
    valueLabel:SetWidth(width - 140)

    local descLabel = CollectorHelper:CreateDashboardLabel(card, label, "GameFontHighlightSmall",
        { "TOPLEFT", valueLabel, "BOTTOMLEFT", 0, -2 }, COLORS.muted)
    descLabel:SetWidth(width - 140)

    local bar
    if progress then
        bar = CreateModernBackdrop(card, nil, width - 32, 6, { "BOTTOMLEFT", card, "BOTTOMLEFT", 16, 10 }, COLORS.background, 3)
        local fill = bar:CreateTexture(nil, "ARTWORK")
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

local NAVIGATION = {
    { id = "overview", label = "Overview", icon = ICONS.NAV.overview },
    { id = "tools", label = "Collection tools", icon = ICONS.NAV.tools },
    { id = "recipes", label = "Recipe journal", icon = ICONS.NAV.recipes },
    { id = "lfr", label = "LFR data", icon = ICONS.NAV.lfr },
    { id = "settings", label = "Preferences", icon = ICONS.NAV.settings },
    { id = "news", label = "What's new", icon = ICONS.NAV.news },
    { id = "support", label = "Support", icon = ICONS.NAV.support },
    { id = "theme", label = "Theme", icon = ICONS.NAV.theme },
}

local function GetNavigationIcon(addon, entry)
    if entry.id ~= "lfr" then
        return entry.icon
    end

    local firstRaidID
    local firstRaid
    for _, raids in pairs(addon.db.lfrData or {}) do
        for raidID, raid in pairs(raids) do
            if raid.wings and (not firstRaidID or raidID < firstRaidID) then
                firstRaidID = raidID
                firstRaid = raid
            end
        end
    end

    return firstRaid and (firstRaid.icon or addon:GetLFRRaidArtwork(firstRaidID)) or entry.icon
end

-- Builds the resizable dashboard shell and connects its page modules.
function CollectorHelper:InitDashboard()
    if self.dashboard then return end

    local frame = self:CreateModernBackdrop(
        UIParent,
        "CollectorHelperDashboard",
        math.min(1600, math.max(MIN_PANEL_WIDTH, tonumber(settings.dashboardWidth) or PANEL_WIDTH)),
        math.min(1200, math.max(MIN_PANEL_HEIGHT, tonumber(settings.dashboardHeight) or PANEL_HEIGHT)),
        { "CENTER", UIParent, "CENTER", 0, 0 },
        COLORS.background,
        10
    )
    frame:SetFrameStrata("DIALOG")
    frame:SetToplevel(true)
    frame:SetClampedToScreen(true)
    frame:SetClipsChildren(true)
    frame:SetMovable(true)
    frame:SetResizable(true)
    frame:SetResizeBounds(MIN_PANEL_WIDTH, MIN_PANEL_HEIGHT, 1600, 1200)
    frame:EnableMouse(true)
    frame:SetScript("OnMouseDown", function(widget, button)
        if button == "LeftButton" then widget:StartMoving() end
    end)
    frame:SetScript("OnMouseUp", function(widget)
        widget:StopMovingOrSizing()
    end)
    frame:Hide()
    self.dashboard = frame

    -- Allow ESC to close the dashboard via the default UI (doesn't block game input)
    tinsert(UISpecialFrames, "CollectorHelperDashboard")

    local resizeGrip = CreateFrame("Button", nil, frame)
    resizeGrip:SetSize(18, 18)
    resizeGrip:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -6, 6)
    resizeGrip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    resizeGrip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    resizeGrip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
    resizeGrip:SetScript("OnMouseDown", function()
        frame:StartSizing("BOTTOMRIGHT")
    end)
    resizeGrip:SetScript("OnMouseUp", function()
        frame:StopMovingOrSizing()
        settings.dashboardWidth = math.floor(frame:GetWidth() + 0.5)
        settings.dashboardHeight = math.floor(frame:GetHeight() + 0.5)
    end)

    local header = CreateFrame("Frame", nil, frame)
    header:SetPoint("TOPLEFT", 16, -14)
    header:SetPoint("TOPRIGHT", -16, -14)
    header:SetHeight(56)
    header:EnableMouse(true)
    header:SetScript("OnMouseDown", function(_, button)
        if button == "LeftButton" then frame:StartMoving() end
    end)
    header:SetScript("OnMouseUp", function()
        frame:StopMovingOrSizing()
    end)

    local logo = header:CreateTexture(nil, "ARTWORK")
    logo:SetSize(46, 46)
    logo:SetPoint("LEFT", 2, 0)
    logo:SetTexture("Interface\\AddOns\\CollectorHelper\\core\\Media\\Textures\\Logo")
    self:CreateDashboardLabel(header, "Collector Helper", "GameFontNormalLarge",
        { "TOPLEFT", logo, "TOPRIGHT", 10, -4 }, COLORS.text)
    self:CreateDashboardLabel(header, ("Collection dashboard  |cff54c9bb%s|r"):format(self.version or "unknown"),
        "GameFontHighlightSmall", { "TOPLEFT", logo, "TOPRIGHT", 10, -28 }, COLORS.muted)

    local closeButton = CreateFrame("Button", nil, header, "BackdropTemplate")
    closeButton:SetSize(26, 26)
    closeButton:SetPoint("TOPRIGHT", -2, -2)
    closeButton:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    closeButton:SetBackdropColor(unpack(COLORS.panel))
    closeButton:SetBackdropBorderColor(unpack(COLORS.border))
    ApplyRoundedCorners(closeButton, 6)
    local closeLabel = self:CreateDashboardLabel(closeButton, "×", "GameFontNormalLarge",
        { "CENTER", closeButton, "CENTER", 0, 0 }, COLORS.muted)
    closeButton:SetScript("OnEnter", function(widget)
        widget:SetBackdropColor(unpack(COLORS.panelHover))
        closeLabel:SetTextColor(unpack(COLORS.text))
        GameTooltip:SetOwner(widget, "ANCHOR_RIGHT")
        GameTooltip:SetText("Close (Esc)", 1, 1, 1)
        GameTooltip:Show()
    end)
    closeButton:SetScript("OnLeave", function(widget)
        widget:SetBackdropColor(unpack(COLORS.panel))
        closeLabel:SetTextColor(unpack(COLORS.muted))
        GameTooltip:Hide()
    end)
    closeButton:SetScript("OnClick", function()
        frame:Hide()
    end)

    local accent = self:CreateModernBackdrop(frame, nil, 1, 2,
        { "TOPLEFT", frame, "TOPLEFT", 16, -84 }, COLORS.accent)
    accent:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -16, -84)
    accent:SetBackdropBorderColor(0, 0, 0, 0)

    local sidebar = self:CreateModernBackdrop(frame, nil, SIDEBAR_WIDTH, 1,
        { "TOPLEFT", frame, "TOPLEFT", 16, -94 }, COLORS.panel, 6)
    sidebar:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 16, 16)

    local pageContainer = self:CreateModernBackdrop(frame, nil, 1, 1,
        { "TOPLEFT", frame, "TOPLEFT", SIDEBAR_WIDTH + 24, -94 }, COLORS.panelRaised, 6)
    pageContainer:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -16, 16)
    pageContainer:SetClipsChildren(true)

    local pageContent = CreateFrame("Frame", nil, pageContainer)
    pageContent:SetPoint("TOPLEFT", pageContainer, "TOPLEFT", 14, -14)
    pageContent:SetPoint("BOTTOMRIGHT", pageContainer, "BOTTOMRIGHT", -14, 14)
    pageContent:SetClipsChildren(true)
    local contentWidth = math.max(1, pageContent:GetWidth())

    local pages = {}
    local navigationButtons = {}
    for index, entry in ipairs(NAVIGATION) do
        local pageID = entry.id
        local button = CreateFrame("Button", nil, sidebar, "BackdropTemplate")
        button:SetSize(SIDEBAR_WIDTH - 24, 40)
        button:SetPoint("TOPLEFT", 12, -12 - (index - 1) * 46)
        button:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
            insets = { left = 1, right = 1, top = 1, bottom = 1 },
        })
        button:SetBackdropColor(unpack(COLORS.background))
        button:SetBackdropBorderColor(unpack(COLORS.border))
        ApplyRoundedCorners(button, 6)

        local icon = button:CreateTexture(nil, "ARTWORK")
        icon:SetSize(20, 20)
        icon:SetPoint("LEFT", 12, 0)
        icon:SetTexture(GetNavigationIcon(self, entry))
        local label = self:CreateDashboardLabel(button, entry.label, "GameFontNormal",
            { "LEFT", icon, "RIGHT", 10, 0 }, COLORS.text)
        label:SetWidth(SIDEBAR_WIDTH - 70)
        label:SetJustifyH("LEFT")

        local indicator = button:CreateTexture(nil, "ARTWORK")
        indicator:SetSize(2, 24)
        indicator:SetPoint("LEFT", button, "LEFT", 2, 0)
        indicator:SetPoint("CENTER", button, "CENTER", 0, 0)
        indicator:SetColorTexture(unpack(COLORS.accent))
        indicator:Hide()
        button.activeIndicator = indicator

        button:SetScript("OnEnter", function(widget)
            widget:SetBackdropColor(unpack(COLORS.panelRaised))
            widget:SetBackdropBorderColor(unpack(COLORS.accent))
            widget.activeIndicator:Show()
        end)
        button:SetScript("OnLeave", function(widget)
            local active = self.dashboardActivePage == pageID
            widget:SetBackdropColor(unpack(active and COLORS.panelHover or COLORS.background))
            widget:SetBackdropBorderColor(unpack(active and COLORS.accentSoft or COLORS.border))
            widget.activeIndicator:SetShown(active)
        end)
        button:SetScript("OnClick", function()
            self:ShowDashboardPage(pageID)
        end)
        navigationButtons[pageID] = button
    end

    local footer = self:CreateDashboardLabel(sidebar, "A little more room\nfor your next collection.",
        "GameFontHighlightSmall", { "BOTTOMLEFT", sidebar, "BOTTOMLEFT", 14, 16 }, COLORS.muted)
    footer:SetJustifyH("LEFT")

    local function CreatePage(pageID)
        local page = CreateFrame("Frame", nil, pageContent)
        page:SetAllPoints()
        page:Hide()
        pages[pageID] = page
        return page
    end

    local layoutHandlers = {}
    local context = {
        contentWidth = contentWidth,
        frame = frame,
    }

    layoutHandlers[#layoutHandlers + 1] = self:InitDashboardOverview(CreatePage("overview"), context)
    layoutHandlers[#layoutHandlers + 1] = self:InitDashboardTools(CreatePage("tools"), context)
    self:InitDashboardRecipeJournal(CreatePage("recipes"))
    layoutHandlers[#layoutHandlers + 1] = self:InitDashboardLFR(CreatePage("lfr"), context)
    layoutHandlers[#layoutHandlers + 1] = self:InitDashboardPreferences(CreatePage("settings"), context)
    self:InitDashboardNews(CreatePage("news"))
    layoutHandlers[#layoutHandlers + 1] = self:InitDashboardSupport(CreatePage("support"), context)
    layoutHandlers[#layoutHandlers + 1] = self:InitDashboardTheme(CreatePage("theme"), context)

    self.dashboardPages = pages
    self.dashboardNavigation = navigationButtons

    local function RefreshResponsiveLayout()
        contentWidth = math.max(1, pageContent:GetWidth())
        if pageContent:GetWidth() <= 0 then
            contentWidth = math.max(1, frame:GetWidth() - SIDEBAR_WIDTH - 76)
        end

        for _, resize in ipairs(layoutHandlers) do
            resize(contentWidth)
        end
    end

    frame:SetScript("OnSizeChanged", function(_, width, height)
        settings.dashboardWidth = math.floor(width + 0.5)
        settings.dashboardHeight = math.floor(height + 0.5)
        RefreshResponsiveLayout()
    end)

    RefreshResponsiveLayout()
    self:ShowDashboardPage("overview")
    self:RefreshDashboardStats()
    self:ShowDashboardForFirstVisit()
end

function CollectorHelper:ShowDashboardPage(pageID)
    if not self.dashboardPages or not self.dashboardPages[pageID] then return end

    self.dashboardActivePage = pageID
    for id, page in pairs(self.dashboardPages) do
        page:SetShown(id == pageID)
    end

    for id, button in pairs(self.dashboardNavigation) do
        local active = id == pageID
        button:SetBackdropColor(unpack(active and COLORS.panelHover or COLORS.background))
        button:SetBackdropBorderColor(unpack(active and COLORS.accentSoft or COLORS.border))
        button.activeIndicator:SetShown(active)
    end

    if pageID == "settings" then
        for _, refresh in ipairs(self.dashboardSettingRefreshers) do
            refresh()
        end
    elseif pageID == "lfr" then
        self:RefreshLFRData()
    elseif pageID == "recipes" then
        self:SelectCurrentDashboardRecipeCharacter()
    elseif pageID == "news" and self.RefreshDashboardNews then
        self:RefreshDashboardNews()
    end
end

function CollectorHelper:ToggleDashboard(pageID)
    if not self.dashboard then return end

    if pageID then
        self:ShowDashboardPage(pageID)
        self.dashboard:Show()
        self:RefreshDashboardStats()
    else
        self.dashboard:SetShown(not self.dashboard:IsShown())
        if self.dashboard:IsShown() then
            self:RefreshDashboardStats()
        end
    end

    if self.dashboard:IsShown() then
        local characterID = self.player or self:GetCurrentPlayerID()
        if characterID and characterID ~= "Unknown" then
            mainPanelViewed[characterID] = true
        end
    end
end

function CollectorHelper:ShowDashboardForFirstVisit()
    local characterID = self.player
    if not self.dashboard or not characterID or mainPanelViewed[characterID] then
        return
    end

    self:ToggleDashboard("overview")
end
