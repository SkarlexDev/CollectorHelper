local CollectorHelper = LibStub("AceAddon-3.0"):GetAddon("CollectorHelper")
local SKLib = assert(_G.SKLib, "CollectorHelper requires SKLib")

local COLORS = CollectorHelper.DASHBOARD_COLORS

local PROFESSION_ICONS = {
    Alchemy = 136240,
    Blacksmithing = 136241,
    Cooking = 133971,
    Enchanting = 136244,
    Engineering = 136243,
    Herbalism = 136246,
    Inscription = 237171,
    Jewelcrafting = 134071,
    Leatherworking = 136247,
    Mining = 136248,
    Skinning = 134366,
    Tailoring = 136249,
}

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

function CollectorHelper:GetCurrentRecipeProfessions()
    local first, second, _, _, cooking = GetProfessions()
    local professions = {}
    local function AddProfession(professionIndex, category)
        if not professionIndex then return end
        local name, icon, _, _, _, _, tradeSkillID = GetProfessionInfo(professionIndex)
        if name then
            PROFESSION_ICONS[name] = icon
            professions[name] = {
                icon = icon,
                tradeSkillID = tradeSkillID,
                category = category,
            }
        end
    end
    AddProfession(first, "primary")
    AddProfession(second, "primary")
    AddProfession(cooking, "cooking")
    return professions
end

function CollectorHelper:CreateRecipeProfessionTile(details)
    local tile = CreatePanel(details, 1, 92)
    tile.icon = tile:CreateTexture(nil, "ARTWORK")
    tile.icon:SetSize(48, 48)
    tile.icon:SetPoint("BOTTOMLEFT", tile, "BOTTOMLEFT", 14, 14)

    tile.name = CreateLabel(tile, "", "GameFontNormal", { "TOPLEFT", tile, "TOPLEFT", 76, -12 })
    tile.name:SetTextColor(unpack(COLORS.text))
    tile.progress = CreateLabel(tile, "", "GameFontNormal", { "TOPLEFT", tile, "TOPLEFT", 76, -34 })
    tile.progress:SetTextColor(unpack(COLORS.muted))
    tile.progress:SetJustifyH("LEFT")
    tile.lastSync = CreateLabel(tile, "", "GameFontHighlightSmall",
        { "TOPLEFT", tile, "TOPLEFT", 76, -56 })
    tile.lastSync:SetTextColor(unpack(COLORS.muted))
    tile.lastSync:SetJustifyH("LEFT")

    tile.progressBar = CreateFrame("StatusBar", nil, tile)
    tile.progressBar:SetHeight(4)
    tile.progressBar:SetStatusBarTexture("Interface\\Buttons\\WHITE8x8")
    tile.progressBar:SetStatusBarColor(unpack(COLORS.accent))
    tile.progressBar:SetMinMaxValues(0, 1)
    tile.progressBar:SetValue(0)
    tile.progressBar:SetPoint("BOTTOMLEFT", tile, "BOTTOMLEFT", 76, 10)
    tile.progressBar.background = tile.progressBar:CreateTexture(nil, "BACKGROUND")
    tile.progressBar.background:SetAllPoints()
    tile.progressBar.background:SetColorTexture(unpack(COLORS.border))

    tile.sync = CreateButton(tile, 84, 28, "Sync")
    tile.sync:SetPoint("RIGHT", tile, "RIGHT", -14, 0)
    tile.sync:SetScript("OnEnter", function(button)
        if button.syncing then return end
        button:SetBackdropColor(unpack(COLORS.accentSoft))
        button:SetBackdropBorderColor(unpack(COLORS.accent))
        button.label:SetTextColor(unpack(COLORS.text))
    end)
    tile.sync:SetScript("OnLeave", function(button)
        if button.syncing and button.label:GetText() == "Synced" then
            button:SetBackdropColor(unpack(COLORS.green))
            return
        end
        button:SetBackdropColor(unpack(COLORS.panelHover))
        button:SetBackdropBorderColor(unpack(COLORS.border))
        button.label:SetTextColor(unpack(COLORS.text))
    end)
    tile.sync:SetScript("OnClick", function(button)
        if not button.tradeSkillID or button.syncing then return end

        button.syncing = true
        button.label:SetText("Syncing...")
        button:SetEnabled(false)
        C_TradeSkillUI.OpenTradeSkill(button.tradeSkillID)
        C_Timer.After(0.5, function()
            local synced = self:SyncProfessionData(button, button.professionName)
            if synced then
                button.label:SetText("Synced")
                button:SetBackdropColor(unpack(COLORS.green))
            else
                button.label:SetText("Try again")
            end

            self:RefreshDashboardRecipeJournal()
            self:RefreshDashboardStats()
            C_Timer.After(1.5, function()
                button.syncing = false
                button:SetEnabled(true)
                button.label:SetText("Sync")
                button:SetBackdropColor(unpack(COLORS.panelHover))
            end)
        end)
    end)

    tile.placeholder = CreateLabel(tile, "+", "GameFontNormalHuge",
        { "CENTER", tile, "CENTER", 0, 8 })
    tile.placeholder:SetTextColor(unpack(COLORS.accent))
    tile.placeholderText = CreateLabel(tile, "Empty profession slot", "GameFontHighlightSmall",
        { "CENTER", tile, "CENTER", 0, -22 })
    tile.placeholderText:SetTextColor(unpack(COLORS.muted))
    return tile
