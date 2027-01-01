# Analysis — 20270101-034127

- **Addon:** OutfitterReborn 2.2.0 → 2.3.0 (release run, [`manifest.json`](manifest.json) `release` `2.3.0`; `addonVersion` reads 2.2.0 because the run comes before the bump)
- **Verdict:** green
- **Commit:** `e968554` (feat/2026-12-30-pre-release)
- **Previous run:** `20261226-134104` (the 2.2.0 release run)

## Headline

The release gate for 2.3.0 passed. All four suites are green, no function is above CCN 15, and `lizard` saw every file. The headless suite is also green under the Forever kit profile, with 1881 passed and 0 failed. Since 2.2.0 the suite grew by 61 cases and the frame budgets by four checks; nothing here needs a fix.

## Release gate

| Gate | Result | Detail |
|---|---|---|
| Lint | PASS | 0 warnings / 0 errors in 218 files |
| Tests | PASS | 0 failed of 1937 |
| Perf | PASS | 13 scenarios, budgets 31/31 |
| Complexity | PASS | ran; lizard 1.24.0 |
| CCN <= 15 | PASS | 0 functions over 15, max CCN 15 |
| Sighted | PASS | blindFiles 0, crashedFiles 0 |
| Forever tests | PASS | 0 failed of 1937 (second run, console only) |

## Suites

| Suite | Status | Result | Artifact | Moved since `20261226-134104` |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 218 files | [`lint.txt`](lint.txt) | one more file, still 0/0 |
| tests | pass | 1853 passed, 84 skipped, 0 failed, 1937 total (Retail profile) | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | +60 passed, +1 skipped, +61 total |
| tests (Forever profile) | pass | 1881 passed, 56 skipped, 0 failed, 1937 total | none: `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua --jobs 4` writes no bundle, so this row comes from that run's console (same commit) | +61 passed, skips unchanged, +61 total |
| perf | pass | 13 scenarios, budgets 31/31 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | same 13 scenarios, four more budget checks, 0 over |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | larger, no denser |

Every value below comes from [`manifest.json`](manifest.json) `suites.complexity`:

| Metric | Value |
|---|---|
| Total NLOC | 56684 |
| Functions | 7094 |
| Avg NLOC / function | 7.1 |
| Avg CCN | 2.3 |
| Max CCN | 15 |
| Avg tokens / function | 64.3 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 0 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

**tests, the 84 skips on Retail.** Each is a `Kit.skip` case with its reason in [`tests.txt`](tests.txt), counted neither as passed nor as failed. The one new skip is the debug line for an ammo slot with nothing to list. Retail has no ammo slot, and the case runs under the Forever profile.

**perf, what it does not cover.** The bundle's perf suite ran under the Retail profile, so WoW Forever's two ammo picker checks (`ammoPickerFirstOpen`, `ammoPickerReopen`) were not measured here. The headless mocks also understate what a frame costs in the client, so the figures to rely on are the counts of widgets, frames, rows and API calls, not the milliseconds.

## What moved

- **lint:** 217 → 218 files, 0/0 both times.
- **tests:** 1876 → 1937 cases. The new `test_debug_coverage.lua` brings 37. The other 24 are in `test_preview_place`, `test_preview_samples`, `test_window_settings`, `test_fade`, `test_diagnostics`, `test_settings`, `test_loadorder`, `test_slash`, `test_window_render` and the kit's `test_lizard_sighted`.
- **perf scenarios:** `notes/iter` did not move, and `bytes/iter` moved only in the two `gaGeneration` scenarios (468136.3 → 468132.3). Every `ms/iter` is lower than last time. [`perf.txt`](perf.txt) warns against comparing timings across machines, and the 2.2.0 run was under a different load, so this is not a speedup claim.
- **perf budgets:** 27 → 31 checks. New are `testModeFull`, `testModeSwap`, `progressDialogFirstOpen` and `progressDialogReopen` (`99fc618`). The largest first open is `barFirstShow` at 11.914 of 100 ms, the largest single frame `reportMissing` at 5.406 of 32 ms, and `optimizeResume` takes 4.505 of 10 ms.
- **perf ceilings:** three report checks changed theirs, each explained in the history comment of `tests/perf.lua`. `reportDiagnostics` now writes 97 lines instead of 118 and uses 443751 bytes against a new ceiling of 448400 (was 436700). `reportList` prints 91 chat lines instead of 88, against ceilings of 91 lines (was 89) and 51500 bytes (was 50100), because of the new settings. `reportZone` kept its 5983 bytes under a ceiling raised from 6000 to 6300.
- **complexity:** NLOC 55115 → 56684 and functions 6927 → 7094. The averages held at 7.1 NLOC and CCN 2.3; average tokens went from 63.7 to 64.3. The addon and its suites grew without getting denser.
- **Forever profile:** 1820 → 1881 passed, 56 skipped both times.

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

- **Answer:** Deferred
- **Asked:** 2027-01-01, by `/dev-copilot:wow-pre-release`. Taken from [`docs/test-sim/2026-12-31-3/`](../../test-sim/2026-12-31-3/), the fourth look made for this release, which still holds on this commit.
- **Files reviewed:** test-mode data `modules/Preview.lua` and `defaults/PreviewOutfits.lua`; no simulator (owner ruling H18); suites `tests/test_preview.lua`, `tests/test_preview_place.lua`, `tests/test_preview_samples.lua`, the test-mode blocks of `tests/test_fade.lua`, `tests/test_bar_fold.lua`, `tests/test_dock_forever.lua`, `tests/test_outfit_menu.lua`, `tests/test_list_model.lua` and `tests/test_window_render.lua`, and the test-mode checks of `tests/perf.lua`.
- **Commits since `2.2.0-release` touching them:** 11
- **Note:** the last look found nothing new and no P1. Two P2 rows stay for later, both ruled `leave` by the owner on 2026-12-31:
  - `SIM:2026-12-14:TS-5`, an in-game simulator: a new feature that would reverse owner ruling H18.
  - `SIM:2026-12-09:TS-5`, the item sections in test mode: a real item row arms a secure button with a real bag slot, so a sample would need a second row renderer that the live list does not use.

  Two P3 rows stay as well, on the same ruling: `SIM:2026-12-16:TS-4` (the folded bar's test marker as the fold's own word) and `SIM:2026-12-09:TS-10` (a real outfit's tooltip in test mode). The sample data itself was brought up to date for this release: `aef0021` added the full and the empty state, `17011e4` pinned the window's scale and opacity in test mode, and `9ea478d` keeps the bar beside a rescaled window.

## Actions

None.
