-- tests/test_bar_fold.lua — MIN-OR (Ka0sAddonsCommonTasks docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md,
-- ruling D8; standalone-windows, *The minimize mark*): the outfit bar's minimize mark and its fold to the
-- "Outfits" band. The characterization cases come first and were green before the change: the expanded
-- bar's rows and height, a redraw that leaves the saved place alone, and the bar's lack of a resize grip.
-- The outfit WINDOW carries no mark (ruling D2: it is always docked to the character sheet).
--
-- The scene is tests/bar_scene.lua's: a fresh instance, the geometry recorder and the bar shown.

local T = _G.OUTFITTERREBORN_TEST
local test, assertEqual, assertTrue, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertNil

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
