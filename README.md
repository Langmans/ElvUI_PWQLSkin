# ElvUI Pretty Wide Quest Log Skin

> [!WARNING]
> **Archived, no longer maintained.** The author no longer plays with Pretty Wide Quest Log. The
> plugin worked with its version 2026.12.08.A; whether the map plate is recognised was never
> confirmed in game. Pretty Wide Quest Log skins most of its window with ElvUI itself.

An ElvUI plugin that finishes **Pretty Wide Quest Log**'s own ElvUI skin, for WoW: Forever.

> [!NOTE]
> **Inspiration:** Pretty Wide Quest Log already skins itself with ElvUI, but leaves a few parts
> out. This plugin finishes them.

Pretty Wide Quest Log skins its quest log window with ElvUI itself while ElvUI's Blizzard quest
skin is on: the window, its buttons, search box, the list's and the details' scroll bars and the
close buttons. This plugin adds what it leaves:

- **The quest map's panel** (the map with Zone Info under it): ElvUI's backdrop instead of the
  Quest Arrow menu's plate. Opaque by default, as Pretty Wide Quest Log makes its window.
- **Zone Info's scroll bar**: ElvUI's.
- **Shadows**: with Eltruism or WindTools loaded and that addon's own shadows on, the window and
  the map's panel get its shadow.

With ElvUI's quest skin off, Pretty Wide Quest Log has a look of its own and the plugin leaves it
alone. Eltruism and WindTools are optional; Pretty Wide Quest Log is required, and without it the game
does not load the plugin.

## Use

`/ec` > **Skins** > **Pretty Wide Quest Log** switches the whole look on or off. Pretty Wide Quest
Log follows ElvUI's quest skin, so this switch is that skin (also under Skins > Blizzard >
Quest Frames, which skins Blizzard's own quest windows too); ElvUI asks for a reload after a change.
The plugin's own options under `/ec` > **Pretty Wide Quest Log Skin**: opaque or see-through, and
the shadows.

## How it works

Pretty Wide Quest Log keeps its frames to itself; only the window (`PrettyWideQuestLogFrame`) and
the map canvas (`PrettyWideQuestLogMapFrame`) have global names. ElvUI's Skins calls the plugin
once the addon is loaded, and the plugin hooks the window's OnShow, after the addon's own (which
skins the window). The first time the window opens with the map built:

- the map panel is the canvas's holder's parent; it gets ElvUI's `Transparent` template;
- under it, the plate (the frame whose first texture is the addon's `Route-Menu` art) is hidden,
  also when the panel's first show adds it, and every `MinimalScrollBar` (its `Track` and
  `GetThumb`) gets `HandleTrimScrollBar`. The canvas is skipped: the pins on it are the map's.

The panel and the shadows are painted again after `E:UpdateMedia` and after an option changes.

With _DebugLog installed, `Debug.lua` logs what the plugin finds and skins in a tab of its own under
`/dl`.

## Development

`lua tests/check.lua` runs StyLua, WoW Lua LS, the busted specs and the coverage check (100%).
`tests/setup-lua.ps1` sets up Lua 5.1 and the test rocks in `.lua\`. `InGame/Tests.lua` holds
WoWUnit tests that check, in the game, what the specs' test client assumes about ElvUI, the
client and Pretty Wide Quest Log; it is only in development builds.

## License

MIT, see [LICENSE](LICENSE).
