# Test and sim mode re-look, 2026-12-16: coverage and the standards check

Rows from `01_INVENTORY.md` 1.1 (G and GT). The 2026-12-14 focus rows (A, K, P, R, B) keep that bundle's
matrix, with its TS-1 to TS-3 landed (`c0f1a5a`, `d5fb697`, `b3366ea`) and their smoke rows signed off
(TSM-OR-6 to TSM-OR-9, owner-marked 2026-12-16); they are not repeated here.

Marks as the command defines them: `T` test mode draws it, `S` a scenario step (none: no simulator), `P`
a one-shot preview, `K:<file>` only a headless case, `M:<ID>` a smoke row, `—` not covered, `n/a` cannot
apply. Every cell holds on **Retail and WoW Forever alike** (the fade has no client split, `01_INVENTORY.md`
1.4), so one column stands for both and the totals are per client.

## The fade, live (G)

| Row | Test mode | Suites | Smoke |
|---|---|---|---|
| G1 the Window tab | n/a (a settings page, not a display; test mode draws no panel) | `K:test_fade` (4 cases) | `M:FF-OR-1`, `-9`, `-10`, `-11` |
| G2 the bar's fade-in and resting alpha | `T` (GT1) | `K:test_fade` (live bar) | `M:FF-OR-2`, `-4` |
| G3 the bar's fade-out and reversal | `T` (GT2-GT4) | `K:test_fade` (live bar) | `M:FF-OR-2`, `-3` |
| G4 the window: in, hide at once | `T` (GT6, GT7) | `K:test_fade` (live window) | `M:FF-OR-5` |
| G5 the dialogs | n/a (GT12: no dialog opens in test mode) | `K:test_fade` (4 cases) | `M:FF-OR-6`, `-7` |
| G6 the library's windows | n/a (library-owned, not a test-mode surface) | library suites | `M:FF-OR-8` |

## The fade under test mode (GT)

