-- tests/perf.lua — the offline scenario runner (performance-§9, testing-§7).
--
--   lua tests/perf.lua [--out <path>] [--label <text>]
--
-- OUTSIDE THE GREEN GATE: `lua tests/run.lua` never runs it, and no commit depends on it. Its
-- scenarios assert only deterministic quantities, bytes allocated per iteration and bracket notes per
-- iteration, each measured loop isolated by a full collect on either side with the collector stopped
-- inside it. Their timings are printed for orientation only: compare scenarios within a run, never
-- across machines. THE FRAME-BUDGET CHECKS after them (performance-§13, the section headed "frame
-- budgets") are the one place wall clock is judged: against the owner's budgets times the kit's
-- machine factor (tests/_kit/perf_budget.lua), beside deterministic counts with strict ceilings.
--
-- THE SCENARIOS (P4.31), each measured with capture OFF and ON on a whole addon of its own. Their
-- drivers are tests/perf_scenes.lua's, which tests/test_perf_harness.lua proves reach their buckets:
--   equipPlan      full-bag plan: one E.Update with one change, its events and Inv.Sync
--                  (equipUpdate, equipExecute, bagSync)
--   zoneFlips      50 BG zone flips through the zone producer (zoneUpdate; the battleground
--                  outfit's binding dispatches on each state edge, triggerDispatch)
--   triggerFanout  one PLAYER_UPDATE_RESTING edge through 40 bindings (triggerDispatch)
--   tooltips       the "Used by outfits" line on 100 bag items (tooltipUsedBy)
--   gaGeneration   one genetic generation, 275 children over whole resumes (optimizeStep)
--   dockIdle       the docked window shown with nothing changing: one States poll tick (statePoll) and one
--                  follow tick (dockFollow); the idle bracket announces nothing, so nothing redraws
-- and THE INSTRUMENTATION-ABSENT ARM (performance-§9): tooltipsAbsent, the tooltips step on an
-- instance whose Tooltips.OnItem has no bracket at all (Scenes.ABSENT), measured with capture off.
-- tooltipsCaptureOff must allocate no more than it: the off/on pair cannot show "free when off", since
-- a dormant bracket that allocates pays the same bytes in both halves.
-- With a ceiling per scenario in BYTE_CEILING and a pinned note count in NOTES_PER_ITER. A ceiling
-- sits a little above the measured figure; raise one only by re-measuring and saying why: a rise is
-- the finding.
--
-- CEILINGS. Measured 2026-11-04 on Lua 5.1, identical over repeat runs and in both halves of every
-- pair bar an occasional one-off in an off window (Scenes.PAIR_WINDOW_BYTES): equipPlan 229584, zoneFlips 118023, triggerFanout 106104, tooltips 138494, gaGeneration
-- 468127 bytes/iter. Each ceiling is about 2% over its figure. equipPlan (224208, ceiling 229000) and
-- triggerFanout (104748) were re-measured 2026-11-05 after the Outfits broker (modules/Broker.lua)
-- registered six bus messages. The addon's own bytes did not move: the rise is the recorder's.
-- M.__fire (tests/_kit/mock_record.lua) builds M.__registrations(), one row per live registration,
-- for every game event it fires, so each of the six adds 896 bytes to an equipPlan step. Both were
-- re-pinned again 2026-11-05 (equipPlan 235856, ceiling 240000; triggerFanout 107675, ceiling 109500)
-- when the Outfit Window settings (modules/Dock.lua, modules/SlotEnables.lua) added four more: the
-- same recorder cost, 4 x 896 a step, gone to the byte with those four lines out. Both were re-pinned
-- DOWN 2026-12-08 (equipPlan 132279.9, ceiling 135000; triggerFanout 61715.2, ceiling 63000) at the
-- LibKa0s v1.129.0 re-vendor: kit revision 72's M.__fire walks only the fired event's registrations
-- (LIB-ORB-3), so the per-registration survey is gone and an unrelated subscriber costs a step
-- nothing (ORB-3). zoneFlips (149134) and triggerFanout
-- (119534) were re-measured when the Equip bracket stopped allocating: each zone flip and each binding
-- dispatch runs through E.Batch, so the old vararg table and two xpcall closures were in every call. The figures are large because a step
-- is a whole path on the real addon (an equipment update builds its change list and moves items
-- through mock_gear; a generation breeds 275 children) and include the mocks' own recording.
-- dockIdle is the exception, 192 bytes/iter: 96 the follow tick and 96 Scenes.quiet's own list; the
-- poll's E.Batch bracket allocates nothing (it cost 344 with the vararg table and two xpcall closures that
-- modules/Equip.lua's run used to build). With the C-01 gate reverted the idle bracket redraws the
-- window and the step costs about 180 KB. Its 200 ceiling holds the idle window quiet and the bracket
-- allocation-free.
--
-- ITERATIONS. ITERS[scene] steps per measured loop (N when absent): a step of the zone, fan-out,
-- tooltip and genetic scenes is 40 to 275 calls of its path, so they take fewer steps.
-- gaGeneration's step makes only 3 bracket calls, so it runs 200 steps: the off-side window
-- allowance spread over a window's calls must stay under Scenes.SMALLEST_ALLOC bytes a call, or a
-- per-call allocation could hide in it (Scenes.pairFailures refuses the pair).
--
-- WHAT THE BYTES INCLUDE. The mocks record as they go (M.__timers takes a queue entry per armed
-- timer, mock_gear its event queue per move, the printed list each chat line), so a figure is the
-- addon's allocation plus the recorder's, the same in both halves of a pair.

local root = (arg and arg[0] and arg[0]:match("^(.*)/tests/perf%.lua$")) or "."
package.path = root .. "/tests/?.lua;" .. package.path

local Loader  = dofile(root .. "/tests/_kit/loader.lua")
local mockmod = assert(loadfile(root .. "/tests/wow_mock.lua"))(root)
Loader.addonName = "OutfitterReborn"

local N = 2000
local USAGE = "usage: lua tests/perf.lua [--out <path>] [--label <text>]\n"

local ITERS = { equipPlan = 500, zoneFlips = 50, triggerFanout = 100, tooltips = 50, gaGeneration = 200 }

-- Per scenario: the bytes/iter ceiling and the bracket notes/iter it is pinned at.
local BYTE_CEILING = {
    equipPlanCaptureOff = 135000, equipPlanCaptureOn = 135000,      -- re-pinned 2026-12-08: kit 72's M.__fire (header)
    zoneFlipsCaptureOff = 120500, zoneFlipsCaptureOn = 120500,         -- red under: run()'s vararg table and xpcall closures
    triggerFanoutCaptureOff = 63000, triggerFanoutCaptureOn = 63000,   -- red under: the same; re-pinned 2026-12-08 (header)
    tooltipsCaptureOff = 141000, tooltipsCaptureOn = 141000, tooltipsAbsent = 141000,
    gaGenerationCaptureOff = 478000, gaGenerationCaptureOn = 478000,
    dockIdleCaptureOff = 200, dockIdleCaptureOn = 200,         -- red under: reverting C-01's st.touched gate, or run()'s vararg table
}
local NOTES_PER_ITER = {
    equipPlanCaptureOff = 0, equipPlanCaptureOn = 3,            -- equipUpdate, equipExecute, bagSync
    zoneFlipsCaptureOff = 0, zoneFlipsCaptureOn = 100,          -- 50 zoneUpdate, 50 triggerDispatch
    triggerFanoutCaptureOff = 0, triggerFanoutCaptureOn = 40,   -- one triggerDispatch per binding
    tooltipsCaptureOff = 0, tooltipsCaptureOn = 100,            -- one tooltipUsedBy per item
    tooltipsAbsent = 0,                                         -- no bracket to note
    gaGenerationCaptureOff = 0, gaGenerationCaptureOn = 3,      -- three 100-child resumes
    dockIdleCaptureOff = 0, dockIdleCaptureOn = 2,              -- one statePoll, one dockFollow
}
-- The capture-off/capture-on pairs, judged by Scenes.pairFailures (tests/perf_scenes.lua, where the
-- slack, the noise and the off-side window allowance live and the harness suite pins them).
local PAIRS = {
    equipPlanCaptureOff = "equipPlanCaptureOn", zoneFlipsCaptureOff = "zoneFlipsCaptureOn",
    triggerFanoutCaptureOff = "triggerFanoutCaptureOn", tooltipsCaptureOff = "tooltipsCaptureOn",
    gaGenerationCaptureOff = "gaGenerationCaptureOn", dockIdleCaptureOff = "dockIdleCaptureOn",
}

local opts = { out = nil, label = "offline" }
do
    local i = 1
    while arg and arg[i] do
        local a = arg[i]
        if a == "--out" and arg[i + 1] then opts.out = arg[i + 1]; i = i + 2
        elseif a == "--label" and arg[i + 1] then opts.label = arg[i + 1]; i = i + 2
        else
            io.stderr:write("unknown argument: " .. tostring(a) .. "\n")
            io.stderr:write(USAGE)
            os.exit(2)
        end
    end
end

-- ── environment ─────────────────────────────────────────────────────────────────────────────────
-- Both load lists are DERIVED (testing-§9): the library's from LibKa0s.xml, the addon's from the TOC,
-- so this runner measures what the client loads and never a hand-kept list.

local LIB_FILES = Loader.xmlFiles(root .. "/libs/LibKa0s/LibKa0s.xml")
local ADDON_REL = Loader.tocFiles(root .. "/OutfitterReborn.toc")
local ADDON_FILES = {}
for i, rel in ipairs(ADDON_REL) do ADDON_FILES[i] = root .. "/" .. rel end

--- `strip.file`'s source with every line matching one of `strip.patterns` blanked (its line ending
--- kept, so line numbers stay). Each pattern must match exactly one line: one that matches nothing
--- has gone stale, and the "absent" instance would be the bracketed one.
local function stripped(strip)
    local src = Loader.readFile(root .. "/" .. strip.file)
    local hits = {}
    src = src:gsub("([^\n]*)(\n?)", function(line, nl)
        for i, pat in ipairs(strip.patterns) do
            if line:find(pat) then
                hits[i] = (hits[i] or 0) + 1
                return nl
            end
        end
    end)
    for i, pat in ipairs(strip.patterns) do
        assert(hits[i] == 1, ("%s: the strip pattern %q matched %d lines, not 1"):format(strip.file, pat, hits[i] or 0))
    end
    return src
end

-- The addon's load, the TOC's files in order, with `strip.file` (when given) loaded stripped.
local function loadAddon(NS, mocks, strip)
    local found = false
    for i, rel in ipairs(ADDON_REL) do
        if strip and rel == strip.file then
            found = true
            Loader.loadSource(stripped(strip), "@" .. ADDON_FILES[i], NS, mocks)
        else
            Loader.load(ADDON_FILES[i], NS, mocks)
        end
    end
    assert(found or not strip, "the strip names a file the TOC does not load")
end

-- The client's load and login, as tests/run.lua's T.load gives it: `o.mutate(mocks)` runs before
-- anything loads, and PLAYER_LOGIN reaches the skin library's retry frame beside OnEnable. `o.strip`
-- is the instrumentation-absent arm's source transform (Scenes.ABSENT). `o.holdPicker` holds the
-- login's first-run skin picker while the timers fire, as tests/run.lua's T.load does: shown, it
-- enters test mode (skinning-§10) and builds the outfit window before anything is measured. The
-- budget world needs a window not yet built; the scenarios above keep the load they were pinned on.
local function loadInstance(o)
    o = o or {}
    local mocks = mockmod.build()
    if o.mutate then o.mutate(mocks) end
    mocks._G = Loader.makeEnv(mocks)
    _G.OutfitterRebornDB, _G.OutfitterRebornPerfDB = nil, nil
    local NS = {}
    Loader.loadAll(LIB_FILES, NS, mocks)
    loadAddon(NS, mocks, o.strip)
    local AceAddon = mocks.LibStub("AceAddon-3.0")
    AceAddon:InitializeAddon(NS)
    local skin = mocks.LibStub("LibKa0s-Skin-1.0", true)
    local retry = skin and skin.__euiEventFrame
    if retry and retry.__fire then retry:__fire("OnEvent", "PLAYER_LOGIN") end
    AceAddon:EnableAddon(NS)
    local show = NS.MaybeShowSkinPicker
    if o.holdPicker then NS.MaybeShowSkinPicker = function() end end
    if mocks.__fireTimers then mocks.__fireTimers() end
    NS.MaybeShowSkinPicker = show
    return { NS = NS, mocks = mocks }
end

local Scenes = dofile(root .. "/tests/perf_scenes.lua")({ root = root, load = loadInstance })
local NS = loadInstance().NS

local failures = {}
local function check(ok, msg) if not ok then failures[#failures + 1] = msg end end

check(NS.Perf.BuildRecord ~= nil, "NS.Perf is the degradation stub: every scenario would measure a stub")

-- Count the bracket's notes without allocating: a counter, not a list. Each scene's instance gets the
-- counter on its own NS.Perf.
local notes = 0
local function countNotes(perf)
    local real = perf.Note
    perf.Note = function(key, ms, parent)
        notes = notes + 1
        return real(key, ms, parent)
    end
end

local results = {}

-- The warm-up and the measured loop run through this one function, at the same stack depth.
local function loop(n, fn)
    for _ = 1, n do fn() end
end

-- A step this large either way is a table rehashing with the collector stopped, far past anything
-- one step of a scenario allocates (the heaviest, gaGeneration, is about 480 KB): skipped, so it
-- bills neither half of a pair.
local REHASH_KB = 1024

--- Run `fn` n times after a warm-up of the same length, the collector stopped inside the loop. A
--- second warm-up with the collector stopped keeps nothing and lets a table that only grows while it
--- is stopped reach its size there, so neither half of a pair is billed for that rehash.
local function measure(name, n, fn)
    loop(n, fn)
    collectgarbage("collect"); collectgarbage("stop")
    loop(n, fn)
    collectgarbage("restart")
    notes = 0
    collectgarbage("collect"); collectgarbage("collect")
    collectgarbage("stop")
    local grown, last = 0, collectgarbage("count")
    local t0 = os.clock()
    for _ = 1, n do
        fn()
        local now = collectgarbage("count")
        local step = now - last
        if step > 0 and step < REHASH_KB then grown = grown + step end
        last = now
    end
    local t1 = os.clock()
    collectgarbage("restart")
    results[#results + 1] = {
        name = name, iterations = n, totalMs = (t1 - t0) * 1000, msPerIter = (t1 - t0) * 1000 / n,
        notesPerIter = notes / n, bytesPerIter = grown * 1024 / n,
    }
end

--- One stopped-collector pass in each capture mode, recording nothing: the first window measured on
--- a fresh scene came in heavier than the later ones (triggerFanout by 3 bytes/iter), so the scene is
--- settled before either half is measured.
local function settle(perf, n, fn)
    for _, on in ipairs({ false, true }) do
        perf.on = on
        collectgarbage("collect"); collectgarbage("stop")
        loop(n, fn)
        collectgarbage("restart")
    end
end

--- One scenario measured with capture off, then on, on the instance `perf` belongs to.
local function pair(perf, base, n, fn)
    settle(perf, n, fn)
    perf.on = false
    measure(base .. "CaptureOff", n, fn)
    perf.on = true
    measure(base .. "CaptureOn", n, fn)
    perf.on = false
end

-- ── scenarios ───────────────────────────────────────────────────────────────────────────────────

for _, name in ipairs(Scenes.PERF) do
    local ok, step, sceneNS = pcall(Scenes[name])
    check(ok, ("the %s scene did not build: %s"):format(name, tostring(step)))
    if ok then
        check(sceneNS.Perf.BuildRecord ~= nil, name .. ": NS.Perf is the degradation stub")
        countNotes(sceneNS.Perf)
        local ran, err = pcall(pair, sceneNS.Perf, name, ITERS[name] or N, step)
        check(ran, ("the %s scene raised: %s"):format(name, tostring(err)))
    end
end

-- The instrumentation-absent arm: settled like a pair, measured with capture off. A short pass with
-- capture on first proves the strip took the bracket (the bracketed file notes 100 times a step).
do
    local ok, step, sceneNS = pcall(Scenes.tooltipsAbsent)
    check(ok, ("the tooltipsAbsent scene did not build: %s"):format(tostring(step)))
    if ok then
        local perf = sceneNS.Perf
        countNotes(perf)
        local ran, err = pcall(function()
            settle(perf, ITERS.tooltips, step)
            notes = 0
            perf.on = true
            step()
            perf.on = false
            check(notes == 0, ("tooltipsAbsent noted %d times with capture on: the strip left a bracket"):format(notes))
            measure("tooltipsAbsent", ITERS.tooltips, step)
        end)
        perf.on = false
        check(ran, ("the tooltipsAbsent scene raised: %s"):format(tostring(err)))
    end
end

for _, r in ipairs(results) do
    local ceiling = BYTE_CEILING[r.name]
    check(ceiling ~= nil and r.bytesPerIter <= ceiling,
        ("%s allocated %.1f bytes/iter, over its %s-byte ceiling"):format(r.name, r.bytesPerIter, tostring(ceiling)))
    local want = NOTES_PER_ITER[r.name]
    check(want ~= nil and math.abs(r.notesPerIter - want) < 1e-9,
        ("%s noted %.2f times/iter, pinned at %s"):format(r.name, r.notesPerIter, tostring(want)))
end

local byName = {}
for _, r in ipairs(results) do byName[r.name] = r end
for offName, onName in pairs(PAIRS) do
    local off, on = byName[offName], byName[onName]
    check(off ~= nil and on ~= nil, ("the pair %s / %s was not measured"):format(offName, onName))
    if off and on then
        for _, msg in ipairs(Scenes.pairFailures((offName:gsub("CaptureOff$", "")), off, on)) do check(false, msg) end
    end
end

-- Capture off against no instrumentation at all: the zero-overhead evidence (performance-§2, §9).
-- red under: a table built beside the dormant t0 in Tooltips.OnItem, on its line
-- (`local t0 = Perf.on and debugprofilestop(); local probe = { link }`).
do
    local off, absent = byName.tooltipsCaptureOff, byName.tooltipsAbsent
    check(off ~= nil and absent ~= nil, "the tooltips capture-off / instrumentation-absent pair was not measured")
    if off and absent and off.bytesPerIter > absent.bytesPerIter + Scenes.PAIR_NOISE then
        check(false, ("tooltipsCaptureOff allocated %.1f bytes/iter, more than tooltipsAbsent's %.1f: the dormant bracket is not free")
            :format(off.bytesPerIter, absent.bytesPerIter))
    end
end

-- ── frame budgets (performance-§13, LibKa0s#149) ────────────────────────────────────────────────
--
-- The budget checks go through the kit's tests/_kit/perf_budget.lua, which prints one `budget:` line
-- each (the shape run-automated-tests.sh records) and judges two ways: wall clock against the owner's
-- budgets (first open 50 ms, a transition, repaint or any other frame 16 ms) times the kit's machine
-- factor, and the DETERMINISTIC figures strictly against BUDGET_CEIL below. A breach exits 1.
--
-- THE WORLD. One stress instance (01_AUDIT.md's OutfitterReborn row, F7): the `geared` Warrior with
-- five full 16-slot bags of invented fixture gear (80 bag slots) and BUDGET_OUTFITS outfits, clones of
-- the worn set with every third one an accessory (the Head slot alone), so the list has two long
-- categories and every bag walk reads 80 slots. Every item is tests/fixtures/items.lua's.
--
-- THE COUNTERS every check samples:
--   api      client API calls: every function the instance's mock client publishes, and every
--            function member of its C_* tables, wrapped by PB.countCalls (frame methods are not
--            counted, as performance-§9 has it). A file that captured a client function in a
--            load-time local is not counted; the count is a regression line, not a census.
--   frames   CreateFrame calls (counted inside the API wrap, so `api` includes them).
--   builds   list model builds (NS.WindowListModel.Build): a full rebuild of the window's entries.
--   rows     window rows bound (NS.WindowRows.Bind), one a visible row per render.
--   bagReads bag-slot item reads (NS.ItemInfo.FromBag): what a rebuild's bag walks cost.
-- Report verbs add `lines` (debug console lines, the library's REPORT_SYNC_LINES is the line past
-- which a report should step) and `chat` (chat lines).
--
-- COVERED: the outfit window's first open and its transitions (below); test mode's start (a
-- transition, S-4), its held states and the swap between them; the outfit menu's
-- first open and a later one; the new-outfit, trigger, rebuild and search progress dialogs' first
-- opens and reopens; WoW Forever's ammo picker, first open and reopen, on that profile alone;
-- the icon browser's first open through the host's lease (its host tabs' lists are built here) and a
-- reopen; the outfit bar's first show and a later render; the report
-- verbs `diagnostics`, `list`, `zone` and `missing` (the last over an open bank). The settings pages
-- are the library's schema renderer with the library's IconChooser and skin picker, and no host-built
-- list, maker or custom widget, so they have no check here (the library's own perf covers them).
--
-- THE WINDOW'S TRANSITIONS (PL-R-OutfitterReborn step 3, the audit's ranks 1, 2, 4, 6 and 8), each
-- added with the fix that brings it under budget (the kit cannot mark a check expected-OVER), and
-- its commit body has the before and after: the scroll step (F1), a select (F2), the fold, a dirty
-- repaint after an inventory change, a close-and-reopen and test mode's stop (F3).
--
-- THE GENETIC OPTIMIZER (rank 3, F4): one stepped check, the search run to its end one tick a frame.
--
-- THE SIMPLE SEARCH (rank 5, F5): the new-outfit dialog's stat build, Trial and the search in one frame.
--
-- THE BROKER HOVER (rank 8, F7): the Outfits broker's menu, from the list model's kept order and statuses.

local PB = dofile(root .. "/tests/_kit/perf_budget.lua")

local BUDGET_OUTFITS = 120
local BUDGET_GEAR = { "boe_legs", "warbound_cloak", "greatsword", "staff", "sword_1h_b", "ring_plain_a",
                      "ring_plain_b", "trinket_use", "trinket_passive", "dagger_offhand", "shield",
                      "tome_holdable", "greataxe", "bow_ranged", "chest_champion", "mace_mainhand" }
local BUDGET_ITEMS = dofile(root .. "/tests/fixtures/items.lua").db
local BUDGET_CLIENT = (os.getenv("KA0S_KIT_CLIENT") == "forever") and "forever" or "retail"

-- THE CEILINGS, one row per check and kit profile: the figures measured when the checks were added
-- (PL-R-OutfitterReborn, 2026-12-20, nine runs per profile identical) plus about 2%: bytes rounded
-- up to the hundred, a count rounded down, so a small count (one build, 14 rows) stays exact. Every
-- figure is deterministic under the mock. A count that has to grow moves its row in the same commit,
-- and the commit says why. Lower them freely.
-- HISTORY. F2 (2026-12-20): Retail's outfitMenuFirstOpen and iconBrowserFirstOpen bytes re-pinned
-- (up 4-11%) when windowSelect went in before them: its first select builds the slot drawer, and a
-- first open's bytes count the one-time table growth earlier checks did or did not cause.
-- F3 (2026-12-20): windowScroll's bytes re-pinned up 3% (37200 -> 38200, 38700 -> 39600): a cached
-- build leaves each outfit's status unread until its row is bound, so a scroll step that brings an
-- outfit into view reads its status then; windowFirstOpen lowered (one bag walk, half the reads).
-- F6 (2026-12-20): outfitMenuOpen lowered (api 111 -> 102, 116 -> 107): the Title submenu reads the
-- kept title list, not the client's every title id (five in this world, over 900 on Retail).
-- F7 (2026-12-20): the three dialogs' first-open bytes re-pinned back up to their values before F3
-- (newOutfitDialogFirstOpen, triggerDialogFirstOpen, rebuildDialogFirstOpen, up 3-23%): brokerHover
-- went in before them, and its menu grows the tables those first opens otherwise grew themselves.
-- TIMING (2026-12-20): the timed opens and transitions (NS.OpenTimer: the window's open, a list
-- rebuild, the outfit menu, the broker menu, the simple search) read debugprofilestop twice each, so
-- windowFold, windowReopen, testModeStart/Stop and the outfit menu's checks are up 1-6 api and their
-- bytes by the timer's table; reportDiagnostics gains the timing section (lines +6) and, with logging
-- turned on by the run, the long-frame watch's frame (frames 16 -> 17).
-- REVIEW (2026-12-20): windowDirtyInventory re-pinned up (api 224 -> 237, 221 -> 234; bytes 109100 ->
-- 120100, 106500 -> 117500): a kept bag slot whose binding was "boe" or "warbound" asks IsBound once
-- a walk (13 such slots in the fixture), since an item binds in place with its link unchanged.
-- OR-20 (2026-12-31): the console steps a long report, so reportDiagnostics is the verb's own frame,
-- its first lines only (lines 121 -> 4, api 210 -> 91, 212 -> 91); the rest comes at up to 50 lines a
-- frame. reportZone's bytes re-pinned up (6000 -> 6300): it is now the check that first grows the
-- console's emptied line table, which the 119 lines before it grew until now.
-- DC-12 + DC-18 (2026-12-31): the settings section lists what is off its default instead of every
-- setting, and the report gains the worn outfits, the outfits and the live state. It is 97 lines, under
-- the console's 100-line limit, so it is written in the verb's own frame again: reportDiagnostics is the
-- whole report (lines 4 -> 97, api 91 -> 182, bytes 399200 -> 448400, 396100 -> 444600).
-- SETTINGS D-1 (2026-12-31): `/or list` prints a line for each setting, and Outfit window scale and
-- opacity are two more, so reportList is up two lines (chat 89 -> 91, bytes 50100 -> 51500).
-- OR-24 (2026-12-31): six new rows, no old one moved: testModeFull, testModeSwap, progressDialogFirstOpen
-- and progressDialogReopen on both clients, ammoPickerFirstOpen and ammoPickerReopen on Forever. The
-- figures are the largest of nine runs per profile, plus about 2%.
local BUDGET_CEIL = {
    retail = {
        windowFirstOpen          = { bytes = 2902900, api = 1373, rows = 14, bagReads = 81, builds = 1, frames = 127 },
        windowScroll             = { bytes = 38200, api = 142, rows = 14, bagReads = 0, builds = 0, frames = 0 },
        windowSelect             = { bytes = 875400, api = 413, rows = 14, bagReads = 0, builds = 0, frames = 37 },
        windowFold               = { bytes = 68900, api = 139, rows = 14, bagReads = 0, builds = 1, frames = 0 },
        windowDirtyInventory     = { bytes = 120100, api = 237, rows = 14, bagReads = 0, builds = 1, frames = 0 },
        windowReopen             = { bytes = 70300, api = 147, rows = 14, bagReads = 0, builds = 1, frames = 0 },
        barFirstShow             = { bytes = 8083100, api = 1650, rows = 0, bagReads = 0, builds = 0, frames = 651 },
        barRender                = { bytes = 117700, api = 69, rows = 0, bagReads = 0, builds = 0, frames = 0 },
        testModeStart            = { bytes = 41800, api = 120, rows = 14, bagReads = 0, builds = 1, frames = 1 },
        testModeStop             = { bytes = 138600, api = 284, rows = 28, bagReads = 0, builds = 2, frames = 0 },
        testModeFull             = { bytes = 62900, api = 273, rows = 28, bagReads = 0, builds = 2, frames = 0 },
        testModeSwap             = { bytes = 52300, api = 272, rows = 28, bagReads = 0, builds = 2, frames = 0 },
        outfitMenuFirstOpen      = { bytes = 648500, api = 138, rows = 0, bagReads = 0, builds = 0, frames = 20 },
        outfitMenuOpen           = { bytes = 265600, api = 105, rows = 0, bagReads = 0, builds = 0, frames = 0 },
        brokerHover              = { bytes = 414800, api = 623, rows = 0, bagReads = 0, builds = 0, frames = 0, statuses = 0 },
        newOutfitDialogFirstOpen = { bytes = 448300, api = 129, rows = 0, bagReads = 0, builds = 0, frames = 18 },
        newOutfitDialogReopen    = { bytes = 9500, api = 2, rows = 0, bagReads = 0, builds = 0, frames = 0 },
        triggerDialogFirstOpen   = { bytes = 297400, api = 98, rows = 0, bagReads = 0, builds = 0, frames = 16 },
        triggerDialogReopen      = { bytes = 8200, api = 2, rows = 0, bagReads = 0, builds = 0, frames = 0 },
        rebuildDialogFirstOpen   = { bytes = 317800, api = 86, rows = 0, bagReads = 0, builds = 0, frames = 17 },
        rebuildDialogReopen      = { bytes = 4200, api = 0, rows = 0, bagReads = 0, builds = 0, frames = 0 },
        progressDialogFirstOpen  = { bytes = 168800, api = 54, rows = 0, bagReads = 0, builds = 0, frames = 10 },
        progressDialogReopen     = { bytes = 1000, api = 0, rows = 0, bagReads = 0, builds = 0, frames = 0 },
        iconBrowserFirstOpen     = { bytes = 1580400, api = 399, rows = 0, bagReads = 0, builds = 0, frames = 108 },
        iconBrowserReopen        = { bytes = 75000, api = 55, rows = 0, bagReads = 0, builds = 0, frames = 0 },
        optimizeResume           = { bytes = 46752900, api = 29471, rows = 0, bagReads = 0, builds = 0, frames = 0, steps = 289, children = 29197 },
        statBuild                = { bytes = 99900, api = 412, rows = 0, bagReads = 0, builds = 0, frames = 0, scores = 94 },
        reportDiagnostics        = { bytes = 448400, api = 182, rows = 0, bagReads = 0, builds = 0, frames = 17, chat = 2, lines = 97 },
        reportList               = { bytes = 51500, api = 0, rows = 0, bagReads = 0, builds = 0, frames = 0, chat = 91, lines = 0 },
        reportZone               = { bytes = 6300, api = 9, rows = 0, bagReads = 0, builds = 0, frames = 0, chat = 1, lines = 7 },
        reportMissing            = { bytes = 389700, api = 14, rows = 0, bagReads = 0, builds = 0, frames = 0, chat = 1, lines = 14 },
    },
    forever = {
        windowFirstOpen          = { bytes = 2917100, api = 1370, rows = 14, bagReads = 81, builds = 1, frames = 127 },
        windowScroll             = { bytes = 39600, api = 147, rows = 14, bagReads = 0, builds = 0, frames = 0 },
        windowSelect             = { bytes = 1006200, api = 440, rows = 14, bagReads = 0, builds = 0, frames = 41 },
        windowFold               = { bytes = 69000, api = 182, rows = 14, bagReads = 0, builds = 1, frames = 0 },
        windowDirtyInventory     = { bytes = 117500, api = 234, rows = 14, bagReads = 0, builds = 1, frames = 0 },
        windowReopen             = { bytes = 69400, api = 144, rows = 14, bagReads = 0, builds = 1, frames = 0 },
        barFirstShow             = { bytes = 8069100, api = 1650, rows = 0, bagReads = 0, builds = 0, frames = 651 },
        barRender                = { bytes = 113900, api = 69, rows = 0, bagReads = 0, builds = 0, frames = 0 },
        testModeStart            = { bytes = 41800, api = 120, rows = 14, bagReads = 0, builds = 1, frames = 1 },
        testModeStop             = { bytes = 136900, api = 278, rows = 28, bagReads = 0, builds = 2, frames = 0 },
        testModeFull             = { bytes = 60800, api = 273, rows = 28, bagReads = 0, builds = 2, frames = 0 },
        testModeSwap             = { bytes = 62800, api = 272, rows = 28, bagReads = 0, builds = 2, frames = 0 },
        outfitMenuFirstOpen      = { bytes = 529100, api = 144, rows = 0, bagReads = 0, builds = 0, frames = 21 },
        outfitMenuOpen           = { bytes = 194400, api = 110, rows = 0, bagReads = 0, builds = 0, frames = 0 },
        brokerHover              = { bytes = 413800, api = 623, rows = 0, bagReads = 0, builds = 0, frames = 0, statuses = 0 },
        newOutfitDialogFirstOpen = { bytes = 396500, api = 144, rows = 0, bagReads = 0, builds = 0, frames = 20 },
        newOutfitDialogReopen    = { bytes = 9000, api = 6, rows = 0, bagReads = 0, builds = 0, frames = 0 },
        triggerDialogFirstOpen   = { bytes = 309400, api = 99, rows = 0, bagReads = 0, builds = 0, frames = 16 },
        triggerDialogReopen      = { bytes = 7200, api = 3, rows = 0, bagReads = 0, builds = 0, frames = 0 },
        rebuildDialogFirstOpen   = { bytes = 297800, api = 86, rows = 0, bagReads = 0, builds = 0, frames = 17 },
        rebuildDialogReopen      = { bytes = 4600, api = 0, rows = 0, bagReads = 0, builds = 0, frames = 0 },
        progressDialogFirstOpen  = { bytes = 165200, api = 54, rows = 0, bagReads = 0, builds = 0, frames = 10 },
        progressDialogReopen     = { bytes = 1000, api = 0, rows = 0, bagReads = 0, builds = 0, frames = 0 },
        iconBrowserFirstOpen     = { bytes = 1557000, api = 399, rows = 0, bagReads = 0, builds = 0, frames = 108 },
        iconBrowserReopen        = { bytes = 71900, api = 55, rows = 0, bagReads = 0, builds = 0, frames = 0 },
        optimizeResume           = { bytes = 47380900, api = 29758, rows = 0, bagReads = 0, builds = 0, frames = 0, steps = 292, children = 29478 },
        statBuild                = { bytes = 100600, api = 381, rows = 0, bagReads = 0, builds = 0, frames = 0, scores = 94 },
        reportDiagnostics        = { bytes = 444600, api = 182, rows = 0, bagReads = 0, builds = 0, frames = 17, chat = 2, lines = 97 },
        reportList               = { bytes = 51500, api = 0, rows = 0, bagReads = 0, builds = 0, frames = 0, chat = 91, lines = 0 },
        reportZone               = { bytes = 6300, api = 9, rows = 0, bagReads = 0, builds = 0, frames = 0, chat = 1, lines = 7 },
        reportMissing            = { bytes = 331600, api = 14, rows = 0, bagReads = 0, builds = 0, frames = 0, chat = 1, lines = 14 },
        ammoPickerFirstOpen      = { bytes = 61500, api = 201, rows = 0, bagReads = 0, builds = 0, frames = 4 },
        ammoPickerReopen         = { bytes = 18900, api = 197, rows = 0, bagReads = 0, builds = 0, frames = 0 },
    },
}
local function ceil(name) return BUDGET_CEIL[BUDGET_CLIENT][name] end

local B
do
    local bagSlots = {}
    for bag = 0, 4 do
        local items = {}
        for slot = 1, 16 do items[slot] = BUDGET_GEAR[(bag * 16 + slot - 1) % #BUDGET_GEAR + 1] end
        bagSlots[bag] = bag == 0 and { items = items } or { bag = "bag_backpack16", items = items }
    end
    -- Scenes.world's load with the first-run picker held (loadInstance's holdPicker), so the window is
    -- not built until the first-open check builds it, and test mode is off.
    local installPaint = dofile(root .. "/tests/_kit/mock_paint.lua")
    local inst = loadInstance({ holdPicker = true, mutate = function(Mk)
        installPaint(Mk)
        Mk.__gear:load("geared", { bags = bagSlots })
    end })
    local NSb, M = inst.NS, inst.mocks
    M.__now = 100
    M.__fire("PLAYER_ENTERING_WORLD")
    Scenes.settle(M)
    local worn = {}
    for _, slot in ipairs(NSb.ItemData.SLOT_NAMES) do
        local info = NSb.ItemInfo.FromSlot(slot)
        if info then worn[slot] = NSb.ItemInfo.Snapshot(info) end
    end
    -- Every tenth outfit holds a helm the player does not own, so the window marks it missing and
    -- `/or missing` has lines to write.
    local lost = NSb.ItemInfo.Snapshot(NSb.ItemInfo.FromLink(BUDGET_ITEMS.unusable_helm.link))
    local ids = {}
    for i = 1, BUDGET_OUTFITS do
        local items = (i % 3 == 0) and { HeadSlot = worn.HeadSlot } or worn
        if i % 10 == 0 then
            items = {}
            for slot, item in pairs(worn) do items[slot] = item end
            items.HeadSlot = lost
        end
        ids[i] = NSb.Outfits.Create(("Outfit %03d"):format(i), items)
    end
    M.__now = M.__now + 2
    Scenes.settle(M)
    Scenes.quiet(M)
    assert(not NSb.Preview.IsActive(), "perf: the budget world logged in on test mode")
    assert(not NSb.Dock.built, "perf: the outfit window was built before its first open")

    -- The counters. CreateFrame is counted before the API wrap, so `api` counts it too.
    local framesMade, builds, rowsBound, bagReads = 0, 0, 0, 0
    do
        local realCreateFrame = M.CreateFrame
        M.CreateFrame = function(...) framesMade = framesMade + 1; return realCreateFrame(...) end
        local LM, Rows, II = NSb.WindowListModel, NSb.WindowRows, NSb.ItemInfo
        local realBuild, realBind, realFromBag = LM.Build, Rows.Bind, II.FromBag
        LM.Build = function(...) builds = builds + 1; return realBuild(...) end
        Rows.Bind = function(...) rowsBound = rowsBound + 1; return realBind(...) end
        II.FromBag = function(...) bagReads = bagReads + 1; return realFromBag(...) end
    end
    local api = PB.countCalls(M)
    B = PB.new{ counters = {
        api      = api.count,
        frames   = function() return framesMade end,
        builds   = function() return builds end,
        rows     = function() return rowsBound end,
        bagReads = function() return bagReads end,
    } }

    local function after() Scenes.settle(M); Scenes.quiet(M) end

    -- ── the outfit window ───────────────────────────────────────────────────────────────────
    -- The first open is /or show's path on a shown character sheet: Dock.Open builds the window
    -- (chrome, footer, 14 pooled rows with their secure children) and renders the whole list.
    M.__world:openCharacter()
    B:open("windowFirstOpen", function() NSb.Dock.Open() end, { ceilings = ceil("windowFirstOpen") })
    assert(NSb.Dock.IsShown(), "perf: the outfit window did not open")
    after()

    -- ── the outfit window's transitions ─────────────────────────────────────────────────────
    -- The window renders on the dock's follow tick, so a marked change is billed with the tick's
    -- throttled half (Dock.ApplyLayers, then Window.RenderIfDirty), called here as the tick calls it:
    -- the mock's fader shows the window without its OnShow hook, so the driver is never armed.
    local driver = M.OutfitterRebornDockDriver
    local function tick() driver:__fire("OnUpdate", NSb.Dock.FOLLOW_INTERVAL) end
    local function follow() NSb.Dock.ApplyLayers(); NSb.Window.RenderIfDirty() end
    local Win = NSb.Window
    local down = true
    B:transition("windowScroll", function() Win.SetOffset(Win.offset + (down and 1 or -1)) end, {
        iters = 20, setup = function()
            if Win.offset >= 10 then down = false elseif Win.offset <= 0 then down = true end
        end, ceilings = ceil("windowScroll") })
    Win.SetOffset(0)
    after()
    -- A select (a row click): a rebind of the visible rows (F2). The first select builds the slot
    -- drawer's frames, so `frames` is that one-time build.
    local pick = 0
    B:transition("windowSelect", function()
        pick = pick % 10 + 1
        NSb.Stack.Select(ids[pick])
        follow()
    end, { iters = 10, ceilings = ceil("windowSelect") })
    after()
    -- A fold: the entries rebuilt from the list model's cached sorts and sections (F3).
    B:transition("windowFold", function() Win.ToggleCollapsed("Accessory") end,
        { iters = 10, ceilings = ceil("windowFold") })
    after()
    -- An inventory change: the sections and statuses dropped and rebuilt; each bag slot's info is
    -- kept while its link holds, so no slot is read again (F3).
    B:repaint("windowDirtyInventory", function()
        NSb.SendBus(NSb.MSG.INVENTORY_CHANGED, false, true)
        follow()
    end, { iters = 10, ceilings = ceil("windowDirtyInventory") })
    after()
    -- A close and reopen: the entries rebuilt from the kept caches (F3).
    B:frame("windowReopen", function() NSb.Dock.Open() end, {
        iters = 10, setup = function() NSb.Dock.Close(); after() end, ceilings = ceil("windowReopen") })
    after()

    -- ── the outfit bar (a HUD) ──────────────────────────────────────────────────────────────
    -- Before test mode, whose start would build it. Its first show is `/or bar show`, an open: the
    -- write, then the refresh the write schedules on a 0 s timer, run at once here (Bar.Refresh
    -- cancels the timer). It builds one button per outfit, so on this world it is the heaviest open.
    B:open("barFirstShow", function()
        assert(NSb.SetByPath("bar.shown", true))
        assert(NSb.Bar.Refresh(), "perf: the bar did not show")
    end, { ceilings = ceil("barFirstShow") })
    after()
    B:frame("barRender", function() NSb.Bar.Render(NSb.Bar.LiveSource) end,
        { iters = 10, ceilings = ceil("barRender") })
    after()

    -- ── test mode's start (a transition, S-4) ───────────────────────────────────────────────
    -- /or test on the shown window: the strip and the sample list (the window renders on the follow
    -- tick, so the tick is part of the start), then its stop.
    B:transition("testModeStart", function() NSb.Preview.Start(); tick() end, {
        iters = 10, setup = function() NSb.Preview.Stop(); tick(); after() end,
        ceilings = ceil("testModeStart") })
    assert(NSb.Preview.IsActive(), "perf: test mode did not start")
    -- Its stop: the real list back, rebuilt from the kept caches (F3). It builds once or twice: the
    -- dock's PREVIEW_CHANGED receiver renders at once and the window's marks the list for the tick,
    -- and the bus walks its receivers in a table's hash order, which moves from run to run, so the
    -- ceiling allows the two.
    B:transition("testModeStop", function() NSb.Preview.Stop(); follow() end, {
        iters = 10, setup = function() NSb.Preview.Start(); follow(); after() end,
        ceilings = ceil("testModeStop") })
    assert(not NSb.Preview.IsActive(), "perf: test mode did not stop")
    after()

    -- ── menus ───────────────────────────────────────────────────────────────────────────────
    local anchor = M.UIParent
    B:open("outfitMenuFirstOpen", function() assert(NSb.OutfitMenu.Open(anchor, ids[1])) end,
        { ceilings = ceil("outfitMenuFirstOpen") })
    B:frame("outfitMenuOpen", function() assert(NSb.OutfitMenu.Open(anchor, ids[2])) end, {
        iters = 10, setup = function() NSb.CloseMenu(); after() end, ceilings = ceil("outfitMenuOpen") })
    NSb.CloseMenu()
    after()

    -- The Outfits broker's hover menu (rank 8, F7; its watcher frame built by an untimed first hover).
    -- `statuses` counts NS.Outfits.Status reads: the hover reads the list model's kept statuses.
    local broker = M.LibStub("LibDataBroker-1.1"):GetDataObjectByName("OutfitterRebornOutfits")
    local statusReads, realStatus = 0, NSb.Outfits.Status
    NSb.Outfits.Status = function(...) statusReads = statusReads + 1; return realStatus(...) end
    broker.OnEnter(anchor)
    NSb.CloseMenu()
    after()
    B:frame("brokerHover", function() broker.OnEnter(anchor) end, {
        iters = 10, setup = function() NSb.CloseMenu(); after() end,
        counters = { statuses = function() return statusReads end }, ceilings = ceil("brokerHover") })
    NSb.Outfits.Status = realStatus
    NSb.CloseMenu()
    after()

    -- ── dialogs ─────────────────────────────────────────────────────────────────────────────
    local DIALOGS = {
        { "newOutfitDialog", NSb.OutfitDialog, function() return NSb.OutfitDialog.OpenNew() end },
        { "triggerDialog",   NSb.TriggerDialog, function() return NSb.TriggerDialog.Open(ids[1]) end },
        { "rebuildDialog",   NSb.RebuildDialog, function() return NSb.RebuildDialog.Open(ids[1]) end },
    }
    for _, d in ipairs(DIALOGS) do
        local name, mod, open = d[1], d[2], d[3]
        B:open(name .. "FirstOpen", function() assert(open()) end, { ceilings = ceil(name .. "FirstOpen") })
        B:frame(name .. "Reopen", function() assert(open()) end, {
            iters = 10, setup = function() mod.Close("perf"); after() end, ceilings = ceil(name .. "Reopen") })
        mod.Close("perf")
        after()
    end

    -- The search progress dialog (OR-24), for an invented search: OPTIMIZE_STARTED opens it and
    -- OPTIMIZE_DONE closes it. Before the genetic check below, whose own search would build it.
    local search = { name = "Outfit 001", statName = "Stamina" }
    local function startSearch() NSb.SendBus(NSb.MSG.OPTIMIZE_STARTED, search) end
    local function endSearch() NSb.SendBus(NSb.MSG.OPTIMIZE_DONE, search, true); after() end
    B:open("progressDialogFirstOpen", startSearch, { ceilings = ceil("progressDialogFirstOpen") })
    assert(NSb.ProgressDialog.IsOpen(), "perf: the progress dialog did not open")
    B:frame("progressDialogReopen", startSearch, {
        iters = 10, setup = endSearch, ceilings = ceil("progressDialogReopen") })
    endSearch()
    assert(not NSb.ProgressDialog.IsOpen(), "perf: the progress dialog did not close")

    -- ── the icon browser (the library's, leased; the host tabs' lists are the addon's) ──────
    B:open("iconBrowserFirstOpen", function() NSb.IconBrowser.Open(ids[1]) end,
        { ceilings = ceil("iconBrowserFirstOpen") })
    assert(NSb.IconBrowser.IsOpen(), "perf: the icon browser did not open")
    B:frame("iconBrowserReopen", function() NSb.IconBrowser.Open(ids[2]) end, {
        iters = 10, setup = function() NSb.IconBrowser.Close("perf"); after() end,
        ceilings = ceil("iconBrowserReopen") })
    NSb.IconBrowser.Close("perf")
    after()

    -- ── the genetic optimizer (stepped work, F4) ────────────────────────────────────────────
    -- A two-stat build over the world's 80 bag slots, seeded, run to its end one ticker tick a
    -- "frame". The mock's clock is frozen, so each resume yields on its child count (100) and the
    -- step count is deterministic; the largest tick is judged against the 5 ms step budget.
    local function lcg(seed)
        local st = seed
        return function(m)
            st = (st * 16807) % 2147483647
            local f = (st - 1) / 2147483646
            if m == nil then return f end
            return math.floor(f * m) + 1
        end
    end
    local gaJob
    B:stepped("optimizeResume", function()
        gaJob.ga.ticker.func()
        return gaJob.done == true
    end, {
        start = function()
            gaJob = assert(NSb.Optimize.Generate("Best", { { stat = "STA" }, { stat = "ITEM_LEVEL" } },
                { rng = lcg(11) }, function() end), "perf: the genetic search did not start")
            assert(gaJob.ga and gaJob.ga.ticker, "perf: the cfg did not take the genetic search")
        end,
        counters = { children = function() return gaJob and gaJob.generated or 0 end },
        ceilings = ceil("optimizeResume") })
    after()

    -- ── the simple search (rank 5, F5) ──────────────────────────────────────────────────────
    -- The new-outfit dialog's "Best for <stat>" click: Optimize.Trial, then the simple search in the
    -- same frame, one score cache handed to both (as modules/Dialog_Outfit.lua does). `scores` counts
    -- the stat's own reads: one per candidate, not two.
    local sta = NSb.Stats.Get("STA")
    local scoreReads, realScore = 0, sta.score
    sta.score = function(...) scoreReads = scoreReads + 1; return realScore(...) end
    B:frame("statBuild", function()
        local cache = setmetatable({}, { __mode = "k" })
        assert(NSb.Optimize.Trial({ { stat = "STA" } }, { scores = cache }), "perf: no item has STA")
        local got
        NSb.Optimize.Generate("Stamina", { { stat = "STA" } }, { scores = cache }, function(items) got = items end)
        assert(got, "perf: the simple search delivered nothing")
    end, { iters = 5, counters = { scores = function() return scoreReads end }, ceilings = ceil("statBuild") })
    sta.score = realScore
    after()

    -- ── test mode's held states (OR-24) ─────────────────────────────────────────────────────
    -- `/or test full` from off, 18 samples over the window's 14 rows, then a running session swapped
    -- by turns to empty and to full, the larger of the two counted. Each builds once or twice, by the
    -- bus order testModeStop's note describes, so the ceilings allow the two. They run here, not after
    -- testModeStop, so that the first opens between keep their own one-time table growth.
    B:transition("testModeFull", function() NSb.Preview.Hold("full"); follow() end, {
        iters = 10, setup = function() NSb.Preview.Stop(); follow(); after() end,
        ceilings = ceil("testModeFull") })
    assert(NSb.Preview.state == "full", "perf: test mode did not hold full")
    B:transition("testModeSwap", function()
        NSb.Preview.Hold(NSb.Preview.state == "full" and "empty" or "full")
        follow()
    end, { iters = 10, setup = after, ceilings = ceil("testModeSwap") })
    NSb.Preview.Stop()
    follow()
    after()

    -- ── report verbs ────────────────────────────────────────────────────────────────────────
    -- Each writes its body in one frame. `missing` reads the bank, so it runs over an open one.
    local console = NSb.DebugLog
    local lines = function() return #console.buffer end
    local chat = function() return #M.__printed() end
    local REPORTS = {
        { "reportDiagnostics", "diagnostics" },
        { "reportList",        "list" },
        { "reportZone",        "zone" },
        { "reportMissing",     "missing", function() M.__gear:openBank() end },
    }
    for _, r in ipairs(REPORTS) do
        if r[3] then r[3]() end
        B:frame(r[1], function() NSb.RunVerb(r[2], "") end, {
            iters = 5, setup = function() console:Clear(); after() end,
            counters = { lines = lines, chat = chat }, ceilings = ceil(r[1]) })
    end
    console:Clear()

    -- ── WoW Forever's ammo picker (OR-24; Retail has no ammo slot) ──────────────────────────
    -- Last, because it changes the bags: the fifth bag holds 16 stacks of the three fixture ammo
    -- types, so the list walks all 80 slots and draws one button a type. FrameXML's three item-button
    -- painters, which the mock lacks, are no-ops, so the figures leave Blizzard's painting out.
    if BUDGET_CLIENT == "forever" then
        local AMMO = { "ammo_arrow_low", "ammo_arrow_high", "ammo_bullet" }
        local quiver = {}
        for slot = 1, 16 do quiver[slot] = { key = AMMO[(slot - 1) % #AMMO + 1], count = 200 } end
        bagSlots[4] = { bag = "bag_backpack16", items = quiver }
        M.__gear:load("geared", { bags = bagSlots })
        for _, name in ipairs({ "SetItemButtonTexture", "SetItemButtonCount", "SetItemButtonQuality" }) do
            M[name] = M[name] or function() end
        end
        after()
        local Ammo = NSb.QuickSlots.Ammo
        assert(not M.OutfitterRebornAmmoPicker, "perf: the ammo picker was built before its first open")
        assert(#Ammo.List() == #AMMO, "perf: the ammo picker's list is not the three fixture types")
        B:open("ammoPickerFirstOpen", Ammo.Open, { ceilings = ceil("ammoPickerFirstOpen") })
        assert(Ammo.IsOpen(), "perf: the ammo picker did not open")
        B:frame("ammoPickerReopen", Ammo.Open, {
            iters = 10, setup = function() Ammo.Close(); after() end, ceilings = ceil("ammoPickerReopen") })
        Ammo.Close()
    end
end

-- ── report ──────────────────────────────────────────────────────────────────────────────────────

print(("Ka0s Outfitter Reborn \226\128\148 offline perf  (v%s, label '%s')"):format(tostring(NS.Version()), opts.label))
print()
-- Five columns, exactly: tests/_kit/run-automated-tests.sh counts scenarios structurally as the
-- five-field rows under this header.
print(("%-24s %8s %11s %10s %11s"):format("scenario", "iters", "ms/iter", "notes/iter", "bytes/iter"))
for _, r in ipairs(results) do
    print(("%-24s %8d %11.5f %10.2f %11.1f"):format(r.name, r.iterations, r.msPerIter, r.notesPerIter, r.bytesPerIter))
end
print()
print("timings are for orientation only \226\128\148 compare scenarios within a run, never across machines")
if #failures > 0 then
    print()
    print(("%d assertion%s FAILED:"):format(#failures, #failures == 1 and "" or "s"))
    for _, msg in ipairs(failures) do print("  - " .. msg) end
end

-- ── the record ──────────────────────────────────────────────────────────────────────────────────

local function writeRecord(path)
    local buckets = {}
    for _, r in ipairs(results) do
        buckets[r.name] = { calls = r.iterations, totalMs = r.totalMs, maxMs = r.msPerIter,
                            notesPerIter = r.notesPerIter, bytesPerIter = r.bytesPerIter }
    end
    local fh, err = io.open(path, "w")
    if not fh then
        io.stderr:write("cannot write " .. path .. ": " .. tostring(err) .. "\n")
        os.exit(2)
    end
    fh:write(NS.Perf.EncodeJSON({
        schema = 1, addon = "OutfitterReborn", source = "offline",
        version = tostring(NS.Version()), interface = 0, timestamp = os.time(),
        label = opts.label, buckets = buckets, failures = failures,
    }), "\n")
    fh:close()
    print("wrote " .. path)
end

if opts.out then writeRecord(opts.out) end

-- The budget summary last, so its line ends the output; on any breach the kit names each on stderr.
local budgetOver = B:finish(true)
if budgetOver > 0 then
    for _, rec in ipairs(B:results()) do
        if not rec.ok then
            io.stderr:write(("perf: %s (%s) over its budget: %s\n"):format(rec.name, rec.kind,
                table.concat(rec.over, ", ")))
        end
    end
end
os.exit((#failures == 0 and budgetOver == 0) and 0 or 1)
