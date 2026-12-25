local CollectorHelper = LibStub("AceAddon-3.0"):GetAddon("CollectorHelper")
local ICONS = CollectorHelper.ICONS or {}
CollectorHelper.ICONS = ICONS

-- Thematic collection icons (replaces generic INV_Misc_* placeholders).
-- Using Blizzard built-in icons so no custom media is required.

ICONS.NAV = {
    overview    = "Interface\\Icons\\INV_Misc_Star_02",      -- Collection overview
    tools       = "Interface\\Icons\\INV_Misc_Bag_10",        -- Collection tools
    recipes     = "Interface\\Icons\\INV_Misc_Book_09",       -- Recipe journal
    lfr         = "Interface\\Icons\\INV_Misc_Map_01",        -- LFR data
    settings    = "Interface\\Icons\\Trade_Engineering",      -- Preferences
    news        = "Interface\\Icons\\INV_Misc_Note_01",       -- What's new
    support     = "Interface\\Icons\\INV_Misc_GroupLooking",  -- Support
    theme       = "Interface\\Icons\\misc_rnrpaintbuttonup",   -- Theme / appearance
}

ICONS.CATEGORY = {
    mounts  = "Interface\\Icons\\Ability_Mount_Drake_DragonBlue",   -- Mounts
    pets    = "Interface\\Icons\\Ability_Hunter_BeastCall",         -- Battle pets
    toys    = "Interface\\Icons\\INV_Misc_Kitten_White",            -- Toys
    appear  = "Interface\\Icons\\INV_Misc_EngravedScripts",         -- Appearances / transmog
    recipes = "Interface\\Icons\\INV_Misc_Book_09",                 -- Recipes
    housing = "Interface\\Icons\\INV_Housing_Blueprint",            -- Housing
    gold    = "Interface\\Icons\\INV_Misc_Coin_01",                 -- Gold / cost
    ah      = "Interface\\Icons\\INV_Misc_Coin_02",                 -- Auction house
    empty   = "Interface\\Icons\\INV_Misc_QuestionMark",            -- Empty / no data
    search  = "Interface\\Icons\\INV_Misc_Spyglass_03",             -- Search / find
    add     = "Interface\\Buttons\\UI-Plus-Button",                 -- Add / create
    remove  = "Interface\\Buttons\\UI-Plus-MinusButton",            -- Remove / delete
}

ICONS.STATUS = {
    collected  = "Interface\\RaidFrame\\ReadyCheck-Ready",   -- Green check
    missing    = "Interface\\RaidFrame\\ReadyCheck-NotReady",-- Red X
    partial    = "Interface\\RaidFrame\\ReadyCheck-Waiting", -- Grey ?
    lock       = "Interface\\PetBattles\\DeadPetIcon",       -- Locked / unlearnable
    unknown    = "Interface\\Icons\\INV_Misc_QuestionMark",  -- Unknown / pending
}

ICONS.ACTION = {
    buyAll     = "Interface\\Icons\\INV_Misc_Coin_01",
    hideOwned  = "Interface\\Icons\\INV_Misc_Bag_10",
    ahtrack    = "Interface\\Icons\\INV_Misc_Coin_02",
    housing    = "Interface\\Icons\\INV_Misc_House_01",
    sync       = "Interface\\Icons\\INV_Misc_EngravedScripts",  -- Sync / refresh
    delete     = "Interface\\Buttons\\UI-Plus-MinusButton",     -- Delete / remove
    close      = "Interface\\Buttons\\UI-Panel-MinimizeButton-Up", -- Close / collapse
}

function CollectorHelper:GetIcon(key, category)
    if category and ICONS.CATEGORY[category] then
        return ICONS.CATEGORY[category]
    end
    return ICONS.NAV[key] or ICONS.CATEGORY.recipes
end

return ICONS