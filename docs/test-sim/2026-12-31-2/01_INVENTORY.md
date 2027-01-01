# Test and sim mode re-look, 2026-12-31, second run: the inventory

`/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.2.0), the `sim` step of the pre-release run on
branch `feat/2026-12-30-pre-release`, started at `87cdac7`. Standard: **v2.154.0 (2026-12-31)**, read from the
sibling `../WowAddonStandards`, clean, HEAD `e0d5927` equal to `git ls-remote origin master`. Clients:
`retail+forever`. LibKa0s v1.152.0, test kit 84.

## What changed since the last re-look

The last one is `docs/test-sim/2026-12-31/` (standard v2.153.1). Since its last commit `f590997`, on
`core/ modules/ settings/ defaults/ locales/` and the TOC:

| Change | Commits | Player-visible | Reaches test mode? |
|---|---|---|---|
| The outfit bar moves beside the window again when *Outfit window scale* changes in a test session | `9ea478d` | Where the bar stands in test mode | **Yes**: this is the last bundle's TS-2 |
| Six unused names removed | `c5a915d` to `de9b346` | None | No |
| LibKa0s v1.152.0; the calls that dropped unsaved settings text are gone | `d4d5ad5` | None: no settings page here has a text box | No |

## 1.1 What the addon draws

The 2026-12-09 inventory with the additions of every bundle since. Nothing new: no surface, rendering option or
event was added.

## 1.2 The inventory of test and sim data

Groups A to H are as `docs/test-sim/2026-12-30/01_INVENTORY.md` lists them, with its two state words built: one
handler (`modules/Preview.lua`), literal samples (`defaults/PreviewOutfits.lua`: seven, eighteen under `full`, none
under `empty`), no simulator (owner ruling H18), no sample person. Suite `test_preview_place` has three more cases
since: one from the last re-look, two from `9ea478d`. Smoke rows TSM-OR-14, TSM-OR-15, SET-OR-2 and FX-OR-3 are unrun.

## 1.4 The client split and currency

One code path on both clients. The samples and their ids have not changed since they were checked against Retail
12.1.7.71586 and WoW Forever 1.60.1.71619, and the seeds step of this run found both builds still the newest.
Interface 120107, 16001.

## 1.5 Secret values and combat

Unchanged. Test mode ends when combat starts and is refused in it, and no test-mode path receives a secret value.

## 1.7 The baseline

`luacheck` 0 / 0 in 218 files. `lua tests/run.lua --jobs 4`: Retail 1850 passed, 0 failed, 83 skipped; WoW Forever
1877 passed, 0 failed, 56 skipped.
