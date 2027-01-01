-- tests/test_preview_samples.lua — what test mode's sample outfits draw on the bar and the window,
-- beyond the five the suite began with (docs/test-sim/2026-12-09, the test and sim mode re-look):
-- Test Outfit 1's worn highlight on the bar under each Worn outfit highlight value (TS-1), Test
-- Outfit 6's dimmed automation mark and Disabled name (TS-2), Test Outfit 7's banked name (TS-3) and
-- its colored glyph (TS-7), and Test Outfit 3 on WoW Forever's spec shape, a class-wide spec with no
-- icon (TS-6); then each sample's own trigger read on the live path, in the browse-only menu's
-- regrouped picker per client and the window's lightning (docs/test-sim/2026-12-14 TS-1); then the two
-- held states, `/or test full` and `/or test empty` (docs/test-sim/2026-12-30 TS-1, TS-2). Every sample is fed through the live renderers (Bar.SetButton, RENDER.outfit), so each
-- case here goes red when a sample's field stops reaching its renderer. test_preview pins the sample
-- set itself, the mode's lifetime and its refusals.

local T = _G.OUTFITTERREBORN_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local GLYPH, GLYPH_COLOR = "ph:t-shirt", "33ccff"

--- A fresh instance on the geared scenario with the bar resumed and the paint recorder in.
local function scene()
    local inst = T.load({ mutate = function(M) M.__gear:load("geared") end })
    local NS, M = inst.NS, inst.mocks
    M.__now = 100
    NS.PlayerState.Resume()
    NS.Inventory.Resume()
    NS.Equip.Resume()
    M.__fireTimers()
    dofile(T.root .. "/tests/_kit/mock_paint.lua")(M)
    NS.Bar.Resume()
    M.__fireTimers()
    return NS, M
end

local function settle(M) M.__fireTimers() end

local dockScene = dofile(T.root .. "/tests/dock_scene.lua")(T)

local function testScene()
    local NS, M, fakes = dockScene()
    M.__sheets.place(M.UIParent, 1920, 1080)
    return NS, M, fakes
end

local function outfitRows(NS)
    local out = {}
    for _, row in ipairs(NS.WindowRows.rows) do
        if row.entry and row.entry.kind == "outfit" then out[#out + 1] = row end
    end
    return out
end

local function button(NS, id)
    for _, b in ipairs(NS.Bar.Buttons()) do if b.outfit.id == id then return b end end
    return nil
end

--- WoW Forever's spec answer (docs/forever-quirks.md, the class-wide pseudo spec): the same spec with
--- no icon. On the Forever kit profile the spec reads through C_SpecializationInfo, whose shim the
--- mock builds; on Retail through the bare global. The descriptors are rebuilt from the new answer.
local function foreverSpecShape(NS, M)
    local api = M.C_SpecializationInfo
    local owner = (api and api.GetSpecializationInfo) and api or M
    local base = owner.GetSpecializationInfo
    owner.GetSpecializationInfo = function(i)
        local id, name, desc, _, role, primary = base(i)
        return id, name, desc, nil, role, primary
    end
    NS.Triggers.Finalize()
end

-- ── the bar ───────────────────────────────────────────────────────────────────────────────────

test("preview: the bar draws Test Outfit 1's worn highlight under each bar.worn.style, and none on the other samples", function()
    -- TS-1 (docs/test-sim/2026-12-09): Outfit Bar > Icons > Worn outfit highlight is judged in test
    -- mode, so the sample marked worn must draw it through the bar's own paint path.
    local NS, M = scene()
    NS.Preview.Start()
    settle(M)
    local function shown(btn) return btn.worn:IsShown(), btn.wornEdge ~= nil and btn.wornEdge:IsShown() end
    local function check(style, wantMark, wantEdge)
        NS.SetByPath("bar.worn.style", style)
        settle(M)
        local first = false
        for _, btn in ipairs(NS.Bar.Buttons()) do
            local mark, edge = shown(btn)
            if btn.outfit.id == "preview:1" then
                first = true
                -- red under: SetButton's not rec.placeholder guard (the bar ignores a sample's worn field)
                assertEqual(mark, wantMark, style .. ": Test Outfit 1's worn mark")
                assertEqual(edge, wantEdge, style .. ": Test Outfit 1's accent edge")
            else
                assertFalse(mark or edge, style .. ": " .. btn.outfit.name .. " drawn worn")
            end
        end
        assertTrue(first, "Test Outfit 1 is on the bar")
    end
    check("both", true, true)
    check("mark", true, false)
    check("border", false, true)
    check("none", false, false)
end)

