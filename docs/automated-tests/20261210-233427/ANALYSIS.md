# Analysis — 20261210-233427

- **Addon:** OutfitterReborn 2.0.0 (release run; the manifest's `addonVersion` reads 1.1.0 because the runner read the TOC before the bump edited it)
- **Verdict:** green
- **Commit:** 0841475 (feat/2026-12-10-release-2.0.0)
- **Previous run:** 20261209-200650

## Headline

The 2.0.0 release run is green on all four suites with no function above CCN 15 and every file sighted (`blindFiles` 0, `crashedFiles` 0), so the release gate passed. The headless suite also ran under the Forever kit profile (`KA0S_KIT_CLIENT=forever`, no bundle): 1676 passed, 54 skipped, 0 failed, 1730 total. Since the previous run the suite grew by five cases and the tree by 160 NLOC and 19 functions with no average moving; nothing is owed.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261209-200650 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 210 files | [`lint.txt`](lint.txt) | No change |
| tests | pass | 1678 passed, 52 skipped, 0 failed, 1730 total (Retail profile); Forever profile 1676 passed, 54 skipped, 0 failed, 1730 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | +5 passed, +5 total (1673/52/1725 before) |
| perf | pass | 13 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | Same 13 scenarios; see What moved |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | +160 NLOC, +19 functions, averages unchanged |

| Metric | Value |
|---|---|
| Total NLOC | 51957 |
| Functions | 6507 |
| Avg NLOC / function | 7.1 |
| Avg CCN | 2.3 |
| Max CCN | 15 |
| Avg tokens / function | 63.8 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 0 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Every suite is a clean pass. The skipped cases are `Kit.skip` cases carrying their reasons in [`tests.txt`](tests.txt); they are folded into neither passed nor failed. The Forever profile's two extra skips are client-gated cases.

## What moved

- **lint:** 0/0 over 210 files, as before.
- **tests:** 1673 → 1678 passed, 1725 → 1730 total, skips unchanged at 52. The 19 commits in the window carry the perf-findings remediation (PF-OR-01..04: the States poll bucket, the `equipExecute` parent, the Forever ammo shot's one-bag sync), the LibKa0s v1.130.1 and v1.131.0 re-vendors and the Interface 120107 bump.
- **perf:** the same 13 scenarios ran. `bytes/iter` did not move in any scenario. `dockIdleCaptureOn` now records 2.00 notes per iteration (1.00 before): the 0.5 s States poll is bracketed as its own `statePoll` bucket since PF-OR-01, the intended change. Every `ms/iter` figure is higher than the previous run (for example `equipPlanCaptureOff` 0.93659 → 1.18256, `gaGenerationCaptureOff` 4.88422 → 7.26139); this run queued behind eight other bounded runs on a loaded machine, and `perf.txt` says timings orient within a run, never across runs. No scenario changed shape.
- **complexity:** 51797 → 51957 NLOC and 6488 → 6507 functions; avg NLOC 7.1, avg CCN 2.3, avg tokens 63.8 and max CCN 15 unchanged; warnings, band, over-cap, blind and crashed counts all still 0.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|

None.

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-10, by `/dev-copilot:bump-version` (owner answer given in conversation)
- **Files reviewed:** test-mode data: `defaults/PreviewOutfits.lua`, `modules/Preview.lua`, plus the two placeholder-table heuristic matches `core/Bus.lua` (the `PREVIEW_CHANGED` message name) and `core/SkinSetup.lua` (`PICKER_PREVIEW`, the skin picker's preview); simulator: no addon file by name, `LibKa0s-Sim-1.0` used by `tests/test_trigger_dialog.lua`, `tests/test_triggers.lua` and `tests/test_triggers_general.lua`; suites: `tests/test_preview.lua`, `tests/test_preview_place.lua`, `tests/test_preview_samples.lua`
- **Commits since the previous release touching them:** 51 since `1.0.0-release` (against 246 that touched `core/`, `modules/` or `settings/`)
- **Note:** refreshed by the 2026-12-09 test and sim mode re-look (`docs/test-sim/2026-12-09/`). Its fix commits on the discovered files are `b59cb07` (TS-1, the outfit bar draws a sample's worn highlight) and `266f9f0` (TS-2, TS-3, TS-6 and TS-7: two new samples, the dimmed and banked marks, a colored glyph and the Forever spec icon pin). TS-4, TS-5 and TS-8 were deferred and TS-9 and TS-10 declined there, with reasons in `docs/test-sim/2026-12-09/04_PLAN.md`.

## Actions

None.
