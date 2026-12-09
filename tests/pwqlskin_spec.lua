-- The plugin on the test client (tests/wow.lua): what Pretty Wide Quest Log leaves of its window
-- when it skins it with ElvUI itself (its map panel, Zone Info's scroll bar, the shadows), the
-- shadows of Eltruism and WindTools, and its options page.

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

    it("skins the map panel when Pretty Wide Quest Log loads after it", function()
        local client = NewClient({ pwql = false })
        client:LoadPWQL()
        assert.are.equal("Transparent", client:Open().panel.template)
    end)
end)

describe("the window", function()
    it("is left to Pretty Wide Quest Log's own ElvUI skin", function()
        local window = NewClient():Open().window
        assert.is_true(window.pwqlSkinned)
        assert.are.equal(1, window.backdropColor[4])
        assert.is_nil(window.backdrop)
    end)

    it("gets Eltruism's shadow while its shadows are on, and WindTools' while its are", function()
        assert.is_true(NewClient({ eltruism = true }):Open().window.shadow.colored)
        assert.is_true(NewClient({ windtools = true }):Open().window.shadow.wind)
    end)
end)

describe("the map panel", function()
    it("loses the Quest Arrow menu's plate for ElvUI's opaque backdrop", function()
        local client = NewClient()
        local parts = client:Open()
        assert.is_false(parts.plate.shown)
        assert.are.equal("Transparent", parts.panel.template)
        assert.are.same(rgba(client.E.media.backdropfadecolor, 1), parts.panel.backdropColor)
    end)

    it("is see-through as ElvUI's own windows with the opaque switch off, and back", function()
        local client = NewClient()
        local panel = client:Open().panel
        local fade = client.E.media.backdropfadecolor
        client:Set("opaque", false)
        assert.are.same(rgba(fade, fade.a), panel.backdropColor)
        client:Set("opaque", true)
        assert.are.same(rgba(fade, 1), panel.backdropColor)
    end)

    it("takes ElvUI's new colours when its media change", function()
        local client = NewClient()
        local panel = client:Open().panel
        client.E.media.backdropfadecolor = { r = 0.3, g = 0.2, b = 0.1, a = 0.5 }
        client.E:UpdateMedia("font")
        assert.are_not.same({ 0.3, 0.2, 0.1, 1 }, panel.backdropColor)
        client.E:UpdateMedia()
        assert.are.same({ 0.3, 0.2, 0.1, 1 }, panel.backdropColor)
    end)

    it("gives Zone Info's scroll bar ElvUI's, and leaves what is on the map alone", function()
        local parts = NewClient():Open()
        assert.are.equal(1, parts.zoneBar.trimmed)
        assert.is_nil(parts.pin.trimmed)
        assert.is_nil(parts.listBar.trimmed)
    end)

    it("is skinned once, however often the window opens", function()
        local client = NewClient({ eltruism = true })
        client:Open()
        local parts = client:Open()
        assert.are.equal(1, parts.zoneBar.trimmed)
        assert.is_true(parts.panel.shadow.colored)
    end)

    it("is skinned the first time the window opens after Pretty Wide Quest Log built it", function()
        local client = NewClient({ mapLater = true })
        local parts = client:Open()
        assert.is_nil(parts.panel)
        parts.BuildMap()
        client:Open()
        assert.are.equal("Transparent", parts.panel.template)
        assert.is_false(parts.plate.shown)
    end)
end)

describe("without ElvUI's quest skin", function()
    it("leaves the window and its map to Pretty Wide Quest Log's own look", function()
        local parts = NewClient({ questSkin = false, eltruism = true }):Open()
        assert.is_nil(parts.window.template)
        assert.is_nil(parts.window.shadow)
        assert.is_nil(parts.panel.template)
        assert.is_true(parts.plate.shown)
        assert.is_nil(parts.zoneBar.trimmed)
    end)
end)

describe("the shadows", function()
    it("are round the window and the map panel while Eltruism's shadows are on", function()
        local parts = NewClient({ eltruism = true }):Open()
        for _, frame in ipairs({ parts.window, parts.panel }) do
            assert.is_true(frame.shadow.colored)
            assert.are.equal(4, frame.shadow.length)
            assert.is_true(frame.shadow.shown)
        end
    end)

    it("are not there while Eltruism's or WindTools' own shadows are off, nor without them", function()
        local setups =
            { { eltruism = false }, { windtools = false }, { windtools = true, windtoolsShadow = false }, {} }
        for _, opts in ipairs(setups) do
            local parts = NewClient(opts):Open()
            assert.is_nil(parts.window.shadow)
            assert.is_nil(parts.panel.shadow)
        end
    end)

    it("hide and show with the shadow switch", function()
        local client = NewClient({ eltruism = true })
        local parts = client:Open()
        client:Set("shadow", false)
        assert.is_false(parts.window.shadow.shown)
        assert.is_false(parts.panel.shadow.shown)
        client:Set("shadow", true)
        assert.is_true(parts.window.shadow.shown)
    end)
end)

describe("the switch under ElvUI's Skins", function()
    ---@param client table
    ---@return table
    local function switch(client)
        client:LoadOptions()
        return client.E.Options.args.skins.args.ElvUI_PWQLSkin
    end

    it("is named after Pretty Wide Quest Log and shows whether ElvUI's quest skin is on", function()
        local option = switch(NewClient())
        assert.are.equal("Pretty Wide Quest Log", option.name)
        assert.is_string(option.desc)
        assert.is_true(option.get())
        assert.is_false(switch(NewClient({ questSkin = false })).get())
    end)

    it("turns ElvUI's Blizzard skins and their quest skin on, and asks for a reload", function()
        local client = NewClient({ questSkin = false })
        client.E.private.skins.blizzard.enable = false
        switch(client).set(nil, true)
        assert.is_true(client.E.private.skins.blizzard.enable)
        assert.is_true(client.E.private.skins.blizzard.quest)
        assert.is_true(client.E.ShowPopup)
    end)

    it("turns only the quest skin off, leaving ElvUI's other Blizzard skins on", function()
        local client = NewClient()
        switch(client).set(nil, false)
        assert.is_true(client.E.private.skins.blizzard.enable)
        assert.is_false(client.E.private.skins.blizzard.quest)
        assert.is_true(client.E.ShowPopup)
    end)

    it("is hidden without Pretty Wide Quest Log", function()
        assert.is_false(switch(NewClient()).hidden())
        assert.is_true(switch(NewClient({ pwql = false })).hidden())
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
end)
