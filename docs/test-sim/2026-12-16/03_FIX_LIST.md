# Test and sim mode re-look, 2026-12-16: the fix list

Phase 2a. Rows are ranked P1, then P2, then P3. Each closes the cells it names in `02_COVERAGE.md`.
Files 01 to 03 freeze at approval; Phase 2b writes `04_PLAN.md` with the ledger.

## Owner approval

The owner's request, relayed by the pre-release run (2026-12-16), is the approval:

> "update test/sim mode data (we'll be releasing changes soon) for all addons that support it"

Under it:

- **APPROVED:** every P1 row, and every P2 or P3 row that closes a gap on a feature changed since
  `2.0.0-release` with test-mode data, a held state word, a scenario or step, a characterization case, a
  smoke row or a doc line.
- **DEFERRED** for the owner: rows only about older, unchanged features, and rows of another fix kind (a
  code change of the marker's form, a new simulator).
- The open-decision calls are Claude's, recorded under *Calls made* below.

| Row | Priority | Feature (changed since 2.0.0-release?) | Fix kind | Status |
|---|---|---|---|---|
| TS-1 | P3 | The fade on the bar under test mode (FF-2, yes) | case + smoke | **APPROVED** |
| TS-2 | P3 | The fade on the bar's test-session dismissal (FF-2, yes) | case + smoke | **APPROVED** |
| TS-3 | P3 | The fade on test mode's alone window (FF-2, yes) | case + smoke | **APPROVED** |
| TS-4 | P3 | The folded bar's test marker as the fold's own word (MIN-OR + v1.134.0, yes) | standard (code) | **DEFERRED** (not one of the approved fix kinds; reverses the fade/fold run's call B2) |
| TS-5 | P2 | An in-game simulator (2026-12-14 TS-5) | new feature | **DEFERRED** (carried, reason unchanged) |
| CO-1 to CO-5 | carry-overs | Older, unchanged features (2026-12-09) | data / state word | **DEFERRED** (carried) |

**No P1.** Every show and hide test mode causes goes through the fader (preview-mode, *A display fades in and
out*); the samples never draw without the strip, through a fade-out or a reversal included
(`modules/Bar.lua:396-401`, `:418-420`); the folded bar keeps a marker; nothing sends or writes saved data;
no id is invented or out of date; no sample field lacks a reader; there is no simulator to break. The
baseline is green on both profiles.

**No P2.** Test mode reaches every new row it can draw (GT1-GT11). The gaps are depth: states drawn but
pinned by no case, or by no smoke row.

## The rows

### TS-1 (P3, APPROVED): pin the marker through the bar's fade-out and a test-mode reversal

- **Closes:** GT2's headless pin (smoke only today) and GT3 (`—` on case and smoke); GT1's headless pin in
  passing (`02_COVERAGE.md`, *The fade under test mode*). Retail and Forever.
- **Evidence:** `tests/test_fade.lua`'s six bar cases run on live outfits (`liveBar`, `:121`); the test-mode
  cases in `tests/test_preview.lua` run in the kit's instant fade mode and see only end states. FF-2 moved
  the strip's hide behind the fade (`hideFrames`, `modules/Bar.lua:393-401`: "its own flag drops once the
  bar is down") so the seven samples, still drawn through the 0.2 s fade-out after test mode ends (the
  rebuild waits on the 0 s timer, `onPreviewChanged`, `:575-578`, and `hideFrames` re-renders nothing),
  keep their marker. Reverting that line to the pre-FF-2 `if bar.strip then bar.strip:Hide() end` leaves
  every suite green while the samples fade out unmarked (anti-pattern #97). FF-OR-12 is the only pin.
- **Fix kind:** a characterization case and a smoke row. No data or code change: the behavior is right.
- **Files:** `tests/test_fade.lua` (a test-mode block after the bar cases, through `barScene` and the real
  `NS.Preview.Start`/`Stop`, so the seven real samples).
- **Characterization test:** `fade: test mode on a hidden bar fades in with its strip, fades out still
  marked when it ends, and a restart during the fade-out reverses it under the strip`. With `bar.shown`
  false and the library's `FadeMode("live")`: `NS.Preview.Start()`, settle; assert `FadeIsFading(bar) ==
  "in"`, the strip shown, the buttons' outfits `preview:1..7`. Step to the end. `NS.Preview.Stop()`, settle;
  assert `"out"`, `bar:IsShown()`, **the strip still shown**, the buttons still the samples. Step 0.05;
  `NS.Preview.Start()`, settle; assert `"in"` (reversed) and the strip shown. Step to the end, stop, step
  to the end: the bar hidden and the strip's flag dropped.
  `-- red under: hideFrames hiding the strip at once (the pre-FF-2 line), so the samples fade out with no marker`.
  Additive: expected green before any code change, which is the intended pin; Phase 2b sees it red in a
  scratch copy under that line, as 2026-12-14's TS-2 and TS-3 did.
- **Test churn:** `tests/test_fade.lua` 16 -> 17 cases (19 with TS-2 and TS-3); `docs/test-cases.md` and
  the README Tests badge regenerated; `docs/testing.md:203`'s `test_fade` row names test mode.
- **Smoke row owed:** TSM-OR-10 (both clients), below.

### TS-2 (P3, APPROVED): pin the bar's test-session dismissal under the fade

- **Closes:** GT4 (`—` for the fade on case and smoke). Retail and Forever.
- **Evidence:** `/or bar hide`, *Toggle outfit bar* and the bar's close mark in test mode dismiss the bar
  for the session (`Bar.SetTestShown`, `modules/Bar.lua:214-219`) and reach the same `hideFrames`. The
  dismissal cases (`tests/test_preview.lua`) run in the instant mode; no smoke row dismisses with the fade on.
  It is the one test-mode hide the player starts while test mode stays on, so the marker must ride the
  fade-out and the bar must come back through a fade-in (`/or bar show`) with the strip.
- **Fix kind:** a characterization case and a smoke row.
- **Files:** `tests/test_fade.lua`.
- **Characterization test:** `fade: dismissing the bar in test mode fades it out under its strip, and
  bringing it back fades it in with the strip, test mode on throughout`. In live mode, test mode on and the
  fade-in stepped: `Bar.SetTestShown(false)`; assert `"out"`, the strip shown, the samples drawn,
  `NS.Preview.IsActive()`; step to the end: hidden. `Bar.SetTestShown(true)`; assert `"in"` and the strip
  shown; `bar.shown` never written. `-- red under: the dismissal taking a plain Hide, or the strip dropped before the bar is down`.
  Additive, as TS-1.
- **Smoke row owed:** TSM-OR-11 (both clients).

### TS-3 (P3, APPROVED): pin test mode's alone window going at once

- **Closes:** GT7 (`—` on case and smoke) and GT6's headless pin. Retail and Forever.
- **Evidence:** the window's fader is `secure = true` (`modules/Dock.lua`, `Dock.build`; call C4): it fades in
  and hides at once, because it holds the rows' SecureActionButtons. `tests/test_fade.lua:87`, `:102` pin
  that on the docked live window; nothing pins it for the window test mode alone puts on screen, which
  test mode's end hides through `Dock.Refresh`'s `NS.FadeHide(win)` (`:577`) without first swapping it to
  live outfits. FF-OR-12 names only the bar on the way out.
- **Fix kind:** a characterization case and a smoke row.
- **Files:** `tests/test_fade.lua` (through `dockScene`).
- **Characterization test:** `fade: test mode's alone window fades in with its strip and goes at once when
  test mode ends`. Sheet closed, live mode: `NS.Preview.Start()`; assert `FadeIsFading(win) == "in"`, the
  window's strip shown, the window at `NS.Dock.AloneSpot`. Step to the end; `NS.Preview.Stop()`; assert
  `FadeIsFading(win)` nil and `win:IsShown()` false at once.
  `-- red under: a window fader without secure (the alone window, its samples and its secure rows, lingering through a fade-out)`.
  Additive.
- **Smoke row owed:** TSM-OR-12 (both clients).

### TS-4 (P3, DEFERRED): the folded bar's test marker as the fold's own word

- **Would close:** the form question in `02_COVERAGE.md`'s standards check (*A minimized window keeps a
  marker, and from LibKa0s v1.134.0 the marker is the fold's own*). Retail and Forever.
- **Evidence:** the bar folds through `W.Fold` (`modules/Bar_Chrome.lua:139-140`) and folded keeps its
  docked strip under the band (GT10); it passes no `spec.marker`. The v2.133.0 bullet describes a folded
  window that hides its strips and shows the mode word in its title bar, drawn by the fold. The bar meets
  the MUST (a marker is kept, and no host-built folded word exists, which is what the bullet makes a
  finding), so this is not P1.
- **Fix kind:** standard (a code change of the marker's form): `spec.marker = { mode = …, strips = { bar.strip } }`
  on the bar's fold, `fold:RefreshMarker()` on `PREVIEW_CHANGED`, and the band's height while folded no
  longer counting the strip (`Bar.HeaderHeight`), with the 2026-12-14 TS-2 case (`tests/test_bar_fold.lua`)
  and TSM-OR-8/MIN-OR-6 re-pinned.
- **Why deferred, not approved:** it is not one of the approved fix kinds, and it reverses the fade/fold
  run's recorded call (`docs/revendor/2026-12-15-v1.134.0/03_DECISIONS.md` B2: "the strip stays the marker").
  It also changes signed-off smoke rows (TSM-OR-8, MIN-OR-6), which would owe a new sign-off. The owner
  chooses; carried with 2026-12-14's SF-2 (the standard's wording for a minimized HUD window).

### TS-5 (P2, DEFERRED, carried): an in-game simulator

`docs/test-sim/2026-12-14/03_FIX_LIST.md` TS-5, reason unchanged: a new feature reversing owner ruling H18,
not one of the approved fix kinds. The range after 2026-12-14 adds no event-driven feature it would play.

## Smoke rows owed (with the approved rows)

A new section in `docs/smoke-tests.md`, *45. Test and sim mode re-look (2026-12-16)*, after section 44,
continuing section 43's TSM-OR IDs, in section 43's four-column format, **Result blank**.

| # | Do | See |
|---|---|---|
| TSM-OR-10 (TS-1, both clients) | With the bar off (*Show outfit bar* unticked) and the fade on at 0.2 s, `/or test`; end test mode, and at once turn it on again | Test mode's bar fades in with the amber strip already under its band. Ending it, the bar fades out still showing the sample outfits and the strip; turned back on before it is gone, it fades back in from where it was, the strip never leaving. No Lua error |
| TSM-OR-11 (TS-2, both clients) | Test mode on, the fade on: `/or bar hide`, then `/or bar show` | The bar fades out with its strip and the samples, and test mode stays on (the window keeps its strip). It fades back in with the strip. After test mode ends, *Show outfit bar* is as it was |
| TSM-OR-12 (TS-3, both clients) | The sheet closed, the fade on: `/or test` (the window alone mid-screen), then end test mode | The window fades in with its strip under the title band. Ending test mode, the window vanishes at once, without a fade-out, while the bar (if it was off) fades out |

## Docs owed (with the approved rows)

- `docs/testing.md:203` (`test_fade`'s row names the three test-mode cases), the regenerated
  `docs/test-cases.md` and the README Tests badge (1796 -> 1799), per testing.
- `tests/test_fade.lua`'s header comment (the test-mode block).
- `docs/window-chrome.md`, *The fade*: no change (its table already says the bar's strip "goes with it" and
  the window "at once").
- `docs/ARCHITECTURE.md`'s Documentation map already registers `docs/test-sim/`.

## Trade-offs, and the calls made

| Trade-off | Call | Why |
|---|---|---|
| One data set against many states | No state word, no data change | The fade reads no sample field; every GT state is reached by the player's own toggles inside the one test mode |
| Overflow without noise | Not in scope | The range adds no list (CO-1 stays DEFERRED) |
| Determinism | Unchanged | Literal samples; the cases step the library's fade with `FadeStep`, as `test_fade` does |
| A scenario against a suite case | Cases plus smoke rows | No simulator; a fade is a show or hide, not an event worth a step |
| Per-client | All three rows on both clients | The fade has no client split |
| Test churn | Additive: three new cases in `test_fade`, no existing pin moves | |
| A fade-specific test-mode state word (considered, not taken) | None | A held "fading" state is not something a player places or judges; the transition is seen by toggling |

## Calls made (the open decisions)

1. **Which rows now.** TS-1 to TS-3 APPROVED (cases and smoke rows on FF-2, a feature in the release
   range). TS-4 DEFERRED (a code change of the marker's form reversing call B2). TS-5 and CO-1 to CO-5
   DEFERRED (carried).
2. **Where the cases live.** `tests/test_fade.lua`, beside the live fade cases and their `FadeMode("live")`
   set-up, rather than `tests/test_preview.lua`, whose cases stay in the instant mode.
3. **Scenario names and state words.** None.
4. **Smoke IDs.** TSM-OR-10 to TSM-OR-12 in a new section 45. FF-OR-12 (signed off) is left as it is: its
   steps and expectation are unchanged, so it keeps its sign-off.

## Side findings, reported and left alone

| ID | Finding | Evidence | Severity |
|---|---|---|---|
| SF-1 (carried, 2026-12-14 SF-1) | The bar's strip reads *Nothing is equipped or saved*, yet a fold or a drag made in test mode is saved to the profile | `modules/Bar_Chrome.lua` strip text; MIN-OR-6, R3T3 | Nit |
| SF-2 (carried, 2026-12-14 SF-2) | The standard's minimized-window marker bullet is written for a window whose fold hides the strip; it does not say whether a folded HUD window may keep a docked strip | preview-mode, *A minimized window keeps a marker*; TS-4 | Nit (a wording question for the standard, not filed) |
| SF-3 | `Bar.lua:552` re-saves the place on a grow-direction change when `bar:IsShown()`, the raw flag, which is still true through a hide fade-out; a grow change in that 0.2 s saves the place of a bar that is going away. Harmless (the place is the same) and guarded off in test mode (`testPlace()`) | `modules/Bar.lua:552` | Nit |

## Upstream items

None for LibKa0s. The fader, `FadeMode`/`FadeStep`, the strip and the fold behave as their API documents
say; the kit's instant fade mode is the documented default and `FadeMode("live")` reaches the ramp.

## Deferred carry-overs (older features; DEFERRED for the owner)

| ID | From | Call there | Now |
|---|---|---|---|
| CO-1 | 2026-12-09 TS-4: the window's overflow and scroll bar | Deferred | DEFERRED (needs a state word for more than 14 entries) |
| CO-2 | 2026-12-09 TS-5: the item sections in test mode | Deferred | DEFERRED |
| CO-3 | 2026-12-09 TS-8: a long outfit name | Deferred | DEFERRED |
| CO-4 | 2026-12-09 TS-9: the empty bar and window | Declined | DEFERRED, call unchanged |
| CO-5 | 2026-12-09 TS-10: a real outfit tooltip in test mode | Declined | DEFERRED, call unchanged |
| TS-5 | 2026-12-14 TS-5: an in-game simulator | Deferred | DEFERRED (above) |
