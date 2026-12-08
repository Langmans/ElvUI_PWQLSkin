# ElvUI Pretty Wide Quest Log Skin

An ElvUI plugin that gives **Pretty Wide Quest Log**'s window ElvUI's look, for WoW: Forever.

- **The window**: the classic quest log art and book icon are gone; ElvUI's backdrop sits on the
  art's border instead. Opaque by default, so a quest tracker behind the window does not show
  through the quest text.
- **Its parts** through ElvUI's own skins: the buttons (Track, Abandon, Share, Exit, Expand All,
  Track All, Show Map, Zone Info's Ask), the close buttons, the search box, the scroll bars of the
  list, the details and Zone Info, and the map's zone drop-down.
- **The quest map and Zone Info** on ElvUI's backdrop instead of the dialog border.
- **Shadows**: with Eltruism or WindTools loaded and that addon's own shadows on, the window, the
  map and Zone Info get its shadow.

Pretty Wide Quest Log, Eltruism and WindTools are optional; without Pretty Wide Quest Log the
plugin does nothing. On Classic Era and TBC, Pretty Wide Quest Log skins itself under ElvUI; this
plugin is for Forever, where it has its own window.

## Use

Nothing to switch on: the skin is there once the plugin is loaded. Options under `/ec` > **Pretty
Wide Quest Log Skin**: opaque or see-through, and the shadows.

## How it works

Pretty Wide Quest Log has no skin API and keeps its frames to itself; only the window has a
global name, `PrettyWideQuestLogFrame`. ElvUI's Skins calls the plugin once the addon is loaded:
the window gets `S:HandleFrame` with its backdrop inset to the art's border. Each time the window
opens, the plugin looks at the window's children (and those of the map and Zone Info) and paints
each part it has not painted yet, by the template it was made on:

| Part | Known by | ElvUI |
| --- | --- | --- |
| edit box | `EditBox` | `HandleEditBox` |
| drop-down | `SetupMenu` (DropdownButtonMixin) | `HandleDropDownBox` |
| scroll bar | `Track` and `GetThumb` (MinimalScrollBar) | `HandleTrimScrollBar` |
| close button | `NarrationGetName` (UIPanelCloseButtonNoScripts) | `HandleCloseButton` |
| button | `Left`, `Middle`, `Right` (UIPanelButtonTemplate) | `HandleButton` |
| panel | the dialog border as its backdrop | `SetTemplate("Transparent")` |

The map's canvas is skipped: the pins on it are the map's. Anything not recognised is left alone.
Backdrops are painted again after `E:UpdateMedia` and after an option changes.

## Development

`lua tests/check.lua` runs StyLua, WoW Lua LS, the busted specs and the coverage check (100%).
`tests/setup-lua.ps1` sets up Lua 5.1 and the test rocks in `.lua\`. `InGame/Tests.lua` holds
WoWUnit tests that check, in the game, what the specs' test client assumes about ElvUI, the
templates and Pretty Wide Quest Log; it is only in development builds.

## License

MIT, see [LICENSE](LICENSE).
