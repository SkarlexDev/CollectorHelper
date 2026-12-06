local CollectorHelper = LibStub("AceAddon-3.0"):GetAddon("CollectorHelper")
local SKLib = assert(_G.SKLib, "CollectorHelper requires SKLib")
local COLORS = SKLib.Theme.colors

function CollectorHelper:ConfigureFrame(obj, params)
    SKLib.UI:ConfigureFrame(obj, params, true)
end

function CollectorHelper:FontBuilder(params)
    local fontString = SKLib.UI:CreateFont(params.parent, params.text, "GameTooltipText")
    SKLib.UI:ConfigureFrame(fontString, params, true)
    return fontString
end

function CollectorHelper:FrameBuilder(params)
    local frame = SKLib.UI:FrameBuilder({
        frameName = params.frameName,
        parent = params.parent,
        width = params.width,
        height = params.height,
        points = params.points,
        point = params.point,
        bgFile = params.bgFile,
        edgeFile = params.edgeFile,
        edgeSize = params.edgeSize,
        background = {
            params.bgColorR or 0.05,
            params.bgColorG or 0.05,
            params.bgColorB or 0.05,
            params.bgAlpha or 0.95,
        },
        border = { 0, 0, 0, 1 },
    })

    if params.titleBuilder then
        self:FontBuilder({
            parent = frame,
            text = params.titleBuilder.text,
            point = params.titleBuilder.point,
        })
    end

    return frame
end

function CollectorHelper:ButtonBuilder(params)
    local button = SKLib.UI:ButtonBuilder({
        buttonName = params.buttonName,
        parent = params.parent,
        width = params.width,
        height = params.height,
        point = params.point,
        text = params.text or "",
        fontTemplate = "GameFontNormalSmall",
        textColor = COLORS.text,
        hoverTextColor = COLORS.text,
        background = COLORS.panel,
        hoverBackground = COLORS.panelHover,
        border = COLORS.border,
        hoverBorder = COLORS.accentSoft,
        clicks = { "LeftButtonUp", "RightButtonUp" },
    })

    if params.onClickScript then
        button:HookScript("OnClick", params.onClickScript)
    end

    return button
end

function CollectorHelper:SliderBuilder(params)
    local slider = CreateFrame("Slider", params.sliderName, params.parent, "OptionsSliderTemplate")
    SKLib.UI:ConfigureFrame(slider, params, true)

    local min = params.min or 1
    local max = params.max or 20
    local value = params.value or min

    slider:SetMinMaxValues(min, max)
    slider:SetValueStep(params.step or 1)
    slider:SetObeyStepOnDrag(true)
    slider:SetValue(value)

    local lowText = _G[slider:GetName() .. "Low"]
    local highText = _G[slider:GetName() .. "High"]
    local titleText = _G[slider:GetName() .. "Text"]
    lowText:SetText(tostring(min))
    highText:SetText(tostring(max))
    titleText:SetText(params.label or "")
    for _, label in ipairs({ lowText, highText, titleText }) do
        label:SetFont(SKLib.Theme.fonts.interface, SKLib.Theme.typography.small, "")
        label:SetTextColor(unpack(COLORS.muted))
        label:SetShadowColor(unpack(SKLib.Theme.typography.shadow))
        label:SetShadowOffset(unpack(SKLib.Theme.typography.shadowOffset))
    end

    local valueText
    if params.valueDisplay then
        valueText = SKLib.UI:FontBuilder({
            parent = slider,
            template = "GameFontHighlight",
            point = { "BOTTOM", slider, "BOTTOM", 0, -9 },
            color = SKLib.Theme.colors.text,
        })
        valueText:SetText(tostring(value))
    end

    slider:SetScript("OnValueChanged", function(self, newValue)
        newValue = math.floor(newValue + 0.5)

        if valueText then
            valueText:SetText(tostring(newValue))
        end

        if params.onValueChanged then
            params.onValueChanged(self, newValue)
        end
    end)

    return slider
end