-- ── the window ────────────────────────────────────────────────────────────────────────────────

--- The test window open beside the sheet with every name's color role recorded: the sample rows and
--- `painted` (font string -> the role NS.Skin.Text last gave it). `before(NS, M)` runs ahead of test mode.
local function paintedSamples(before)
    local NS, M = testScene()
    if before then before(NS, M) end
    local painted = {}
    local text = NS.Skin.Text
    NS.Skin.Text = function(fs, role, ...) painted[fs] = role; return text(fs, role, ...) end
    M.__sheets.place(M.CharacterFrame, 300, 500)
    M.__world:openCharacter()
    NS.Dock.Open()
    NS.Preview.Start()
    M.OutfitterRebornDockDriver:__fire("OnUpdate", 1)
    return NS, outfitRows(NS), painted
end

test("preview window: Test Outfit 6 draws the dimmed automation mark and the Disabled name", function()
    -- TS-2: a disabled trigger's look (W12, W14), the one sample with two marks, as a real one has.
    local _, rows, painted = paintedSamples()
    local row = rows[6]
    -- red under: a sample set without Test Outfit 6
    assertTrue(row ~= nil and row.entry.id == "preview:6", "no sixth sample row")
    assertTrue(row.trig:IsShown(), "Test Outfit 6 shows the automation mark")
    -- red under: outfitMarks answering dim = false for a sample (its trigger is switched off)
    assertEqual(row.trig:GetAlpha(), 0.4, "Test Outfit 6's mark is not dimmed")
    assertEqual(row.name:GetText(), "Test Outfit 6 (Disabled)")
    assertEqual(painted[row.name], "of.outfit.disabled")
    -- Test Outfit 2's mark stays full while Switch outfits automatically is on: the dim is the
    -- sample's own trigger (docs/test-sim/2026-12-14 TS-1).
    assertEqual(rows[2].trig:GetAlpha(), 1)
    for i, r in ipairs(rows) do
        if i ~= 6 then assertTrue(painted[r.name] ~= "of.outfit.disabled", "sample " .. i .. " drawn disabled") end
    end
end)

test("preview window: Test Outfit 7's name draws in the banked color", function()
    -- TS-3: a banked outfit's name color (W15).
    local _, rows, painted = paintedSamples()
    local row = rows[7]
    -- red under: a sample set without a banked sample
    assertTrue(row ~= nil and row.entry.id == "preview:7", "no seventh sample row")
    assertEqual(row.name:GetText(), "Test Outfit 7")
    assertEqual(painted[row.name], "of.outfit.banked")
    for i, r in ipairs(rows) do
        if i ~= 7 then assertTrue(painted[r.name] ~= "of.outfit.banked", "sample " .. i .. " drawn banked") end
    end
end)

