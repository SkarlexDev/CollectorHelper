local CollectorHelper = LibStub("AceAddon-3.0"):GetAddon("CollectorHelper")
local COLORS = CollectorHelper.DASHBOARD_COLORS

local EXPANSION_ORDER = {
    "Cataclysm",
    "Mists of Pandaria",
    "Warlords of Draenor",
    "Legion",
    "Battle for Azeroth",
    "Shadowlands",
    "Dragonflight",
}

local CARD_BACKDROP = {
    bgFile = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Buttons\\WHITE8x8",
    edgeSize = 1,
    insets = { left = 1, right = 1, top = 1, bottom = 1 },
}

local EXPANSION_SIDEBAR_WIDTH = 190
local EXPANSION_SIDEBAR_GAP = 12
local EXPANSION_NAV_ROW_HEIGHT = 44
local EXPANSION_NAV_ROW_GAP = 8
local WAYPOINT_BUTTON_WIDTH = 32

local journalInstanceIDsByMapID

local function BuildJournalInstanceLookup()
    if journalInstanceIDsByMapID then
        return journalInstanceIDsByMapID
    end

    if not (EJ_GetNumTiers and EJ_GetCurrentTier and EJ_SelectTier and EJ_GetNumInstances
        and EJ_GetInstanceByIndex) then
        return {}
    end

    local journalIDsByMapID = {}
    local currentTier = EJ_GetCurrentTier()
    for tierIndex = 1, EJ_GetNumTiers() do
        EJ_SelectTier(tierIndex)
        for instanceIndex = 1, EJ_GetNumInstances() do
            local journalInstanceID, _, _, _, _, _, _, _, _, _, mapID, _, isRaid =
                EJ_GetInstanceByIndex(instanceIndex, true)
            if isRaid and mapID then
                journalIDsByMapID[mapID] = journalInstanceID
            end
        end
    end

    if currentTier and currentTier > 0 then
        EJ_SelectTier(currentTier)
    end

    if next(journalIDsByMapID) then
        journalInstanceIDsByMapID = journalIDsByMapID
    end

    return journalIDsByMapID
end

function CollectorHelper:GetLFRRaidArtwork(raidID)
    if not raidID or not EJ_GetInstanceInfo then
        return nil
    end

    local journalInstanceID
    if C_EncounterJournal and C_EncounterJournal.GetInstanceForGameMap then
        journalInstanceID = C_EncounterJournal.GetInstanceForGameMap(raidID)
    end
    if journalInstanceID == 0 then
        journalInstanceID = nil
    end
    journalInstanceID = journalInstanceID or BuildJournalInstanceLookup()[raidID]
    if not journalInstanceID then
        return nil
    end

    local _, _, _, buttonImage1, loreImage, buttonImage2 = EJ_GetInstanceInfo(journalInstanceID)
    if buttonImage1 and buttonImage1 ~= 0 then
        return buttonImage1
    elseif buttonImage2 and buttonImage2 ~= 0 then
        return buttonImage2
    elseif loreImage and loreImage ~= 0 then
        return loreImage
    end
end

local function StyleCard(card, hovered, complete)
    if hovered then
        card:SetBackdropColor(unpack(COLORS.panelHover))
        card:SetBackdropBorderColor(unpack(COLORS.accent))
    else
        card:SetBackdropColor(unpack(COLORS.panel))
        card:SetBackdropBorderColor(unpack(complete and COLORS.green or COLORS.border))
    end
end

local function StyleExpansionButton(button, hovered)
    if hovered then
        button:SetBackdropColor(unpack(COLORS.panelHover))
        button:SetBackdropBorderColor(unpack(COLORS.accent))
    elseif button.lfrActive then
        button:SetBackdropColor(unpack(COLORS.panelRaised))
        button:SetBackdropBorderColor(unpack(COLORS.accentSoft))
    else
        button:SetBackdropColor(unpack(COLORS.background))
        button:SetBackdropBorderColor(unpack(COLORS.border))
    end
end

