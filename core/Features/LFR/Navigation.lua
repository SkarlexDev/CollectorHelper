local CollectorHelper = LibStub("AceAddon-3.0"):GetAddon("CollectorHelper")

local MINIMAP_COLOR = { 1, 0.78, 0.2, 0.9 }
local MAP_COLOR = { 1, 0.78, 0.2, 0.8 }
local UPDATE_INTERVAL = 0.1

local destination
local minimapOverlay, minimapLine, minimapMarker
local worldMapOverlay, worldMapLine, worldMapMarker
local updateFrame
local elapsed = 0

local function GetWorldPosition(mapID, x, y)
    if not (C_Map and C_Map.GetWorldPosFromMapPos and CreateVector2D) then
        return nil
    end
    return C_Map.GetWorldPosFromMapPos(mapID, CreateVector2D(x, y))
end

local function GetDestinationWorldPosition()
    if not destination then
        return nil
    end
    local continentID, worldPosition = GetWorldPosition(
        destination.mapID, destination.x, destination.y)
    if not (continentID and worldPosition) then
        return nil
    end
    return continentID, worldPosition
end

local function ClearMatchingLegacyWaypoint(waypoint)
    if not (C_Map and C_Map.GetUserWaypoint and C_Map.ClearUserWaypoint
        and waypoint and waypoint.mapID) then
        return
    end

    local current = C_Map.GetUserWaypoint()
    if not (current and current.uiMapID and current.position) then
        return
    end

    local currentX, currentY = current.position.x, current.position.y
    if not (currentX and currentY) then
        return
    end
    local targetContinentID, targetPosition =
        GetWorldPosition(waypoint.mapID, waypoint.x, waypoint.y)
    local currentContinentID, currentPosition =
        GetWorldPosition(current.uiMapID, currentX, currentY)
    if not (targetContinentID and currentContinentID == targetContinentID
        and targetPosition and currentPosition) then
        return
    end

    local targetX, targetY = targetPosition:GetXY()
    currentX, currentY = currentPosition:GetXY()
    if (targetX - currentX) ^ 2 + (targetY - currentY) ^ 2 < 25 then
        C_Map.ClearUserWaypoint()
    end
end

local function GetPlayerPosition(mapID)
    if not (C_Map and C_Map.GetPlayerMapPosition) then
        return nil
    end
    local position = C_Map.GetPlayerMapPosition(mapID, "player")
    if not position then
        return nil
    end
    return position:GetXY()
end

local function GetMapDestinationPosition(mapID)
    if not mapID then
        return nil
    end
    local continentID, worldPosition = GetDestinationWorldPosition()
    if not continentID then
        return nil
    end
    if mapID == destination.mapID then
        return destination.x, destination.y, continentID
    end
    if not (worldPosition and C_Map.GetMapPosFromWorldPos) then
        return nil
    end
    local _, position = C_Map.GetMapPosFromWorldPos(continentID, worldPosition, mapID)
    if not position then
        return nil
    end
    local x, y = position:GetXY()
    return x, y, continentID
end

local function HideLines()
    if minimapOverlay then
        minimapOverlay:Hide()
    end
    if worldMapOverlay then
        worldMapOverlay:Hide()
    end
end

local function CreateWaypointMarker(parent, size)
    local marker = parent:CreateTexture(nil, "OVERLAY")
    marker:SetTexture("Interface\\Buttons\\WHITE8X8")
    marker:SetSize(size, size)
    marker:SetColorTexture(1, 0.78, 0.2, 1)
    if marker.SetMask then
        marker:SetMask("Interface\\CharacterFrame\\TempPortraitAlphaMask")
    end
    marker:Hide()
    return marker
end

local function EnsureMinimapOverlay()
    if minimapOverlay or not Minimap then
        return
    end
    minimapOverlay = CreateFrame("Frame", nil, Minimap)
    minimapOverlay:SetAllPoints(Minimap)
    minimapOverlay:SetFrameLevel(Minimap:GetFrameLevel() + 5)
    minimapLine = minimapOverlay:CreateLine(nil, "OVERLAY")
    minimapLine:SetThickness(2)
    minimapLine:SetColorTexture(unpack(MINIMAP_COLOR))
    minimapMarker = CreateWaypointMarker(minimapOverlay, 10)
    minimapOverlay:Hide()
end

local function EnsureWorldMapOverlay()
    if worldMapOverlay or not (WorldMapFrame and WorldMapFrame.GetCanvas) then
        return
    end
    local canvas = WorldMapFrame:GetCanvas()
    if not canvas then
        return
    end
    worldMapOverlay = CreateFrame("Frame", nil, canvas)
    worldMapOverlay:SetAllPoints(canvas)
    worldMapOverlay:SetFrameLevel(canvas:GetFrameLevel() + 50)
    worldMapLine = worldMapOverlay:CreateLine(nil, "OVERLAY")
    worldMapLine:SetColorTexture(unpack(MAP_COLOR))
    worldMapMarker = CreateWaypointMarker(worldMapOverlay, 12)
    worldMapOverlay:Hide()
end

