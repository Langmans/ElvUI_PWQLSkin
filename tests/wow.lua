-- A simulated client for the plugin. ElvUI: E with its media and profile, SetTemplate,
-- CreateBackdrop and CreateShadow as Toolkit.lua has them, the Skins module's handlers and addon
-- callbacks, LibElvUIPlugin, AceLocale and LibAceConfigHelper. Eltruism and WindTools: their shadow
-- settings and makers. Pretty Wide Quest Log: its Forever window as its Forever-Quest-Log.lua,
-- Forever-Quest-List.lua, Forever-Quest-Details.lua, Quest-Map.lua, Questie-Map.lua and
-- Zone-Info.lua build it, each frame with the template's parts the plugin looks at.
-- NewClient() resets the globals, loads the .toc's files, then logs in.

---@class TestClientOptions
---@field name string? the folder name the plugin is loaded under, default ElvUI_PWQLSkin
---@field pwql boolean? default true: Pretty Wide Quest Log is loaded before the plugin
---@field noOptions boolean? ElvUI_Options not loaded
---@field db table? the plugin's settings in the profile, over its defaults
---@field eltruism boolean? Eltruism (ElvUI_EltreumUI) is loaded, with its shadows on (true) or off
---@field windtools boolean? ElvUI_WindTools is loaded, with its skins on (true) or off
---@field windtoolsShadow boolean? WindTools' own shadow option, default on

---@param t table
---@return table
local function copy(t)
    local c = {}
    for k, v in pairs(t) do
        c[k] = type(v) == "table" and copy(v) or v
    end
    return c
end

-- BackdropTemplate's pieces (Backdrop.lua): eight on the border layer, the centre on the background.
BACKDROP_PIECES = {
    "TopLeftCorner",
    "TopRightCorner",
    "BottomLeftCorner",
    "BottomRightCorner",
    "TopEdge",
    "BottomEdge",
    "LeftEdge",
    "RightEdge",
    "Center",
}

-- The border Pretty Wide Quest Log gives its map and Zone Info (Quest-Map.lua).
DIALOG_BORDER = "Interface\\DialogFrame\\UI-DialogBox-Border"

