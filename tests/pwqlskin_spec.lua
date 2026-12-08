-- The plugin on the test client (tests/wow.lua): Pretty Wide Quest Log's window and quest map on
-- ElvUI's look, the shadows of Eltruism and WindTools, and its options page.

---@param c ElvUIColor
---@param a number?
---@return number[]
local function rgba(c, a)
    return { c.r, c.g, c.b, a or 1 }
end

describe("the plugin", function()
    it("takes every name the game sees from its folder", function()
        local client = NewClient({ name = "Tester" })
        assert.are.equal("Tester", client.plugin)
        assert.are.equal("Tester", client.registered)
        assert.are.equal("Tester", client.callbacks["Pretty-Wide-Quest-Log"].key)
        assert.is_table(client.E.db.Tester)
        assert.is_table(client:LoadOptions())
    end)

    it("starts without Pretty Wide Quest Log and skins nothing", function()
        local client = NewClient({ pwql = false })
        client.E:UpdateMedia()
        client:Set("opaque", false)
    end)

    it("skins the window when Pretty Wide Quest Log loads after it", function()
        local client = NewClient({ pwql = false })
        local window = client:LoadPWQL().window
        assert.are.equal("Transparent", window.backdrop.template)
    end)
end)

describe("the window", function()
    it("hides its art and book icon, ElvUI's backdrop inside the drawn border instead", function()
        local client = NewClient()
        local parts = client.pwql
        assert.is_false(parts.bookIcon.shown)
        for _, art in ipairs(parts.art) do
            assert.is_false(art.shown)
        end
        local backdrop = parts.window.backdrop
        assert.are.equal("Transparent", backdrop.template)
        assert.are.same({ 11, -9 }, backdrop.points.TOPLEFT)
        assert.are.same({ -33, 46 }, backdrop.points.BOTTOMRIGHT)
    end)

    it("is opaque by default, so Questie's tracker behind it does not show through", function()
        local client = NewClient()
        local backdrop = client.pwql.window.backdrop
        assert.are.same(rgba(client.E.media.backdropfadecolor, 1), backdrop.backdropColor)
    end)

    it("is see-through as ElvUI's own windows with the opaque switch off, and back", function()
        local client = NewClient()
        local backdrop = client.pwql.window.backdrop
        local fade = client.E.media.backdropfadecolor
        client:Set("opaque", false)
        assert.are.same(rgba(fade, fade.a), backdrop.backdropColor)
        client:Set("opaque", true)
        assert.are.same(rgba(fade, 1), backdrop.backdropColor)
    end)

    it("takes ElvUI's new colours when its media change", function()
        local client = NewClient()
        client.E.media.backdropfadecolor = { r = 0.3, g = 0.2, b = 0.1, a = 0.5 }
        client.E:UpdateMedia("font")
        assert.are_not.same({ 0.3, 0.2, 0.1, 1 }, client.pwql.window.backdrop.backdropColor)
        client.E:UpdateMedia()
        assert.are.same({ 0.3, 0.2, 0.1, 1 }, client.pwql.window.backdrop.backdropColor)
    end)
end)

