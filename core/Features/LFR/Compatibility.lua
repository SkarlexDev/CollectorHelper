local CollectorHelper = LibStub("AceAddon-3.0"):GetAddon("CollectorHelper")

local LFR_INSIGHT_ADDON = "LFRInsight"
local POPUP_ID = "COLLECTORHELPER_LFRINSIGHT_COMPATIBILITY"

StaticPopupDialogs[POPUP_ID] = {
    text = "CollectorHelper has detected that LFRInsight is loaded.\n\nLFRInsight is the lightweight version of CollectorHelper and duplicates its Looking For Raid features. We recommend disabling or uninstalling LFRInsight to avoid running both addons.\n\nClick 'Disable & Reload' to disable LFRInsight and reload the UI.",
    button1 = "Disable & Reload",
    button2 = "Keep Enabled",
    OnAccept = function()
        C_AddOns.DisableAddOn(LFR_INSIGHT_ADDON)
        ReloadUI()
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

function CollectorHelper:InitLFRInsightCompatibilityWarning()
    C_Timer.After(5, function()
        if C_AddOns.IsAddOnLoaded(LFR_INSIGHT_ADDON) then
            StaticPopup_Show(POPUP_ID)
        end
    end)
end
