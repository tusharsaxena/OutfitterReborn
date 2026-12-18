-- tests/test_window_titles.lua — every window title bar reads the addon's name without the brand
-- word (WT-OR, Ka0sAddonsCommonTasks docs/2026-12-18-WINDOW_TITLES, owner ruling 2026-12-18): the
-- debug console, the perf panel and the icon browser take NS.BRAND_SHORT, while NS.BRAND keeps
-- "Ka0s" for the uses listed beside other addons (settings, key bindings, launcher, diagnostics).

local T = _G.OUTFITTERREBORN_TEST
local NS = T.NS
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

test("window titles: the short name is the brand without Ka0s", function()
    assertEqual(NS.BRAND_SHORT, "Outfitter Reborn")
    assertEqual(NS.BRAND, "Ka0s " .. NS.BRAND_SHORT, "the brand stays the short name with Ka0s")
end)

test("window titles: the debug console reads the bare name", function()
    NS.DebugLog:Show()
    local f = NS.DebugLog._frameForTest
    assertTrue(f ~= nil, "the console was built")
    assertEqual(f.titleText, "Outfitter Reborn \226\128\148 Debug")
    NS.DebugLog:Hide()
end)

test("window titles: the perf panel reads the bare name", function()
    assertEqual(NS.Perf.title, "Outfitter Reborn")
end)

test("window titles: the icon browser reads the bare name", function()
    assertEqual(NS.IconBrowser.Lease().spec.title, "Outfitter Reborn")
end)
