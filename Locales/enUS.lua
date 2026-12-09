local L = LibStub("AceLocale-3.0"):NewLocale((...), "enUS", true)

-- One line per string: a line StyLua splits after the "=" counts as missed in CI's coverage.
-- stylua: ignore start
L.TITLE = "Pretty Wide Quest Log Skin"
L.DESC = "Pretty Wide Quest Log skins its window with ElvUI itself while ElvUI's quest skin is on. This adds what it leaves: ElvUI's backdrop on the quest map's panel and Zone Info, ElvUI's scroll bar in Zone Info, and the shadows of Eltruism or WindTools."

L.questSkin_TITLE = "Pretty Wide Quest Log"
L.questSkin_DESC = "Pretty Wide Quest Log in ElvUI's look. It skins its quest log with ElvUI itself while ElvUI's quest skin is on, so this switches that skin: Blizzard > Quest Frames below, which gives Blizzard's own quest windows ElvUI's look too. Needs a reload."

L.shadow_TITLE = "Shadows"
L.shadow_DESC = "Eltruism's or WindTools' shadow round the window and the quest map's panel, while that addon's own shadows are on."
L.opaque_TITLE = "Opaque"
L.opaque_DESC = "The quest map's panel without ElvUI's see-through backdrop, as Pretty Wide Quest Log makes its window, so what is behind it does not show through Zone Info."
-- stylua: ignore end
