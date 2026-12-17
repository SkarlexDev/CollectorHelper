local CollectorHelper = LibStub("AceAddon-3.0"):GetAddon("CollectorHelper")
local COLORS = CollectorHelper.DASHBOARD_COLORS
local SKLib = assert(_G.SKLib, "CollectorHelper requires SKLib")

local DISCORD_DIALOG_ID = "COLLECTORHELPER_DISCORD_INVITE"
SKLib.Support:RegisterDiscordPopup(DISCORD_DIALOG_ID, "CollectorHelper")

function CollectorHelper:InitDashboardSupport(page, context)
    self:CreateDashboardLabel(page, "Support CollectorHelper", "GameFontNormalLarge",
        { "TOPLEFT", page, "TOPLEFT", 0, -4 }, COLORS.text)
    self:CreateDashboardLabel(page,
        "Have a question, found an issue, or want to share feedback? Join the community on Discord.",
        "GameFontHighlight", { "TOPLEFT", page, "TOPLEFT", 0, -30 }, COLORS.muted)

    local card = SKLib.Support:CreateCard({
        parent = page,
        width = context.contentWidth,
        height = 190,
        x = 0,
        y = -72,
        addonTitle = "CollectorHelper",
        dialogID = DISCORD_DIALOG_ID,
        description = "Get help with the addon, report problems, and talk with other collectors.",
        background = COLORS.panel,
        border = COLORS.border,
    })

    return function(width)
        card.SetWidthResize(width)
    end
end