local function DrawMinimapLine()
    EnsureMinimapOverlay()
    if not (minimapOverlay and C_Map and C_Map.GetBestMapForUnit) then
        return
    end

    local mapID = C_Map.GetBestMapForUnit("player")
    if not mapID then
        minimapOverlay:Hide()
        return
    end
    local playerX, playerY = GetPlayerPosition(mapID)
    local targetX, targetY, targetContinentID = GetMapDestinationPosition(mapID)
    if not (playerX and playerY and targetX and targetY) then
        minimapOverlay:Hide()
        return
    end
    local playerContinentID = GetWorldPosition(mapID, playerX, playerY)
    if not (playerContinentID and playerContinentID == targetContinentID) then
        minimapOverlay:Hide()
        return
    end

    if not C_Map.GetMapWorldSize then
        minimapOverlay:Hide()
        return
    end
    local width, height = C_Map.GetMapWorldSize(mapID)
    local radius = C_Minimap and C_Minimap.GetViewRadius and C_Minimap.GetViewRadius()
    if not (width and height and width > 0 and height > 0 and radius and radius > 0) then
        minimapOverlay:Hide()
        return
    end

    local targetDX = (targetX - playerX) * width
    local targetDY = (targetY - playerY) * height
    local radiusPixels = Minimap:GetWidth() / 2
    local scale = radiusPixels / radius
    local x, y = targetDX * scale, -targetDY * scale

    if C_CVar and C_CVar.GetCVarBool and C_CVar.GetCVarBool("rotateMinimap") then
        local facing = GetPlayerFacing()
        if facing then
            local cosine, sine = math.cos(-facing), math.sin(-facing)
            x, y = x * cosine - y * sine, x * sine + y * cosine
        end
    end

    local edge = math.max(radiusPixels - 8, 0)
    local distance = math.sqrt(x * x + y * y)
    if distance > edge and distance > 0 then
        x, y = x * edge / distance, y * edge / distance
    end

    minimapLine:SetStartPoint("CENTER", Minimap, 0, 0)
    minimapLine:SetEndPoint("CENTER", Minimap, x, y)
    minimapMarker:ClearAllPoints()
    minimapMarker:SetPoint("CENTER", Minimap, "CENTER", x, y)
    minimapOverlay:Show()
    minimapMarker:Show()
end

local function DrawWorldMapLine()
    EnsureWorldMapOverlay()
    if not (worldMapOverlay and WorldMapFrame and WorldMapFrame:IsShown()) then
        if worldMapOverlay then
            worldMapOverlay:Hide()
        end
        return
    end

    local mapID = WorldMapFrame:GetMapID()
    if not mapID then
        worldMapOverlay:Hide()
        return
    end
    local targetX, targetY, targetContinentID = GetMapDestinationPosition(mapID)
    if not (targetX and targetY and targetContinentID) then
        worldMapOverlay:Hide()
        return
    end

    local width, height = worldMapOverlay:GetSize()
    local canvasScale = WorldMapFrame.GetCanvasScale and WorldMapFrame:GetCanvasScale() or 1
    if not (width > 0 and height > 0 and canvasScale > 0) then
        worldMapOverlay:Hide()
        return
    end

    local endX, endY = targetX, targetY
    local playerX, playerY = GetPlayerPosition(mapID)
    local playerContinentID
    if playerX and playerY then
        playerContinentID = GetWorldPosition(mapID, playerX, playerY)
    end
    local canDrawLine = playerX and playerY and playerContinentID == targetContinentID
        and playerX >= 0 and playerX <= 1 and playerY >= 0 and playerY <= 1

    if canDrawLine then
        local dx, dy = targetX - playerX, targetY - playerY
        local scale = 1
        if targetX > 1 and dx > 0 then
            scale = math.min(scale, (1 - playerX) / dx)
        elseif targetX < 0 and dx < 0 then
            scale = math.min(scale, -playerX / dx)
        end
        if targetY > 1 and dy > 0 then
            scale = math.min(scale, (1 - playerY) / dy)
        elseif targetY < 0 and dy < 0 then
            scale = math.min(scale, -playerY / dy)
        end

        endX, endY = playerX + dx * scale, playerY + dy * scale
        worldMapLine:SetThickness(3 / canvasScale)
        worldMapLine:SetStartPoint("TOPLEFT", worldMapOverlay, playerX * width, -playerY * height)
        worldMapLine:SetEndPoint("TOPLEFT", worldMapOverlay, endX * width, -endY * height)
        worldMapLine:Show()
    else
        if targetX < 0 or targetX > 1 or targetY < 0 or targetY > 1 then
            worldMapOverlay:Hide()
            return
        end
        worldMapLine:Hide()
    end

    worldMapMarker:SetSize(12 / canvasScale, 12 / canvasScale)
    worldMapMarker:ClearAllPoints()
    worldMapMarker:SetPoint("CENTER", worldMapOverlay, "TOPLEFT",
        endX * width, -endY * height)
    worldMapMarker:Show()
    worldMapOverlay:Show()
end

local function UpdateNavigation(_, delta)
    elapsed = elapsed + delta
    if elapsed < UPDATE_INTERVAL then
        return
    end
    elapsed = 0

    if not destination then
        HideLines()
        updateFrame:SetScript("OnUpdate", nil)
        return
    end

    DrawMinimapLine()
    DrawWorldMapLine()
end

function CollectorHelper:SetLFRWaypoint(waypoint)
    if not (waypoint and waypoint.mapID and waypoint.x and waypoint.y
        and C_Map and C_Map.GetWorldPosFromMapPos and C_Map.GetMapPosFromWorldPos) then
        self:Print("Custom waypoint navigation is unavailable on this client.")
        return
    end

    ClearMatchingLegacyWaypoint(waypoint)
    destination = waypoint
    elapsed = 0
    updateFrame:SetScript("OnUpdate", UpdateNavigation)
    DrawMinimapLine()
    DrawWorldMapLine()

    local mapInfo = C_Map.GetMapInfo and C_Map.GetMapInfo(waypoint.mapID)
    self:Print(("CollectorHelper waypoint active: %s%s.")
        :format(waypoint.name, mapInfo and (" in " .. mapInfo.name) or ""))
end

function CollectorHelper:InitLFRNavigation()
    updateFrame = CreateFrame("Frame")
end
