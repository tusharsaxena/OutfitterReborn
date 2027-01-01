-- tests/test_window_render.lua — what a repaint of the outfit window costs (performance-§13; the perf
-- audit's OutfitterReborn fix list, PL-R-OutfitterReborn F1-F3): which changes rebuild the list model
-- (NS.WindowListModel.Build) and which only bind the visible rows again from the cached entries.
-- tests/perf.lua holds the same rows as budget checks over the 120-outfit stress world; these cases
-- pin the same rules on a small scene, and the caches dropped across test mode (docs/test-sim/2026-12-26/).
-- One drawing rule too: a long name stays on its row's one line (docs/test-sim/2026-12-30/ TS-3).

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

test("window render: a long outfit or item name is cut off on one line, never wrapped over its neighbors", function()
    local NS = opened()
    for i, row in ipairs(NS.WindowRows.rows) do
        -- red under: SetWordWrap(false) dropped from either name in modules/Window_Rows.lua's regions().
        assertEqual(row.name:CanWordWrap(), false, "row " .. i .. "'s outfit name wraps")
        assertEqual(row.itemName:CanWordWrap(), false, "row " .. i .. "'s item name wraps")
    end
    assertEqual(#NS.WindowRows.rows, NS.WindowRows.COUNT)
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

-- ── the list model's caches (F3) ────────────────────────────────────────────────────────────────

local function counter(NS, mod, name)
    local n, real = { count = 0 }, NS[mod][name]
    NS[mod][name] = function(...) n.count = n.count + 1; return real(...) end
    return n
end

test("window render: a fold rebuilds the entries from the cached parts, with no sort and no bag walk", function()
    local NS = opened()
    local sorts = counter(NS, "WindowListModel", "SortedIds")
    local sections = counter(NS, "Inventory", "ItemSections")
    NS.Window.ToggleCollapsed("Accessory")
    NS.Window.ToggleCollapsed("Accessory")
    -- red under: LM.Build reading LM.SortedIds and Inventory.ItemSections afresh (the audit's rank 4).
    assertEqual(sorts.count, 0, "a fold sorted the outfits again")
    assertEqual(sections.count, 0, "a fold walked the bags again")
end)

test("window render: a close and reopen keeps the statuses, sorts and sections", function()
    local NS = opened()
    local statuses = counter(NS, "Outfits", "Status")
    local sections = counter(NS, "Inventory", "ItemSections")
    NS.Dock.Close()
    NS.Dock.Open()
    -- red under: Dock.Refresh's MarkDirty(true) (the audit's rank 6).
    assertEqual(statuses.count, 0, "a reopen recomputed every outfit's status")
    assertEqual(sections.count, 0, "a reopen walked the bags again")
end)

test("window render: an inventory change drops the sections and statuses; an outfit change the sorts too", function()
    local NS = opened()
    local sorts = counter(NS, "WindowListModel", "SortedIds")
    local sections = counter(NS, "Inventory", "ItemSections")
    local statuses = counter(NS, "Outfits", "Status")
    NS.SendBus(NS.MSG.INVENTORY_CHANGED, false, true)
    NS.Window.RenderIfDirty()
    assertEqual(sections.count, 1, "an inventory change kept the old sections")
    assertTrue(statuses.count > 0, "an inventory change kept the old statuses")
    -- red under: a cached build reading every outfit's status, not only the bound rows'.
    assertTrue(statuses.count <= NS.WindowRows.COUNT, "statuses were read for rows not shown")
    assertEqual(sorts.count, 0, "an inventory change sorted the outfits again")
    NS.Outfits.Create("Aardvark", { HeadSlot = { id = 0 } })
    NS.Window.RenderIfDirty()
    assertEqual(sorts.count, #NS.Outfits.Categories(), "an outfit change kept the old order")
    assertEqual(sections.count, 2, "an outfit change kept the old Odds 'n ends")
end)

test("window render: sections holding an unsettled item are read again at the next rebuild after item data", function()
    local NS = opened()
    local LM, Inv = NS.WindowListModel, NS.Inventory
    local real = Inv.ItemSections
    Inv.ItemSections = function()
        return { { key = "unused", labelKey = "Odds 'n ends", items = { { id = 1, name = "x", slot = "HeadSlot" } } } }
    end
    LM.Invalidate("inventory")
    NS.Window.MarkDirty(false)
    NS.Window.RenderIfDirty()
    Inv.ItemSections = real
    assertTrue(not LM.Stale(), "nothing has arrived yet")
    Inv.Flush()
    assertTrue(LM.Stale(), "the flush is not seen")
    local sections = counter(NS, "Inventory", "ItemSections")
    -- red under: LM.CachedSections keeping unsettled sections after a flush (a late level or binding
    -- would stay unread until the inventory changed).
    NS.Window.ToggleCollapsed("Accessory")
    assertEqual(sections.count, 1, "the unsettled sections were not read again")
    assertTrue(not LM.Stale())
end)

-- ── the timing marks (performance-§13, DebugLogTiming 1) ───────────────────────────────────────

local function timed(NS)
    local out = {}
    for _, k in ipairs(NS.DebugLog:Timings()) do out[k.label] = k.count end
    return out
end

test("window render: the open, a rebuild, the outfit menu, the broker menu and a simple search are timed", function()
    local NS, M = opened()
    -- red under: no NS.OpenTimer bracket (nothing timed, no TIMING line in /or debug).
    assertEqual(timed(NS)["outfit window"], 1, "the window's open was not timed")
    NS.Window.ToggleCollapsed("Accessory")
    assertTrue((timed(NS)["outfit list rebuild"] or 0) >= 1, "a rebuild was not timed")
    local id = NS.Outfits.FindByName("Outfit 01")
    assertTrue(NS.OutfitMenu.Open(M.UIParent, id))
    NS.CloseMenu()
    M.LibStub("LibDataBroker-1.1"):GetDataObjectByName("OutfitterRebornOutfits").OnEnter(M.UIParent)
    NS.CloseMenu()
    NS.Optimize.Generate("Timed", { { stat = "ITEM_LEVEL" } }, {}, function() end)
    local t = timed(NS)
    assertEqual(t["outfit menu"], 1, "the outfit menu's open was not timed")
    assertEqual(t["outfits broker menu"], 1, "the broker menu's open was not timed")
    assertEqual(t["simple search"], 1, "the simple search was not timed")
end)

-- ── the cached list across test mode (docs/test-sim/2026-12-26/ TS-1) ──────────────────────────
--
-- The window's handlers drop the list model's caches on every message whatever the mode, so a change
-- made while test mode shows the samples is in the real list when test mode ends. Nothing else pins
-- it: test_preview checks the real list after test mode through the uncached LM.Build.

test("window render: a change made while test mode shows the samples is in the real list when it ends", function()
    -- red under: a handler that skips LM.Invalidate while NS.Preview.IsActive()
    local NS, M = scene({})
    local first = NS.Outfits.Create("Real One", { HeadSlot = { id = 0 } })
    M.__world:openCharacter()
    NS.Dock.Open()
    local Win = NS.Window
    Win.RenderIfDirty()
    local function listed(id)
        for _, e in ipairs(Win.entries) do if e.id == id then return true end end
        return false
    end
    assertTrue(listed(first), "the window opens on the real outfit (the cached parts primed)")
    NS.Preview.Start()
    Win.RenderIfDirty()
    local second = NS.Outfits.Create("Real Two", { HeadSlot = { id = 0 } })
    local sections = counter(NS, "Inventory", "ItemSections")
    NS.SendBus(NS.MSG.INVENTORY_CHANGED, false, true)
    Win.RenderIfDirty()
    for _, e in ipairs(Win.entries) do
        assertTrue(e.kind == "category" or e.placeholder == true, "a real entry in test mode: " .. tostring(e.id))
    end
    NS.Preview.Stop()
    Win.RenderIfDirty()
    assertTrue(listed(first), "the first real outfit is back")
    assertTrue(listed(second), "the outfit made during test mode is listed with no /reload")
    assertEqual(sections.count, 1, "the bag sections are read again after the inventory change made in test mode")
end)
