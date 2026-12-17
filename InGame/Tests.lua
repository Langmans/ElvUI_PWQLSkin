--@debug@
-- Tests that run in the game, through WoWUnit (an addon of its own: install it to run them). They
-- check what the busted specs' test client only assumes: ElvUI's settings and handlers, how the
-- client gives a loose file's path back, MinimalScrollBar's parts, and Pretty Wide Quest Log's
-- window and map. The packager drops what is between the debug markers. tests/ingame_spec.lua runs
-- the same tests on the test client.

local NAME, ns = ... ---@type string, ElvUIPWQLSkinNamespace
local Unit = WoWUnit
if not Unit then return end

local E = ElvUI[1]
local AreEqual, IsTrue = Unit.AreEqual, Unit.IsTrue
local Tests = Unit(NAME, "PLAYER_LOGIN")

-- Routes-Arrow-Menu-Panel.lua's PLATE_TEXTURE, spelled as the add-on spells it.
local PLATE_TEXTURE = "Interface\\AddOns\\Pretty-Wide-Quest-Log\\Includes\\Images\\Route-Menu"

---@param value function|table|string|number|boolean|nil
---@return boolean
local function isFunction(value)
    return type(value) == "function"
end

function Tests:ElvUIHasTheSettingsAndHandlersUsed()
    local blizzard = E.private.skins.blizzard ---@type ElvUIBlizzardSkinSettings
    AreEqual("boolean", type(blizzard.enable))
    AreEqual("boolean", type(blizzard.quest))
    local S = E:GetModule("Skins") --[[@as ElvUISkins]]
    IsTrue(isFunction(S.HandleTrimScrollBar) and isFunction(S.AddCallbackForAddon))
end

-- Skin.IsPlate reads the plate's art back from its first texture. The art is Pretty Wide Quest
-- Log's own file: without the add-on a texture on its path gives nothing back.
function Tests:ThePlateIsKnownByItsArt()
    if not C_AddOns.IsAddOnLoaded(ns.PWQL) then return end
    local plate = CreateFrame("Frame", nil, UIParent)
    plate:Hide()
    plate:CreateTexture(nil, "BACKGROUND"):SetTexture(PLATE_TEXTURE)
    IsTrue(ns.Skin.IsPlate(plate))
    local other = CreateFrame("Frame", nil, UIParent)
    other:Hide()
    other:CreateTexture(nil, "BACKGROUND"):SetTexture("Interface\\Buttons\\WHITE8X8")
    IsTrue(not ns.Skin.IsPlate(other))
    IsTrue(not ns.Skin.IsPlate(CreateFrame("Frame", nil, UIParent)))
end

function Tests:AMinimalScrollBarHasItsTrackAndThumb()
    local bar = CreateFrame("EventFrame", nil, UIParent, "MinimalScrollBar")
    bar:Hide()
    IsTrue(bar.Track ~= nil and isFunction(bar.GetThumb))
end

function Tests:PrettyWideQuestLogHasItsWindowAndMap()
    if not C_AddOns.IsAddOnLoaded(ns.PWQL) then return end
    IsTrue(_G.PrettyWideQuestLogFrame ~= nil)
    local canvas = _G.PrettyWideQuestLogMapFrame
    IsTrue(canvas ~= nil and canvas.ScrollContainer ~= nil)
end
--@end-debug@
