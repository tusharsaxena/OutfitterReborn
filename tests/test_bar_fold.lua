-- tests/test_bar_fold.lua — MIN-OR (Ka0sAddonsCommonTasks docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md,
-- ruling D8; standalone-windows, *The minimize mark*): the outfit bar's minimize mark and its fold to the
-- "Outfits" band. The characterization cases come first and were green before the change: the expanded
-- bar's rows and height, a redraw that leaves the saved place alone, and the bar's lack of a resize grip.
-- The fold cases follow: the profile row, the mark, fold and expand, test mode's strip (and test mode
-- started on a folded bar through the real NS.Preview, docs/test-sim/2026-12-14 TS-2), a write from
-- elsewhere, a bottom corner, combat (no secure child), the hover hooks, the degraded load and the layout.
-- The outfit WINDOW carries no mark (ruling D2: it is always docked to the character sheet).
--
-- The scene is tests/bar_scene.lua's: a fresh instance, the geometry recorder and the bar shown.

local T = _G.OUTFITTERREBORN_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local H = dofile(T.root .. "/tests/bar_scene.lua")(T)
local scene, complete, accessory, settle, point = H.scene, H.complete, H.accessory, H.settle, H.point

--- The saved place as text, so a case compares it by value.
local function place(NS)
    local p = NS.db.profile.windows.bar
    return ("%s %s %s"):format(tostring(p.point), tostring(p.x), tostring(p.y))
end

--- Whether the bar's row frames show (row 1 and 2, `OutfitterRebornBarRow1..2`).
local function rowsShown(M)
    local n = 0
    for i = 1, 2 do
        local row = M["OutfitterRebornBarRow" .. i]
        if row and row:IsShown() then n = n + 1 end
    end
    return n
end

-- ── characterization (green before the change) ────────────────────────────────────────────────

