--@debug@
-- Tests that run in the game, through WoWUnit (an addon of its own: install it to run them). They
-- check what the busted specs' test client only assumes: ElvUI's skin handlers, the templates the
-- skin knows the parts by, and Pretty Wide Quest Log's window and how the skin found its parts.
-- The packager drops what is between the debug markers. tests/ingame_spec.lua runs the same tests
-- on the test client.

local NAME, ns = ... ---@type string, ElvUIPWQLSkinNamespace
local Unit = WoWUnit
if not Unit then return end

local E = ElvUI[1]
local AreEqual, IsTrue = Unit.AreEqual, Unit.IsTrue
local Tests = Unit(NAME, "PLAYER_LOGIN")
local kinds = ns.Skin.kinds

---@param value function|table|string|number|boolean|nil
---@return boolean
local function isFunction(value)
    return type(value) == "function"
end

function Tests:ElvUIHasTheSkinHandlersUsed()
    local S = E:GetModule("Skins") --[[@as ElvUISkins]]
    IsTrue(isFunction(S.HandleFrame) and isFunction(S.HandleButton) and isFunction(S.HandleCloseButton))
    IsTrue(isFunction(S.HandleEditBox) and isFunction(S.HandleDropDownBox) and isFunction(S.HandleTrimScrollBar))
end

-- Skin.Kind tells the parts apart by what these templates bring.
function Tests:TheTemplatesAreKnownByTheirParts()
    local Kind = ns.Skin.Kind
    local button = CreateFrame("Button", nil, UIParent, "UIPanelButtonTemplate")
    local close = CreateFrame("Button", nil, UIParent, "UIPanelCloseButtonNoScripts")
    local search = CreateFrame("EditBox", nil, UIParent, "SearchBoxTemplate")
    local bar = CreateFrame("EventFrame", nil, UIParent, "MinimalScrollBar")
    local dropdown = CreateFrame("DropdownButton", nil, UIParent, "WowStyle2DropdownTemplate")
    for _, frame in ipairs({ button, close, search, bar, dropdown }) do
        frame:Hide()
    end
    AreEqual(kinds.button, Kind(button))
    AreEqual(kinds.close, Kind(close))
    AreEqual(kinds.editBox, Kind(search))
    AreEqual(kinds.scrollBar, Kind(bar))
    AreEqual(kinds.dropdown, Kind(dropdown))
    AreEqual(nil, Kind(CreateFrame("Button", nil, UIParent)))
end

function Tests:PrettyWideQuestLogHasItsWindowSkinned()
    if not C_AddOns.IsAddOnLoaded(ns.PWQL) then return end
    local window = _G.PrettyWideQuestLogFrame
    IsTrue(window ~= nil and window.backdrop ~= nil)
    AreEqual("Transparent", (window.backdrop --[[@as Frame]]).template)
    IsTrue(_G.PrettyWideQuestLogMapFrame ~= nil and _G.PrettyWideQuestLogMapFrame.ScrollContainer ~= nil)
end
--@end-debug@
