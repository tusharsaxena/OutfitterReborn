-- tests/test_window_render.lua — what a repaint of the outfit window costs (performance-§13; the perf
-- audit's OutfitterReborn fix list, PL-R-OutfitterReborn F1-F3): which changes rebuild the list model
-- (NS.WindowListModel.Build) and which only bind the visible rows again from the cached entries.
-- tests/perf.lua holds the same rows as budget checks over the 120-outfit stress world; these cases
-- pin the same rules on a small scene.

local T = _G.OUTFITTERREBORN_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local scene = dofile(T.root .. "/tests/dock_scene.lua")(T)

-- The window open on the sheet with more entries than its 14 rows, and a count of model builds.
local function opened()
    local NS, M = scene({})
    for i = 1, 20 do NS.Outfits.Create(("Outfit %02d"):format(i), { HeadSlot = { id = 0 } }) end
    M.__world:openCharacter()
    NS.Dock.Open()
    local LM, n = NS.WindowListModel, { builds = 0 }
    local real = LM.Build
    LM.Build = function(...) n.builds = n.builds + 1; return real(...) end
    return NS, M, n
end

test("window render: a scroll step binds the rows from the cached entries and builds nothing", function()
    local NS, _, n = opened()
    local Win = NS.Window
    assertTrue(#Win.entries > NS.WindowRows.COUNT, "the scene has entries enough to scroll")
    -- red under: Win.Render rebuilding the model on every call (the audit's rank 1).
    Win.SetOffset(2)
    assertEqual(n.builds, 0, "a scroll step rebuilt the list model")
    assertEqual(NS.WindowRows.rows[1].entry, Win.entries[3], "the first row shows the third entry")
    Win.SetOffset(0)
    assertEqual(n.builds, 0)
    assertEqual(NS.WindowRows.rows[1].entry, Win.entries[1])
end)

test("window render: a marked list is rebuilt on its next render", function()
    local NS, _, n = opened()
    NS.Outfits.Create("Zebra", { HeadSlot = { id = 0 } })
    NS.Window.RenderIfDirty()
    assertEqual(n.builds, 1, "OUTFIT_ADDED did not rebuild the list")
    local found = false
    for _, e in ipairs(NS.Window.entries) do
        if e.kind == "outfit" and NS.Outfits.Get(e.id).name == "Zebra" then found = true end
    end
    assertTrue(found, "the new outfit is not listed")
end)

test("window render: a select binds the rows again and builds nothing; the row shows it", function()
    local NS, _, n = opened()
    local target
    for _, e in ipairs(NS.Window.entries) do
        if e.kind == "outfit" then target = e.id; break end
    end
    NS.Stack.Select(target)
    NS.Window.RenderIfDirty()
    -- red under: SELECTION_CHANGED on the rebuild list (the audit's rank 2).
    assertEqual(n.builds, 0, "a select rebuilt the list model")
    local shown = false
    for _, row in ipairs(NS.WindowRows.rows) do
        if row.entry and row.entry.id == target then shown = row.selected == true end
    end
    assertTrue(shown, "the selected outfit's row is not drawn selected")
end)

test("window render: a stack change, the trigger dim and a skin look change rebind without a build", function()
    local NS, _, n = opened()
    local bound = 0
    local realBind = NS.WindowRows.Bind
    NS.WindowRows.Bind = function(...) bound = bound + 1; return realBind(...) end
    NS.SendBus(NS.MSG.STACK_CHANGED)
    NS.Window.RenderIfDirty()
    assertTrue(NS.SetByPath("auto.enabled", false))
    NS.Window.RenderIfDirty()
    assertEqual(n.builds, 0, "a look change rebuilt the list model")
    assertEqual(bound, 2 * NS.WindowRows.COUNT, "each look change binds the visible rows once")
end)
