---@meta
-- Editor-only types: the parts of ElvUI, Eltruism, WindTools and Pretty Wide Quest Log the plugin
-- touches, as their own code defines them (ElvUI's Toolkit.lua and Skins.lua; Pretty Wide Quest
-- Log's Forever-Quest-Log.lua and Quest-Map.lua), and the plugin's own tables. Not in the .toc,
-- not in releases.

---ElvUI's global: { E, L, V, P, G }; the plugin uses the engine and the profile defaults.
---@class ElvUIGlobal
---@field [1] ElvUIEngine
---@field [4] table<string, table> profile defaults (P)

---@type ElvUIGlobal
ElvUI = nil

---An ElvUI colour: a table with r, g, b and sometimes a.
---@class ElvUIColor
---@field r number
---@field g number
---@field b number
---@field a? number

---@class ElvUIMedia
---@field backdropcolor ElvUIColor
---@field backdropfadecolor ElvUIColor
---@field bordercolor ElvUIColor

---@class ElvUIEngine
---@field media ElvUIMedia
---@field db table<string, any> the profile; the plugin's settings under its folder name
---@field public private table<string, any> the private settings
---@field Libs {ACH: LibAceConfigHelper}
---@field Options {args: table<string, table>}
---@field NewModule fun(self: ElvUIEngine, name: string, ...: string): ElvUIPWQLSkinModule
---@field RegisterModule fun(self: ElvUIEngine, name: string)
---@field GetModule fun(self: ElvUIEngine, name: string): any
---@field UpdateMedia fun(self: ElvUIEngine, mediaType: string?)

---@class ElvUIPWQLSkinModule
---@field GetName fun(self: ElvUIPWQLSkinModule): string
---@field SecureHook fun(self: ElvUIPWQLSkinModule, object: table, method: string, handler: string)

---ElvUI's Skins module (Skins.lua): what the plugin uses of it.
---@class ElvUISkins
---@field HandleFrame fun(self: ElvUISkins, frame: Frame, setBackdrop: boolean?, template: string?, x1: number?, y1: number?, x2: number?, y2: number?)
---@field HandleButton fun(self: ElvUISkins, button: Frame, strip: boolean?)
---@field HandleCloseButton fun(self: ElvUISkins, button: Frame)
---@field HandleEditBox fun(self: ElvUISkins, editBox: Frame)
---@field HandleDropDownBox fun(self: ElvUISkins, dropdown: Frame, width: number?)
---@field HandleTrimScrollBar fun(self: ElvUISkins, scrollBar: Frame)
---@field AddCallbackForAddon fun(self: ElvUISkins, addon: string, key: string, callback: fun())

---@class LibElvUIPlugin
---@field RegisterPlugin fun(self: LibElvUIPlugin, name: string, callback: fun())

---ElvUI's LibAceConfigHelper: the option builders the page uses.
---@class LibAceConfigHelper
---@field Group fun(self: LibAceConfigHelper, name: string, desc: string?, order: number, childGroups: string?, get: function?, set: function?, disabled: function?): {args: table<string, table>}
---@field Toggle fun(self: LibAceConfigHelper, name: string, desc: string?, order: number, tristate: boolean?, confirm: boolean?, width: (string|number)?, get: function?, set: function?, disabled: function?): table
---@field Description fun(self: LibAceConfigHelper, name: string, order: number): table

---ElvUI's Toolkit adds these to every frame; the templates the parts are made on bring the rest.
---@class Frame
---@field SetTemplate fun(self: Frame, template: string?)
---@field CreateShadow fun(self: Frame, size: number?)
---@field backdrop? Frame the backdrop ElvUI's CreateBackdrop made under the frame
---@field shadow? Frame the shadow CreateShadow made
---@field customBackdropAlpha? number the alpha SetTemplate gives the backdrop over the template's
---@field template? string the template SetTemplate put the frame on
---@field backdropInfo? {edgeFile: string?} BackdropTemplateMixin's backdrop
---@field SetBackdrop fun(self: Frame, info: table?) BackdropTemplateMixin's, which SetTemplate mixes in
---@field SetupMenu? function DropdownButtonMixin's: only a drop-down has it
---@field GetThumb? fun(self: Frame): Frame ScrollBarMixin's: MinimalScrollBar has it
---@field Track? Frame MinimalScrollBar's track
---@field NarrationGetName? function UIPanelCloseButtonNarrationMixin's: a close button has it
---@field Left? Texture UIPanelButtonTemplate's left piece
---@field Middle? Texture
---@field Right? Texture
---@field ScrollContainer? Frame MapCanvasMixin's: the quest map's canvas has it

---Pretty Wide Quest Log's window on Forever (Forever-Quest-Log.lua).
---@type Frame
PrettyWideQuestLogFrame = nil

---Eltruism's addon object: ShadowColor colours a shadow CreateShadow made.
---@class EltruismAddon
---@field ShadowColor fun(self: EltruismAddon, shadow: Frame?)

---@type EltruismAddon?
ElvUI_EltreumUI = nil

---Eltruism's shadow settings (E.db.ElvUI_EltreumUI.skins.shadow).
---@class EltruismShadowSettings
---@field enable boolean
---@field length number

---WindTools' skin settings (E.private.WT.skins).
---@class WindToolsSkinSettings
---@field enable boolean
---@field shadow boolean

---@class WindToolsAddon
---@field Modules {Skins: {CreateShadow: fun(self: table, frame: Frame)}}

---WindTools' global: { W, F, ... }.
---@class WindToolsGlobal
---@field [1] WindToolsAddon

---@type WindToolsGlobal?
WindTools = nil

---The plugin's settings in the profile (Core.lua's P[NAME]).
---@class ElvUIPWQLSkinSettings
---@field shadow boolean Eltruism's or WindTools' shadow round the window and the map
---@field opaque boolean the backdrops without ElvUI's see-through alpha

---Shadow.lua.
---@class ElvUIPWQLSkinShadow
---@field variants {eltruism: string, windtools: string}
---@field AddonLoaded fun(): boolean
---@field Variant fun(): string?
---@field Update fun(frame: Frame)

---Skin.lua.
---@class ElvUIPWQLSkinSkin
---@field kinds {button: string, close: string, editBox: string, dropdown: string, scrollBar: string, panel: string}
---@field INSET {left: number, top: number, right: number, bottom: number}
---@field Kind fun(frame: Frame): string?
---@field Register fun()
---@field Refresh fun()

---The addon's private namespace, shared by its files.
---@class ElvUIPWQLSkinNamespace
---@field NAME string
---@field PWQL string the folder of Pretty Wide Quest Log
---@field db fun(): ElvUIPWQLSkinSettings
---@field Update fun()
---@field InsertOptions fun()
---@field Shadow ElvUIPWQLSkinShadow
---@field Skin ElvUIPWQLSkinSkin
