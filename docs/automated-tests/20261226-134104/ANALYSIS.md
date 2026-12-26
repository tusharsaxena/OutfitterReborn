# Analysis — 20261226-134104

- **Addon:** OutfitterReborn 2.1.1 → 2.2.0 (release run, [`manifest.json`](manifest.json) `release` `2.2.0`; `addonVersion` reads 2.1.1 because the run gates the tree before the re-version is written)
- **Verdict:** green
- **Commit:** `6a8c8d7` (master)
- **Previous run:** `20261226-113621` (the 2.1.1 release run, earlier today)

## Headline

The 2.2.0 release run is green on all four suites with no function above CCN 15 and every file sighted (`blindFiles` 0, `crashedFiles` 0), so the release gate passed. The headless suite also ran under the Forever kit profile (`KA0S_KIT_CLIENT=forever`, no bundle): 1820 passed, 56 skipped, 0 failed, 1876 total. The owner ruled on 2026-12-26 that every addon ships as 2.2.0, a minor increase over 2.1.0, so the 2.1.1 released this morning (never tagged) is re-versioned to 2.2.0 on this bundle. No addon code changed since the 2.1.1 run: the one commit between them is the 2.1.1 bump itself.

## Suites

| Suite | Status | Result | Artifact | Moved since `20261226-113621` |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 217 files | [`lint.txt`](lint.txt) | unchanged, 217 files, 0/0 |
| tests | pass | 1793 passed, 83 skipped, 0 failed, 1876 total (Retail profile) | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | unchanged |
| tests (Forever profile) | pass | 1820 passed, 56 skipped, 0 failed, 1876 total | none: `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` writes no bundle, so this row comes from that run's console (same tree, `6a8c8d7`) | unchanged |
| perf | pass | 13 scenarios, budgets 27/27 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | same 13 scenarios, same 27 checks, 0 over |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | identical figures |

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

**tests (83 skips on Retail).** Every skip is a `Kit.skip` case carrying its reason in [`tests.txt`](tests.txt), folded into neither passed nor failed. As at 2.1.1 they are client-gated WoW Forever cases (the ammo slot, the sheet button and drawer, Spirit Regeneration, the Forever window key, the armed arrow's level, the Forever trade skills, the side-tab icon), which the Forever profile runs, plus the diagnostics-contract opt-out case this addon does not use.

## What moved

- **lint:** nothing; 0/0 over 217 files.
- **tests:** nothing; 1876 cases, 1793 passed, 83 skipped, 0 failed.
- **perf:** the same 13 scenarios. `notes/iter` and `bytes/iter` did not move in any scenario. `ms/iter` moved both ways against a run on a differently loaded machine (for example `zoneFlipsCaptureOn` 1.67114 → 2.16668); [`perf.txt`](perf.txt) says timings orient within a run, never across runs, and no code changed. Frame budgets 27/27 within: `optimizeResume` 7.093 → 5.800 of 10 ms with steps 284/289 and children 28625/29197 held, `windowScroll` builds 0/0 and bagReads 0/0, `brokerHover` statuses 0/0.
- **complexity:** identical to the 2.1.1 run (55115 NLOC, 6927 functions, max CCN 15, 0 warnings, band, over-cap, blind and crashed counts all 0).
- **Forever profile:** unchanged at 1820 passed, 56 skipped, 1876 total.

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

- **Answer:** Refreshed (carried from the 2.1.1 run; no file reviewed has changed since)
- **Asked:** 2026-12-26, by `/dev-copilot:bump-version` for 2.1.1 (the owner delegated the answer to the lead); carried to this 2.2.0 re-version run the same day
- **Files reviewed:** test-mode data: `defaults/PreviewOutfits.lua`, `modules/Preview.lua`, plus the placeholder-table heuristic matches `core/Bus.lua` (the `PREVIEW_CHANGED` message name) and `core/SkinSetup.lua` (the skin picker's preview); simulator: no addon file by name and none calling `LibKa0s-Sim-1.0`; suites: `tests/test_preview.lua`, `tests/test_preview_place.lua`, `tests/test_preview_samples.lua`.
- **Commits since `2.1.0-release` touching them:** 0 (unchanged; none since the 2.1.1 run)
- **Note:** refreshed by the 2026-12-26 re-look ([`docs/test-sim/2026-12-26/`](../../test-sim/2026-12-26/)): `48877ac` (TS3-1, the outfit window's cached list pinned across test mode, in `tests/test_window_render.lua`).

## Showcase

Showcase: captured at `1f475e6` (2026-12-12), 32 UI commits since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

1. The showcase predates 32 UI commits (the whole Forever side-tab icon, the 0.08 icon crop, the skinned window titles). Re-run `/dev-copilot:wow-screenshot-showcase`. Carried from the 2.1.1 run.
