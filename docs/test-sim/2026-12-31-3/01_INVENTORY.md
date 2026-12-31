# Test and sim mode re-look, 2026-12-31, third run: the inventory

`/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.2.0), the `sim` step of the pre-release run on
branch `feat/2026-12-30-pre-release`, started at `600f3b9`. Standard: **v2.154.0 (2026-12-31)**, read from the
sibling `../WowAddonStandards`, clean, HEAD `e0d5927` equal to `git ls-remote origin master`, the same commit the
last re-look read. Clients: `retail+forever`. LibKa0s v1.152.0.

## What changed since the last re-look

The last one is `docs/test-sim/2026-12-31-2/`, committed in `52b7c87`. Since then, on
`core/ modules/ settings/ defaults/ locales/` and the TOC:

| Change | Commit | Player-visible | Reaches test mode? |
|---|---|---|---|
| Five debug lines: a refused new or renamed outfit, a refused item drop, a pet not summoned, no ammo to list | `85e12b6` | The debug console only, with logging on | No, see below |
| A comment's count of key bindings | `c641092` | None | No |

The windows, dialogs and chat say what they said before. A sample outfit cannot write the item drop line:
`Bar.Drop` returns on a placeholder before it reads the item (`modules/Bar_Buttons.lua:134`). The other lines belong
to real outfits, the outfit dialog and WoW Forever's ammo slot, none of which draws a sample.

## 1.1 What the addon draws

As the last bundle: no surface, rendering option or event was added.

## 1.2 The inventory of test and sim data

Groups A to H are as `docs/test-sim/2026-12-30/01_INVENTORY.md` lists them, with its two state words built. The
handler, the samples and their suites have not changed since the last bundle. Group F gains two frame-budget checks
in `tests/perf.lua` (`99fc618`): `testModeFull` starts `/or test full` from off, and `testModeSwap` swaps a running
session between empty and full. Smoke rows TSM-OR-14, TSM-OR-15, SET-OR-2, FX-OR-2 and FX-OR-3 are unrun.

## 1.4 The client split and currency

One code path on both clients. The samples have not changed since their ids were checked, and the seeds step of this
run found Retail 12.1.7.71586 and WoW Forever 1.60.1.71619 still the newest builds. Interface 120107, 16001.

## 1.5 Secret values and combat

Unchanged. Test mode ends when combat starts and is refused in it, and no test-mode path receives a secret value.

## 1.7 The baseline

`luacheck` 0 / 0 in 218 files. `lua tests/run.lua --jobs 4`: Retail 1853 passed, 0 failed, 84 skipped; WoW Forever
1881 passed, 0 failed, 56 skipped.
