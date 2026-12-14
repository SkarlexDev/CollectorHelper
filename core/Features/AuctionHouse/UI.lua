local CollectorHelper = LibStub("AceAddon-3.0"):GetAddon("CollectorHelper")
local SKLib = assert(_G.SKLib, "CollectorHelper requires SKLib")
local COLORS = CollectorHelper.DASHBOARD_COLORS or {}

-- ============================================================================
-- Initializes the Auction House (AH) list UI
-- ============================================================================
function CollectorHelper:InitAHUI()
    -- Main AH window frame
    self.ahFrame = self:FrameBuilder({
        frameName = "CollectorHelper_MerchantSource_AH",
        parent = UIParent,
        width = 330,
        height = 400,
        point = { pos = "CENTER", x = 0, y = 0 },
        titleBuilder = {
            text = "Collector Ah List",
            point = { pos = "TOP", x = 0, y = -8 },
        }
    })

    -- Make it movable
    self.ahFrame:SetMovable(true)
    self.ahFrame:EnableMouse(true)
    self.ahFrame:RegisterForDrag("LeftButton")
    self.ahFrame:SetScript("OnDragStart", self.ahFrame.StartMoving)
    self.ahFrame:SetScript("OnDragStop", self.ahFrame.StopMovingOrSizing)
    self.ahFrame:Hide()

    -- Empty state
    self.ahEmptyState = CreateFrame("Frame", nil, self.ahFrame, "BackdropTemplate")
    self.ahEmptyState:SetPoint("TOPLEFT", self.ahFrame, "TOPLEFT", 15, -40)
    self.ahEmptyState:SetPoint("BOTTOMRIGHT", self.ahFrame, "BOTTOMRIGHT", -15, 40)
    self.ahEmptyState:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    self.ahEmptyState:SetBackdropColor(unpack(COLORS.panel))
    self.ahEmptyState:SetBackdropBorderColor(unpack(COLORS.border))
    local emptyIcon = self.ahEmptyState:CreateTexture(nil, "ARTWORK")
    emptyIcon:SetSize(48, 48)
    emptyIcon:SetPoint("TOP", self.ahEmptyState, "TOP", 0, -30)
    emptyIcon:SetTexture("Interface\\Icons\\INV_Misc_Coin_02")
    local emptyLabel = SKLib.UI:FontBuilder({
        parent = self.ahEmptyState,
        template = "GameFontNormal",
        text = "No tracked items",
        point = { "TOP", emptyIcon, "BOTTOM", 0, -12 },
        color = COLORS.text,
    })
    local emptySub = SKLib.UI:FontBuilder({
        parent = self.ahEmptyState,
        template = "GameFontHighlightSmall",
        text = "Use the AH track button on the merchant panel to add items.",
        point = { "TOP", emptyLabel, "BOTTOM", 0, -8 },
        color = COLORS.muted,
        justifyH = "CENTER",
    })
    emptySub:SetWidth(240)
    self.ahEmptyState:Hide()

    -- Scrollable item list
    self.ahScrollableContent = self:CreateScrollableContent({
        parent = self.ahFrame,
        width = 262,
        xwidth = 287,
        height = 320,
        xpos = 25,
        point = { pos = "TOPLEFT", x = 15, y = -37 },
    })

    -- Close button
    self:ButtonBuilder({
        buttonName = "Collector_MAHCloseButton",
        parent = self.ahFrame,
        text = "Close",
        width = 100,
        height = 22,
        point = { pos = "BOTTOMRIGHT", x = -13, y = 8 },
        onClickScript = function(_, button)
            if button == "LeftButton" then self.ahFrame:Hide() end
        end
    })

    -- Clear List button
    self:ButtonBuilder({
        buttonName = "Collector_MAHClearButton",
        parent = self.ahFrame,
        text = "Clear List",
        width = 100,
        height = 22,
        point = { pos = "BOTTOMLEFT", x = 13, y = 8 },
        onClickScript = function(_, button)
            if button == "LeftButton" then
                self.db.ahItems = {}
                self.ahScrollableContent.UpdateRows(self.db.ahItems)
                self:UpdateAHEmptyState()
            end
        end
    })
end

function CollectorHelper:UpdateAHEmptyState()
    if not self.ahFrame or not self.ahEmptyState then return end
    local hasItems = self.db.ahItems and #self.db.ahItems > 0
    self.ahEmptyState:SetShown(not hasItems)
    self.ahScrollableContent.scrollFrame:SetShown(hasItems)
end