end

function CollectorHelper:EnsureRecipeProfessionTile(details, professionTiles, index)
    if not professionTiles[index] then
        professionTiles[index] = self:CreateRecipeProfessionTile(details)
    end
    return professionTiles[index]
end

function CollectorHelper:RefreshRecipeProfessionTiles(
    details, parent, professionTiles, characterData, currentProfessions, isCurrentCharacter)
    local primaryNames = {}
    local cookingName
    for professionName, data in pairs(characterData or {}) do
        local currentProfession = currentProfessions[professionName]
        if type(data) == "table" and (not isCurrentCharacter or currentProfession) then
            local isCooking = currentProfession and currentProfession.category == "cooking"
                or data.isCooking == true
                or strlower(professionName) == "cooking"
                or data.icon == PROFESSION_ICONS.Cooking
            if isCooking then
                cookingName = professionName
            else
                primaryNames[#primaryNames + 1] = professionName
            end
        end
    end
    table.sort(primaryNames)

    local detailWidth = details:GetWidth()
    if detailWidth <= 0 then
        detailWidth = parent:GetWidth() - 208
    end
    local tileWidth = math.max(detailWidth, 190)
    local TILE_HEIGHT = 92
    local TILE_GAP = 12
    local FIRST_TILE_Y = -78
    -- Keep two primary slots and one cooking slot stable even when a profession is missing.
    local COOKING_EXTRA_GAP = 20
    local slots = {
        { professionName = primaryNames[1], placeholder = "Empty profession slot", y = FIRST_TILE_Y },
        { professionName = primaryNames[2], placeholder = "Empty profession slot", y = FIRST_TILE_Y - (TILE_HEIGHT + TILE_GAP) },
        { professionName = cookingName, placeholder = "Empty cooking slot", y = FIRST_TILE_Y - 2 * (TILE_HEIGHT + TILE_GAP) - COOKING_EXTRA_GAP },
    }
    for index, slot in ipairs(slots) do
        local tile = self:EnsureRecipeProfessionTile(details, professionTiles, index)
        tile:SetSize(tileWidth, TILE_HEIGHT)
        local textWidth = math.max(tileWidth - 190, 1)
        tile.name:SetWidth(textWidth)
        tile.progress:SetWidth(textWidth)
        tile.lastSync:SetWidth(textWidth)
        tile.progressBar:SetWidth(textWidth)
        tile:ClearAllPoints()
        tile:SetPoint("TOPLEFT", details, "TOPLEFT", 0, slot.y)

        local professionName = slot.professionName
        local data = professionName and characterData[professionName]
        if data then
            local currentProfession = currentProfessions[professionName]
            data.isCooking = (currentProfession and currentProfession.category == "cooking")
                or data.isCooking == true
            tile.name:SetText(professionName)
            local collected = tonumber(data.collected) or 0
            local total = tonumber(data.total) or 0
            tile.progress:SetText(string.format("%d / %d recipes learned", collected, total))
            tile.lastSync:SetText("Last synced: " .. (data.lastSync or "Not synced"))
            tile.progressBar:SetMinMaxValues(0, math.max(total, 1))
            tile.progressBar:SetValue(math.min(collected, total))
            tile.icon:SetTexture(data.icon or (currentProfession and currentProfession.icon)
                or PROFESSION_ICONS[professionName] or 134400)
            tile.placeholder:Hide()
            tile.placeholderText:Hide()
            tile.name:Show()
            tile.progress:Show()
            tile.lastSync:Show()
            tile.icon:Show()
            tile.progressBar:Show()
            tile.sync.professionName = professionName
            tile.sync.tradeSkillID = currentProfession and currentProfession.tradeSkillID
            tile.sync.iconTexture = currentProfession and currentProfession.icon or data.icon
            tile.sync:SetShown(tile.sync.tradeSkillID ~= nil)
        else
            tile.name:Hide()
            tile.progress:Hide()
            tile.lastSync:Hide()
            tile.icon:Hide()
            tile.progressBar:Hide()
            tile.sync:Hide()
            tile.placeholder:Show()
            tile.placeholderText:SetText(slot.placeholder)
            tile.placeholderText:Show()
        end
        tile:Show()
    end

    for index = #slots + 1, #professionTiles do
        professionTiles[index]:Hide()
    end
end
