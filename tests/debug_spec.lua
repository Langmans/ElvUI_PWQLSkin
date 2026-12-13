-- The log for _DebugLog (Debug.lua), on a stand-in for that addon's DLAPI.

describe("the debug log", function()
    local lines
    before_each(function()
        lines = {}
        _G.DLAPI = {
            DebugLog = function(tab, format, ...)
                lines[#lines + 1] = tab .. ": " .. format:format(...)
            end,
        }
    end)
    after_each(function()
        _G.DLAPI = nil
    end)

    it("has each part as it is skinned, once, in a tab under the folder name", function()
        local client = NewClient({ name = "Tester" })
        client:Open()
        client:Open()
        assert.are.same({
            "Tester: skin~window",
            "Tester: skin~map panel",
            "Tester: skin~scroll bar",
            "Tester: skin~plate hidden",
        }, lines)
    end)

    it("says when the window opens without its map panel", function()
        NewClient({ mapLater = true }):Open()
        assert.are.equal("ElvUI_PWQLSkin: WARN~skin~not found: map panel", lines[2])
    end)

    it("says when ElvUI's quest skin is off", function()
        NewClient({ questSkin = false }):Open()
        assert.are.same({ "ElvUI_PWQLSkin: WARN~skin~ElvUI's quest skin is off: nothing skinned" }, lines)
    end)

    it("keeps a | from colouring the line, a ~ from ending a flag, and a % as it is", function()
        NewClient().ns.Log("skin", "a | b ~8 100%")
        assert.are.same({ "ElvUI_PWQLSkin: skin~a || b ≈8 100%" }, lines)
    end)

    it("does without _DebugLog", function()
        _G.DLAPI = nil
        assert.are.equal("Transparent", NewClient():Open().panel.template)
    end)
end)
