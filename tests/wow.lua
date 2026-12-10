-- A simulated client for the plugin. ElvUI: E with its media, profile and private settings,
-- SetTemplate and CreateShadow as Toolkit.lua has them, the Skins module's handlers and addon
-- callbacks, LibElvUIPlugin, AceLocale and LibAceConfigHelper. Eltruism and WindTools: their shadow
-- settings and makers. Pretty Wide Quest Log 2026.12.08.A: its Forever window as
-- Forever-Quest-Log.lua builds it and Quest-Log-Skins.lua skins it under ElvUI, and its map panel as
-- Quest-Map.lua, Zone-Info.lua and Routes-Arrow-Menu-Panel.lua's plate build it.
-- NewClient() resets the globals, loads the .toc's files, then logs in.

---@class TestClientOptions
---@field name string? the folder name the plugin is loaded under, default ElvUI_PWQLSkin
---@field pwql boolean? default true: Pretty Wide Quest Log is loaded before the plugin
---@field mapLater boolean? Pretty Wide Quest Log builds its map panel only when client.pwql.BuildMap runs
---@field questSkin boolean? ElvUI's Blizzard quest skin, default on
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

-- The art of the Quest Arrow menu's plate, as Routes-Arrow-Menu-Panel.lua names it. The test client
-- gives a loose file's path back in a form of its own (forward slashes, the file's extension), so
-- the plugin cannot count on any one spelling.
PLATE_TEXTURE = "Interface\\AddOns\\Pretty-Wide-Quest-Log\\Includes\\Images\\Route-Menu"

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

    ---A texture as the client keeps one: its art and whether it shows.
    ---@return table
    local function Texture()
        local t = { shown = true }
        function t:IsObjectType(kind)
            return kind == "Texture"
        end
        function t:SetTexture(file)
            self.file = file
        end
        function t:GetTextureFilePath()
            return self.file and (self.file:gsub("\\", "/") .. ".tga")
        end
        return t
    end

    ---A frame as the client makes one, with the backdrop API on every frame (ElvUI's SetTemplate
    ---adds BackdropTemplate where it is missing), ElvUI's toolkit, and the scripts a test can fire.
    ---@param kind string? the object type, default "Frame"
    ---@param parent table?
    ---@param frameName string? a global name, as CreateFrame's
    ---@return table
    local function Frame(kind, parent, frameName)
        local f = { kind = kind or "Frame", children = {}, regions = {}, scripts = {}, shown = true, alpha = 1 }
        if frameName then _G[frameName] = f end
        function f:IsObjectType(objectType)
            return self.kind == objectType
        end
        function f:SetParent(newParent)
            if self.parent then
                for i, child in ipairs(self.parent.children) do
                    if child == self then table.remove(self.parent.children, i) end
                end
            end
            self.parent = newParent
            if newParent then newParent.children[#newParent.children + 1] = self end
        end
        function f:GetParent()
            return self.parent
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
        function f:CreateTexture()
            local t = Texture()
            self.regions[#self.regions + 1] = t
            return t
        end
        function f:SetAlpha(a)
            self.alpha = a
        end
        function f:Show()
            self.shown = true
        end
        function f:Hide()
            self.shown = false
        end
        function f:IsShown()
            return self.shown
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
        function f:SetBackdrop(info)
            self.backdropInfo = info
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
        function f:CreateShadow(size)
            self.shadow = Frame("Frame", self)
            self.shadow.length = size
        end
        f:SetParent(parent)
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
    function ACH:Toggle(toggleName, desc, order, _, _, width, get, set, disabled, hidden)
        return {
            type = "toggle",
            name = toggleName,
            desc = desc,
            order = order,
            width = width,
            get = get,
            set = set,
            disabled = disabled,
            hidden = hidden,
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
    local P, V = { general = {} }, { general = {}, skins = { blizzard = { enable = true, quest = true } } }
    E.media = {
        backdropcolor = { r = 0.1, g = 0.1, b = 0.1 },
        backdropfadecolor = { r = 0.06, g = 0.06, b = 0.06, a = 0.8 },
        bordercolor = { r = 0, g = 0, b = 0 },
        blankTex = "Interface\\ElvUI\\Blank",
    }
    -- ElvUI_Options: its Skins page among the others.
    E.Options = not opts.noOptions and { args = { skins = { type = "group", args = {} } } } or nil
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

    -- Skins.lua: HandleTrimScrollBar marks the bar with how often it ran.
    local S = {}
    function S:HandleTrimScrollBar(bar)
        bar.trimmed = (bar.trimmed or 0) + 1
    end
    ---AddCallbackForAddon: kept, and run once the client loads that addon (client:LoadPWQL).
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

    ---MinimalScrollBar: an EventFrame with its track and thumb.
    ---@param parent table
    ---@return table
    local function ScrollBar(parent)
        local bar = Frame("EventFrame", parent)
        bar.Track = Frame("Frame", bar)
        local thumb = Frame("Button", bar.Track)
        function bar:GetThumb()
            return thumb
        end
        return bar
    end

    ---Builds Pretty Wide Quest Log's window, as the game does when it loads, and runs ElvUI's
    ---callbacks for it. The parts the tests look at are kept on client.pwql.
    function client:LoadPWQL()
        local window = Frame("Frame", UIParent, "PrettyWideQuestLogFrame")
        window:Hide()
        local parts = { window = window }
        local canvas = Frame("Frame", UIParent, "PrettyWideQuestLogMapFrame")
        canvas.ScrollContainer = Frame("ScrollFrame", canvas)
        parts.canvas = canvas
        parts.listBar = ScrollBar(Frame("Frame", window))
        -- Quest-Log-Skins.lua: under ElvUI's quest skin, ElvUI's portrait frame handler the first
        -- time the window opens, its Transparent template on the window itself, made opaque.
        window:HookScript("OnShow", function(self)
            local blizzard = E.private.skins.blizzard
            if not (blizzard.enable and blizzard.quest) or self.pwqlSkinned then return end
            self.pwqlSkinned = true
            self.customBackdropAlpha = 1
            self:SetTemplate("Transparent")
        end)

        ---Quest-Map.lua and Zone-Info.lua, run with the add-on's other parts: the panel, its map
        ---under the header, Zone Info with its scroll bar and Ask button, and the plate its first show adds.
        function parts.BuildMap()
            local panel = Frame("Frame", window)
            parts.panel = panel
            panel:HookScript("OnShow", function(self)
                if parts.plate then return end
                local plate = Frame("Frame", self)
                plate.alpha = 0.8
                for _ = 1, 9 do
                    plate:CreateTexture():SetTexture(PLATE_TEXTURE)
                end
                parts.plate = plate
            end)
            Frame("Frame", panel) -- The header
            local holder = Frame("Frame", panel)
            canvas:SetParent(holder)
            parts.pin = ScrollBar(canvas)
            local box = Frame("Frame", panel)
            local scroll = Frame("ScrollFrame", box)
            parts.zoneBar = ScrollBar(box)
            parts.ask = Frame("Button", Frame("Frame", scroll))
        end
        if not opts.mapLater then parts.BuildMap() end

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
    E.private.skins.blizzard.quest = opts.questSkin ~= false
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
    _G.PrettyWideQuestLogFrame, _G.PrettyWideQuestLogMapFrame = nil, nil
    C_AddOns = {
        IsAddOnLoaded = function(addon)
            return addon == "Pretty-Wide-Quest-Log" and _G.PrettyWideQuestLogFrame ~= nil
        end,
    }
    function CreateFrame(kind, _, parent)
        if kind == "EventFrame" then return ScrollBar(parent) end
        return Frame(kind, parent)
    end
    if opts.pwql ~= false then client:LoadPWQL() end
    for _, module in pairs(client.modules) do
        module:Initialize()
    end

    ---Opens Pretty Wide Quest Log's window: its OnShow, then its map panel's.
    function client:Open()
        local parts = self.pwql
        parts.window:Show()
        parts.window:Fire("OnShow")
        if parts.panel then parts.panel:Fire("OnShow") end
        return parts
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
