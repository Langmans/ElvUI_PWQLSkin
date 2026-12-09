-- The plugin's page in ElvUI's options (/ec > Pretty Wide Quest Log Skin): every option read and
-- written by its own key in the profile, and the skin painted again at once.

local NAME, ns = ... ---@type string, ElvUIPWQLSkinNamespace
local E = ElvUI[1]
local L = LibStub("AceLocale-3.0"):GetLocale(NAME)

---@param info string[]
---@return boolean
local function get(info)
    return ns.db()[info[#info]] --[[@as boolean]]
end

---@param info string[]
---@param value boolean
local function set(info, value)
    ns.db()[info[#info]] = value
    ns.Update()
end

---The shadow switch does something only with Eltruism or WindTools loaded.
---@return boolean
local function noShadow()
    return not ns.Shadow.AddonLoaded()
end

---Pretty Wide Quest Log skins itself with ElvUI exactly while ElvUI's quest skin is on.
---@return boolean
local function getQuestSkin()
    return ns.Skin.QuestSkinOn()
end

---Turns ElvUI's quest skin on (with its Blizzard skins, which it needs) or off. ElvUI reads it as it
---loads, so it asks for a reload once its options close.
---@param _ table info
---@param value boolean
local function setQuestSkin(_, value)
    local blizzard = E.private.skins.blizzard ---@type ElvUIBlizzardSkinSettings
    if value then blizzard.enable = true end
    blizzard.quest = value
    E.ShowPopup = true
end

---The switch is there only with Pretty Wide Quest Log loaded.
---@return boolean
local function noPWQL()
    return not C_AddOns.IsAddOnLoaded(ns.PWQL)
end

---Adds the page, and the switch on ElvUI's Skins page; LibElvUIPlugin calls it once ElvUI_Options
---is loaded.
function ns.InsertOptions()
    local ACH = E.Libs.ACH
    E.Options.args.skins.args[NAME] =
        ACH:Toggle(L.questSkin_TITLE, L.questSkin_DESC, 5, nil, nil, nil, getQuestSkin, setQuestSkin, nil, noPWQL)
    local page = ACH:Group(L.TITLE, nil, 50, nil, get, set)
    page.args.desc = ACH:Description(L.DESC, 1)
    page.args.opaque = ACH:Toggle(L.opaque_TITLE, L.opaque_DESC, 2, nil, nil, "full")
    page.args.shadow = ACH:Toggle(L.shadow_TITLE, L.shadow_DESC, 3, nil, nil, "full", nil, nil, noShadow)
    E.Options.args[NAME] = page
end
