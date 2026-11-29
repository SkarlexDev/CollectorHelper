local CollectorHelper = LibStub("AceAddon-3.0"):GetAddon("CollectorHelper")
local COLORS = CollectorHelper.DASHBOARD_COLORS

local EXPANSION_ORDER = {
    { name = "Cataclysm", expansionID = 3 },
    { name = "Mists of Pandaria", expansionID = 4 },
    { name = "Warlords of Draenor", expansionID = 5 },
    { name = "Legion", expansionID = 6 },
    { name = "Battle for Azeroth", expansionID = 7 },
    { name = "Shadowlands", expansionID = 8 },
}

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

function CollectorHelper:GetLFRExpansionArtwork(expansionID)
    if not expansionID or not GetExpansionDisplayInfo then
        return nil
    end

    local expansionInfo = GetExpansionDisplayInfo(expansionID)
    local icon = expansionInfo and expansionInfo.logo
    return icon and icon ~= 0 and icon or nil
end

function CollectorHelper:InitDashboardLFR(page, context)
    self:CreateDashboardLabel(page, "LFR DATA & PROGRESS", "GameFontNormalLarge",
        { "TOPLEFT", page, "TOPLEFT", 0, -4 }, COLORS.text)
    self:CreateDashboardLabel(page, "Raid wings from the collection tracker, grouped by expansion.",
        "GameFontHighlight", { "TOPLEFT", page, "TOPLEFT", 0, -30 }, COLORS.muted)

    local expansions = {}
    local expansionsByName = {}
    for _, expansionInfo in ipairs(EXPANSION_ORDER) do
        local expansion = {
            name = expansionInfo.name,
            icon = self:GetLFRExpansionArtwork(expansionInfo.expansionID),
            raids = {},
        }
        expansions[#expansions + 1] = expansion
        expansionsByName[expansionInfo.name] = expansion
    end
    for raidID, raid in pairs(self.db.lfrData) do
        local expansion = expansionsByName[raid.expansion]
        if expansion then
            expansion.raids[#expansion.raids + 1] = raidID
        end
    end
    for _, expansion in ipairs(expansions) do
        table.sort(expansion.raids)
    end

    local scroll = CreateFrame("ScrollFrame", nil, page)
    scroll:SetPoint("TOPLEFT", page, "TOPLEFT", 0, -54)
    scroll:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", 0, 0)
    scroll:EnableMouseWheel(true)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(1, 1)
    scroll:SetScrollChild(content)
    self:CreateModernScrollBar(scroll)

    local sections = {}
    for _, expansion in ipairs(expansions) do
        local headingIcon = content:CreateTexture(nil, "ARTWORK")
        headingIcon:SetSize(254, 80) -- 254x24 is the size of the default expansion header texture
        headingIcon:SetTexture(expansion.icon or "Interface\\Icons\\INV_Misc_Map_01")

        local section = {
            icon = headingIcon,
            heading = self:CreateDashboardLabel(content, expansion.name, "GameFontNormal",
                { "TOPLEFT", content, "TOPLEFT", 32, 0 }, COLORS.accent),
            summary = self:CreateDashboardLabel(content, "", "GameFontHighlightSmall",
                { "TOPRIGHT", content, "TOPRIGHT", 0, 0 }, COLORS.muted),
            raids = {},
        }

        for _, raidID in ipairs(expansion.raids) do
            local raid = self.db.lfrData[raidID]
            if raid then
                local card = self:CreateDashboardBackdrop(content, nil, 1, 1,
                    { "TOPLEFT", content, "TOPLEFT", 0, 0 }, COLORS.panel)
                local artwork = card:CreateTexture(nil, "ARTWORK")
                artwork:SetSize(72, 72)
                artwork:SetPoint("TOPLEFT", card, "TOPLEFT", 12, -10)
                artwork:SetTexCoord(0.06, 0.94, 0.06, 0.94)
                artwork:SetTexture(raid.icon or self:GetLFRRaidArtwork(raidID)
                    or "Interface\\Icons\\INV_Misc_Map_01")

                local title = self:CreateDashboardLabel(card, raid.name, "GameFontNormal",
                    { "TOPLEFT", card, "TOPLEFT", 96, -13 }, COLORS.text)
                local summary = self:CreateDashboardLabel(card, "", "GameFontHighlightSmall",
                    { "TOPLEFT", card, "TOPLEFT", 96, -32 }, COLORS.muted)

                local track = CreateFrame("Frame", nil, card, "BackdropTemplate")
                track:SetHeight(6)
                track:SetPoint("TOPLEFT", card, "TOPLEFT", 96, -52)
                track:SetPoint("TOPRIGHT", card, "TOPRIGHT", -14, -52)
                track:SetBackdrop({
                    bgFile = "Interface\\Buttons\\WHITE8x8",
                    edgeFile = "Interface\\Buttons\\WHITE8x8",
                    edgeSize = 1,
                })
                track:SetBackdropColor(unpack(COLORS.background))
                track:SetBackdropBorderColor(unpack(COLORS.border))

                local fill = track:CreateTexture(nil, "ARTWORK")
                fill:SetPoint("TOPLEFT", track, "TOPLEFT", 1, -1)
                fill:SetPoint("BOTTOMLEFT", track, "BOTTOMLEFT", 1, 1)
                fill:SetWidth(0)
                fill:SetColorTexture(unpack(COLORS.accent))

                local wingIDs = {}
                for wingID in pairs(raid.wings or {}) do
                    table.insert(wingIDs, wingID)
                end
                table.sort(wingIDs)

                local wingRows = {}
                for _, wingID in ipairs(wingIDs) do
                    wingRows[#wingRows + 1] = {
                        id = wingID,
                        name = self:CreateDashboardLabel(card, raid.wings[wingID].name, "GameFontHighlightSmall",
                            { "TOPLEFT", card, "TOPLEFT", 14, 0 }, COLORS.muted),
                        state = self:CreateDashboardLabel(card, "NOT COLLECTED", "GameFontHighlightSmall",
                            { "TOPRIGHT", card, "TOPRIGHT", -14, 0 }, COLORS.muted),
                    }
                end

                section.raids[#section.raids + 1] = {
                    id = raidID,
                    frame = card,
                    artwork = artwork,
                    title = title,
                    summary = summary,
                    track = track,
                    fill = fill,
                    wingRows = wingRows,
                }
            end
        end

        if #section.raids > 0 then
            sections[#sections + 1] = section
        end
    end

    local function Layout(width)
        local cardWidth = math.max((width - 12) / 2, 1)
        local yOffset = 0

        for _, section in ipairs(sections) do
            section.heading:ClearAllPoints()
            section.heading:SetPoint("TOPLEFT", content, "TOPLEFT", 32, -yOffset)
            section.icon:ClearAllPoints()
            section.icon:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -yOffset - 2)
            section.summary:ClearAllPoints()
            section.summary:SetPoint("TOPRIGHT", content, "TOPRIGHT", -4, -yOffset)
            yOffset = yOffset + 28

            for firstRaid = 1, #section.raids, 2 do
                local firstCard = section.raids[firstRaid]
                local secondCard = section.raids[firstRaid + 1]
                local secondWingCount = secondCard and #secondCard.wingRows or 0
                local rowHeight = 96 + math.max(#firstCard.wingRows, secondWingCount) * 15

                for column = 0, 1 do
                    local raidCard = section.raids[firstRaid + column]
                    if raidCard then
                        raidCard.frame:SetSize(cardWidth, rowHeight)
                        raidCard.frame:ClearAllPoints()
                        raidCard.frame:SetPoint("TOPLEFT", content, "TOPLEFT",
                            column * (cardWidth + 12), -yOffset)
                        raidCard.title:SetWidth(math.max(cardWidth - 112, 1))
                        raidCard.summary:SetWidth(math.max(cardWidth - 112, 1))
                        for wingIndex, row in ipairs(raidCard.wingRows) do
                            local rowY = -84 - (wingIndex - 1) * 15
                            row.name:ClearAllPoints()
                            row.name:SetPoint("TOPLEFT", raidCard.frame, "TOPLEFT", 14, rowY)
                            row.name:SetWidth(math.max(cardWidth - 132, 1))
                            row.state:ClearAllPoints()
                            row.state:SetPoint("TOPRIGHT", raidCard.frame, "TOPRIGHT", -14, rowY)
                        end
                    end
                end

                yOffset = yOffset + rowHeight + 12
            end
            yOffset = yOffset + 8
        end

        content:SetSize(width, math.max(yOffset, 1))
        scroll:UpdateScrollChildRect()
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
                        row.state:SetText("COLLECTED")
                        row.state:SetTextColor(unpack(COLORS.green))
                        row.name:SetTextColor(unpack(COLORS.text))
                    else
                        row.state:SetText("NOT COLLECTED")
                        row.state:SetTextColor(unpack(COLORS.muted))
                        row.name:SetTextColor(unpack(COLORS.muted))
                    end
                end

                local totalWings = #raidCard.wingRows
                expansionCollected = expansionCollected + collectedCount
                expansionTotal = expansionTotal + totalWings
                local progress = totalWings > 0 and collectedCount / totalWings or 0
                raidCard.summary:SetText(("%d / %d wings"):format(collectedCount, totalWings))
                raidCard.fill:SetWidth(math.max(0, (raidCard.track:GetWidth() - 2) * progress))
                raidCard.fill:SetColorTexture(unpack(
                    totalWings > 0 and collectedCount == totalWings and COLORS.green or COLORS.accent))
            end

            local expansionProgress = expansionTotal > 0 and expansionCollected / expansionTotal or 0
            section.summary:SetText(("%d%% complete  |  %d / %d wings"):format(
                math.floor(expansionProgress * 100 + 0.5), expansionCollected, expansionTotal))
            section.summary:SetTextColor(unpack(
                expansionTotal > 0 and expansionCollected == expansionTotal and COLORS.green or COLORS.muted))
        end
    end

    local function Resize(width)
        Layout(math.max(width - 16, 1))
        self:RefreshLFRData()
    end

    Resize(context.contentWidth)
    return Resize
end