---@param opts TestClientOptions?
function NewClient(opts)
    opts = opts or {}
    local name = opts.name or "ElvUI_PWQLSkin"
    local client = { modules = {}, ns = {}, NAME = name, callbacks = {} }

    function wipe(t)
        for k in pairs(t) do
            t[k] = nil
        end
        return t
    end

    function hooksecurefunc(object, method, hook)
        if hook == nil then
            object, method, hook = _G, object, method
        end
        local original = object[method]
        object[method] = function(...)
            local results = { original(...) }
            hook(...)
            return unpack(results)
        end
    end

    ---A texture as the client keeps one: its layer, art, alpha and whether it shows.
    ---@param layer string?
    ---@return table
    local function Texture(layer)
        local t = { layer = layer or "ARTWORK", alpha = 1, shown = true }
        function t:IsObjectType(kind)
            return kind == "Texture"
        end
        function t:SetTexture(file)
            self.file = file
        end
        function t:SetVertexColor(r, g, b, a)
            self.vertex = { r, g, b, a or 1 }
        end
        function t:SetAlpha(a)
            self.alpha = a
        end
        function t:Show()
            self.shown = true
        end
        function t:Hide()
            self.shown = false
        end
        return t
    end
    client.Texture = Texture

    ---A frame as the client makes one, with the backdrop API on every frame (ElvUI's SetTemplate
    ---adds BackdropTemplate where it is missing), ElvUI's toolkit, and the scripts a test can fire.
    ---@param kind string? the object type, default "Frame"
    ---@param parent table?
    ---@param frameName string? a global name, as CreateFrame's
    ---@return table
    local function Frame(kind, parent, frameName)
        local f = {
            kind = kind or "Frame",
            children = {},
            regions = {},
            points = {},
            scripts = {},
            shown = true,
            parent = parent,
            name = frameName,
        }
        if frameName then _G[frameName] = f end
        f.level = parent and parent.level + 1 or 1
        if parent then parent.children[#parent.children + 1] = f end
        function f:IsObjectType(objectType)
            return self.kind == objectType or (objectType == "Button" and self.kind == "DropdownButton")
        end
        function f:GetChildren()
            return unpack(self.children)
        end
        function f:GetNumChildren()
            return #self.children
        end
        function f:GetRegions()
            return unpack(self.regions)
        end
        function f:CreateTexture(_, layer)
            local t = Texture(layer)
            self.regions[#self.regions + 1] = t
            return t
        end
        function f:ClearAllPoints()
            wipe(self.points)
        end
        function f:SetPoint(point, ...)
            self.points[point] = { ... }
        end
        -- ElvUI's Point: SetPoint with its pixel scaling.
        f.Point = f.SetPoint
        function f:GetFrameLevel()
            return self.level
        end
        function f:Show()
            self.shown = true
        end
        function f:Hide()
            self.shown = false
        end
        function f:SetScript(script, fn)
            self.scripts[script] = fn
        end
        function f:HookScript(script, fn)
            local old = self.scripts[script]
            self.scripts[script] = function(...)
                if old then old(...) end
                fn(...)
            end
        end
        function f:Fire(script)
            if self.scripts[script] then self.scripts[script](self) end
        end
        ---BackdropTemplate's SetBackdrop: the info kept as backdropInfo, its pieces textures of the
        ---frame itself, made the first time and kept by every later SetBackdrop.
        function f:SetBackdrop(info)
            self.backdropInfo = info
            if not info or self.Center then return end
            for _, piece in ipairs(BACKDROP_PIECES) do
                self[piece] = self:CreateTexture(nil, piece == "Center" and "BACKGROUND" or "BORDER")
            end
        end
        function f:SetBackdropColor(r, g, b, a)
            self.backdropColor = { r, g, b, a or 1 }
        end
        function f:SetBackdropBorderColor(r, g, b, a)
            self.borderColor = { r, g, b, a or 1 }
        end
        function f:SetTemplate(...)
            return client.E:SetTemplate(self, ...)
        end
        ---Toolkit.lua's CreateBackdrop: a frame under this one, on the template.
        function f:CreateBackdrop(template)
            self.backdrop = Frame("Frame", self)
            self.backdrop:SetTemplate(template)
        end
        ---Toolkit.lua's StripTextures: every texture of the frame emptied and hidden.
        function f:StripTextures()
            for _, region in ipairs(self.regions) do
                if region:IsObjectType("Texture") then
                    region:SetTexture(nil)
                    region:Hide()
                end
            end
        end
        function f:CreateShadow(size)
            self.shadow = Frame("Frame", self)
            self.shadow.length = size
        end
        return f
    end
    client.Frame = Frame

    UIParent = Frame("Frame")

    -- LibStub with the libraries the plugin asks for.
    local locales = {}
    local ACH = {}
    function ACH:Group(groupName, desc, order, childGroups, get, set)
        return { type = "group", name = groupName, desc = desc, order = order, get = get, set = set, args = {} }
    end
    function ACH:Toggle(toggleName, desc, order, _, _, width, get, set, disabled)
        return {
            type = "toggle",
            name = toggleName,
            desc = desc,
            order = order,
            width = width,
            get = get,
            set = set,
            disabled = disabled,
        }
    end
    function ACH:Description(descName, order)
        return { type = "description", name = descName, order = order }
    end
    local libs = {
        ["AceLocale-3.0"] = {
            NewLocale = function(_, app, _, isDefault)
                if not isDefault then return nil end
                locales[app] = setmetatable({}, {
                    __newindex = function(t, k, v)
                        rawset(t, k, v == true and k or v)
                    end,
                })
                return locales[app]
            end,
            GetLocale = function(_, app)
                return locales[app]
            end,
        },
        ["LibElvUIPlugin-1.0"] = {
            RegisterPlugin = function(_, pluginName, callback)
                client.plugin = pluginName
                client.optionsCallback = callback
            end,
        },
    }
    function LibStub(libName)
        return assert(libs[libName], "no library " .. libName)
    end

    -- ElvUI: the engine, its profile defaults (P), private defaults (V) and media.
    local E = { Libs = { ACH = ACH } }
    local P, V = { general = {} }, { general = {} }
    E.media = {
        backdropcolor = { r = 0.1, g = 0.1, b = 0.1 },
        backdropfadecolor = { r = 0.06, g = 0.06, b = 0.06, a = 0.8 },
        bordercolor = { r = 0, g = 0, b = 0 },
        blankTex = "Interface\\ElvUI\\Blank",
    }
    E.Options = not opts.noOptions and { args = {} } or nil
    client.E = E

    ---Toolkit.lua's SetTemplate: ElvUI's blank backdrop, its colours (the faded one for
    ---"Transparent", the frame's customBackdropAlpha over the alpha), the border colour.
    function E:SetTemplate(frame, template)
        frame.template = template or "Default"
        frame:SetBackdrop({ edgeFile = self.media.blankTex, bgFile = self.media.blankTex, edgeSize = 1 })
        local c = template == "Transparent" and self.media.backdropfadecolor or self.media.backdropcolor
        local a = frame.customBackdropAlpha or (template == "Transparent" and c.a) or 1
        frame:SetBackdropColor(c.r, c.g, c.b, a)
        local b = self.media.bordercolor
        frame:SetBackdropBorderColor(b.r, b.g, b.b, 1)
    end
    function E:UpdateMedia(_) end

    -- Skins.lua: each handler marks the frame with what handled it, its arguments and how often.
    local S = {}
    for _, handler in ipairs({
        "HandleButton",
        "HandleCloseButton",
        "HandleEditBox",
        "HandleDropDownBox",
        "HandleTrimScrollBar",
    }) do
        S[handler] = function(_, frame, ...)
            frame.handled, frame.handledArgs = handler, { ... }
            frame.handledTimes = (frame.handledTimes or 0) + 1
        end
    end
    ---HandleFrame: the frame's textures stripped, then a backdrop on the template at the offsets.
    function S:HandleFrame(frame, setBackdrop, template, x1, y1, x2, y2)
        frame:StripTextures()
        assert(setBackdrop, "the plugin asks for a backdrop of its own")
        frame:CreateBackdrop(template or "Transparent")
        frame.backdrop:Point("TOPLEFT", x1 or 0, y1 or 0)
        frame.backdrop:Point("BOTTOMRIGHT", x2 or 0, y2 or 0)
    end
    ---AddCallbackForAddon: kept, and run once the client loads that addon (client:LoadAddon).
    function S:AddCallbackForAddon(addon, key, fn)
        client.callbacks[addon] = { key = key, fn = fn }
    end
    function E:GetModule(moduleName)
        return ({ Skins = S })[moduleName]
    end
    function E:NewModule(moduleName)
        local module = { name = moduleName }
        function module:GetName()
            return self.name
        end
        function module:SecureHook(object, method, handler)
            hooksecurefunc(object, method, function(...)
                self[handler](self, ...)
            end)
        end
        client.modules[moduleName] = module
        return module
    end
    function E:RegisterModule(moduleName)
        client.registered = moduleName
    end
    ElvUI = { E, {}, V, P, {} }

    ---A button on UIPanelButtonTemplate: its three art pieces under their keys.
    ---@param parent table
    ---@return table
    local function PanelButton(parent)
        local button = Frame("Button", parent)
        button.Left, button.Middle, button.Right =
            button:CreateTexture(nil, "BACKGROUND"),
            button:CreateTexture(nil, "BACKGROUND"),
            button:CreateTexture(nil, "BACKGROUND")
        return button
    end

    ---UIPanelCloseButtonNoScripts: a button with UIPanelCloseButtonNarrationMixin.
    ---@param parent table
    ---@return table
    local function CloseButton(parent)
        local button = Frame("Button", parent)
        function button:NarrationGetName() end
        return button
    end

    ---MinimalScrollBar: an EventFrame with its arrows, track and thumb.
    ---@param parent table
    ---@return table
    local function ScrollBar(parent)
        local bar = Frame("EventFrame", parent)
        bar.Back, bar.Forward, bar.Track = Frame("Button", bar), Frame("Button", bar), Frame("Frame", bar)
        local thumb = Frame("Button", bar.Track)
        function bar:GetThumb()
            return thumb
        end
        return bar
    end

    ---A DropdownButton on WowStyle2DropdownTemplate: DropdownButtonMixin's SetupMenu.
    ---@param parent table
    ---@return table
    local function Dropdown(parent)
        local dropdown = Frame("DropdownButton", parent)
        function dropdown:SetupMenu() end
        return dropdown
    end

    -- The templates CreateFrame knows, as the in-game tests make them.
    local templates = {
        UIPanelButtonTemplate = PanelButton,
        UIPanelCloseButtonNoScripts = CloseButton,
        MinimalScrollBar = ScrollBar,
        WowStyle2DropdownTemplate = Dropdown,
    }
    function CreateFrame(kind, _, parent, template)
        return templates[template] and templates[template](parent) or Frame(kind, parent)
    end
    C_AddOns = {
        IsAddOnLoaded = function(addon)
            return addon == "Pretty-Wide-Quest-Log" and _G.PrettyWideQuestLogFrame ~= nil
        end,
    }

    ---A frame on BackdropTemplate with Pretty Wide Quest Log's dialog border.
    ---@param parent table
    ---@return table
    local function DialogPanel(parent)
        local panel = Frame("Frame", parent)
        panel:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark", edgeFile = DIALOG_BORDER })
        return panel
    end

    ---Builds Pretty Wide Quest Log's window, as the game does when it loads, and runs ElvUI's
    ---callbacks for it. The parts the tests look at are kept on client.pwql.
    function client:LoadPWQL()
        local window = Frame("Frame", UIParent, "PrettyWideQuestLogFrame")
        window:Hide()
        local parts = { window = window, art = {} }
        parts.bookIcon = window:CreateTexture(nil, "BACKGROUND")
        for i = 1, 4 do
            parts.art[i] = window:CreateTexture(nil, "ARTWORK")
        end
        parts.close = CloseButton(window)
        parts.buttons = {}
        for i = 1, 4 do -- Track, Abandon, Exit, Share
            parts.buttons[i] = PanelButton(window)
        end
        parts.grip = Frame("Button", window)
        parts.search = Frame("EditBox", window)
        local listBox = Frame("Frame", window)
        parts.row = Frame("Button", Frame("Frame", listBox))
        parts.listBar = ScrollBar(window)
        for i = 5, 6 do -- Expand All, Track All
            parts.buttons[i] = PanelButton(window)
        end
        local detailScroll = Frame("ScrollFrame", Frame("Frame", window))
        parts.detailBar = ScrollBar(detailScroll)

        -- The quest map, docked: its holder, canvas (with a pin on it), close button, Show Map.
        local holder = DialogPanel(window)
        parts.holder = holder
        local canvas = Frame("Frame", holder, "PrettyWideQuestLogMapFrame")
        canvas.ScrollContainer = Frame("ScrollFrame", canvas)
        parts.pin = PanelButton(canvas)
        parts.buttons[7] = PanelButton(window)
        parts.mapClose = CloseButton(holder)
        parts.dropdown = Dropdown(holder)
        parts.dropdown.width = 150
        function parts.dropdown:GetWidth()
            return self.width
        end
        -- Zone Info under it, with its two scrolled columns and its Ask button.
        local box = DialogPanel(holder)
        parts.zoneInfo = box
        local content = Frame("Frame", box)
        parts.zoneBars = { ScrollBar(Frame("Frame", content)), ScrollBar(Frame("Frame", content)) }
        parts.ask = PanelButton(content)

        self.pwql = parts
        local callback = self.callbacks["Pretty-Wide-Quest-Log"]
        if callback then callback.fn() end
        return parts
    end

    -- The plugin's files, then login: ElvUI reads the profile and private settings, defaults
    -- included, and its Skins runs the callbacks of the addons loaded already.
    for _, file in ipairs(TOC_FILES) do
        assert(loadfile(file))(name, client.ns)
    end
    E.db = copy(P)
    E.private = copy(V)
    for k, v in pairs(opts.db or {}) do
        E.db[name][k] = v
    end
    -- WindTools: its skin settings and its Skins module's CreateShadow.
    _G.WindTools = nil
    if opts.windtools ~= nil then
        E.private.WT = { skins = { enable = opts.windtools, shadow = opts.windtoolsShadow ~= false } }
        local W = {
            Modules = {
                Skins = {
                    CreateShadow = function(_, frame)
                        frame.shadow = Frame("Frame", frame)
                        frame.shadow.wind = true
                    end,
                },
            },
        }
        _G.WindTools = { W }
    end
    -- Eltruism: its shadow settings and ShadowColor.
    _G.ElvUI_EltreumUI = nil
    if opts.eltruism ~= nil then
        E.db.ElvUI_EltreumUI = { skins = { shadow = { enable = opts.eltruism, length = 4 } } }
        _G.ElvUI_EltreumUI = {
            ShadowColor = function(_, shadow)
                shadow.colored = true
            end,
        }
    end
    _G.PrettyWideQuestLogFrame = nil
    if opts.pwql ~= false then client:LoadPWQL() end
    for _, module in pairs(client.modules) do
        module:Initialize()
    end

    ---Opens Pretty Wide Quest Log's window.
    function client:Open()
        local window = self.pwql.window
        window:Show()
        window:Fire("OnShow")
        return self.pwql
    end
    ---Loads ElvUI_Options: LibElvUIPlugin runs the plugin's callback.
    function client:LoadOptions()
        self.optionsCallback()
        return E.Options.args[name]
    end
    ---An option on the plugin's page by its key.
    function client:Option(key)
        return self:LoadOptions().args[key]
    end
    ---Changes a setting as its option on the page does.
    function client:Set(key, value)
        self:LoadOptions().set({ key }, value)
    end
    return client
end
