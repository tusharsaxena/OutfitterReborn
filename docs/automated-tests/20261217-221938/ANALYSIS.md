# Analysis — 20261217-221938

- **Addon:** OutfitterReborn 2.0.0 → 2.1.0 (release run, [`manifest.json`](manifest.json) `release` `2.1.0`; `addonVersion` reads 2.0.0 because the run gates the tree before the bump is written)
- **Verdict:** green
- **Commit:** `1c74761` (feat/2026-12-17-release-2.1.0)
- **Previous run:** `20261210-233427` (the 2.0.0 release run)

## Headline

The 2.1.0 release run is green on all four suites with no function above CCN 15 and every file sighted (`blindFiles` 0, `crashedFiles` 0), so the release gate passed. The headless suite also ran under the Forever kit profile (`KA0S_KIT_CLIENT=forever`, no bundle): 1786 passed, 56 skipped, 0 failed, 1842 total. Since the 2.0.0 release run the suite grew by 112 cases and the tree by 2170 NLOC and 268 functions with no average moving except tokens per function (63.8 → 64.1); nothing is owed.

## Suites

| Suite | Status | Result | Artifact | Moved since `20261210-233427` |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 215 files | [`lint.txt`](lint.txt) | 210 → 215 files, still 0/0 |
| tests | pass | 1761 passed, 81 skipped, 0 failed, 1842 total (Retail profile) | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | +83 passed, +29 skipped, +112 total (1678/52/1730 before) |
| tests (Forever profile) | pass | 1786 passed, 56 skipped, 0 failed, 1842 total | none: `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` writes no bundle, so this row comes from that run's console | +110 passed, +2 skipped, +112 total (1676/54/1730 before) |
| perf | pass | 13 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | Same 13 scenarios; see What moved |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | +2170 NLOC, +268 functions, averages flat |

Every value below comes from [`manifest.json`](manifest.json) `suites.complexity`:

| Metric | Value |
|---|---|
| Total NLOC | 54127 |
| Functions | 6775 |
| Avg NLOC / function | 7.1 |
| Avg CCN | 2.3 |
| Max CCN | 15 |
| Avg tokens / function | 64.1 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 0 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Every suite is a clean pass. The run is sighted: `blindFiles` and `crashedFiles` are both 0, so every function was measured. The functions at the limit, CCN 15, include `QS.ArrangeFlyout` (`modules/QuickSlots.lua`:202–220), `foreverStripInset` (`modules/Sheet.lua`:358–375) and `hostAnswer` (`core/WidgetsSetup.lua`:364–380) ([`complexity.txt`](complexity.txt)).

**tests (81 skips on Retail).** Every skip is a `Kit.skip` case carrying its reason in [`tests.txt`](tests.txt), folded into neither passed nor failed. All but one are client-gated: 38 pin WoW Forever's ammo slot (OR-1, "Retail has none"), 21 the Forever sheet button, 9 the Forever drawer, and the rest Spirit Regeneration (Forever only since OR-3), the Forever window key and the armed arrow's Forever level. The one that is not is the diagnostics-contract opt-out case, which does not apply because this addon keeps the default. The 29 new skips are the Forever cases added since 2.0.0, which the Forever profile runs.

## What moved

- **lint:** 0/0, now over 215 files (210 before): the five files added since 2.0.0 are `modules/QuickSlots_Click.lua`, `tests/test_ammo_outfits.lua`, `tests/test_bar_fold.lua`, `tests/test_fade.lua` and `tests/test_quickslots_click.lua`.
- **tests:** 1730 → 1842 cases, 1678 → 1761 passed, 52 → 81 skipped, 0 failed. The 45 commits (36 without merges) since `2.0.0-release` carry the Forever ammo outfits (OR-1), the Forever window key (OR-2), the per-client trigger audit and its migration (OR-3, OR-3b), the every-rank spell matching on Forever (OR-D10), the outfit bar's fold (MIN-OR), the fade (FF-2), the slot click through the armed arrow (OR-CF), two test/sim passes (TS, TS2) and four LibKa0s re-vendors (v1.132.0 to v1.135.0).
- **perf:** the same 13 scenarios ran. `notes/iter` did not move in any scenario. `bytes/iter` moved only in `gaGenerationCaptureOff` and `gaGenerationCaptureOn` (468126.7 → 468136.3, +9.6 bytes per iteration). Every `ms/iter` figure is lower than the previous run (for example `gaGenerationCaptureOff` 7.26139 → 5.37479); the previous run queued on a loaded machine, and [`perf.txt`](perf.txt) says timings orient within a run, never across runs. No scenario changed shape.
- **complexity:** 51957 → 54127 NLOC and 6507 → 6775 functions; avg NLOC 7.1, avg CCN 2.3 and max CCN 15 unchanged; avg tokens 63.8 → 64.1; warnings, band, over-cap, blind and crashed counts all still 0.
- **Forever profile:** 1730 → 1842 total, 1676 → 1786 passed, 54 → 56 skipped.

**The first gate run.** The collection's first release-gate run on 2026-12-17 was refused in 15 of 21 addons. This addon's own first run (`20261217-214749`, same commit `1c74761`) was green on every gate, with no CCN warning and no perf finding; its record is in Ka0sAddonsCommonTasks `docs/2026-12-17-RELEASE_2_1_0/inputs/gate-run-1-refused/OutfitterReborn/`. No REL-FIX commit was needed here. This bundle is the release run taken with the rest of the collection afterwards.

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
- **Asked:** 2026-12-17, by `/dev-copilot:bump-version` (owner answer given in conversation, for all 21 addons)
- **Files reviewed:** test-mode data: `defaults/PreviewOutfits.lua`, `modules/Preview.lua`, plus the two placeholder-table heuristic matches `core/Bus.lua` (the `PREVIEW_CHANGED` message name) and `core/SkinSetup.lua` (`PICKER_PREVIEW`, the skin picker's preview); simulator: no addon file by name, `LibKa0s-Sim-1.0` used by `tests/test_trigger_dialog.lua`, `tests/test_triggers.lua` and `tests/test_triggers_general.lua`; suites: `tests/test_preview.lua`, `tests/test_preview_place.lua`, `tests/test_preview_samples.lua`. Dropped: `media/screenshots/showcase/social-preview.png`, a name match on the showcase's social card.
- **Commits since `2.0.0-release` touching them:** 3 (`efe4a6b`, `2209d43`, `c0f1a5a`), against 13 that touched `core/`, `modules/` or `settings/`
- **Note:** refreshed by the 2026-12-16 pre-release test/sim pass, [`docs/test-sim/2026-12-16/`](../../test-sim/2026-12-16/): `2b18838` (TS2-0, the re-look), `157c19c` (TS2-1, test mode's bar strip through the fade-out and a restart), `cdc629b` (TS2-2, the bar's test-session dismissal under the fade) and `9fb8648` (TS2-3, test mode's alone window going at once). The TS2 fixes pinned the test-mode path in its suites rather than editing the discovered data files. Before it, the 2026-12-14 pass ([`docs/test-sim/2026-12-14/`](../../test-sim/2026-12-14/)) covered the 2026-12-13 batch features (TS-0 to TS-4).

## Showcase

Showcase: captured at `1f475e6` (2026-12-12), 13 UI commits since. Re-run `/dev-copilot:wow-screenshot-showcase` to refresh the screenshots.

## Actions

None.
