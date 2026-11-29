local CollectorHelper = LibStub("AceAddon-3.0"):GetAddon("CollectorHelper")
local COLORS = CollectorHelper.COLORS or {}

local LOCKED_RAID_DIFFICULTIES = {
    [7] = true,
    [17] = true,
}

local WING_OPTION_HEIGHT = 16
local WING_OPTION_GAP = 3
local COMPLETED_ICON = 130751
local COLLECT_CHECKBOX_SIZE = 22

local function GetGossipChildren()
    local greetingPanel = GossipFrame and GossipFrame.GreetingPanel
    local scrollBox = greetingPanel and greetingPanel.ScrollBox
    local scrollTarget = scrollBox and scrollBox.ScrollTarget
    if not scrollTarget then
        return {}
    end

    return { scrollTarget:GetChildren() }
end

local function GetGossipOptionID(child)
    if not child.GetData then
        return nil
    end

    local data = child:GetData()
    return data and data.info and data.info.gossipOptionID
end

local function ResolveNpcGossipData(gossipData, children)
    local optionIDs = {}
    for _, child in ipairs(children) do
        local optionID = GetGossipOptionID(child)
        if optionID then
            optionIDs[optionID] = true
        end
    end

    local npcIDs = {}
    for npcID in pairs(gossipData or {}) do
        table.insert(npcIDs, npcID)
    end
    table.sort(npcIDs, function(left, right)
        return tostring(left) < tostring(right)
    end)

    local bestMatchCount = 0
    local bestMatch
    for _, npcID in ipairs(npcIDs) do
        local candidate = gossipData[npcID]
        local matchCount = 0
        for optionID in pairs(optionIDs) do
            if candidate[optionID] then
                matchCount = matchCount + 1
            end
        end

        if matchCount > bestMatchCount then
            bestMatch = candidate
            bestMatchCount = matchCount
        end
    end

    return bestMatch
end

local function HideWingControls(children)
    for _, child in ipairs(children) do
        if child.LFRCollectButton then
            child.LFRCollectButton:Hide()
        end
        child.LFRGossipRef = nil
        child.LFRWingName = nil
        child.LFRBossTooltipLines = nil
    end
end

-- ============================================================================
-- Set lockdown data
-- ============================================================================
function CollectorHelper:GenerateLockDownData()
    for instanceIndex = 1, GetNumSavedInstances() do
        local _, _, _, difficultyID, locked, _, _, isRaid, _, _, numEncounters, _, _, instanceID =
            GetSavedInstanceInfo(instanceIndex)

        if isRaid and LOCKED_RAID_DIFFICULTIES[difficultyID] and locked then
            self.db.lockDownData[instanceID] = {}
            for encounterIndex = 1, numEncounters do
                local _, _, killed = GetSavedInstanceEncounterInfo(instanceIndex, encounterIndex)
                self.db.lockDownData[instanceID][encounterIndex] = killed
            end
        end
    end
end

local function GetWingProgress(addon, gossipRef, wing)
    local lockedEncounters = addon.db.lockDownData[gossipRef.raidID]
    local progress = {
        killed = 0,
        total = #wing.bosses,
        collected = false,
        bossLines = {},
    }

    for _, boss in ipairs(wing.bosses) do
        if lockedEncounters and lockedEncounters[boss.index] then
            progress.killed = progress.killed + 1
            table.insert(progress.bossLines, addon:TextCFormat(COLORS.red, boss.bossName))
        else
            table.insert(progress.bossLines, boss.bossName)
        end
    end

    local collection = lfrCollected and lfrCollected[gossipRef.raidID]
    progress.collected = collection and collection.wings and collection.wings[gossipRef.wingID] or false

    return progress
end

