local CollectorHelper = LibStub("AceAddon-3.0"):GetAddon("CollectorHelper")
local SKLib = assert(_G.SKLib, "CollectorHelper requires SKLib")

local COLORS = CollectorHelper.DASHBOARD_COLORS

local function CreateLabel(parent, text, font, point)
    return SKLib.UI:FontBuilder({
        parent = parent,
        template = font or "GameFontNormal",
        point = point,
        text = text or "",
    })
end

local function CreatePanel(parent, width, height)
    local frame = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    frame:SetSize(width, height)
    frame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    frame:SetBackdropColor(unpack(COLORS.panel))
    frame:SetBackdropBorderColor(unpack(COLORS.border))
    return frame
end

local function CreateButton(parent, width, height, text)
    local button = CreateFrame("Button", nil, parent, "BackdropTemplate")
    button:SetSize(width, height)
    button:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    button:SetBackdropColor(unpack(COLORS.panelHover))
    button:SetBackdropBorderColor(unpack(COLORS.border))
    button.label = CreateLabel(button, text, "GameFontNormal", { "CENTER", button, "CENTER", 0, 0 })
    button.label:SetTextColor(unpack(COLORS.text))
    button:SetScript("OnEnter", function(widget)
        widget:SetBackdropColor(unpack(COLORS.panelRaised))
        widget:SetBackdropBorderColor(unpack(COLORS.accentSoft))
    end)
    button:SetScript("OnLeave", function(widget)
        widget:SetBackdropColor(unpack(COLORS.panelHover))
        widget:SetBackdropBorderColor(unpack(COLORS.border))
    end)
    return button
end

