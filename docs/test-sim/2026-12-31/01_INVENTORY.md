# Test and sim mode re-look, 2026-12-31: the inventory

`/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.1.1), the `sim` step of the pre-release run on
branch `feat/2026-12-30-pre-release`, started at `d836f78`. Standard: **v2.153.1 (2026-12-30)**, read from the
sibling `../WowAddonStandards`, clean, HEAD `2a41941` equal to `git ls-remote origin master`. Clients:
`retail+forever`. LibKa0s v1.151.0 (its local tag), test kit 84.

## What changed since the last re-look

The last one is `docs/test-sim/2026-12-30/`, same standard version. Since its commit `aef0021`, on
`core/ modules/ settings/ defaults/ locales/` and the TOC:

| Change | Commits | Player-visible | Reaches test mode? |
|---|---|---|---|
| Outfit window scale (0.5 to 2, at 1.25) and Outfit window opacity (20% to 100%, at 100%) | `7968bb9` | The outfit window's size and opacity | **Yes**: test mode shows the same window, docked or alone. See R1 to R3 |
| A long outfit or item name stays on one line and ends in an ellipsis | `abc1254` | The outfit window's rows | **Yes**, the outfit name: Test Outfit 8 under `/or test full`. The item name is in the item sections, which test mode does not list |
| Labels and tooltips reworded | `ef6901d`, `564acfe`, `8b135c8`, `58e170d`, `a4bb4fd` | The settings pages | No. Smoke rows name a few of the rows |
| Hyjal Summit's ids in the 20 player raids (WoW Forever) | `f8de3b4` | When an outfit goes on | No: no sample carries that trigger |
| The debug log and the diagnostics report | `31efb4d`, `9ad509a` | The console | No: it logs a refused start, and the report says why the bar and the window are hidden |
| Unused names removed, TOC notes | `cbd1f6c`, `2e03d51` to `d580306` | None | No |
| LibKa0s v1.151.0 | `8bedca1` | None here (the save box is the settings panel's) | No |

## 1.1 What the addon draws

The 2026-12-09 inventory with the additions of 2026-12-14, 2026-12-16, 2026-12-26 and 2026-12-30, and three rows new
here:

| Row | Surface and state |
|---|---|
| R1 | The outfit window at another scale: 0.5, 1.25 and 2; docked, and alone in test mode |
| R2 | The outfit window at another opacity: 20% and 100% |
| R3 | The scale changed while test mode shows the window alone, with the bar beside it |

## 1.2 The inventory of test and sim data

Unchanged from `docs/test-sim/2026-12-30/01_INVENTORY.md`, whose groups A to H hold: one handler
(`modules/Preview.lua`), literal samples (`defaults/PreviewOutfits.lua`, seven, and eighteen under `full`, none under
`empty`), no simulator (owner ruling H18), no sample person. Smoke rows TSM-OR-14 and TSM-OR-15 are still unrun.

## 1.4 The client split and currency

One code path on both clients. The four icon files (132276, 1376041, 132261, 136245) are in the frozen
`ManifestInterfaceData` of both builds, which the seeds step found still the newest (Retail 12.1.7.71586, WoW Forever
1.60.1.71619). `QUEST_TURNIN` and `FISHING` are still shipped triggers on both. Interface 120107, 16001.

## 1.5 Secret values and combat

Unchanged. A scale changed in combat waits for its end (`tests/test_window_settings.lua`); test mode has ended by then.

## 1.7 The baseline

`luacheck` 0 / 0 in 218 files. `lua tests/run.lua --jobs 4`: Retail 1848 passed, 0 failed, 83 skipped; WoW Forever
1875 passed, 0 failed, 56 skipped.
