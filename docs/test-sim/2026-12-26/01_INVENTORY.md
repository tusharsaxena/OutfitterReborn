# Test and sim mode re-look, 2026-12-26: the inventory

Phase 1 of `/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.37.0), read-only on addon code, run on
branch `feat/2026-12-26-release` at `c792d29`. The owner's request (2026-12-26): *"regenerate test/sim
mode data for all addons in the roster"*, ahead of a release of every addon.

**What changed since the last re-look.** The last deep re-look is `docs/test-sim/2026-12-16/` (TS2,
executed 2026-12-17: TS-1 to TS-3 done, TS-4 and TS-5 deferred, CO-1 to CO-5 carried). Since `2.1.0`
(`12527fd`), `git log` on `core/ modules/ settings/ locales/ defaults/`:

| Batch | Commits | Player-visible change | Reaches test mode? |
|---|---|---|---|
| Window titles | `63afd3b` WT-OR | Window titles read "Outfitter Reborn" | Only the no-library title fallback (`tests/test_preview.lua:744`), which keeps its mode word |
| Perf, loads and windows | `2201bad` … `9939475` PL-R | **F1-F3: the outfit window renders from cached entries** (`modules/Window_ListModel.lua:104-157` the sort, section and status caches; `modules/Window.lua:62` `INVALIDATES`, `:92` `Win.Render` building with `cached = true`); F4-F5 the optimizer; F6 a kept title list (`modules/PlayerState.lua`, read by the outfit menu's Title submenu); F7 the broker's hover reads the window's kept order; LOGIN combat-gated; timing marks | **Yes**: every test-mode start and stop now goes through the cached build (`PREVIEW_CHANGED` marks the list dirty, `LM.Build(..., true)`); the sample menu's Title submenu reads the kept list |
| IR run | `75dc254` … `2465dfe` IR-R | Icon art cropped 0.08 through the library: on the bar only game art, a glyph whole (`modules/Bar_Buttons.lua:310` `Bar.SetButton`, `drawnIcon`); the broker's art crop | **Yes**: the samples include fileID art (Test Outfits 1, 2, 4, 6) and a colored glyph (Test Outfit 7) |
| IR follow-ups | `0cf4897` FU-OR-TAB | WoW Forever's side tab draws its outfit icon whole (`DEV-SIDE-TAB-ICON-WHOLE`) | No (the sheet tab shows the worn outfit's icon; test mode does not draw on it) |
| Re-vendors and doc runs | v1.137.0 … v1.142.0, std v2.136.0 … v2.140.1, SD-FIN-10, README | No change to test-mode code | |

`defaults/PreviewOutfits.lua` and `modules/Preview*.lua` have not changed since 2026-12-17. So the
sample set, the marker and the strip are as the 2026-12-16 inventory left them; this bundle re-looks at
the changes above and re-checks the whole addon against standard v2.142.0. The unmoved rows are the
2026-12-09, 2026-12-14 and 2026-12-16 inventories.

## Inputs read

| Input | What was read |
|---|---|
| The standard | `standards/STANDARDS.md` **v2.142.0 (2026-12-26)**, from the sibling `../WowAddonStandards`, clean, HEAD `10ff37b` equal to `git ls-remote origin master`. `preview-mode` read whole; neighbors consulted for the rows they bind |
| The Sim document | Not used: the addon ships no simulator (owner ruling H18; 2026-12-14 TS-5 deferred) |
| Deviations | `docs/ARCHITECTURE.md` → `## Documented deviations`: `DEV-SIDE-TAB-ICON-WHOLE` (new, the Forever tab; no test-mode surface); none covers the cached list or the markers |
| Last re-looks | `docs/test-sim/2026-12-16/`, `2026-12-14/`, `2026-12-09/` |
| Clients | `roster_clients.py OutfitterReborn` → **`retail+forever`** |

## 1.1 What the addon draws (the rows this re-look adds)

### The cached outfit list (PL-R F1-F3)