| Row | Test mode draws it | Pinned by a case | Smoke | Cell |
|---|---|---|---|---|
| GT1 test mode on a hidden bar: fades in with the strip | `T` | — (`test_preview` asserts the end state in instant mode) | `M:FF-OR-12` | covered `T`+`M`; unpinned headless |
| GT2 test mode ended, bar hidden live: fades out with the samples **and the strip** until down | `T` | **—** | `M:FF-OR-12` | covered `T`+`M`; **the marker-through-fade rule is unpinned headless** |
| GT3 test mode re-started during GT2's fade-out | `T` | **—** | **—** | **gap (no case, no smoke row)** |
| GT4 `/or bar hide` in test mode with the fade on | `T` | — (`test_preview` dismissal, instant) | **—** | **gap for the fade (no live-mode case, no smoke row)** |
| GT5 test mode ended, bar shown live: strip drops, no fade | `T` | `K:test_preview` (instant; the end state is the whole story, no fade runs) | `M:RT1` (the samples), live rows | covered |
| GT6 the alone window fades in with its strip | `T` | — (`test_fade`'s window cases are live) | `M:FF-OR-12` | covered `T`+`M`; unpinned headless |
| GT7 test mode ended: the alone window goes **at once** | `T` | **—** | **—** (FF-OR-12 names the bar only) | **gap** |
| GT8 the docked window across test mode | `T` | `K:test_preview` | `M:R3T1`, `M:R3T2` | covered (no fade runs) |
| GT9 test mode ended by combat | n/a (the fade's middle runs in combat, where test mode no longer draws) | `K:test_preview` (combat end, instant) | `M:FF-OR-12` does not enter combat | `K`; nothing secret, no plain-number gap |
| GT10 the folded bar in test mode | `T` | `K:test_bar_fold` (2026-12-14 TS-2, instant) | `M:TSM-OR-8`, `MIN-OR-6` | covered |
| GT11 the fade off or 0 s in test mode | `T` (the player can flip the setting with test mode on) | `K:test_fade` (live bar, same path) | `M:FF-OR-9`, `-10` | covered |
| GT12 dialogs in test mode | n/a | — | — | n/a |

### Totals, per client (Retail = WoW Forever)

| | Rows | `T` pinned by a case or smoke row | `T` with smoke only (no case) | `—` gap | `K` only | `n/a` |
|---|---|---|---|---|---|---|
| G | 6 | 3 (G2-G4) | 0 | 0 | 0 | 3 (G1, G5, G6: test mode draws none of them; each has `K` and `M`) |
| GT | 12 | 4 (GT5, GT8, GT10, GT11) | 3 (GT1, GT2, GT6: `M:FF-OR-12` only; the marker held through the fade-out unpinned headless) | 3 (GT3, GT4, GT7) | 1 (GT9) | 1 (GT12) |

### Event-driven features with no scenario step

None new in the range after 2026-12-14. The fade is not event-driven in the player's sense: it runs on a
show or hide the player (or test mode, combat or a visibility rule) starts, and test mode itself drives
every show and hide it causes. The 2026-12-14 list (ammo swap, the trigger migration's line, the D10 ranks,
the window key) stands with its reasons, named in `docs/scope.md:58-62` (2026-12-14 TS-4); the simulator
that would play them stays DEFERRED (2026-12-14 TS-5).

## The standards check (v2.134.0)

| Rule | Where it bites | Verdict |
|---|---|---|
| preview-mode, *A display fades in and out* (MUST from the re-vendor of LibKa0s v1.134.0) | Every show and hide of the bar goes through `NS.FadeShow`/`NS.FadeHide`, test mode's included (GT1-GT4); the window through its secure fader (GT6, GT7); a toggle reads the logical state (`Dock.IsShown` -> `NS.FadeShown`; the bar's `/or bar toggle` reads `Bar.PlayerWants`, a setting or the session's dismissal, never the frame); the bar fades as one unit, its buttons never fade per tick (`docs/window-chrome.md`, call C8). The window's hide at once is standalone-windows' *Fading in and out* allowance for a frame with secure children | **Compliant.** Two plain hides remain on the window, the combat suspend and the stand-down (`modules/Dock.lua:772-775`, `:862-866`), recorded in `docs/window-chrome.md` as decided: the fader refuses a secure frame in lockdown |
| preview-mode, *A test mode MUST say so on the display*, every layout in which placeholder data is visible (anti-pattern #97) | GT2/GT4: the samples stay drawn through the bar's fade-out, so the strip must too. `hideFrames` hides it only once the bar is down (`modules/Bar.lua:396-401`) | **Compliant**, but **pinned only by smoke** (FF-OR-12). A regression back to the pre-FF-2 `if bar.strip then bar.strip:Hide() end` would leave the seven samples fading out under no marker with every suite green: TS-1 |
| preview-mode, *Where the strip sits* (anti-pattern #118) | Unchanged: the library's docking, under the bar's band and the window's title band | Compliant |
| preview-mode, *A minimized window keeps a marker, and from LibKa0s v1.134.0 the marker is the fold's own* | The outfit bar folds through `W.Fold` (`modules/Bar_Chrome.lua:139-140`, `resize = false`) and is a window in the standard's sense (a header band). Folded, it **keeps its docked strip** under the band (GT10, `Bar.HeaderHeight(true)`), passes no `spec.marker`, and draws **no hand-built folded word** (`Bar.SetTitle`'s *Outfits (test mode)* only when no strip can be drawn, the library absent, where there is no `W.Fold` either) | **Compliant with the MUST** (a marker is kept; no host-built word, which is what the bullet makes a finding). The **form** differs from the one the bullet describes (the strip hidden and the fold's word in the title bar). The fade/fold run decided this (`docs/revendor/2026-12-15-v1.134.0/03_DECISIONS.md` B2; 2026-12-14 SF-2). Recorded as TS-4, DEFERRED for the owner |
| preview-mode, test mode's lifetime | Session-only; ended by combat (GT9), its switch, *Reset all*; refused in combat; not ended by re-locking | Compliant (unchanged) |
| preview-mode, *Sample characters* | No named person | Compliant (unchanged) |
| preview-mode, *MUST NOT hand an invented game-content id to the client* | The fade adds no id; the samples' ids are 2026-12-14's | Compliant |
| preview-mode, *Kept current at every release*: Coverage | The release changes how the bar and window show and hide under test mode (FF-2) | Covered by `T`; GT3, GT4 and GT7 have no smoke row and GT2/GT3/GT4/GT7 no case (TS-1, TS-2, TS-3) |
| preview-mode, *Kept current*: Currency | No game content added | Compliant |
| preview-mode, *Kept current*: Fidelity | No sample field the fade reads or stopped reading; no removed option; no simulator | Compliant |
| options-ui, Master controls *Test mode* row; launcher's *Test mode* entry; skinning-§10 picker | One handler, unchanged; the picker now fades in (library) | Compliant |
| slash-commands | `/or test` unchanged; no state word | Compliant |
| savedvariables | The fade writes nothing; `general.fade*` are profile rows written only by the Window tab | Compliant |
| localization | No new label in the range's test-mode path | Compliant |
| testing, *a test that cannot fail* | `tests/test_preview.lua`'s start/end cases run in the kit's instant fade mode, so they cannot see a strip dropped mid-fade | The gap TS-1 closes |
| automated-tests-§5 / documentation | `docs/test-sim/` registered in `docs/ARCHITECTURE.md`'s Documentation map as a directory | Compliant |
