-- The plugin's ElvUI module. Its settings live in ElvUI's profile under the folder name
-- (E.db[NAME]). The skin itself is Skin.lua, started once ElvUI's Skins sees Pretty Wide Quest Log
-- loaded, and painted again when ElvUI's media or a setting change.

local NAME, ns = ... ---@type string, ElvUIPWQLSkinNamespace
local E, P = ElvUI[1], ElvUI[4]

ns.NAME = NAME
-- The folder of the addon this skins.
ns.PWQL = "Pretty-Wide-Quest-Log"

P[NAME] = {
    shadow = true,
    opaque = true,
}

local M = E:NewModule(NAME, "AceHook-3.0")

---The plugin's settings in the current profile.
---@return ElvUIPWQLSkinSettings
function ns.db()
    return E.db[NAME] --[[@as ElvUIPWQLSkinSettings]]
end

---Paints every skinned panel again with the current settings and ElvUI's media.
function ns.Update()
    ns.Skin.Refresh()
end

---After ElvUI read its media again. With a media type it is SharedMedia announcing a new font or
---texture, which changes nothing of ElvUI's own.
---@param _ table E
---@param mediaType string?
function M:MediaChanged(_, mediaType)
    if not mediaType then ns.Update() end
end

function M:Initialize()
    LibStub("LibElvUIPlugin-1.0"):RegisterPlugin(NAME, ns.InsertOptions)
    self:SecureHook(E, "UpdateMedia", "MediaChanged")
end

-- ElvUI's Skins runs this during its own start for an addon loaded already, before any plugin's
-- module, and on ADDON_LOADED for one that loads later.
local S = E:GetModule("Skins") ---@type ElvUISkins
S:AddCallbackForAddon(ns.PWQL, NAME, function()
    ns.Skin.Register()
end)

E:RegisterModule(M:GetName())
