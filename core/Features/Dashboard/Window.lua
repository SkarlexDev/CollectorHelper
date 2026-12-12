local CollectorHelper = LibStub("AceAddon-3.0"):GetAddon("CollectorHelper")

local PANEL_WIDTH = 1120
-- Cache frequently used globals for the dashboard window
local math_floor = math.floor
local math_max = math.max
local table_insert = table.insert
local unpack = unpack
local ipairs = ipairs
local pairs = pairs
local PANEL_HEIGHT = 760
local MIN_PANEL_WIDTH = 920
local MIN_PANEL_HEIGHT = 620
local SIDEBAR_WIDTH = 172
local COLORS = CollectorHelper.DASHBOARD_COLORS

local NAVIGATION = {
    { id = "overview", label = "Overview", icon = "Interface\\Icons\\INV_Misc_Star_02" },
    { id = "tools", label = "Collection tools", icon = "Interface\\Icons\\INV_Misc_Bag_10" },
    { id = "recipes", label = "Recipe journal", icon = "Interface\\Icons\\INV_Misc_Book_09" },
    { id = "lfr", label = "LFR data", icon = "Interface\\Icons\\INV_Misc_Map_01" },
    { id = "settings", label = "Preferences", icon = "Interface\\Icons\\Trade_Engineering" },
    { id = "news", label = "What's new", icon = "Interface\\Icons\\INV_Misc_Note_01" },
    { id = "support", label = "Support", icon = "Interface\\Icons\\INV_Misc_GroupLooking" },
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

    local frame = self:CreateDashboardBackdrop(
        UIParent,
        "CollectorHelperDashboard",
        math.min(1600, math.max(MIN_PANEL_WIDTH, tonumber(settings.dashboardWidth) or PANEL_WIDTH)),
        math.min(1200, math.max(MIN_PANEL_HEIGHT, tonumber(settings.dashboardHeight) or PANEL_HEIGHT)),
        { "CENTER", UIParent, "CENTER", 0, 0 },
        COLORS.background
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

    local resizeGrip = CreateFrame("Button", nil, frame)
    resizeGrip:SetSize(18, 18)
    resizeGrip:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -4, 4)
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
    header:SetPoint("TOPLEFT", 14, -12)
    header:SetPoint("TOPRIGHT", -14, -12)
    header:SetHeight(58)
    header:EnableMouse(true)
    header:SetScript("OnMouseDown", function(_, button)
        if button == "LeftButton" then frame:StartMoving() end
    end)
    header:SetScript("OnMouseUp", function()
        frame:StopMovingOrSizing()
    end)

    local logo = header:CreateTexture(nil, "ARTWORK")
    logo:SetSize(54, 54)
    logo:SetPoint("LEFT", 4, 0)
    logo:SetTexture("Interface\\AddOns\\CollectorHelper\\core\\Media\\Textures\\Logo")
    self:CreateDashboardLabel(header, "Collector Helper", "GameFontNormalLarge",
        { "TOPLEFT", logo, "TOPRIGHT", 12, -3 }, COLORS.text)
    self:CreateDashboardLabel(header, ("Collection dashboard  |cff54c9bb%s|r"):format(self.version or "unknown"),
        "GameFontHighlightSmall", { "TOPLEFT", logo, "TOPRIGHT", 12, -26 }, COLORS.muted)

    local closeButton = CreateFrame("Button", nil, header, "BackdropTemplate")
    closeButton:SetSize(28, 28)
    closeButton:SetPoint("TOPRIGHT", -4, -2)
    closeButton:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    closeButton:SetBackdropColor(unpack(COLORS.panel))
    closeButton:SetBackdropBorderColor(unpack(COLORS.border))
    local closeLabel = self:CreateDashboardLabel(closeButton, "×", "GameFontNormalLarge",
        { "CENTER", closeButton, "CENTER", 0, 0 }, COLORS.muted)
    closeButton:SetScript("OnEnter", function(widget)
        widget:SetBackdropColor(unpack(COLORS.panelHover))
        closeLabel:SetTextColor(unpack(COLORS.text))
    end)
    closeButton:SetScript("OnLeave", function(widget)
        widget:SetBackdropColor(unpack(COLORS.panel))
        closeLabel:SetTextColor(unpack(COLORS.muted))
    end)
    closeButton:SetScript("OnClick", function()
        frame:Hide()
    end)

    local accent = self:CreateDashboardBackdrop(frame, nil, 1, 2,
        { "TOPLEFT", frame, "TOPLEFT", 14, -82 }, COLORS.accent)
    accent:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -14, -82)
    accent:SetBackdropBorderColor(0, 0, 0, 0)

    local sidebar = self:CreateDashboardBackdrop(frame, nil, SIDEBAR_WIDTH, 1,
        { "TOPLEFT", frame, "TOPLEFT", 14, -91 }, COLORS.panel)
    sidebar:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 14, 14)

    local pageContainer = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    pageContainer:SetPoint("TOPLEFT", frame, "TOPLEFT", SIDEBAR_WIDTH + 32, -91)
    pageContainer:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -14, 14)
    pageContainer:SetClipsChildren(true)
    pageContainer:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    pageContainer:SetBackdropColor(unpack(COLORS.panelRaised))
    pageContainer:SetBackdropBorderColor(unpack(COLORS.border))

    local pageContent = CreateFrame("Frame", nil, pageContainer)
    pageContent:SetPoint("TOPLEFT", pageContainer, "TOPLEFT", 12, -12)
    pageContent:SetPoint("BOTTOMRIGHT", pageContainer, "BOTTOMRIGHT", -12, 12)
    pageContent:SetClipsChildren(true)
    local contentWidth = math.max(1, pageContent:GetWidth())

    local pages = {}
    local navigationButtons = {}
    for index, entry in ipairs(NAVIGATION) do
        local pageID = entry.id
        local button = CreateFrame("Button", nil, sidebar, "BackdropTemplate")
        button:SetSize(SIDEBAR_WIDTH - 16, 34)
        button:SetPoint("TOPLEFT", 8, -12 - (index - 1) * 40)
        button:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
            insets = { left = 1, right = 1, top = 1, bottom = 1 },
        })
        button:SetBackdropColor(unpack(COLORS.background))
        button:SetBackdropBorderColor(unpack(COLORS.border))

        local icon = button:CreateTexture(nil, "ARTWORK")
        icon:SetSize(20, 20)
        icon:SetPoint("LEFT", 9, 0)
        icon:SetTexture(GetNavigationIcon(self, entry))
        local label = self:CreateDashboardLabel(button, entry.label, "GameFontNormal",
            { "LEFT", icon, "RIGHT", 8, 0 }, COLORS.text)
        label:SetWidth(SIDEBAR_WIDTH - 68)
        label:SetJustifyH("LEFT")

        local indicator = button:CreateTexture(nil, "ARTWORK")
        indicator:SetWidth(2)
        indicator:SetPoint("TOPLEFT", button, "TOPLEFT", 1, -7)
        indicator:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 1, 7)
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
