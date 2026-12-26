# Analysis — 20261226-113621

- **Addon:** OutfitterReborn 2.1.0 → 2.1.1 (release run, [`manifest.json`](manifest.json) `release` `2.1.1`; `addonVersion` reads 2.1.0 because the run gates the tree before the bump is written)
- **Verdict:** green
- **Commit:** `8b8c24d` (master)
- **Previous run:** `20261217-221938` (the 2.1.0 release run)

## Headline

The 2.1.1 release run is green on all four suites with no function above CCN 15 and every file sighted (`blindFiles` 0, `crashedFiles` 0), so the release gate passed. The headless suite also ran under the Forever kit profile (`KA0S_KIT_CLIENT=forever`, no bundle): 1820 passed, 56 skipped, 0 failed, 1876 total. The first gate run, at `5560e0d`, was refused on one function at CCN 16; REL `8b8c24d` cleared it. The perf suite now carries 27 frame-budget checks, all within.

## Suites

| Suite | Status | Result | Artifact | Moved since `20261217-221938` |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 217 files | [`lint.txt`](lint.txt) | 215 → 217 files, still 0/0 |
| tests | pass | 1793 passed, 83 skipped, 0 failed, 1876 total (Retail profile) | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | +32 passed, +2 skipped, +34 total (1761/81/1842 before) |
| tests (Forever profile) | pass | 1820 passed, 56 skipped, 0 failed, 1876 total | none: `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` writes no bundle, so this row comes from that run's console (same tree, `8b8c24d`) | +34 passed, 0 skipped, +34 total (1786/56/1842 before) |
| perf | pass | 13 scenarios, budgets 27/27 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | Same 13 scenarios; frame budgets new (0 → 27 checks, 0 over) |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | +988 NLOC, +152 functions, averages flat |

Every value below comes from [`manifest.json`](manifest.json) `suites.complexity`:

| Metric | Value |
|---|---|
| Total NLOC | 55115 |
| Functions | 6927 |
| Avg NLOC / function | 7.1 |
| Avg CCN | 2.3 |
| Max CCN | 15 |
| Avg tokens / function | 63.7 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 0 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Every suite is a clean pass. The run is sighted: `blindFiles` and `crashedFiles` are both 0, so every function was measured.

**tests (83 skips on Retail).** Every skip is a `Kit.skip` case carrying its reason in [`tests.txt`](tests.txt), folded into neither passed nor failed. As at 2.1.0 they are client-gated WoW Forever cases (the ammo slot, the sheet button and drawer, Spirit Regeneration, the Forever window key, the armed arrow's level, the Forever trade skills), which the Forever profile runs, plus the diagnostics-contract opt-out case this addon does not use. The two new skips are Forever cases added since 2.1.0 (FU-OR-TAB's side-tab icon cases).

### The refused first run

The first `--release 2.1.1` run on 2026-12-26 measured `5560e0d`. Lint, tests and perf passed, but complexity listed one function above CCN 15 (max CCN 16, 1 warning over 6925 functions):

- `LM.Build` in `modules/Window_ListModel.lua`, CCN 16 (grown by PL-R F3's cached build path)

The commit that cleared the gate:

- `8b8c24d` REL: complexity: split LM.Build (CCN 16) for the 2.1.1 gate (one category's outfit rows and one item section's rows moved into `outfitEntries` and `itemEntries`)

That run's bundle was not kept in this repo; this paragraph is its record.

## What moved

- **lint:** 0/0 over 217 files (215 before): `tests/test_window_render.lua` and `tests/test_window_titles.lua` are new.
- **tests:** 1842 → 1876 cases, 1761 → 1793 passed, 81 → 83 skipped, 0 failed. Since `2.1.0-release`: the PL-R perf-and-loads work (F1 to F7: row binding from the cached entries, list-model caches, the optimizer's 4 ms resume, one score cache for the stat build, the kept title list and broker order, the combat-gated login pass), IR-R's 0.08 icon crop, FU-OR-TAB's whole Forever side-tab icon, WT-OR's window titles, TS3-1's cached list across test mode and eight LibKa0s re-vendors (v1.137.0 to v1.142.0).
- **perf:** the same 13 scenarios ran. `notes/iter` did not move in any scenario. `bytes/iter` moved only in `zoneFlipsCaptureOff` and `zoneFlipsCaptureOn` (118017.0 / 118025.6 → 117934.4 / 117934.4). `ms/iter` rose in most scenarios against a run on a differently loaded machine; [`perf.txt`](perf.txt) says timings orient within a run, never across runs. New since 2.1.0, the frame budgets (performance-§13): 27 checks, 0 over. The closest to its budget is `optimizeResume` at 7.093 of 10 ms, holding steps 284/289 and children 28625/29197; `windowScroll` holds builds 0/0 and bagReads 0/0, and `brokerHover` statuses 0/0. Each check holds a deterministic count beside its ms, so none passes on ms alone.
- **complexity:** 54127 → 55115 NLOC and 6775 → 6927 functions; avg NLOC 7.1, avg CCN 2.3 and max CCN 15 unchanged; avg tokens 64.1 → 63.7; warnings, band, over-cap, blind and crashed counts all 0.
- **Forever profile:** 1842 → 1876 total, 1786 → 1820 passed, 56 → 56 skipped.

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
- **Asked:** 2026-12-26, by `/dev-copilot:bump-version` (the owner delegated the answer to the lead; recorded from the release table)
- **Files reviewed:** test-mode data: `defaults/PreviewOutfits.lua`, `modules/Preview.lua`, plus the placeholder-table heuristic matches `core/Bus.lua` (the `PREVIEW_CHANGED` message name) and `core/SkinSetup.lua` (the skin picker's preview); simulator: no addon file by name and none calling `LibKa0s-Sim-1.0`; suites: `tests/test_preview.lua`, `tests/test_preview_place.lua`, `tests/test_preview_samples.lua`. Dropped: `media/screenshots/showcase/social-preview.png`, a name match.
- **Commits since `2.1.0-release` touching them:** 0, against 18 that touched `core/`, `modules/` or `settings/`
- **Note:** refreshed by the 2026-12-26 re-look ([`docs/test-sim/2026-12-26/`](../../test-sim/2026-12-26/)): `48877ac` (TS3-1, the outfit window's cached list pinned across test mode, in `tests/test_window_render.lua`). The fix pinned the test-mode path in its suite rather than editing the discovered data files.

## Showcase

Showcase: captured at `1f475e6` (2026-12-12), 32 UI commits since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

1. The showcase predates 32 UI commits (the whole Forever side-tab icon, the 0.08 icon crop, the skinned window titles). Re-run `/dev-copilot:wow-screenshot-showcase`. New here.
