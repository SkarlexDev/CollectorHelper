local CollectorHelper = LibStub("AceAddon-3.0"):GetAddon("CollectorHelper")
local LFRGossipLib = assert(_G.LFRGossipLib, "CollectorHelper requires the LFRGossipLib addon")

-- ============================================================================
-- Initialize Database Fields
-- ============================================================================
--- Initializes internal database tables and runtime flags.
function CollectorHelper:InitDB()
    -- Persistent saved data tables
    self.db.lfrData           = {}
    self.db.gossipData        = {}
    self.db.news              = {}
    self.db.lockDownData      = {}
    self.db.itemIndexMap      = {}
    self.db.ahItems           = {}
    self.db.merchantBoeIndex  = {}

    -- Runtime flags / session state
    self.gossipUpdate      = false
    self.forceShowMerchant = false
    self.doAhTrack         = false
    self.isElvuiSLE        = false

    -- Initialize sub-systems
    LFRGossipLib:InitLFRData(self)
    LFRGossipLib:InitLFRGossipData(self)
    for _, raids in pairs(self.db.lfrData) do
        for raidID, raid in pairs(raids) do
            raid.icon = self:GetLFRRaidArtwork(raidID)
        end
    end
    self:InitNewsData()
end


-- ============================================================================
-- LFR raid lookup
-- ============================================================================
function CollectorHelper:GetLFRRaid(raidID)
    return LFRGossipLib:GetLFRRaid(self, raidID)
end