describe("the window's parts", function()
    it("are left alone until the window first opens", function()
        local client = NewClient()
        assert.is_nil(client.pwql.close.handled)
    end)

    it("get ElvUI's buttons, their art stripped, the Ask button of Zone Info too", function()
        local parts = NewClient():Open()
        for _, button in ipairs(parts.buttons) do
            assert.are.equal("HandleButton", button.handled)
            assert.are.same({ true }, button.handledArgs)
        end
        assert.are.equal("HandleButton", parts.ask.handled)
    end)

    it("get ElvUI's close buttons, on the window and on the map", function()
        local parts = NewClient():Open()
        assert.are.equal("HandleCloseButton", parts.close.handled)
        assert.are.equal("HandleCloseButton", parts.mapClose.handled)
    end)

    it("give the search box ElvUI's edit box and the zone drop-down ElvUI's at its own width", function()
        local parts = NewClient():Open()
        assert.are.equal("HandleEditBox", parts.search.handled)
        assert.are.equal("HandleDropDownBox", parts.dropdown.handled)
        assert.are.same({ 150 }, parts.dropdown.handledArgs)
    end)

    it("give every scroll bar ElvUI's, the list's, the details' and Zone Info's", function()
        local parts = NewClient():Open()
        for _, bar in ipairs({ parts.listBar, parts.detailBar, parts.zoneBars[1], parts.zoneBars[2] }) do
            assert.are.equal("HandleTrimScrollBar", bar.handled)
            assert.is_nil(bar.Back.handled)
        end
    end)

    it("put the map and Zone Info on ElvUI's opaque backdrop instead of the dialog border", function()
        local client = NewClient()
        local parts = client:Open()
        for _, panel in ipairs({ parts.holder, parts.zoneInfo }) do
            assert.are.equal("Transparent", panel.template)
            assert.are_not.equal(DIALOG_BORDER, panel.backdropInfo.edgeFile)
            assert.are.same(rgba(client.E.media.backdropfadecolor, 1), panel.backdropColor)
        end
        client:Set("opaque", false)
        assert.are.equal(client.E.media.backdropfadecolor.a, parts.holder.backdropColor[4])
    end)

    it("leave the resize grip, the quest rows and whatever is on the map alone", function()
        local parts = NewClient():Open()
        assert.is_nil(parts.grip.handled)
        assert.is_nil(parts.row.handled)
        assert.is_nil(parts.pin.handled)
    end)

    it("are each skinned once, however often the window opens", function()
        local client = NewClient()
        client:Open()
        local parts = client:Open()
        assert.are.equal(1, parts.close.handledTimes)
        assert.are.equal(1, parts.buttons[1].handledTimes)
    end)

    it("include a part made after the window first opened, the next time it opens", function()
        local client = NewClient()
        local parts = client:Open()
        local late = client.Frame("EditBox", parts.window)
        client:Open()
        assert.are.equal("HandleEditBox", late.handled)
    end)
end)

describe("the shadows", function()
    it("are Eltruism's round the window and the map while its shadows are on", function()
        local parts = NewClient({ eltruism = true }):Open()
        for _, frame in ipairs({ parts.window.backdrop, parts.holder, parts.zoneInfo }) do
            assert.is_true(frame.shadow.colored)
            assert.are.equal(4, frame.shadow.length)
            assert.is_true(frame.shadow.shown)
        end
    end)

    it("are WindTools' while its skins and shadows are on", function()
        local parts = NewClient({ windtools = true }):Open()
        assert.is_true(parts.window.backdrop.shadow.wind)
        assert.is_true(parts.holder.shadow.wind)
    end)

    it("are not there while Eltruism's or WindTools' own shadows are off, nor without them", function()
        for _, opts in ipairs({
            { eltruism = false },
            { windtools = false },
            { windtools = true, windtoolsShadow = false },
            {},
        }) do
            local parts = NewClient(opts):Open()
            assert.is_nil(parts.window.backdrop.shadow)
        end
    end)

    it("hide and show with the shadow switch", function()
        local client = NewClient({ eltruism = true })
        local backdrop = client:Open().window.backdrop
        client:Set("shadow", false)
        assert.is_false(backdrop.shadow.shown)
        client:Set("shadow", true)
        assert.is_true(backdrop.shadow.shown)
    end)
end)

describe("the options page", function()
    it("greys out the shadow switch without Eltruism and WindTools", function()
        assert.is_true(NewClient():Option("shadow").disabled())
        assert.is_false(NewClient({ windtools = true }):Option("shadow").disabled())
        assert.is_false(NewClient({ eltruism = true }):Option("shadow").disabled())
    end)

    it("reads and writes each setting by its key", function()
        local client = NewClient()
        local page = client:LoadOptions()
        assert.is_true(page.get({ "opaque" }))
        client:Set("opaque", false)
        assert.is_false(page.get({ "opaque" }))
        assert.is_false(client.E.db.ElvUI_PWQLSkin.opaque)
        assert.is_string(page.args.desc.name)
    end)

    it("is left out without ElvUI_Options", function()
        local client = NewClient({ noOptions = true })
        assert.is_nil(client.E.Options)
    end)
end)
