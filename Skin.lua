-- The skin: what Pretty Wide Quest Log leaves when it skins its own window with ElvUI (its
-- Quest-Log-Skins.lua, under ElvUI's quest skin). The window keeps its skin and gets a shadow; its
-- map panel loses the Quest Arrow menu's plate for ElvUI's backdrop, and Zone Info's scroll bar gets
-- ElvUI's. Without ElvUI's quest skin the add-on has a look of its own, and the plugin leaves it be.
-- The add-on keeps its frames to itself: the panel is found as the map canvas's grandparent.

local _, ns = ... ---@type string, ElvUIPWQLSkinNamespace
local E = ElvUI[1]
local S = E:GetModule("Skins") ---@type ElvUISkins

local Skin = {}
ns.Skin = Skin

-- The plate's art (Routes-Arrow-Menu-Panel.lua's PLATE_TEXTURE). For a loose file the client gives
-- no path back but a negative stand-in file ID, even from GetTextureFilePath, so a hidden texture
-- of the plugin's own holds the art and a texture is compared with what that one gives back.
local PLATE_TEXTURE = "Interface\\AddOns\\Pretty-Wide-Quest-Log\\Includes\\Images\\Route-Menu"
local plateArt ---@type (string|number)?

-- The window and its map panel, once skinned.
local skinnedWindow, skinnedPanel ---@type Frame?, Frame?
-- Scroll bars already given ElvUI's.
local trimmed = setmetatable({}, { __mode = "k" }) ---@type table<Frame, boolean>

---Whether ElvUI's Blizzard skins and their quest skin are on: then the add-on skins its window
---with ElvUI.
---@return boolean
function Skin.QuestSkinOn()
    local blizzard = E.private.skins.blizzard ---@type ElvUIBlizzardSkinSettings
    return (blizzard.enable and blizzard.quest) and true or false
end

---Whether a frame is the Quest Arrow menu's plate: its first region is the plate's art.
---@param frame Frame
---@return boolean
function Skin.IsPlate(frame)
    local art = frame:GetRegions()
    if not (art and art:IsObjectType("Texture")) then return false end
    ---@cast art Texture
    if not plateArt then
        local reference = CreateFrame("Frame"):CreateTexture()
        reference:SetTexture(PLATE_TEXTURE)
        plateArt = reference:GetTextureFilePath()
    end
    return plateArt ~= nil and art:GetTextureFilePath() == plateArt
end

---ElvUI's transparent backdrop, opaque while the setting says so, with Eltruism's or WindTools'
---shadow.
---@param frame Frame
local function paintBackdrop(frame)
    frame.customBackdropAlpha = ns.db().opaque and 1 or nil
    frame:SetTemplate("Transparent")
    ns.Shadow.Update(frame)
end

---Under a frame: the plate hidden and the scroll bars (MinimalScrollBar's track and thumb) given
---ElvUI's, once. The map canvas is left out: what is on it is the map's.
---@param frame Frame
local function skinParts(frame)
    for i = 1, frame:GetNumChildren() do
        local child = select(i, frame:GetChildren()) --[[@as Frame]]
        if Skin.IsPlate(child) then
            if child:IsShown() then ns.Log("skin", "plate hidden") end
            child:Hide()
        elseif child.GetThumb and child.Track then
            if not trimmed[child] then
                trimmed[child] = true
                S:HandleTrimScrollBar(child)
                ns.Log("skin", "scroll bar")
            end
        elseif not child.ScrollContainer then
            skinParts(child)
        end
    end
end

---The map panel: the map canvas's holder's parent, once the add-on has put it on the window.
---@param window Frame
---@return Frame?
local function findPanel(window)
    local canvas = _G.PrettyWideQuestLogMapFrame
    local holder = canvas and canvas:GetParent()
    local panel = holder and holder:GetParent()
    if panel and panel:GetParent() == window then return panel end
    return nil
end

---After the add-on's own OnShow has skinned the window: its shadow, then its map panel the first
---time it is there. The plate comes with the panel's first show, so the panel is looked over then
---too.
---@param window Frame
local function windowShown(window)
    if not Skin.QuestSkinOn() then
        ns.Log("skin", "nothing skinned", "ElvUI's quest skin is off")
        return
    end
    if not skinnedWindow then
        skinnedWindow = window
        ns.Log("skin", "window")
        ns.Shadow.Update(window)
    end
    if skinnedPanel then return end
    local panel = findPanel(window)
    if not panel then
        ns.Log("skin", "map panel", "not found")
        return
    end
    skinnedPanel = panel
    ns.Log("skin", "map panel")
    paintBackdrop(panel)
    skinParts(panel)
    panel:HookScript("OnShow", skinParts)
end

---Hooks the window's OnShow, after the add-on's own.
function Skin.Register()
    local window = _G.PrettyWideQuestLogFrame --[[@as Frame]]
    window:HookScript("OnShow", windowShown)
end

---Paints the window's shadow and the panel again: after ElvUI's media or a setting changed.
function Skin.Refresh()
    if skinnedWindow then ns.Shadow.Update(skinnedWindow) end
    if skinnedPanel then paintBackdrop(skinnedPanel) end
end
