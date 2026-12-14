local CollectorHelper = LibStub("AceAddon-3.0"):GetAddon("CollectorHelper")
local COLORS = CollectorHelper.DASHBOARD_COLORS

function CollectorHelper:InitDashboardTools(page, context)
    self:CreateDashboardLabel(page, "Collection tools", "GameFontNormalLarge",
        { "TOPLEFT", page, "TOPLEFT", 0, -4 }, COLORS.text)
    self:CreateDashboardLabel(page, "Choose a tool. Your existing collection data stays right where it is.",
        "GameFontHighlight", { "TOPLEFT", page, "TOPLEFT", 0, -30 }, COLORS.muted)

    local cards = {
        { "Interface\\Icons\\INV_Misc_Book_09", "Recipe journal",
            "Sync professions and compare character progress.",
            function() self:ShowDashboardPage("recipes") end },
        { "Interface\\Icons\\INV_Misc_Coin_01", "Merchant helper",
            "Open a merchant to see ownership and costs.",
            function()
                if MerchantFrame and MerchantFrame:IsShown() then
                    context.frame:Hide()
                    self:UpdateShop()
                else
                    self:Print("Visit a merchant to use the merchant collection tools.")
                end
            end },
        { "Interface\\Icons\\INV_Misc_Coin_02", "Auction house list",
            "Review tracked vendor items and their quantities.",
            function()
                context.frame:Hide()
                self.ahFrame:Show()
            end },
        { "Interface\\Icons\\Achievement_Raid_10man", "LFR progress",
            "Your wing markers appear beside supported raid gossip options.",
            function()
                context.frame:Hide()
                if GossipFrame and GossipFrame:IsShown() then
                    self:GossipLfr()
                else
                    self:Print("Speak with a supported raid NPC to view and update LFR wing progress.")
                end
            end },
        { "Interface\\Icons\\INV_Misc_Note_01", "Changelog",
            "Read what is new in CollectorHelper.",
            function() self:ShowDashboardPage("news") end },
        { "Interface\\Icons\\Trade_Engineering", "Preferences",
            "Adjust your collection, merchant, and minimap options.",
            function() self:ShowDashboardPage("settings") end },
    }

    local CARD_HEIGHT = 76
    local CARD_ROW_GAP = 84

    local toolCards = {}
    for index, card in ipairs(cards) do
        toolCards[index] = self:CreateDashboardCard(page, 0, -68,
            math.max((context.contentWidth - 12) / 2, 1), CARD_HEIGHT,
            card[1], card[2], card[3], card[4])
    end

    return function(width)
        local cardWidth = math.max((width - 28) / 2, 1)
        for index, card in ipairs(toolCards) do
            local column = (index - 1) % 2
            local row = math.floor((index - 1) / 2)
            card:SetWidth(cardWidth)
            card:ClearAllPoints()
            card:SetPoint("TOPLEFT", page, "TOPLEFT",
                column * (cardWidth + 12), -68 - row * CARD_ROW_GAP)
            card.titleText:SetWidth(math.max(cardWidth - 72, 1))
            card.descriptionText:SetWidth(math.max(cardWidth - 72, 1))
        end
    end
end