local function EnsureWingControls(addon, child)
    local checkButton = child.LFRCollectButton
    if not checkButton then
        checkButton = CreateFrame("CheckButton", nil, child, "UICheckButtonTemplate")
        checkButton:SetSize(COLLECT_CHECKBOX_SIZE, COLLECT_CHECKBOX_SIZE)
        checkButton:SetPoint("RIGHT", child, "RIGHT", -8, 0)
        child.LFRCollectButton = checkButton

        checkButton:SetScript("OnClick", function()
            local gossipRef = child.LFRGossipRef
            local collection = gossipRef and lfrCollected and lfrCollected[gossipRef.raidID]
            local wings = collection and collection.wings
            if not wings then
                return
            end

            wings[gossipRef.wingID] = not wings[gossipRef.wingID]
            addon:UpdateLfrGossip(addon.activeLfrNpc)
            if addon.RefreshLFRData then
                addon:RefreshLFRData()
            end
        end)

        checkButton:SetScript("OnEnter", function(button)
            local action = button:GetChecked() and "Unmark as collected" or "Mark as collected"
            GameTooltip:SetOwner(button, "ANCHOR_TOPRIGHT")
            GameTooltip:SetText(action, 1, 1, 1)
            GameTooltip:AddLine("Personal collection tracker", nil, nil, nil, true)
            GameTooltip:Show()
        end)
        checkButton:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)
    end
    checkButton:Show()

    child:SetScript("OnEnter", function()
        if not child.LFRBossTooltipLines then
            return
        end

        GameTooltip:SetOwner(GossipFrame, "ANCHOR_RIGHT", 0, -34)
        GameTooltip:SetText(child.LFRWingName, 1, 1, 1)
        for _, line in ipairs(child.LFRBossTooltipLines) do
            GameTooltip:AddLine(line, nil, nil, nil, true)
        end
        GameTooltip:Show()
    end)
    child:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
end

local function UpdateWingOption(addon, child, gossipRef, wing)
    local progress = GetWingProgress(addon, gossipRef, wing)
    local displayText = "[" .. progress.killed .. "/" .. progress.total .. "] " .. wing.name

    if progress.killed > 0 and progress.killed < progress.total and not progress.collected then
        displayText = addon:TextCFormat(COLORS.yellow, displayText)
    end

    if child.Icon then
        if not child.LFROriginalIconCaptured then
            child.LFROriginalIconTexture = child.Icon:GetTexture()
            child.LFROriginalIconCaptured = true
        end

        if progress.killed == progress.total then
            child.Icon:SetTexture(COMPLETED_ICON)
        else
            child.Icon:SetTexture(child.LFROriginalIconTexture)
        end
    end
    if progress.killed == progress.total and not progress.collected then
        displayText = addon:TextCFormat(COLORS.green, displayText)
    elseif progress.collected then
        displayText = addon:TextCFormat(COLORS.red, displayText)
    end

    child:SetText(displayText)
    child:SetHeight(WING_OPTION_HEIGHT)
    child.LFRGossipRef = gossipRef
    child.LFRWingName = wing.name
    child.LFRBossTooltipLines = progress.bossLines
    EnsureWingControls(addon, child)
    child.LFRCollectButton:SetChecked(progress.collected)
end

local function LayoutWingOptions(children, npcGossipData, lfrData)
    local previousWingOption

    for _, child in ipairs(children) do
        local optionID = GetGossipOptionID(child)
        local gossipRef = optionID and npcGossipData[optionID]
        local raid = gossipRef and lfrData[gossipRef.raidID]
        local wing = raid and raid.wings and raid.wings[gossipRef.wingID]

        if wing then
            if previousWingOption then
                child:ClearAllPoints()
                child:SetPoint("TOPLEFT", previousWingOption, "BOTTOMLEFT", 0, -WING_OPTION_GAP)
            end
            previousWingOption = child
        end
    end
end

-- ============================================================================
-- Resolve the current NPC's LFR options and update the gossip entries
-- ============================================================================
function CollectorHelper:GossipLfr()
    if not self.db then
        return
    end

    self.db.lockDownData = {}
    self:GenerateLockDownData()

    local children = GetGossipChildren()
    local npcGossipData = ResolveNpcGossipData(self.db.gossipData, children)
    if not npcGossipData then
        self.activeLfrNpc = nil
        self.gossipUpdate = false
        HideWingControls(children)
        GameTooltip:Hide()
        return
    end

    self.activeLfrNpc = npcGossipData
    self:UpdateLfrGossip(npcGossipData)
end

-- ============================================================================
-- Render progress and collection state for each supported wing
-- ============================================================================
function CollectorHelper:UpdateLfrGossip(npcGossipData)
    local children = GetGossipChildren()
    HideWingControls(children)
    self.gossipUpdate = false

    if not npcGossipData then
        self.activeLfrNpc = nil
        return
    end

    self.activeLfrNpc = npcGossipData
    for _, child in ipairs(children) do
        local optionID = GetGossipOptionID(child)
        local gossipRef = optionID and npcGossipData[optionID]
        local raid = gossipRef and self.db.lfrData[gossipRef.raidID]
        local wing = raid and raid.wings and raid.wings[gossipRef.wingID]

        if wing then
            self.gossipUpdate = true
            UpdateWingOption(self, child, gossipRef, wing)
        end
    end

    LayoutWingOptions(children, npcGossipData, self.db.lfrData)

    if not self.gossipUpdate then
        self.activeLfrNpc = nil
        GameTooltip:Hide()
    end
end
