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