local function CreateWaypointButton(addon, parent, waypoint)
    if not waypoint then
        return nil
    end

    local button = CreateFrame("Button", nil, parent, "BackdropTemplate")
    button:SetSize(WAYPOINT_BUTTON_WIDTH, EXPANSION_NAV_ROW_HEIGHT)
    button:SetBackdrop(CARD_BACKDROP)
    button:SetBackdropColor(unpack(COLORS.panelRaised))
    button:SetBackdropBorderColor(unpack(COLORS.border))
    addon:CreateDashboardLabel(button, "WP", "GameFontHighlightSmall",
        { "CENTER", button, "CENTER", 0, 0 }, COLORS.text)
    button:SetScript("OnEnter", function(widget)
        widget:SetBackdropColor(unpack(COLORS.panelHover))
        widget:SetBackdropBorderColor(unpack(COLORS.accent))
        GameTooltip:SetOwner(widget, "ANCHOR_TOP")
        GameTooltip:SetText("Navigate to " .. waypoint.name)
        GameTooltip:AddLine(
            "Sets a custom CollectorHelper waypoint and draws direct guidance where map coordinates allow.",
            1, 1, 1, true)
        GameTooltip:AddLine("This is not a terrain-aware route.", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function(widget)
        widget:SetBackdropColor(unpack(COLORS.panelRaised))
        widget:SetBackdropBorderColor(unpack(COLORS.border))
        GameTooltip:Hide()
    end)
    button:SetScript("OnClick", function()
        addon:SetLFRWaypoint(waypoint)
    end)

    return button
end

function CollectorHelper:InitDashboardLFR(page, context)
    self:CreateDashboardLabel(page, "LFR DATA & PROGRESS", "GameFontNormalLarge",
        { "TOPLEFT", page, "TOPLEFT", 0, -4 }, COLORS.text)
    self:CreateDashboardLabel(page, "Raid wings from the collection tracker, grouped by expansion.",
        "GameFontHighlight", { "TOPLEFT", page, "TOPLEFT", 0, -30 }, COLORS.muted)

    local expansionSidebar = CreateFrame("Frame", nil, page, "BackdropTemplate")
    expansionSidebar:SetPoint("TOPLEFT", page, "TOPLEFT", 0, -68)
    expansionSidebar:SetPoint("BOTTOMLEFT", page, "BOTTOMLEFT", 0, 0)
    expansionSidebar:SetWidth(EXPANSION_SIDEBAR_WIDTH)
    expansionSidebar:SetBackdrop(CARD_BACKDROP)
    expansionSidebar:SetBackdropColor(unpack(COLORS.panel))
    expansionSidebar:SetBackdropBorderColor(unpack(COLORS.border))
    self:CreateDashboardLabel(expansionSidebar, "EXPANSIONS", "GameFontNormal",
        { "TOPLEFT", expansionSidebar, "TOPLEFT", 12, -12 }, COLORS.text)

    local scroll = CreateFrame("ScrollFrame", nil, page)
    scroll:SetPoint("TOPLEFT", page, "TOPLEFT",
        EXPANSION_SIDEBAR_WIDTH + EXPANSION_SIDEBAR_GAP, -68)
    scroll:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", 0, 0)
    scroll:EnableMouseWheel(true)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(1, 1)
    scroll:SetScrollChild(content)
    self:CreateModernScrollBar(scroll)

    local sections = {}
    for _, expansionName in ipairs(EXPANSION_ORDER) do
        local raidsByID = self.db.lfrData[expansionName]
        local raidIDs = {}
        for raidID, raid in pairs(raidsByID or {}) do
            if raid.wings then
                raidIDs[#raidIDs + 1] = raidID
            end
        end
        table.sort(raidIDs)
        if #raidIDs > 0 then
            local rule = content:CreateTexture(nil, "ARTWORK")
            rule:SetHeight(1)
            rule:SetColorTexture(unpack(COLORS.border))

            local section = {
                heading = self:CreateDashboardLabel(content, expansionName, "GameFontNormalLarge",
                    { "TOPLEFT", content, "TOPLEFT", 0, 0 }, COLORS.text),
                summary = self:CreateDashboardLabel(content, "", "GameFontHighlightSmall",
                    { "TOPRIGHT", content, "TOPRIGHT", 0, 0 }, COLORS.muted),
                name = expansionName,
                waypoint = raidsByID[raidIDs[1]].waypoint,
                rule = rule,
                raids = {},
            }

            for _, raidID in ipairs(raidIDs) do
                local raid = raidsByID[raidID]
                local card = CreateFrame("Frame", nil, content, "BackdropTemplate")
                card:SetBackdrop(CARD_BACKDROP)
                card:EnableMouse(true)
                StyleCard(card, false, false)
                card:SetScript("OnEnter", function(widget)
                    StyleCard(widget, true, widget.lfrComplete)
                end)
                card:SetScript("OnLeave", function(widget)
                    StyleCard(widget, false, widget.lfrComplete)
                end)

                local stripe = card:CreateTexture(nil, "ARTWORK")
                stripe:SetWidth(3)
                stripe:SetPoint("TOPLEFT", card, "TOPLEFT", 1, -1)
                stripe:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 1, 1)
                stripe:SetColorTexture(unpack(COLORS.accent))

                local iconPlate = CreateFrame("Frame", nil, card, "BackdropTemplate")
                iconPlate:SetSize(58, 58)
                iconPlate:SetPoint("TOPLEFT", card, "TOPLEFT", 16, -14)
                iconPlate:SetBackdrop(CARD_BACKDROP)
                iconPlate:SetBackdropColor(0.02, 0.03, 0.05, 1)
                iconPlate:SetBackdropBorderColor(unpack(COLORS.border))

                local artwork = iconPlate:CreateTexture(nil, "ARTWORK")
                artwork:SetPoint("TOPLEFT", iconPlate, "TOPLEFT", 0, 0)
                artwork:SetPoint("BOTTOMRIGHT", iconPlate, "BOTTOMRIGHT", 25, -25)
                artwork:SetTexCoord(0.08, 0.92, 0.08, 0.92)
                artwork:SetTexture(raid.icon or self:GetLFRRaidArtwork(raidID)
                    or "Interface\\Icons\\INV_Misc_Map_01")

                local title = self:CreateDashboardLabel(card, raid.name, "GameFontNormal",
                    { "TOPLEFT", card, "TOPLEFT", 88, -16 }, COLORS.text)
                title:SetJustifyH("LEFT")
                local summary = self:CreateDashboardLabel(card, "", "GameFontHighlightSmall",
                    { "TOPLEFT", card, "TOPLEFT", 88, -36 }, COLORS.muted)
                summary:SetJustifyH("LEFT")

                local badge = CreateFrame("Frame", nil, card, "BackdropTemplate")
                badge:SetSize(54, 20)
                badge:SetPoint("TOPRIGHT", card, "TOPRIGHT", -12, -14)
                badge:SetBackdrop(CARD_BACKDROP)
                badge:SetBackdropColor(unpack(COLORS.background))
                badge:SetBackdropBorderColor(unpack(COLORS.border))
                local badgeText = badge:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                badgeText:SetPoint("CENTER", badge, "CENTER", 0, 0)
                badgeText:SetTextColor(unpack(COLORS.muted))

                local track = CreateFrame("Frame", nil, card, "BackdropTemplate")
                track:SetHeight(8)
                track:SetPoint("TOPLEFT", card, "TOPLEFT", 88, -56)
                track:SetPoint("TOPRIGHT", card, "TOPRIGHT", -14, -56)
                track:SetBackdrop(CARD_BACKDROP)
                track:SetBackdropColor(unpack(COLORS.background))
                track:SetBackdropBorderColor(unpack(COLORS.border))

                local fill = track:CreateTexture(nil, "ARTWORK")
                fill:SetPoint("TOPLEFT", track, "TOPLEFT", 1, -1)
                fill:SetPoint("BOTTOMLEFT", track, "BOTTOMLEFT", 1, 1)
                fill:SetWidth(0)
                fill:SetColorTexture(unpack(COLORS.accent))

                local wingWash = card:CreateTexture(nil, "BACKGROUND")
                wingWash:SetPoint("TOPLEFT", card, "TOPLEFT", 12, -80)
                wingWash:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -12, 10)
                wingWash:SetColorTexture(0.028, 0.038, 0.055, 0.9)

                local wingIDs = {}
                for wingID in pairs(raid.wings) do
                    table.insert(wingIDs, wingID)
                end
                table.sort(wingIDs)

                local wingRows = {}
                for _, wingID in ipairs(wingIDs) do
                    local pip = card:CreateTexture(nil, "OVERLAY")
                    pip:SetSize(7, 7)
                    pip:SetColorTexture(unpack(COLORS.muted))

                    wingRows[#wingRows + 1] = {
                        id = wingID,
                        pip = pip,
                        name = self:CreateDashboardLabel(card, raid.wings[wingID].name, "GameFontHighlightSmall",
                            { "TOPLEFT", card, "TOPLEFT", 32, 0 }, COLORS.muted),
                        state = self:CreateDashboardLabel(card, "Missing", "GameFontHighlightSmall",
                            { "TOPRIGHT", card, "TOPRIGHT", -22, 0 }, COLORS.muted),
                    }
                end

                section.raids[#section.raids + 1] = {
                    id = raidID,
                    frame = card,
                    stripe = stripe,
                    title = title,
                    summary = summary,
                    badge = badge,
                    badgeText = badgeText,
                    track = track,
                    fill = fill,
                    wingRows = wingRows,
                }
            end

            sections[#sections + 1] = section
        end
    end

    local activeSection
    local function SetActiveSection(section, scrollToSection)
        activeSection = section
        for _, entry in ipairs(sections) do
            entry.navigationButton.lfrActive = entry == section
            StyleExpansionButton(entry.navigationButton, false)
        end

        if scrollToSection then
            local target = math.min(section.scrollY or 0, scroll:GetVerticalScrollRange())
            scroll:SetVerticalScroll(target)
            scroll:UpdateModernScrollBar()
        end
    end

    for index, section in ipairs(sections) do
        local targetSection = section
        local navigationButton = CreateFrame("Button", nil, expansionSidebar, "BackdropTemplate")
        navigationButton:SetSize(
            EXPANSION_SIDEBAR_WIDTH - 16 - WAYPOINT_BUTTON_WIDTH - 6,
            EXPANSION_NAV_ROW_HEIGHT)
        navigationButton:SetPoint("TOPLEFT", expansionSidebar, "TOPLEFT", 8,
            -38 - (index - 1) * (EXPANSION_NAV_ROW_HEIGHT + EXPANSION_NAV_ROW_GAP))
        navigationButton:SetBackdrop(CARD_BACKDROP)
        navigationButton.lfrActive = false
        StyleExpansionButton(navigationButton, false)

        local navigationTitle = self:CreateDashboardLabel(navigationButton, section.name,
            "GameFontNormalSmall", { "TOPLEFT", navigationButton, "TOPLEFT", 8, -6 }, COLORS.text)
        navigationTitle:SetWidth(navigationButton:GetWidth() - 16)
        navigationTitle:SetJustifyH("LEFT")
        section.navigationSummary = self:CreateDashboardLabel(navigationButton, "0%  0 wings",
            "GameFontHighlightSmall", { "BOTTOMLEFT", navigationButton, "BOTTOMLEFT", 8, 5 },
            COLORS.muted)
        section.navigationSummary:SetWidth(navigationButton:GetWidth() - 16)
        section.navigationSummary:SetJustifyH("LEFT")

        section.navigationButton = navigationButton
        navigationButton:SetScript("OnEnter", function(widget)
            StyleExpansionButton(widget, true)
        end)
        navigationButton:SetScript("OnLeave", function(widget)
            StyleExpansionButton(widget, false)
        end)
        navigationButton:SetScript("OnClick", function()
            SetActiveSection(targetSection, true)
        end)

        local waypointButton = CreateWaypointButton(self, expansionSidebar, section.waypoint)
        if waypointButton then
            waypointButton:SetPoint("LEFT", navigationButton, "RIGHT", 6, 0)
        end
    end

    if sections[1] then
        SetActiveSection(sections[1], false)
    end

    scroll:HookScript("OnVerticalScroll", function(_, offset)
        if not (sections[1] and sections[1].scrollY) then
            return
        end
        local sectionAtTop = sections[1]
        for _, section in ipairs(sections) do
            if section.scrollY <= offset + 16 then
                sectionAtTop = section
            else
                break
            end
        end
        if sectionAtTop ~= activeSection then
            SetActiveSection(sectionAtTop, false)
        end
    end)

    local function Layout(width)
        local cardWidth = math.max(width, 1)
        local yOffset = 8

        for _, section in ipairs(sections) do
            section.scrollY = yOffset
            section.heading:ClearAllPoints()
            section.heading:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -yOffset)
            section.summary:ClearAllPoints()
            section.summary:SetPoint("TOPRIGHT", content, "TOPRIGHT", -2, -yOffset - 2)
            section.rule:ClearAllPoints()
            section.rule:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -yOffset - 24)
            section.rule:SetPoint("TOPRIGHT", content, "TOPRIGHT", 0, -yOffset - 24)
            yOffset = yOffset + 36

            for _, raidCard in ipairs(section.raids) do
                local rowHeight = 102 + #raidCard.wingRows * 20
                raidCard.frame:SetSize(cardWidth, rowHeight)
                raidCard.frame:ClearAllPoints()
                raidCard.frame:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -yOffset)

                local textWidth = math.max(cardWidth - 172, 1)
                raidCard.title:SetWidth(textWidth)
                raidCard.summary:SetWidth(textWidth)
                for wingIndex, row in ipairs(raidCard.wingRows) do
                    local rowY = -90 - (wingIndex - 1) * 20
                    row.pip:ClearAllPoints()
                    row.pip:SetPoint("TOPLEFT", raidCard.frame, "TOPLEFT", 22, rowY - 3)
                    row.name:ClearAllPoints()
                    row.name:SetPoint("TOPLEFT", raidCard.frame, "TOPLEFT", 36, rowY)
                    row.name:SetWidth(math.max(cardWidth - 150, 1))
                    row.name:SetJustifyH("LEFT")
                    row.state:ClearAllPoints()
                    row.state:SetPoint("TOPRIGHT", raidCard.frame, "TOPRIGHT", -22, rowY)
                end

                yOffset = yOffset + rowHeight + 12
            end
            yOffset = yOffset + 10
        end

        content:SetSize(width, math.max(yOffset, 1))
        scroll:UpdateScrollChildRect()
        if activeSection then
            scroll:SetVerticalScroll(math.min(activeSection.scrollY, scroll:GetVerticalScrollRange()))
        end
        scroll.UpdateModernScrollBar()
    end

    function self:RefreshLFRData()
        for _, section in ipairs(sections) do
            local expansionCollected = 0
            local expansionTotal = 0
            for _, raidCard in ipairs(section.raids) do
                local collection = lfrCollected and lfrCollected[raidCard.id]
                local collectedCount = 0
                for _, row in ipairs(raidCard.wingRows) do
                    local collected = collection and collection.wings and collection.wings[row.id] == true
                    if collected then
                        collectedCount = collectedCount + 1
                        row.state:SetText("Collected")
                        row.state:SetTextColor(unpack(COLORS.green))
                        row.name:SetTextColor(unpack(COLORS.text))
                        row.pip:SetColorTexture(unpack(COLORS.green))
                    else
                        row.state:SetText("Missing")
                        row.state:SetTextColor(unpack(COLORS.muted))
                        row.name:SetTextColor(unpack(COLORS.muted))
                        row.pip:SetColorTexture(0.35, 0.42, 0.5, 1)
                    end
                end

                local totalWings = #raidCard.wingRows
                local complete = totalWings > 0 and collectedCount == totalWings
                expansionCollected = expansionCollected + collectedCount
                expansionTotal = expansionTotal + totalWings
                local progress = totalWings > 0 and collectedCount / totalWings or 0
                raidCard.frame.lfrComplete = complete
                if complete then
                    raidCard.summary:SetText("All wings collected")
                    raidCard.summary:SetTextColor(unpack(COLORS.green))
                else
                    raidCard.summary:SetText(("%d of %d wings"):format(collectedCount, totalWings))
                    raidCard.summary:SetTextColor(unpack(COLORS.muted))
                end
                raidCard.badgeText:SetText(("%d/%d"):format(collectedCount, totalWings))
                raidCard.badgeText:SetTextColor(unpack(complete and COLORS.green or COLORS.text))
                raidCard.badge:SetBackdropBorderColor(unpack(complete and COLORS.green or COLORS.border))
                raidCard.stripe:SetColorTexture(unpack(complete and COLORS.green or COLORS.accent))
                raidCard.fill:SetWidth(math.max(0, (raidCard.track:GetWidth() - 2) * progress))
                raidCard.fill:SetColorTexture(unpack(complete and COLORS.green or COLORS.accent))
                if not raidCard.frame:IsMouseOver() then
                    StyleCard(raidCard.frame, false, complete)
                end
            end

            local expansionProgress = expansionTotal > 0 and expansionCollected / expansionTotal or 0
            local expansionComplete = expansionTotal > 0 and expansionCollected == expansionTotal
            section.navigationSummary:SetText(("%d%%  %d/%d wings"):format(
                math.floor(expansionProgress * 100 + 0.5), expansionCollected, expansionTotal))
            section.navigationSummary:SetTextColor(
                unpack(expansionComplete and COLORS.green or COLORS.muted))
            section.summary:SetText(("%d%%  |  %d / %d wings"):format(
                math.floor(expansionProgress * 100 + 0.5), expansionCollected, expansionTotal))
            section.summary:SetTextColor(unpack(expansionComplete and COLORS.green or COLORS.muted))
        end
    end

    local function Resize(width)
        Layout(math.max(width - EXPANSION_SIDEBAR_WIDTH - EXPANSION_SIDEBAR_GAP - 16, 1))
        self:RefreshLFRData()
    end

    Resize(context.contentWidth)
    return Resize
end