| Row | State | Source |
|---|---|---|
| L1 | Test mode's start swaps the window's list for the seven samples through the cached build; its stop brings back the real list | `PREVIEW_CHANGED` in `DIRTY_ON` (`modules/Window.lua:61`), not in `INVALIDATES`; `LM.Build` → `sampleEntries` (`Window_ListModel.lua:189`, `:207`) |
| L2 | **A change that arrives while test mode shows the samples** (an inventory change, an equipment-manager sync, a trigger rebind) drops its cache at once and shows in the real list when test mode ends | `Win.Install`'s handlers call `LM.Invalidate(kind)` on every message whatever the mode (`Window.lua:384-388`) |
| L3 | A scroll step, a select, a stack change or a skin look rebinds rows without a rebuild; test mode clears the selection | `Win.MarkRebind`; `tests/test_preview.lua:772` |

### The icon crop on the samples (IR-R)

| Row | State | Source |
|---|---|---|
| I1 | Test Outfits 1, 2, 4 and 6 (fileID art) cropped 0.08 on the bar; Test Outfit 7's glyph drawn whole in its color; a pooled button switching between them resets its coords | `Bar.SetButton` `Bar_Buttons.lua:310-319` (`NS.SetIcon`, `drawnIcon`) |
| I2 | The window's rows: art in `outfitArt`, a glyph in `outfitIcon` | `modules/Window_Rows.lua` |

### The sample's menu (PL-R F6)

| Row | State | Source |
|---|---|---|
| M1 | A sample's gear opens the browse-only menu; its Title submenu reads the kept title list | `modules/OutfitMenu.lua:335`, `PS.KnownTitles` |

### Event-driven features in the focus

L2 is the only one: a live event changing the real list while test mode shows the samples. There is no
simulator to play it; a case can.

## 1.2 The inventory of test and sim data

Discovery re-run; unchanged since 2026-12-16.

- **A. Test mode.** `NS.Preview` (`Start`, `Stop`, `Toggle`, `IsActive`), the Master-controls row, the
  launcher entry, the skin picker; ends on combat, *Reset all*, the stand-down; session-only. The data
  set: `defaults/PreviewOutfits.lua`, seven literal samples (deterministic), drawn on the bar and in the
  window (alone mid-screen with the sheet closed, docked with it open), with the amber strip on both.
- **B. The unlock preview.** None beyond the bar's own lock; test mode is the preview.
- **C. The simulator.** None (H18).
- **D. One-shot previews.** The skin picker enters test mode (skinning-§10). The showcase deck.
- **E. Sample people.** None: the samples are outfits (`Test Outfit N`, localized labels), and test mode
  never draws the player's name or realm (`tests/test_preview.lua:939`).
- **F. Suites.** `tests/test_preview.lua` (33 cases), `test_preview_place.lua`, `test_preview_samples.lua`,
  `test_fade.lua` (the TS2 test-mode block), `tests/perf.lua`'s `testModeStart` and `testModeStop`
  transitions (PL-R). The PL-R list cases (`tests/test_window_render.lua`, 9 cases) run on live outfits
  only; `tests/test_preview.lua:173` checks the real list after test mode through the **uncached**
  `LM.Build({}, {})`, not the window's cached path.
- **G. Smoke rows.** TSM-OR-1 to TSM-OR-12, FF-OR-12, **PL-OR-4** (`/or test` twice: the real list comes
  back as it was), **IR-OR-1** and **IR-OR-7** (art cropped, a glyph whole): owner reported pass
  2026-12-25 (`1424b30`).
- **H. Docs.** `docs/scope.md`, `docs/slash-dispatch.md`, `docs/window-chrome.md`, README Usage.

## 1.4 The client split

Both clients, one code path. The samples draw the same on both apart from Test Outfit 3 (no spec icon
on Forever, pinned by `test_preview_samples.lua:175`). Currency: the TOC reads `## Interface: 120107,
16001`, unchanged since 2026-12-16; the sample icons are shipped trigger icons covered by
`docs/validate-seeds.md`. Nothing in the data changed, so nothing new to check.

## 1.5 Secret values and combat

Unchanged. Test mode ends on `PLAYER_REGEN_DISABLED` and is refused in combat (`tests/test_preview.lua:226`,
`:244`, `:613`, `:642`). The new LOGIN combat gate (the seed pass waits out combat) does not touch test mode.

## 1.7 The baseline

`ka0s-bounded luacheck .`: 0 warnings / 0 errors in 217 files. `ka0s-bounded lua tests/run.lua --jobs
auto`: Retail **1792 passed, 0 failed, 83 skipped** (1875); `KA0S_KIT_CLIENT=forever`: **1819 passed, 0
failed, 56 skipped** (1875). Green.
