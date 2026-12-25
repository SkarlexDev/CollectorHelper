local CollectorHelper = LibStub("AceAddon-3.0"):GetAddon("CollectorHelper")
local COLORS = CollectorHelper.DASHBOARD_COLORS
local SKLib = assert(_G.SKLib, "CollectorHelper requires SKLib")

function CollectorHelper:InitDashboardTheme(page, context)
    self:CreateDashboardLabel(page, "Theme", "GameFontNormalLarge",
        { "TOPLEFT", page, "TOPLEFT", 0, -4 }, COLORS.text)
    self:CreateDashboardLabel(page,
        "Customize the look and feel of the addon.",
        "GameFontHighlight", { "TOPLEFT", page, "TOPLEFT", 0, -30 }, COLORS.muted)

    local cardWidth = math.max(200, (context and context.contentWidth) or 600)
    local card = SKLib.UI:FrameBuilder({
        parent = page,
        width = cardWidth,
        height = 172,
        points = { { "TOPLEFT", page, "TOPLEFT", 0, -72 } },
        background = COLORS.panel,
        border = COLORS.border,
    })

    local title = SKLib.UI:CreateFont(card, "Theme Studio", "GameFontNormal",
        "TOPLEFT", card, "TOPLEFT", 16, -16, COLORS.text)
    title:SetJustifyH("LEFT")

    local desc = SKLib.UI:CreateFont(card,
        "Open Theme Studio to edit colors, borders,\nand live UI styling for CollectorHelper.",
        "GameFontHighlightSmall", "TOPLEFT", card, "TOPLEFT", 16, -38, COLORS.muted)
    desc:SetWidth(cardWidth - 32)
    desc:SetJustifyH("LEFT")
    desc:SetWordWrap(true)

    local warning = SKLib.UI:CreateFont(card,
        "|cffffb347Warning:|r Theme Studio integration is still in progress for this addon.",
        "GameFontHighlightSmall", "TOPLEFT", card, "TOPLEFT", 16, -84, COLORS.muted)
    warning:SetWidth(cardWidth - 32)
    warning:SetJustifyH("LEFT")
    warning:SetWordWrap(true)

    SKLib.UI:ButtonBuilder({
        parent = card,
        width = 140,
        height = 28,
        point = { "BOTTOMLEFT", card, "BOTTOMLEFT", 16, 16 },
        text = "Theme Studio",
        fontTemplate = "GameFontNormalSmall",
        background = COLORS.background,
        hoverBackground = COLORS.panelHover,
        border = COLORS.border,
        hoverBorder = COLORS.accent,
        onClickScript = function()
            if _G.SKLib and _G.SKLib.ThemeStudio then
                _G.SKLib.ThemeStudio:Toggle()
            end
        end,
    })

    return function(width)
        local w = math.max(200, width or cardWidth)
        if card.SetWidth then
            card:SetWidth(w)
        end
        if card.SetWidthResize then
            card.SetWidthResize(w)
        end
        desc:SetWidth(math.max(120, w - 32))
        warning:SetWidth(math.max(120, w - 32))
    end
end