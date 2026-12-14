local CollectorHelper = LibStub("AceAddon-3.0"):GetAddon("CollectorHelper")
local SKLib = assert(_G.SKLib, "CollectorHelper requires SKLib")
local COLORS = CollectorHelper.DASHBOARD_COLORS

function CollectorHelper:InitDashboardOverview(page, context)
    local overviewScroll = CreateFrame("ScrollFrame", nil, page)
    overviewScroll:SetPoint("TOPLEFT", page, "TOPLEFT", 0, 0)
    overviewScroll:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -20, 0)

    local overview = CreateFrame("Frame", nil, overviewScroll)
    local initialWidth = math.max(context.contentWidth - 20, 1)
    overview:SetSize(initialWidth, 632)
    overviewScroll:SetScrollChild(overview)
    local scrollbar = SKLib.UI:ScrollbarBuilder({
        scrollFrame = overviewScroll,
        parent = page,
    })

    local hero = self:CreateDashboardBackdrop(overview, nil, initialWidth, 104,
        { "TOPLEFT", overview, "TOPLEFT", 0, 0 }, COLORS.panel)
    local heroStripe = self:CreateDashboardBackdrop(hero, nil, 3, 70,
        { "LEFT", hero, "LEFT", 0, 0 }, COLORS.accent)
    heroStripe:SetBackdropBorderColor(0, 0, 0, 0)

    local heroIcon = hero:CreateTexture(nil, "ARTWORK")
    heroIcon:SetSize(38, 38)
    heroIcon:SetPoint("LEFT", hero, "LEFT", 20, 0)
    heroIcon:SetTexture("Interface\\Icons\\INV_Misc_Star_02")
    self:CreateDashboardLabel(hero, "Your collection, one stop at a time.", "GameFontNormalLarge",
        { "TOPLEFT", hero, "TOPLEFT", 70, -23 }, COLORS.text)
    local playerName = UnitName("player") or "Collector"
    self:CreateDashboardLabel(hero, "Welcome back, " .. playerName .. ". Pick up where your next collection begins.",
        "GameFontHighlight", { "TOPLEFT", hero, "TOPLEFT", 70, -52 }, COLORS.muted)

    local statCard = self:CreateDashboardBackdrop(overview, nil, math.max(initialWidth - 16, 1), 78,
        { "TOPLEFT", overview, "TOPLEFT", 0, -128 }, COLORS.panel)
    local stripe = statCard:CreateTexture(nil, "ARTWORK")
    stripe:SetWidth(2)
    stripe:SetPoint("TOPLEFT", statCard, "TOPLEFT", 1, -12)
    stripe:SetPoint("BOTTOMLEFT", statCard, "BOTTOMLEFT", 1, 12)
    stripe:SetColorTexture(unpack(COLORS.accent))
    self:CreateDashboardLabel(statCard, "Recipes learned", "GameFontHighlightSmall",
        { "TOPLEFT", statCard, "TOPLEFT", 18, -11 }, COLORS.muted)
    local recipeCount = self:CreateDashboardLabel(statCard, "0", "GameFontNormalLarge",
        { "TOPLEFT", statCard, "TOPLEFT", 18, -29 }, COLORS.text)
    local detail = self:CreateDashboardLabel(statCard, "Across all characters", "GameFontHighlightSmall",
        { "BOTTOMLEFT", statCard, "BOTTOMLEFT", 18, 9 }, COLORS.accent)
    self.dashboardStats = { recipes = recipeCount }

    self:CreateDashboardLabel(overview, "Quick access", "GameFontNormal",
        { "TOPLEFT", overview, "TOPLEFT", 0, -228 }, COLORS.accent)

    local CARD_HEIGHT = 76
    local CARD_GAP = 12
    local CARD_ROW_GAP = 86

    local overviewCards = {
        self:CreateDashboardCard(overview, 0, -250, math.max((initialWidth - 12) / 2, 1), CARD_HEIGHT,
            "Interface\\Icons\\INV_Misc_Book_09", "Recipe journal",
            "Sync professions and browse character progress.",
            function() self:ShowDashboardPage("recipes") end),
        self:CreateDashboardCard(overview, 0, -250, math.max((initialWidth - 12) / 2, 1), CARD_HEIGHT,
            "Interface\\Icons\\INV_Misc_Coin_01", "Auction house list",
            "Review the items you still need to buy.",
            function()
                context.frame:Hide()
                self.ahFrame:Show()
            end),
        self:CreateDashboardCard(overview, 0, -250 - CARD_ROW_GAP, math.max((initialWidth - 12) / 2, 1), CARD_HEIGHT,
            "Interface\\Icons\\INV_Misc_Note_01", "Latest changes",
            ("See what changed in version %s."):format(self.version or "unknown"),
            function() self:ShowDashboardPage("news") end),
        self:CreateDashboardCard(overview, 0, -250 - CARD_ROW_GAP, math.max((initialWidth - 12) / 2, 1), CARD_HEIGHT,
            "Interface\\Icons\\Trade_Engineering", "Fine-tune your setup",
            "Adjust collection and merchant preferences.",
            function() self:ShowDashboardPage("settings") end),
        self:CreateDashboardCard(overview, 0, -250 - 2 * CARD_ROW_GAP, math.max((initialWidth - 12) / 2, 1), CARD_HEIGHT,
            "Interface\\Icons\\INV_Misc_Map_01", "LFR data",
            "Browse raid wings, track progress, and navigate to supported NPCs.",
            function() self:ShowDashboardPage("lfr") end),
    }

    local commandPanelTop = 250 + math.ceil(#overviewCards / 2) * CARD_ROW_GAP + CARD_GAP
    local commandPanel = self:CreateDashboardBackdrop(overview, nil, math.max(initialWidth - 16, 1), 168,
        { "TOPLEFT", overview, "TOPLEFT", 0, -commandPanelTop }, COLORS.panel)
    self:CreateDashboardLabel(commandPanel, "Slash commands", "GameFontNormal",
        { "TOPLEFT", commandPanel, "TOPLEFT", 14, -14 }, COLORS.accent)
    local commandNote = self:CreateDashboardLabel(commandPanel,
        "These legacy shortcuts remain supported. Their names and organization are planned for refactoring in a future update; until then, they work as described below.",
        "GameFontHighlightSmall", { "TOPLEFT", commandPanel, "TOPLEFT", 14, -36 }, COLORS.muted)
    commandNote:SetJustifyH("LEFT")
    commandNote:SetWordWrap(true)

    local commandLines = {}
    for _, entry in ipairs(self.SLASH_COMMANDS) do
        commandLines[#commandLines + 1] = "|cff54c9bb/ch " .. entry.cmd .. "|r  " .. entry.desc
    end
    local commandList = self:CreateDashboardLabel(commandPanel, table.concat(commandLines, "\n"),
        "GameFontHighlightSmall", { "TOPLEFT", commandPanel, "TOPLEFT", 14, -65 }, COLORS.text)
    commandList:SetJustifyH("LEFT")
    commandList:SetSpacing(2)

    return function(width)
        local overviewWidth = math.max(width - 20, 1)
        hero:SetWidth(overviewWidth)
        overview:SetWidth(overviewWidth)
        overview:SetHeight(math.max(page:GetHeight(), commandPanelTop + 176))
        overviewScroll:UpdateScrollChildRect()
        scrollbar:Update()
        statCard:SetWidth(overviewWidth)
        detail:SetWidth(math.max(overviewWidth - 31, 1))
        commandPanel:SetWidth(overviewWidth)
        commandNote:SetWidth(math.max(overviewWidth - 28, 1))
        commandList:SetWidth(math.max(overviewWidth - 28, 1))

        local cardWidth = math.max((overviewWidth - 12) / 2, 1)
        for index, card in ipairs(overviewCards) do
            local column = (index - 1) % 2
            local row = math.floor((index - 1) / 2)
            card:SetWidth(cardWidth)
            card:ClearAllPoints()
            card:SetPoint("TOPLEFT", overview, "TOPLEFT", column * (cardWidth + 12), -250 - row * CARD_ROW_GAP)
            card.titleText:SetWidth(math.max(cardWidth - 72, 1))
            card.descriptionText:SetWidth(math.max(cardWidth - 72, 1))
        end
    end
end

function CollectorHelper:RefreshDashboardStats()
    if not self.dashboardStats then return end

    local recipeCount = 0
    for _, characterData in pairs(recipeCollected or {}) do
        for _, professionData in pairs(characterData) do
            if type(professionData) == "table" then
                recipeCount = recipeCount + (tonumber(professionData.collected) or 0)
            end
        end
    end

    self.dashboardStats.recipes:SetText(tostring(recipeCount))
end