test("preview: Test Outfit 7 draws its glyph in its color on the bar and the window", function()
    -- TS-7: a colored glyph, the icon browser's Ka0s set, on both surfaces (B14, W18).
    local NS, M = scene()
    local path = NS.Icon(GLYPH)
    assertTrue(type(path) == "string", "the glyph ships")
    local tr, tg, tb = NS.Glyph.Tint(GLYPH_COLOR)
    NS.Preview.Start()
    settle(M)
    local btn = button(NS, "preview:7")
    assertTrue(btn ~= nil, "Test Outfit 7 is on the bar")
    -- red under: a sample set whose seventh record carries no glyph (it draws the default icon)
    assertEqual(btn.icon:GetTexture(), path)
    local r, g, b = btn.icon:GetVertexColor()
    assertTrue(r == tr and g == tg and b == tb, "the bar's glyph is not in its color")
    local _, rows = paintedSamples()
    local row = rows[7]
    assertEqual(row.outfitIcon:GetTexture(), path)
    assertTrue(row.outfitIcon:IsShown(), "the window draws the glyph whole (outfitIcon)")
    assertFalse(row.outfitArt:IsShown(), "the window drew the glyph as edged art")
    r, g, b = row.outfitIcon:GetVertexColor()
    assertTrue(r == tr and g == tg and b == tb, "the window's glyph is not in its color")
end)

-- ── WoW Forever's spec shape ──────────────────────────────────────────────────────────────────

test("preview: on Forever's spec shape (no spec icon) Test Outfit 3 draws the default icon on the bar and the window", function()
    -- TS-6: the Forever kit's mock answers a Retail-shaped spec with an icon, so test_preview's icon
    -- pin passes there on a shape the client never answers. This case feeds the shape it does answer.
    -- Additive: the spec rung already degrades, so it passed before any code change and guards a
    -- regression, not a gap closed by code.
    local NS, M = scene()
    foreverSpecShape(NS, M)
    assertEqual(NS.Triggers.Get("SPEC_1").icon, false, "the spec descriptor kept an icon")
    NS.Preview.Start()
    settle(M)
    local btn = button(NS, "preview:3")
    assertTrue(btn ~= nil, "Test Outfit 3 is on the bar")
    -- red under: a spec rung that answers a stale or invented icon when the client gives none
    assertEqual(btn.icon:GetTexture(), NS.DefaultOutfitIcon())
    local windowNS, rows = paintedSamples(foreverSpecShape)
    assertEqual(rows[3].entry.id, "preview:3")
    assertEqual(rows[3].outfitArt:GetTexture(), windowNS.DefaultOutfitIcon())
    assertTrue(rows[3].outfitArt:IsShown(), "the window did not draw the default as edged art")
end)

-- ── a sample's trigger, read on the live path (docs/test-sim/2026-12-14 TS-1) ─────────────────

local FOREVER = dofile("tests/_kit/mock_client.lua").current() == "forever"
local menuScene = dofile(T.root .. "/tests/dialog_scene.lua")(T)

local function plain(label) return (tostring(label):gsub("|T.-|t%s*", ""):gsub("%s+$", "")) end

--- The row of `rows` whose plain label is `text` exactly, or nil.
local function exact(rows, text)
    for _, r in ipairs(rows or {}) do
        if r.label and plain(r.label) == text then return r end
    end
    return nil
end