test("bar fold (characterization): expanded, the rows show under the band and the bar is as tall as its layout", function()
    local NS, M, Bar = scene()
    complete(NS, "A"); accessory(NS, "B")
    settle(M)
    local f = Bar.Frame()
    assertEqual(rowsShown(M), 2, "both category rows show")
    assertEqual(#Bar.Buttons(), 2)
    local g = Bar.Layout.Compute(Bar.LayoutSpec({ 1, 1 }))
    assertEqual(f.__h, g.height, "the bar is as tall as its layout")
    assertTrue(f.__h > Bar.HeaderHeight(), "taller than its band")
    assertEqual(f.__w, g.width)
end)

test("bar fold (characterization): a redraw leaves the saved place alone and anchors at it", function()
    local NS, M, Bar = scene()
    complete(NS, "A")
    NS.db.profile.windows.bar = { point = "BOTTOMLEFT", x = 100, y = 50 }
    settle(M)
    local before = place(NS)
    for _ = 1, 3 do Bar.Refresh() end
    assertEqual(place(NS), before, "a redraw wrote the saved place")
    local p = point(Bar.Frame())
    assertEqual(p[1], "BOTTOMLEFT"); assertEqual(p[4], 100); assertEqual(p[5], 50)
end)

test("bar fold (characterization): the bar has no resize grip; its size is its layout's", function()
    local NS, M, Bar = scene()
    complete(NS, "A")
    settle(M)
    assertNil(Bar.Frame().grip, "the bar grew a resize grip")
end)

-- ── the fold (MIN-OR) ─────────────────────────────────────────────────────────────────────────

--- A shown bar with one outfit in each category, settled.
local function twoRows(opts)
    local NS, M, Bar, ctl = scene(opts)
    complete(NS, "A"); accessory(NS, "B")
    settle(M)
    return NS, M, Bar, ctl
end

local function click(f)
    f.minimize:__fire("OnClick", "LeftButton")
end

test("bar fold: bar.folded is a profile row, default off and never drawn, so an existing profile comes up expanded", function()
    local NS, M, Bar = twoRows()
    -- red under: no `folded` in defaults/Profile.lua's bar table, or no `bar.folded` row
    assertEqual(NS.defaults.profile.bar.folded, false)
    local row = NS.FindSchemaRow("bar.folded")
    assertTrue(row ~= nil, "no bar.folded row")
    assertEqual(row.type, "bool"); assertEqual(row.default, false)
    assertEqual(row.skipRender, true, "the panel would draw a checkbox for the mark's state")
    assertFalse(Bar.Folded())
    assertEqual(rowsShown(M), 2)
end)

test("bar fold: the band carries the stock minimize mark, inward of settings, in its tips", function()
    local NS, _, Bar = twoRows()
    local f = Bar.Frame()
    -- red under: no `spec.minimize` on the bar's NS.HeaderButtons
    assertTrue(f.minimize ~= nil, "the bar has no minimize mark")
    assertTrue(f.minimize == f.headerButtons.minimize, "the bar keeps the strip's mark")
    assertEqual(f.minimize.__tip, NS.L["Minimize window"])
    assertFalse(f.minimize:GetMinimized())
    assertTrue(f.fold ~= nil, "the bar has no fold")
end)

test("bar fold: a click folds the bar to its band and a second gives the rows and the height back", function()
    local NS, M, Bar = twoRows()
    local f = Bar.Frame()
    local w, h, before = f.__w, f.__h, place(NS)
    click(f)
    -- red under: a fold that keeps the rows (no body) or keeps the height (no re-lay through Bar_Layout)
    assertEqual(NS.db.profile.bar.folded, true, "the fold is not in the profile")
    assertEqual(f.__h, Bar.HeaderHeight(), "folded to the band")
    assertEqual(f.__w, w, "the band changed width")
    assertEqual(rowsShown(M), 0, "the rows show folded")
    assertEqual(#Bar.Buttons(), 0)
    assertTrue(f:IsShown(), "the bar itself stays shown")
    assertTrue(f.minimize:GetMinimized(), "the mark's face did not turn")
    assertEqual(f.minimize.__tip, NS.L["Expand window"])
    settle(M)
    assertEqual(f.__h, Bar.HeaderHeight(), "the settings echo unfolded it")
    assertEqual(place(NS), before, "the fold wrote the saved place")
    click(f)
    settle(M)
    assertEqual(NS.db.profile.bar.folded, false)
    assertEqual(f.__h, h, "the height did not come back")
    assertEqual(rowsShown(M), 2)
    assertEqual(#Bar.Buttons(), 2)
    assertFalse(f.minimize:GetMinimized())
    assertEqual(place(NS), before, "the expand wrote the saved place")
end)

test("bar fold: in test mode the bar folds to its band and the strip under it", function()
    local NS, M, Bar, ctl = scene({ hidden = true })
    ctl.preview = true
    ctl.previewRows = { { categoryID = "Complete", outfits = {
        { id = "preview:1", name = "Test Outfit 1", icon = 132276, placeholder = true } } } }
    NS.SendBus(NS.MSG.PREVIEW_CHANGED, true)
    settle(M)
    local f = Bar.Frame()
    click(f)
    settle(M)
    assertEqual(f.__h, Bar.HeaderHeight(true), "the strip's height is not kept")
    assertTrue(f.strip:IsShown(), "the strip went with the rows")
    assertEqual(#Bar.Buttons(), 0)
end)

--- A fresh instance with the REAL NS.Preview and the seven real samples (bar_scene fakes the
--- preview), every frame's SetSize recorded (`__h`), the paint recorder in and the bar resumed and shown.
local function realPreviewScene()
    local inst = T.load({ mutate = function(M)
        M.__gear:load("geared")
        local prev = M.CreateFrame
        M.CreateFrame = function(...)
            local f = prev(...)
            if type(f) == "table" then
                rawset(f, "SetSize", function(self, w, h) rawset(self, "__w", w); rawset(self, "__h", h) end)
            end
            return f
        end
    end })
    local NS, M = inst.NS, inst.mocks
    M.__now = 100
    NS.PlayerState.Resume()
    NS.Inventory.Resume()
    NS.Equip.Resume()
    M.__fireTimers()
    dofile(T.root .. "/tests/_kit/mock_paint.lua")(M)
    NS.db.profile.bar.shown = true
    NS.Bar.Resume()
    settle(M)
    return NS, M, NS.Bar
end

test("bar fold: test mode started on a folded bar shows the band and the strip, the seven samples come with the expand, and the end leaves it folded", function()
    -- docs/test-sim/2026-12-14 TS-2 (F5): the state a player who folded the bar earlier meets on
    -- turning test mode on to place it, through NS.Preview.Start and the real samples. Additive: the
    -- code already behaves, so this pins it rather than closing a gap in code.
    -- red under: a PREVIEW_CHANGED that unfolds the bar, or a folded layout that draws the sample buttons
    local NS, M, Bar = realPreviewScene()
    complete(NS, "A"); accessory(NS, "B")
    settle(M)
    local f = Bar.Frame()
    click(f)
    settle(M)
    assertTrue(NS.db.profile.bar.folded == true, "the bar did not fold on live outfits")
    assertTrue(NS.Preview.Start(), "test mode did not start")
    settle(M)
    assertTrue(NS.db.profile.bar.folded == true, "starting test mode unfolded the bar")
    assertEqual(f.__h, Bar.HeaderHeight(true), "the folded test bar is not its band and strip")
    assertTrue(f.strip ~= nil and f.strip:IsShown(), "the folded test bar has no strip")
    assertEqual(#Bar.Buttons(), 0, "the folded test bar drew sample buttons")
    click(f)
    settle(M)
    local ids = {}
    for _, b in ipairs(Bar.Buttons()) do ids[#ids + 1] = b.outfit.id end
    table.sort(ids)
    assertEqual(table.concat(ids, ","), "preview:1,preview:2,preview:3,preview:4,preview:5,preview:6,preview:7",
        "the expand did not bring the seven samples")
    assertTrue(f.strip:IsShown(), "the strip went with the expand")
    click(f)
    settle(M)
    NS.Preview.Stop()
    settle(M)
    assertTrue(NS.db.profile.bar.folded == true, "the end of test mode unfolded the bar")
    assertFalse(f.strip ~= nil and f.strip:IsShown(), "the strip outlived test mode")
    assertEqual(f.__h, Bar.HeaderHeight(), "the folded bar is not its band after test mode")
end)

test("bar fold: the folded state persists: a write from elsewhere folds the bar and turns the face", function()
    local NS, M, Bar = twoRows()
    local f = Bar.Frame()
    -- as `/or set bar.folded true` or a profile switch writes it
    NS.SetByPath("bar.folded", true)
    settle(M)
    assertEqual(f.__h, Bar.HeaderHeight())
    -- red under: a face turned only by the fold's own click
    assertTrue(f.minimize:GetMinimized(), "the face stayed expanded")
    local turns = 0
    local real = f.minimize.SetMinimized
    rawset(f.minimize, "SetMinimized", function(self, on) turns = turns + 1; return real(self, on) end)
    for _ = 1, 3 do Bar.Refresh() end
    assertEqual(turns, 0, "the face is repainted on every draw, not only on a change")
    -- and a click after it still expands (the fold's record is behind the write)
    click(f)
    settle(M)
    assertEqual(NS.db.profile.bar.folded, false)
    assertEqual(rowsShown(M), 2)
end)

test("bar fold: a profile already folded comes up folded", function()
    local NS, M, Bar = scene({ hidden = true })
    complete(NS, "A")
    NS.db.profile.bar.folded = true
    NS.db.profile.bar.shown = true
    Bar.Resume()
    settle(M)
    local f = Bar.Frame()
    assertEqual(f.__h, Bar.HeaderHeight())
    assertEqual(rowsShown(M), 0)
    assertTrue(f.minimize:GetMinimized())
end)

test("bar fold: at a bottom corner the band stays put, and a drag while folded saves the expanded place", function()
    local NS, M, Bar = scene()
    complete(NS, "A"); accessory(NS, "B")
    NS.db.profile.windows.bar = { point = "BOTTOMLEFT", x = 100, y = 50 }
    settle(M)
    local f = Bar.Frame()
    local full = f.__h
    click(f)
    settle(M)
    local hf = f.__h
    assertTrue(hf < full, "not folded")
    -- red under: a fold that only sets the height, which drops a bottom-anchored band by full - hf
    local p = point(f)
    assertEqual(p[1], "BOTTOMLEFT"); assertEqual(p[4], 100); assertEqual(p[5], 50 + (full - hf))
    assertEqual(place(NS), "BOTTOMLEFT 100 50", "the fold wrote the saved place")
    -- A drag stop where it lies: the folded rect, the band's top at 50 + full.
    H.geom(M.UIParent, 0, 1000, 800, 0)
    H.geom(f, 100, 100 + f.__w, 50 + full, 50 + full - hf)
    Bar.SavePosition()
    -- red under: SavePosition reading the folded bottom edge (the place would rise by full - hf)
    assertEqual(place(NS), "BOTTOMLEFT 100 50")
    click(f)
    settle(M)
    p = point(f)
    assertEqual(p[5], 50, "expanded, the bar stands at its saved place")
end)

test("bar fold: the bar has no secure child, so it folds in combat", function()
    local NS, M, Bar = twoRows()
    M.InCombatLockdown = function() return true end
    click(Bar.Frame())
    settle(M)
    -- red under: `secure = true` on the bar's fold (it would refuse with FOLD_COMBAT)
    assertEqual(NS.db.profile.bar.folded, true)
    assertEqual(rowsShown(M), 0)
end)

test("bar fold: the minimize mark holds the bar at full alpha under the pointer, as the other marks do", function()
    local NS, M, Bar, ctl = twoRows()
    NS.SetByPath("alpha", 0.5)
    settle(M)
    local f = Bar.Frame()
    f.minimize:__fire("OnEnter")
    assertEqual(f:GetAlpha(), 1, "the mark does not hover the bar in")
    local fades = #ctl.fades
    f.minimize:__fire("OnLeave")
    -- red under: the mark without the HoverIn / HoverOut hooks (Bar_Chrome.lua marks)
    assertEqual(#ctl.fades, fades + 1, "leaving the mark does not fade the bar")
end)

test("bar fold: without the library there is no mark and no fold, whatever the profile says", function()
    local inst = T.load({ libFiles = {} })
    local NS, DM = inst.NS, inst.mocks
    dofile(T.root .. "/tests/_kit/mock_paint.lua")(DM)
    NS.db.profile.bar.shown = true
    NS.db.profile.bar.folded = true
    NS.Outfits.Create("A", H.naked())
    NS.Bar.Resume()
    DM.__fireTimers()
    local f = NS.Bar.Frame()
    assertNil(f.minimize, "a degraded minimize mark")
    assertNil(f.fold)
    assertFalse(NS.Bar.Folded(), "a stored fold stranded a bar with no mark")
    assertEqual(#NS.Bar.Buttons(), 1, "the rows are drawn")
end)

test("bar fold: Bar_Layout folded answers the band's height, the expanded width and no blocks", function()
    local Layout = T.NS.Bar.Layout
    local spec = { size = 10, spacing = 2, padding = 3, counts = { 2 }, labelH = 0, top = 20, minWidth = 50,
                   gx = 1, gy = -1 }
    local open = Layout.Compute(spec)
    spec.folded = true
    local g = Layout.Compute(spec)
    assertEqual(g.height, 20)
    assertEqual(g.width, open.width)
    assertEqual(g.expandedHeight, open.height)
    assertEqual(#g.blocks, 0)
    assertEqual(open.expandedHeight, open.height)
    -- four marks and the title: 6 + 4 x 18 + 3 x 6 = 96, and 64 for the title
    assertEqual(Layout.MIN_WIDTH, 160)
end)
