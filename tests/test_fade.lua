-- tests/test_fade.lua — FF-2 (LibKa0s#98; Ka0sAddonsCommonTasks docs/2026-12-15-FADE_AND_FOLDED_MARKER, calls
-- C1-C5, C8): the General > Window tab's rows (LibKa0s#167's Tool window scale among them) and the fade on this addon's own frames.
--
-- The families routed through the library's fader (core/WidgetsSetup.lua's NS.Fade* seam):
--   the outfit window   modules/Dock.lua; it owns secure children (the rows' SecureActionButtons), so
--                       it fades IN only and hides at once (C4)
--   the outfit bar      modules/Bar.lua; a HUD display whose resting alpha is Master alpha (times the
--                       combat alpha, full while hovered), stated to the fader as spec.alpha
--   the dialogs         modules/UIDialogs.lua's Show, Hide and IsOpen, which the five dialogs use
--
-- The kit's mock runs every fade instantly (LIBKA0S_FADE_MODE = "instant"), so every other suite
-- asserts end states unchanged. The ramp cases here set the library's FadeMode("live") and advance it
-- with FadeStep; each instance is fresh, so the mode never leaks into another case.
--
-- Test mode under the fade (docs/test-sim/2026-12-16, TS-1 to TS-3) runs the real NS.Preview and its
-- seven samples in the live mode: the bar's strip held through the fade-out when test mode ends and a
-- restart reversing it (TS-1); the bar dismissed for the test session fading out under its strip and
-- back in with it, test mode on throughout and `bar.shown` never written (TS-2); and test mode's alone
-- window fading in with its strip and, its fader secure, hiding at once when test mode ends (TS-3).

local T = _G.OUTFITTERREBORN_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local barScene = dofile(T.root .. "/tests/bar_scene.lua")(T)
local dockScene = dofile(T.root .. "/tests/dock_scene.lua")(T)
local dialogScene = dofile(T.root .. "/tests/dialog_scene.lua")(T)

local function W(M) return M.LibStub("LibKa0s-Widgets-1.0") end

local function near(a, b) return math.abs((a or -1) - b) < 1e-6 end

-- ── the Window tab ────────────────────────────────────────────────────────────────────────────

test("fade: General > Window carries the library's three fade rows, profile-scoped, defaults on, 0.2 s and 0.2 s", function()
    local NS = T.load().NS
    local want = { { "general.fade", "bool", true }, { "general.fadeIn", "number", 0.2 }, { "general.fadeOut", "number", 0.2 } }
    for _, w in ipairs(want) do
        local row = NS.FindSchemaRow(w[1])
        -- red under: a General page with no Window tab (no FadeRows rows registered).
        assertTrue(row ~= nil, w[1] .. " is not a schema row")
        assertEqual(row.page, "general", w[1])
        assertEqual(row.group, "Window", w[1])
        assertEqual(row.type, w[2], w[1])
        assertEqual(row.default, w[3], w[1])
    end
    assertEqual(NS.defaults.profile.general.fade, true)
    assertEqual(NS.defaults.profile.general.fadeIn, 0.2)
    assertEqual(NS.defaults.profile.general.fadeOut, 0.2)
    local slider = NS.FindSchemaRow("general.fadeIn")
    assertEqual(slider.min, 0); assertEqual(slider.max, 1); assertEqual(slider.step, 0.05)
end)

-- LK-167 (LibKa0s#167, v1.148.0): FadeRows' opt-in fourth row, the size of the library's own windows.
test("window tab: Tool window scale is the fourth row, 0.5 to 2, default 1", function()
    -- red under: FadeRows without `toolScale` (three rows), or a profile default without the key
    local inst = T.load()
    local NS, w = inst.NS, W(inst.mocks)
    local rows = {}
    for _, r in ipairs(NS.Schema.AllRows()) do
        if r.page == "general" and r.group == "Window" then rows[#rows + 1] = r end
    end
    assertEqual(#rows, 4, "the Window tab holds four rows")
    local row = rows[4]
    assertEqual(row.path, "general.toolScale"); assertEqual(row.type, "number")
    assertEqual(row.label, "Tool window scale")
    assertEqual(row.default, 1); assertEqual(row.min, 0.5); assertEqual(row.max, 2); assertEqual(row.step, 0.05)
    assertNil(row.disabledIf, "the fade switch does not dim it")
    assertEqual(NS.db.profile.general.toolScale, 1, "stored in the profile")
    assertEqual(w.ToolScale("OutfitterReborn"), 1, "the fade source answers it")
    NS.SetByPath("general.toolScale", 1.5)
    assertEqual(w.ToolScale("OutfitterReborn"), 1.5, "a write reaches the library")
end)

test("window tab: a new Tool window scale reaches the open debug console at once", function()
    -- red under: a host onChange in place of the library's (the console keeps its size until reopened)
    local inst = T.load()
    local NS = inst.NS
    NS.DebugLog:Show()
    local f = NS.DebugLog._frameForTest
    assertTrue(f ~= nil and f:IsShown(), "the console is open")
    local got = {}
    f.SetScale = function(_, s) got[#got + 1] = s end
    f.GetScale = function() return got[#got] or 1 end
    NS.SetByPath("general.toolScale", 1.5)
    assertEqual(#got, 1, "resized while open"); assertEqual(got[1], 1.5, "the new scale")
    NS.SetByPath("general.toolScale", 1)
    assertEqual(#got, 2, "and back"); assertEqual(got[2], 1, "the default")
end)

-- R2-OR (LibKa0s#179, v1.149.0): the tooltip is composed from the windows settings/General.lua names. This
-- addon opens five of the library's seven, and its Master controls hold a Master scale row.
test("window tab: Tool window scale's tooltip names this addon's own tool windows and Master scale", function()
    -- red under: `toolScale = true` (no window named), a window this addon cannot open named, one it
    -- opens left out, or masterScale left out
    local NS = T.load().NS
    local tip = NS.FindSchemaRow("general.toolScale").desc
    for word, here in pairs({ ["debug console"] = true, copy = true, performance = true, icon = true,
        ["skin picker"] = true, export = false, simulator = false }) do
        assertEqual(tip:find(word, 1, true) ~= nil, here, word .. ": " .. tip)
    end
    assertEqual(NS.FindSchemaRow("scale").label, "Master scale", "the row the last sentence speaks of")
    assertEqual(tip, "Scales this addon's debug console, copy, performance, icon and skin picker windows. " ..
        "Separate from Master scale.")
end)

test("fade: the Window tab sits after Master controls and Behavior, before the Skin tab", function()
    local NS = T.load().NS
    local order, seen = {}, {}
    for _, row in ipairs(NS.Schema.AllRows()) do
        if row.page == "general" and row.group and not seen[row.group] then
            seen[row.group] = true
            order[#order + 1] = row.group
        end
    end
    -- red under: the fade rows registered after the skin rows (the tab would follow Skin).
    assertEqual(table.concat(order, ","), "Master controls,Behavior,Window,Appearance")
end)

test("fade: the owner's config is the profile's, so the library windows follow the setting too", function()
    local inst = T.load()
    local NS, M = inst.NS, inst.mocks
    local on, fin, fout = W(M).FadeConfig("OutfitterReborn")
    assertTrue(on); assertTrue(near(fin, 0.2)); assertTrue(near(fout, 0.2))
    NS.SetByPath("general.fade", false)
    NS.SetByPath("general.fadeIn", 0.5)
    NS.SetByPath("general.fadeOut", 0)
    on, fin, fout = W(M).FadeConfig("OutfitterReborn")
    -- red under: no W.RegisterFade in OnInitialize (the library answers its defaults: on, 0.2, 0.2).
    assertFalse(on, "the fade switch did not reach the library")
    assertTrue(near(fin, 0.5)); assertTrue(near(fout, 0))
end)

test("fade: a profile switch is read at the next fade, with no re-registration", function()
    local inst = T.load()
    local NS, M = inst.NS, inst.mocks
    NS.SetByPath("general.fadeIn", 0.7)
    NS.db:SetProfile("Other")
    local _, fin = W(M).FadeConfig("OutfitterReborn")
    -- red under: a source registered as the profile table itself (it would keep the old profile's 0.7).
    assertTrue(near(fin, 0.2), "the new profile's default")
end)

-- ── the outfit window (secure children: fades in only) ────────────────────────────────────────

test("fade: the outfit window fades in on open and rests at full alpha", function()
    local NS, M = dockScene()
    M.__world:openCharacter()
    W(M).FadeMode("live")
    NS.Dock.Open()
    local win = NS.Window.Frame()
    -- red under: Dock.Refresh's plain win:Show() (no fader, no fade).
    assertEqual(W(M).FadeIsFading(win), "in", "the window did not fade in")
    assertTrue(NS.Dock.IsShown())
    W(M).FadeStep(1)
    assertNil(W(M).FadeIsFading(win))
    assertTrue(near(win:GetAlpha(), 1), "resting alpha")
    W(M).FadeMode(nil)
end)

test("fade: the outfit window hides at once (it holds secure children), and a second open shows it again", function()
    local NS, M = dockScene()
    M.__world:openCharacter()
    W(M).FadeMode("live")
    NS.Dock.Open()
    W(M).FadeStep(1)
    local win = NS.Window.Frame()
    NS.Dock.Close()
    -- red under: a fader without `secure` (the window would linger through a fade-out with live secure rows).
    assertFalse(win:IsShown(), "the window waited on a fade-out")
    assertFalse(NS.Dock.IsShown())
    assertTrue(near(win:GetAlpha(), 1), "the resting alpha is back on the hidden window")
    NS.Dock.Toggle()
    assertTrue(NS.Dock.IsShown(), "the toggle reopened it")
    W(M).FadeMode(nil)
end)

-- ── the outfit bar (a HUD display with an opacity setting) ────────────────────────────────────

local function liveBar(alpha)
    local NS, M, Bar = barScene.scene({ hidden = true })
    barScene.complete(NS, "A")
    if alpha then NS.SetByPath("alpha", alpha) end
    barScene.settle(M)
    W(M).FadeMode("live")
    NS.db.profile.bar.shown = true
    Bar.Refresh()
    return NS, M, Bar, Bar.Frame()
end

test("fade: the outfit bar fades in to its resting alpha, Master alpha", function()
    local _, M, _, f = liveBar(0.6)
    -- red under: Bar.Refresh's plain bar:Show().
    assertEqual(W(M).FadeIsFading(f), "in")
    assertTrue(f:GetAlpha() < 0.6, "it starts below its resting alpha")
    W(M).FadeStep(1)
    -- red under: Bar.ApplyAlpha's SetAlpha during the fade-in, or a fader without spec.alpha (it would end at 1).
    assertTrue(near(f:GetAlpha(), 0.6), "the fade ends at Master alpha")
    assertNil(W(M).FadeIsFading(f))
end)

test("fade: the outfit bar fades out, then hides, and keeps its resting alpha for the next show", function()
    local NS, M, Bar, f = liveBar(0.6)
    W(M).FadeStep(1)
    NS.db.profile.bar.shown = false
    Bar.Refresh()
    -- red under: hideFrames' plain bar:Hide().
    assertEqual(W(M).FadeIsFading(f), "out")
    assertTrue(f:IsShown(), "still drawn while it fades")
    assertFalse(W(M).FadeShown(f), "logically hidden from the first step")
    W(M).FadeStep(1)
    assertFalse(f:IsShown())
    assertTrue(near(f:GetAlpha(), 0.6), "the resting alpha is put back")
end)

test("fade: a show during the bar's fade-out reverses it, and the bar never hides", function()
    local NS, M, Bar, f = liveBar()
    W(M).FadeStep(1)
    NS.db.profile.bar.shown = false
    Bar.Refresh()
    W(M).FadeStep(0.05)
    NS.db.profile.bar.shown = true
    Bar.Refresh()
    -- red under: a plain Show (the running fade-out would still hide the bar).
    assertEqual(W(M).FadeIsFading(f), "in", "the fade-out was reversed")
    W(M).FadeStep(1)
    assertTrue(f:IsShown()); assertTrue(near(f:GetAlpha(), 1))
end)

test("fade: with the fade off, or at 0 s, the bar shows and hides at once", function()
    local NS, M, Bar = barScene.scene({ hidden = true })
    barScene.complete(NS, "A")
    barScene.settle(M)
    NS.SetByPath("general.fade", false)
    W(M).FadeMode("live")
    NS.db.profile.bar.shown = true
    Bar.Refresh()
    local f = Bar.Frame()
    -- red under: a fader that ignores the owner's config (it would fade in anyway).
    assertNil(W(M).FadeIsFading(f), "the switch is off")
    assertTrue(f:IsShown())
    NS.SetByPath("general.fade", true)
    NS.SetByPath("general.fadeOut", 0)
    NS.db.profile.bar.shown = false
    Bar.Refresh()
    assertFalse(f:IsShown(), "0 s is no fade")
end)

test("fade: a hover during the fade-in leaves the fade alone and it ends at full alpha", function()
    local _, M, Bar, f = liveBar(0.5)
    Bar.HoverIn()
    -- red under: HoverIn's SetAlpha over a running fade (it would jump to 1 and drop the fade).
    assertEqual(W(M).FadeIsFading(f), "in")
    W(M).FadeStep(1)
    assertTrue(near(f:GetAlpha(), 1), "hovered, the bar rests at full alpha")
end)

test("fade: a hover-out during the fade-in starts no hover fade, and the fade ends at Master alpha", function()
    local NS, M, Bar, ctl = barScene.scene({ hidden = true })
    barScene.complete(NS, "A")
    NS.SetByPath("alpha", 0.5)
    barScene.settle(M)
    W(M).FadeMode("live")
    NS.db.profile.bar.shown = true
    Bar.Refresh()
    local f = Bar.Frame()
    Bar.HoverIn()
    local before = #ctl.fades
    Bar.HoverOut()
    -- red under: HoverOut without its FadeIsFading guard (UIFrameFadeOut would run from 1 over the
    -- library's fade-in, two fades fighting for the alpha).
    assertEqual(#ctl.fades, before, "no hover fade while the show fade runs")
    assertEqual(W(M).FadeIsFading(f), "in")
    W(M).FadeStep(1)
    assertTrue(near(f:GetAlpha(), 0.5), "unhovered, the fade ends at Master alpha")
end)

-- ── test mode under the fade (docs/test-sim/2026-12-16 TS-1 to TS-3) ──────────────────────────
-- The real NS.Preview and the seven real samples (defaults/PreviewOutfits.lua), not bar_scene's fakes,
-- in the library's live mode: test_preview's start, end and dismissal cases run in the kit's instant
-- mode and see only end states, so they cannot see a strip dropped while the samples still fade out.

local SAMPLE_IDS = "preview:1,preview:2,preview:3,preview:4,preview:5,preview:6,preview:7"

--- A fresh instance on the geared scenario, the engine and the bar resumed with `bar.shown` off, the
--- paint recorder in, and the library's fade in its live mode.
local function testModeBar()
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
    W(M).FadeMode("live")
    return NS, M, NS.Bar
end

local function stripUp(f) return f.strip ~= nil and f.strip ~= false and f.strip:IsShown() == true end

test("fade: test mode on a hidden bar fades in with its strip, fades out still marked when it ends, and a restart during the fade-out reverses it under the strip", function()
    local NS, M, Bar = testModeBar()
    assertFalse(NS.GetSetting("bar.shown") == true, "the bar starts off")
    NS.Preview.Start()
    barScene.settle(M)
    local f = Bar.Frame()
    assertEqual(W(M).FadeIsFading(f), "in", "test mode's bar did not fade in")
    assertTrue(stripUp(f), "the bar faded in with no strip")
    assertEqual(barScene.ids(Bar), SAMPLE_IDS)
    W(M).FadeStep(1)
    NS.Preview.Stop()
    barScene.settle(M)
    assertEqual(W(M).FadeIsFading(f), "out", "the bar did not fade out when test mode ended")
    assertTrue(f:IsShown(), "still drawn while it fades")
    -- red under: hideFrames hiding the strip at once (the pre-FF-2 `if bar.strip then bar.strip:Hide()
    -- end`), so the seven samples fade out with no marker (preview-mode, anti-pattern #97).
    assertTrue(stripUp(f), "the samples fade out unmarked")
    assertEqual(barScene.ids(Bar), SAMPLE_IDS, "the fading bar is no longer the samples")
    W(M).FadeStep(0.05)
    NS.Preview.Start()
    barScene.settle(M)
    -- red under: a plain Show (the running fade-out would still hide the bar).
    assertEqual(W(M).FadeIsFading(f), "in", "the restart did not reverse the fade-out")
    assertTrue(stripUp(f), "the reversed bar lost its strip")
    W(M).FadeStep(1)
    assertTrue(f:IsShown())
    NS.Preview.Stop()
    barScene.settle(M)
    W(M).FadeStep(1)
    assertFalse(f:IsShown(), "the bar is down once the fade-out ends")
    assertFalse(W(M).FadeShown(f))
end)

test("fade: dismissing the bar in test mode fades it out under its strip, and bringing it back fades it in with the strip, test mode on throughout", function()
    local NS, M, Bar = testModeBar()
    local wanted = NS.db.profile.bar.shown
    NS.Preview.Start()
    barScene.settle(M)
    local f = Bar.Frame()
    W(M).FadeStep(1)
    -- `/or bar hide`, Toggle outfit bar and the header's close X all land here in test mode.
    assertTrue(Bar.SetTestShown(false), "test mode did not take the dismissal")
    barScene.settle(M)
    -- red under: hideFrames' plain bar:Hide() (no fade-out).
    assertEqual(W(M).FadeIsFading(f), "out", "the dismissal did not fade the bar out")
    assertTrue(f:IsShown(), "still drawn while it fades")
    -- red under: hideFrames hiding the strip at once (the pre-FF-2 line): the samples fade out unmarked.
    assertTrue(stripUp(f), "the dismissed samples fade out unmarked")
    assertEqual(barScene.ids(Bar), SAMPLE_IDS)
    assertTrue(NS.Preview.IsActive(), "the dismissal ended test mode")
    W(M).FadeStep(1)
    assertFalse(f:IsShown(), "the bar is down once the fade-out ends")
    assertTrue(Bar.SetTestShown(true), "test mode did not take the show")
    barScene.settle(M)
    assertEqual(W(M).FadeIsFading(f), "in", "the bar did not fade back in")
    assertTrue(stripUp(f), "the bar came back with no strip")
    assertEqual(barScene.ids(Bar), SAMPLE_IDS)
    W(M).FadeStep(1)
    assertTrue(f:IsShown())
    assertTrue(NS.Preview.IsActive())
    -- red under: a dismissal that writes the player's own setting (Bar.SetTestShown not consulted).
    assertEqual(NS.db.profile.bar.shown, wanted, "the session's dismissal wrote bar.shown")
end)

test("fade: test mode's alone window fades in with its strip and goes at once when test mode ends", function()
    local NS, M = dockScene()
    M.__sheets.place(M.UIParent, 1920, 1080)
    assertFalse(M.PaperDollFrame:IsShown(), "the sheet starts closed")
    W(M).FadeMode("live")
    NS.Preview.Start()
    local win = NS.Window.Frame()
    assertEqual(W(M).FadeIsFading(win), "in", "test mode's window did not fade in")
    assertTrue(win.strip ~= nil and win.strip:IsShown(), "the window faded in with no strip")
    local x, top = NS.Dock.AloneSpot()
    local p = win.__pts[#win.__pts]
    assertTrue(x ~= nil and p[2] == M.UIParent and p[4] == x and p[5] == top, "the window is not at its alone spot")
    W(M).FadeStep(1)
    NS.Preview.Stop()
    -- red under: a window fader without `secure` (the alone window, its samples and its secure rows,
    -- lingering through a fade-out).
    assertNil(W(M).FadeIsFading(win), "the alone window waited on a fade-out")
    assertFalse(win:IsShown(), "the alone window did not go at once")
    assertFalse(NS.Dock.IsShown())
    W(M).FadeMode(nil)
end)

-- ── the dialogs ───────────────────────────────────────────────────────────────────────────────

test("fade: a dialog fades in on open and out on close; IsOpen is false from the close", function()
    local NS, M = dialogScene()
    W(M).FadeMode("live")
    NS.OutfitDialog.OpenNew()
    local f = NS.OutfitDialog.Frame()
    -- red under: NS.Dialogs.Show's plain f:Show().
    assertEqual(W(M).FadeIsFading(f), "in")
    W(M).FadeStep(1)
    assertTrue(near(f:GetAlpha(), 1))
    NS.OutfitDialog.Close()
    -- red under: OD.Close's plain frame:Hide() (no fade-out) or an IsOpen that reads the frame's own flag.
    assertEqual(W(M).FadeIsFading(f), "out")
    assertFalse(NS.OutfitDialog.IsOpen(), "a closing dialog is closed")
    assertTrue(f:IsShown())
    W(M).FadeStep(1)
    assertFalse(f:IsShown())
end)

test("fade: a dialog reopened during its fade-out reverses it", function()
    local NS, M = dialogScene()
    W(M).FadeMode("live")
    NS.OutfitDialog.OpenNew()
    W(M).FadeStep(1)
    local f = NS.OutfitDialog.Frame()
    NS.OutfitDialog.Close()
    W(M).FadeStep(0.05)
    NS.OutfitDialog.OpenNew()
    -- red under: OD.OpenNew showing with a plain Show (the fade-out would still hide it).
    assertEqual(W(M).FadeIsFading(f), "in")
    W(M).FadeStep(1)
    assertTrue(f:IsShown()); assertTrue(NS.OutfitDialog.IsOpen())
end)

test("fade: CloseAll fades every open dialog out, and none reads as open", function()
    local NS, M = dialogScene()
    local id = NS.Outfits.Create("Ride", { FeetSlot = { id = 0 } }, { trigger = "RIDING" })
    W(M).FadeMode("live")
    NS.TriggerDialog.Open(id)
    NS.RebuildDialog.Open(id)
    W(M).FadeStep(1)
    NS.Dialogs.CloseAll("host")
    -- red under: CloseAll's plain f:Hide() or its physical IsShown test.
    assertEqual(W(M).FadeIsFading(NS.TriggerDialog.Frame()), "out")
    assertFalse(NS.TriggerDialog.IsOpen()); assertFalse(NS.RebuildDialog.IsOpen())
    W(M).FadeFinish()
    assertFalse(NS.TriggerDialog.Frame():IsShown()); assertFalse(NS.RebuildDialog.Frame():IsShown())
end)

test("fade: a dialog's Done refuses once its close has begun", function()
    local NS, M = dialogScene()
    W(M).FadeMode("live")
    NS.OutfitDialog.OpenNew()
    W(M).FadeStep(1)
    NS.OutfitDialog.Frame().name:SetText("Fading")
    NS.OutfitDialog.Close()
    -- red under: OD.Done reading the frame's own IsShown (it would create an outfit from a closing dialog).
    assertFalse(NS.OutfitDialog.Done(), "Done ran on a dialog fading out")
    W(M).FadeFinish()
    assertNil(NS.Outfits.FindByName("Fading"), "an outfit was created")
end)