--- The menu tree the sample `id` opens in test mode (its top level's rows).
local function sampleMenu(NS, ctl, id)
    ctl.menus = {}
    assertTrue(NS.OutfitMenu.Open({}, id), id .. "'s menu did not open")
    return ctl.menus[1].rows
end

test("preview menu: a sample's Automation names its own trigger in the client's regrouped picker", function()
    -- F3 (OR-3 regrouped the picker per client): Test Outfit 2's QUEST_TURNIN sits under Questing on
    -- Retail and under Activities on WoW Forever, which has no Questing; Test Outfit 6's FISHING is a
    -- trigger with settings, switched off.
    -- red under: the outfit menu's record reader answering NO_RECORD for a preview id (every sample reads Automation: None)
    local NS, _, ctl = menuScene()
    assertTrue(NS.Preview.Start(), "test mode did not start")
    local auto = exact(sampleMenu(NS, ctl, "preview:2"), "Automation: Quest Turn-in")
    assertTrue(auto ~= nil and auto.submenu ~= nil, "Test Outfit 2's menu does not name Quest Turn-in")
    local noTrigger = exact(auto.submenu, "No trigger")
    assertFalse(noTrigger.selected(noTrigger), "No trigger is ticked on Test Outfit 2")
    local questing, activities = exact(auto.submenu, "Questing"), exact(auto.submenu, "Activities")
    local home = FOREVER and activities or questing
    if FOREVER then assertTrue(questing == nil, "WoW Forever lists a Questing category") end
    assertTrue(home ~= nil, "no " .. (FOREVER and "Activities" or "Questing") .. " category")
    local radio = exact(home.submenu, "Quest Turn-in")
    assertTrue(radio ~= nil, "Quest Turn-in is not in its client's category")
    assertTrue(radio.selected(radio), "Quest Turn-in is not ticked for Test Outfit 2")
    assertTrue(radio.disabled == true, "the sample's radio is live in test mode")

    local top6 = sampleMenu(NS, ctl, "preview:6")
    local auto6 = exact(top6, "Automation: Fishing")
    assertTrue(auto6 ~= nil, "Test Outfit 6's menu does not name Fishing")
    assertTrue(exact(exact(auto6.submenu, "Activities").submenu, "Fishing...") ~= nil,
        "Fishing... is not under Activities")
    local off = exact(top6, "Turn trigger off")
    assertTrue(off.selected(off), "Turn trigger off is not ticked for Test Outfit 6")
    assertTrue(off.disabled == true, "Turn trigger off is live in test mode")
    NS.Preview.Stop()
end)

test("preview window: a sample's lightning follows the live rule, so auto off dims Test Outfit 2", function()
    -- red under: outfitMarks answering a sample's lightning from display flags
    local _, rows = paintedSamples(function(NS) NS.SetByPath("auto.enabled", false) end)
    assertTrue(rows[2].trig:IsShown(), "Test Outfit 2 shows no automation mark")
    assertEqual(rows[2].trig:GetAlpha(), 0.4, "Switch outfits automatically off left Test Outfit 2's mark full")
    assertEqual(rows[6].trig:GetAlpha(), 0.4)
    for _, i in ipairs({ 1, 3, 4, 5, 7 }) do
        assertFalse(rows[i].trig:IsShown(), "sample " .. i .. " shows an automation mark")
    end
end)

-- ── the held states (docs/test-sim/2026-12-30 TS-1, TS-2) ─────────────────────────────────────

--- The window beside the open sheet with test mode held in `state` through the verb's own seam, drawn.
local function heldWindow(state)
    local NS, M = testScene()
    M.__sheets.place(M.CharacterFrame, 300, 500)
    M.__world:openCharacter()
    NS.Dock.Open()
    assertTrue(NS.Preview.Hold(state), state .. " did not start")
    M.OutfitterRebornDockDriver:__fire("OnUpdate", 1)
    return NS, M
end

test("preview full: the window's list overflows its rows, scrolls to its end, and has a name too long for its row", function()
    local NS, M = heldWindow("full")
    local Win, Rows = NS.Window, NS.WindowRows
    -- red under: a `full` that answers the seven default samples (nine entries, no scroll bar)
    assertTrue(#Win.entries > Rows.COUNT, "the full list fits its rows: " .. #Win.entries)
    Win.SetOffset(1000)
    assertEqual(Win.offset, #Win.entries - Rows.COUNT, "the list did not scroll to its end")
    assertEqual(Rows.rows[Rows.COUNT].entry.id, Win.entries[#Win.entries].id, "the last sample is not on the last row")
    local longest = 0
    for _, e in ipairs(Win.entries) do
        if e.kind == "outfit" then
            assertTrue(e.placeholder == true and e.rec.placeholder == true, e.id .. " is not a placeholder")
            assertNil(NS.Outfits.Get(e.id), e.id .. " resolves in the store")
            assertTrue(NS.PreviewOutfits.Get(e.id) == e.rec, e.id .. "'s menu cannot find its record")
            longest = math.max(longest, #e.rec.name)
        end
    end
    -- The name column is 122 px wide: about twenty letters of the row's font.
    assertTrue(longest > 40, "no sample name is longer than its row")
    -- Back to the default set in place: the list shrinks and the offset with it.
    NS.Preview.Stop()
    NS.Preview.Start()
    M.OutfitterRebornDockDriver:__fire("OnUpdate", 1)
    assertEqual(Win.offset, 0, "the default set kept the full list's scroll")
    assertEqual(#Win.entries, 9)
end)

test("preview full: the bar draws every sample of the full set, the seven default ones first in their rows", function()
    local NS, M = scene()
    assertTrue(NS.Preview.Hold("full"))
    settle(M)
    local n, seen = 0, {}
    for _, row in ipairs(NS.PreviewOutfits.Rows("full")) do n = n + #row.outfits end
    for _, btn in ipairs(NS.Bar.Buttons()) do
        assertNil(seen[btn.outfit.id], btn.outfit.id .. " drawn twice")
        seen[btn.outfit.id] = true
    end
    -- red under: a Preview.Source that ignores the held state (seven buttons)
    assertEqual(#NS.Bar.Buttons(), n)
    assertEqual(NS.Bar.Buttons()[1].outfit.id, "preview:1")
    for i = 1, 7 do assertTrue(seen["preview:" .. i], "preview:" .. i .. " left the full set") end
    assertTrue(NS.Bar.Frame().strip:IsShown(), "the full bar has no strip")
end)

test("preview empty: the window keeps its headers and the bar its band, both under the strip, with no outfit", function()
    local NS = heldWindow("empty")
    -- red under: an `empty` that answers the default samples
    assertEqual(#outfitRows(NS), 0, "the empty window lists an outfit")
    assertEqual(#NS.Window.entries, 2, "the category headers are not what is left")
    assertTrue(NS.Window.Frame().strip:IsShown(), "the empty window has no strip")
    local barNS, M = scene()
    assertTrue(barNS.Preview.Hold("empty"))
    settle(M)
    assertEqual(#barNS.Bar.Buttons(), 0, "the empty bar draws a button")
    assertTrue(barNS.Bar.Frame():IsShown(), "the empty bar is hidden")
    assertTrue(barNS.Bar.Frame().strip:IsShown(), "the empty bar has no strip")
end)

test("preview states: a held state swaps in place, writes nothing, and ends with test mode", function()
    local NS, M = scene()
    local function count() return #NS.Bar.Buttons() end
    local sent = {}
    NS.NewBusTarget():RegisterMessage(NS.MSG.PREVIEW_CHANGED, function(_, on, swapped)
        sent[#sent + 1] = tostring(on) .. ":" .. tostring(swapped)
    end)
    assertTrue(NS.Preview.Hold("empty"))
    settle(M)
    assertEqual(count(), 0)
    assertTrue(NS.Preview.Hold("full"))
    assertTrue(NS.Preview.Hold("full"))
    settle(M)
    assertTrue(count() > 7, "empty did not give way to full")
    -- red under: a repeat that redraws, or a swap announced as a new session
    assertEqual(table.concat(sent, ","), "true:nil,true:true")
    NS.Preview.Toggle()     -- the launcher's entry and a bare `/or test`
    settle(M)
    assertFalse(NS.Preview.IsActive(), "a bare toggle did not end a held state")
    NS.Preview.Start()
    settle(M)
    -- red under: a Stop that keeps the held state
    assertEqual(count(), 7, "the held state outlived its session")
    NS.Preview.Stop()
    local lockdown = M.InCombatLockdown
    M.InCombatLockdown = function() return true end
    assertFalse(NS.Preview.Hold("full"), "a held state started in combat")
    M.InCombatLockdown = lockdown
    NS.Preview.Start()
    settle(M)
    -- red under: a refused Hold that leaves its state for the next start
    assertEqual(count(), 7, "a refused state was kept")
end)