function CollectorHelper:InitDashboardRecipeJournal(parent)
    local title = CreateLabel(parent, "Recipe journal", "GameFontNormalLarge",
        { "TOPLEFT", parent, "TOPLEFT", 0, -4 })
    title:SetTextColor(unpack(COLORS.text))

    local subtitle = CreateLabel(parent, "Profession progress, organized by character.",
        "GameFontHighlight", { "TOPLEFT", title, "BOTTOMLEFT", 0, -7 })
    subtitle:SetTextColor(unpack(COLORS.muted))

    local characterHeader = CreateLabel(parent, "Characters", "GameFontNormal",
        { "TOPLEFT", parent, "TOPLEFT", 0, -50 })
    characterHeader:SetTextColor(unpack(COLORS.accent))

    local characterScroll = CreateFrame("ScrollFrame", nil, parent)
    characterScroll:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, -72)
    characterScroll:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 0, 0)
    characterScroll:SetWidth(156)

    local characterContent = CreateFrame("Frame", nil, characterScroll)
    characterContent:SetSize(156, 1)
    characterScroll:SetScrollChild(characterContent)
    local characterScrollbar = SKLib.UI:ScrollbarBuilder({
        scrollFrame = characterScroll,
        parent = parent,
    })

    local details = CreateFrame("Frame", nil, parent)
    details:SetPoint("TOPLEFT", parent, "TOPLEFT", 196, -96)
    details:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -8, 0)

    local selectedCharacter
    local characterButtons = {}
    local professionTiles = {}

    local detailTitle = CreateLabel(details, "", "GameFontNormalLarge",
        { "TOPLEFT", details, "TOPLEFT", 0, 0 })
    detailTitle:SetTextColor(unpack(COLORS.text))
    local detailSubtitle = CreateLabel(details, "", "GameFontHighlightSmall",
        { "TOPLEFT", detailTitle, "BOTTOMLEFT", 0, -6 })
    detailSubtitle:SetTextColor(unpack(COLORS.muted))
    local primaryHeader = CreateLabel(details, "Primary professions", "GameFontNormal",
        { "TOPLEFT", details, "TOPLEFT", 0, -58 })
    primaryHeader:SetTextColor(unpack(COLORS.accent))
    local cookingHeader = CreateLabel(details, "Cooking", "GameFontNormal",
        { "TOPLEFT", details, "TOPLEFT", 0, -286 })
    cookingHeader:SetTextColor(unpack(COLORS.accent))

    local deleteButton = CreateButton(details, 108, 28, "Delete data")
    deleteButton:SetPoint("TOPRIGHT", details, "TOPRIGHT", 0, 2)
    --deleteButton.label:SetFont(SKLib.Theme.fonts.interface, SKLib.Theme.typography.small, "")
    deleteButton.label:SetTextColor(1, 0.58, 0.52)
    deleteButton:SetBackdropColor(unpack(COLORS.panel))
    deleteButton:SetScript("OnEnter", function(widget)
        widget:SetBackdropColor(0.25, 0.10, 0.12, 1)
        widget:SetBackdropBorderColor(0.78, 0.29, 0.30, 1)
        widget.label:SetTextColor(1, 0.76, 0.72)
    end)
    deleteButton:SetScript("OnLeave", function(widget)
        widget:SetBackdropColor(unpack(COLORS.panel))
        widget:SetBackdropBorderColor(unpack(COLORS.border))
        widget.label:SetTextColor(1, 0.58, 0.52)
    end)
    deleteButton:SetScript("OnClick", function()
        if selectedCharacter then
            StaticPopup_Show("COLLECTORHELPER_DELETE_RECIPE_DATA", selectedCharacter, nil, selectedCharacter)
        end
    end)

    -- Empty state overlay
    local emptyState = CreateFrame("Frame", nil, details, "BackdropTemplate")
    emptyState:SetAllPoints(details)
    emptyState:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    emptyState:SetBackdropColor(unpack(COLORS.panel))
    emptyState:SetBackdropBorderColor(unpack(COLORS.border))
    local emptyIcon = emptyState:CreateTexture(nil, "ARTWORK")
    emptyIcon:SetSize(48, 48)
    emptyIcon:SetPoint("CENTER", emptyState, "CENTER", 0, 20)
    emptyIcon:SetTexture(CollectorHelper.ICONS and CollectorHelper.ICONS.CATEGORY.empty or "Interface\\Icons\\INV_Misc_QuestionMark")
    local emptyLabel = CreateLabel(emptyState, "No character data yet", "GameFontNormal",
        { "CENTER", emptyState, "CENTER", 0, -20 })
    emptyLabel:SetTextColor(unpack(COLORS.muted))
    local emptySub = CreateLabel(emptyState, "Open the dashboard and visit a profession trainer to begin tracking recipes.",
        "GameFontHighlightSmall", { "CENTER", emptyState, "CENTER", 0, -44 })
    emptySub:SetTextColor(unpack(COLORS.muted))
    emptySub:SetWidth(300)
    emptySub:SetJustifyH("CENTER")
    emptySub:SetWordWrap(true)
    emptyState:Hide()

    -- Reuse character buttons and size them to wrapped names to avoid truncation.
    local function RefreshCharacters()
        local names = {}
        for characterName in pairs(recipeCollected or {}) do
            names[#names + 1] = characterName
        end
        table.sort(names)

        if not selectedCharacter or not recipeCollected[selectedCharacter] then
            selectedCharacter = self.player
            if not selectedCharacter or not recipeCollected[selectedCharacter] then
                selectedCharacter = names[1]
            end
        end

        local buttonWidth = characterContent:GetWidth() - 2
        local yOffset = 0
        for index, characterName in ipairs(names) do
            local button = characterButtons[index]
            if not button then
                button = CreateButton(characterContent, buttonWidth, 36, "")
                characterButtons[index] = button
                button.label:ClearAllPoints()
                button.label:SetPoint("LEFT", button, "LEFT", 9, 0)
                button.label:SetWidth(buttonWidth - 18)
                button.label:SetJustifyH("LEFT")
                button.label:SetWordWrap(true)
                button:SetScript("OnEnter", function(widget)
                    widget:SetBackdropColor(unpack(COLORS.panelRaised))
                    widget:SetBackdropBorderColor(unpack(COLORS.accentSoft))
                    widget.label:SetTextColor(unpack(COLORS.accent))
                end)
                button:SetScript("OnLeave", function(widget)
                    local selected = widget.characterName == selectedCharacter
                    widget:SetBackdropColor(unpack(selected and COLORS.panelHover or COLORS.panel))
                    widget:SetBackdropBorderColor(unpack(selected and COLORS.accent or COLORS.border))
                    widget.label:SetTextColor(unpack(selected and COLORS.text or COLORS.muted))
                end)
                button:SetScript("OnClick", function(widget)
                    selectedCharacter = widget.characterName
                    self:RefreshDashboardRecipeJournal()
                end)
            end

            button.characterName = characterName
            button:SetWidth(buttonWidth)
            button.label:SetWidth(buttonWidth - 18)
            button.label:SetText(characterName)
            button.label:SetTextColor(unpack(characterName == selectedCharacter and COLORS.text or COLORS.muted))
            local buttonHeight = math.max(36, button.label:GetStringHeight() + 12)
            button:SetHeight(buttonHeight)
            button:ClearAllPoints()
            button:SetPoint("TOPLEFT", characterContent, "TOPLEFT", 0, -yOffset)
            button:SetBackdropColor(unpack(characterName == selectedCharacter and COLORS.panelHover or COLORS.panel))
            button:SetBackdropBorderColor(unpack(characterName == selectedCharacter and COLORS.accent or COLORS.border))
            button:Show()
            yOffset = yOffset + buttonHeight + 6
        end

        for index = #names + 1, #characterButtons do
            characterButtons[index]:Hide()
        end
        characterContent:SetHeight(math.max(yOffset - 6, 1))
        characterScroll:UpdateScrollChildRect()
        characterScrollbar:Update()
        if #names == 0 then
            selectedCharacter = nil
        end
    end

    if not StaticPopupDialogs.COLLECTORHELPER_DELETE_RECIPE_DATA then
        StaticPopupDialogs.COLLECTORHELPER_DELETE_RECIPE_DATA = {
            text = "Delete recipe data for %s?",
            button1 = YES,
            button2 = NO,
            OnAccept = function(_, characterName)
                if characterName == self.player then
                    recipeCollected[characterName] = nil
                    selectedCharacter = characterName
                    self:initializeRecipesCollected()
                    return
                end

                recipeCollected[characterName] = nil
                if selectedCharacter == characterName then
                    selectedCharacter = nil
                end
                self:RefreshDashboardRecipeJournal()
                self:RefreshDashboardStats()
            end,
            timeout = 0,
            whileDead = true,
            hideOnEscape = true,
            preferredIndex = 3,
        }
    end

    -- Render two primary profession slots and one separate Cooking slot.
    function self:RefreshDashboardRecipeJournal()
        RefreshCharacters()
        local characterData = selectedCharacter and recipeCollected[selectedCharacter]
        detailTitle:SetText(selectedCharacter or "No character data yet")
        deleteButton:SetShown(characterData ~= nil)

        local hasData = characterData ~= nil and next(characterData) ~= nil
        emptyState:SetShown(not hasData)

        local isCurrentCharacter = selectedCharacter == self.player
        detailSubtitle:SetText(isCurrentCharacter
            and "Select a profession tile to sync its latest recipe progress."
            or "Saved profession progress for this character.")

        local currentProfessions = isCurrentCharacter and self:GetCurrentRecipeProfessions() or {}
        self:RefreshRecipeProfessionTiles(
            details, parent, professionTiles, characterData, currentProfessions, isCurrentCharacter)
    end

    function self:SelectCurrentDashboardRecipeCharacter()
        if self.player and recipeCollected[self.player] then
            selectedCharacter = self.player
        end
        self:RefreshDashboardRecipeJournal()
    end

    self.dashboardRecipeJournal = parent
    self:RefreshDashboardRecipeJournal()
    parent:SetScript("OnSizeChanged", function()
        self:RefreshDashboardRecipeJournal()
    end)
end
