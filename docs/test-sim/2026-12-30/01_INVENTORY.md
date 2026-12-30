# Test and sim mode re-look, 2026-12-30: the inventory

`/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.1.0), the `sim` step of the pre-release run on
branch `feat/2026-12-30-pre-release`, started at `96fe0b9`. Standard: **v2.153.1 (2026-12-30)**, read from the
sibling `../WowAddonStandards`, clean, HEAD `2a41941` equal to `git ls-remote origin master`. Clients:
`retail+forever`. LibKa0s v1.150.0, test kit 84.

## What changed since the last re-look

The last one is `docs/test-sim/2026-12-26/` (standard v2.142.0; its TS-1 landed, TSM-OR-13 ruled passed). Since
its commit `48877ac`, on `core/ modules/ settings/ defaults/ locales/` and the TOC:

| Change | Commits | Player-visible | Reaches test mode? |
|---|---|---|---|
| Tool window scale, a fourth row on General > Window, and its tooltip naming this addon's tool windows | `9645432`, `2108bc5` | The debug console, copy window, performance panel, icon browser and skin picker resize | No: they are the library's windows, and test mode draws none of them. Pinned by `tests/test_fade.lua`; smoke FF-OR-13, FF-OR-15 |
| `LM.Build` split for the complexity gate | `8b8c24d` | None | The sample branch is unchanged (`modules/Window_ListModel.lua`, `sampleEntries`) |
| Versions 2.1.1 and 2.2.0 | `6a8c8d7`, `f532760` | The version | No |
| LibKa0s v1.143.0 to v1.150.0 | re-vendors | The export dialog and copy window can carry a mode's strip (v1.148.0) | No: this addon exports no sample rows |

preview-mode's text moved in two sentences since v2.142.0: the re-look comes *before* the bump, and this command
runs it. No rule on what a test mode draws changed.

## 1.1 What the addon draws

The full list is the 2026-12-09 inventory with the additions of 2026-12-14, 2026-12-16 and 2026-12-26; nothing
since adds a surface, a rendering option or a state. The rows open at the start of this run, all carried:

| Row | Surface and state | First listed |
|---|---|---|
| W19 | The window's list with more entries than its 14 rows: the scroll bar, its end | 2026-12-09 TS-4 |
| W22 | An outfit name longer than its row | 2026-12-09 TS-8 |
| B4, W20 | The bar and the window with no outfit | 2026-12-09 TS-9 |
| W21 | The window's three item sections | 2026-12-09 TS-5 |
| B16 | A real outfit's tooltip (its items) | 2026-12-09 TS-10 |
| GT10 | The folded bar's marker, as the fold's own word | 2026-12-16 TS-4 |
| Events | Automatic changes, ammo swaps, spell ranks | 2026-12-14 TS-5 |

## 1.2 The inventory of test and sim data

- **A. Test mode.** `NS.Preview` (`modules/Preview.lua`): one handler for `/or test`, the Master-controls row, the
  launcher entry, the strip's own end and the skin picker. Ends on combat, *Reset all* and the stand-down; refused
  in combat; session-only. Data: `defaults/PreviewOutfits.lua`, seven literal samples, deterministic. At the start
  of this run it had no state word.
- **B. The unlock preview.** None: test mode is the preview.
- **C. The simulator.** None (owner ruling H18, `docs/scope.md`).
- **D. One-shot previews.** The skin picker enters test mode (skinning-§10).
- **E. Sample people.** None. The samples are outfits, and test mode never draws the player's name or realm
  (`tests/test_preview.lua`, the case of that name).
- **F. Suites.** `test_preview`, `test_preview_place`, `test_preview_samples`, the test-mode blocks of `test_fade`,
  `test_bar_fold`, `test_dock_forever`, `test_outfit_menu`, `test_list_model` and `test_window_render`, and
  `tests/perf.lua`'s `testModeStart` and `testModeStop`.
- **G. Smoke rows.** TSM-OR-1 to TSM-OR-13, FF-OR-12, RT1, R3T1 to R3T3: all signed off.
- **H. Docs.** README Usage, `docs/scope.md`, `docs/slash-dispatch.md`, `docs/data-flow.md`, `docs/module-map.md`.

## 1.4 The client split and currency

One code path on both clients. The samples name no item, spell or instance; they draw four icon files and two
trigger ids. Checked against the builds the seeds step froze today
(`docs/seed-research/2026-12-30-<client>/raw/ManifestInterfaceData.csv.gz`):

| Icon | File | Retail 12.1.7.71586 | WoW Forever 1.60.1.71619 |
|---|---|---|---|
| 132276 | `Ability_Racial_BearForm` | present | present |
| 1376041 | `Ability_Hunter_HatchetToss` | present | present |
| 132261 | `Ability_Mount_RidingHorse` | present | present |
| 136245 | `Trade_Fishing` | present | present |

`QUEST_TURNIN` and `FISHING` are still shipped triggers on both clients (`test_preview_samples` reads both in the
menu under each kit profile). Interface 120107, 16001.

## 1.5 Secret values and combat

Unchanged. Test mode ends on `PLAYER_REGEN_DISABLED` and is refused in combat, and no test-mode path receives a
secret value. The live combat paths have their own secret cases (`test_secrets`, `test_secrets_states`).

## 1.7 The baseline

`luacheck` 0 / 0 in 217 files. `lua tests/run.lua --jobs auto`: Retail 1798 passed, 0 failed, 83 skipped; WoW
Forever 1825 passed, 0 failed, 56 skipped.
