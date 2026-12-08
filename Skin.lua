-- The skin. Pretty Wide Quest Log keeps its frames to itself, so the window is found by its global
-- name and its parts by what they are: each child of the window, and of its map and Zone Info, is
-- matched to a kind (Skin.Kind) and painted once, the first time the window opens with it there.

local _, ns = ... ---@type string, ElvUIPWQLSkinNamespace
local E = ElvUI[1]
local S = E:GetModule("Skins") ---@type ElvUISkins

local Skin = {}
ns.Skin = Skin

-- The kinds of part the skin knows.
Skin.kinds = {
    button = "button",
    close = "close",
    editBox = "editBox",
    dropdown = "dropdown",
    scrollBar = "scrollBar",
    panel = "panel",
}
local kinds = Skin.kinds

-- Where ElvUI's backdrop goes on the window: on the border of the classic quest log art, as the
-- addon measured it (its LAYOUT.ART_INSET_RIGHT and _BOTTOM, the top its map lines up with), and
-- on the left where ElvUI's own quest log skin puts it on the same art.
Skin.INSET = { left = 11, top = -9, right = -33, bottom = 46 }

-- The border the addon gives its map and Zone Info.
local DIALOG_BORDER = "Interface\\DialogFrame\\UI-DialogBox-Border"

-- Parts already painted, with their kind.
local skinned = setmetatable({}, { __mode = "k" }) ---@type table<Frame, string>
-- Backdrops painted again on Refresh.
local panels = setmetatable({}, { __mode = "k" }) ---@type table<Frame, boolean>

---What kind of part a frame is, by the template it was made on: an edit box (SearchBoxTemplate),
---a drop-down (DropdownButtonMixin's SetupMenu), a scroll bar (MinimalScrollBar's track and
---thumb), a close button (UIPanelCloseButtonNoScripts' narration mixin), a button
---(UIPanelButtonTemplate's three pieces), or a panel on the addon's dialog border.
---@param frame Frame
---@return string? kind one of Skin.kinds
function Skin.Kind(frame)
    if frame:IsObjectType("EditBox") then return kinds.editBox end
    if frame.SetupMenu then return kinds.dropdown end
    if frame.GetThumb and frame.Track then return kinds.scrollBar end
    if frame:IsObjectType("Button") then
        if frame.NarrationGetName then return kinds.close end
        if frame.Left and frame.Middle and frame.Right then return kinds.button end
        return nil
    end
    local info = frame.backdropInfo
    if info and info.edgeFile == DIALOG_BORDER then return kinds.panel end
    return nil
end

---A backdrop: ElvUI's transparent one, opaque while the setting says so, with Eltruism's or
---WindTools' shadow.
---@param frame Frame
local function paintBackdrop(frame)
    frame.customBackdropAlpha = ns.db().opaque and 1 or nil
    frame:SetTemplate("Transparent")
    ns.Shadow.Update(frame)
end

---Keeps a backdrop to be painted again by Refresh, and paints it now.
---@param frame Frame
local function keep(frame)
    panels[frame] = true
    paintBackdrop(frame)
end

-- How each kind is painted.
local painters = {
    [kinds.button] = function(frame)
        S:HandleButton(frame, true)
    end,
    [kinds.close] = function(frame)
        S:HandleCloseButton(frame)
    end,
    [kinds.editBox] = function(frame)
        S:HandleEditBox(frame)
    end,
    [kinds.dropdown] = function(frame)
        S:HandleDropDownBox(frame, frame:GetWidth())
    end,
    [kinds.scrollBar] = function(frame)
        S:HandleTrimScrollBar(frame)
    end,
    [kinds.panel] = function(frame)
        frame:SetBackdrop(nil)
        keep(frame)
    end,
} ---@type table<string, fun(frame: Frame)>

---Paints the parts under a frame not painted yet, and looks under every frame that is not a part
---itself, or is a panel. The map's canvas is left out: what is on it is the map's.
---@param frame Frame
local function paintParts(frame)
    for i = 1, frame:GetNumChildren() do
        local child = select(i, frame:GetChildren()) --[[@as Frame]]
        if not child.ScrollContainer then
            local kind = skinned[child]
            if not kind then
                kind = Skin.Kind(child)
                if kind then
                    skinned[child] = kind
                    painters[kind](child)
                end
            end
            if kind == nil or kind == kinds.panel then paintParts(child) end
        end
    end
end

---The window's art goes and ElvUI's backdrop comes inside its border; its parts are painted as
---the window opens.
function Skin.Register()
    local window = _G.PrettyWideQuestLogFrame --[[@as Frame]]
    local inset = Skin.INSET
    S:HandleFrame(window, true, nil, inset.left, inset.top, inset.right, inset.bottom)
    keep(window.backdrop --[[@as Frame]])
    window:HookScript("OnShow", paintParts)
end

---Paints every kept backdrop again: after ElvUI's media or a setting changed.
function Skin.Refresh()
    for frame in pairs(panels) do
        paintBackdrop(frame)
    end
end
