# Summary: LibKa0s v1.114.0 -> v1.124.0 (RV124-OR)

Re-vendored under Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`, milestone M1. This file covers the copy only. Milestone M2 adds `02_CANDIDATES.md`, `03_DECISIONS.md` and `04_EXECUTION_PLAN.md` to this bundle and extends this summary; the run decided the candidates upfront (IC-OR adopted: a profile `outfit.defaultIcon`; the TooltipBlock hook swap declined).

## The copy
- Both payloads copied whole from `git -C ../LibKa0s archive v1.124.0 LibKa0s testkit tools`. After the copy and before the prune, `diff -rq --strip-trailing-cr` and `diff -rq` of both payloads against the extract printed nothing.
- `prune-icons.lua`: icons kept whole (`all (icon browser).`), so `media/icons/CREDITS.txt` and `dash.tga`, new in the tag, arrive; `media/sounds/` removed, 362 files, as before. After the prune the only difference is `Only in <extract>/LibKa0s/media/sounds: callout`.
- New files: TooltipBlock, the Verdict major (11 files), the Feed major (6 files), WidgetsDragPlace, OptionsIconChooser; kit `toc_paths.lua` and `test_toc_paths.lua`. Nothing removed upstream.
- Provenance rolled to v1.124.0 in `CLAUDE.md`; the icon declaration kept under it. README credits unchanged (all three sets still ship).

## Blockers fixed in the same commit
1. `tests/run.lua` declares the kit 68 suite `test_toc_paths`. Its doc trail moves with it: a row in `docs/testing.md`'s suite table, the same name in design §9.3's kit row (`docs/superpowers/specs/2026-11-03-design.md`, which `test_packaging` mirrors), `docs/test-cases.md` regenerated (Total 1692 -> 1694) and the README badge equal to it. `docs/testing.md` names kit revision 68.
2. The degraded Options stub (`settings/OptionsSetup.lua`) carries the five Options 39 instance members `IconChooser`, `IconChooserLease`, `IconChooserStandDown`, `IconChooserStandUp` and `IconChooserIsStoodDown`, inert, so the surface-parity case holds.
3. `tests/run.lua`'s EXPECTED floor gains `WidgetsDragPlace.lua` and `OptionsIconChooser.lua` in `LibKa0s.xml` order.

## Gate
- `ka0s-bounded luacheck .`: 0 warnings / 0 errors in 209 files.
- `ka0s-bounded lua tests/run.lua`: 1644 passed, 0 failed, 51 skipped, 1695 total.
- `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua`: 1641 passed, 0 failed, 54 skipped, 1695 total.
- `python3 -m pytest -q tools/seeds`: 17 passed.
- 1500-line cap: largest authored Lua file is `tests/test_dock.lua` at 996 lines.

## M2: adoptions

Candidates in `02_CANDIDATES.md`, rulings in `03_DECISIONS.md`, the chain in `04_EXECUTION_PLAN.md`.
Adopted: `placeor` and `iconbrowser-lease` (RV124A-OR), `iconchooser` (IC-OR). Declined, no issue:
`tooltipblock-hook`, `followgrowth`.

### RV124A-OR: PlaceOr, HideFor and the icon browser's lease
- `core/CoreSetup.lua`: `NS.PlaceBodyTip` places by `Tip.PlaceOr(tip, el, nil, group)` and `NS.ShowTitleTip`
  by `Tip.PlaceOr(tip, owner, "chrome")`; `NS.HideTitleTip` hides by `Tip.HideFor`. The host's
  PlaceBeside-then-PlaceAttached chain is retired; without the library a tooltip is still attached above
  its element by a relative point (now answering "attached") and hidden only for its owner.
- `modules/IconBrowserSetup.lua`: the browser is held by `IB.Lease` (no `db`, `settingsFrame = false`),
  built on the first ask; Browser, Close, IsOpen, Suspend and Resume delegate to it. The build-once local
  and its bookkeeping are retired. `NS.IconBrowser.Lease()` hands the lease to IC-OR's chooser row.
- Tests: characterization of the browser across a profile switch and a settings-window hide, and of the
  owner-only hide; new cases for a fallen-back body tooltip re-placed beside its group on Replace, the
  chrome fallback remembered as PlaceOr, HideFor, and the lease (built on first ask, stand-down through it);
  the parity case carries `Lease`.
- Gate: `ka0s-bounded luacheck .` 0 warnings / 0 errors in 209 files; `lua tests/run.lua` 1649 passed,
  0 failed, 51 skipped, 1700 total; Forever profile 1646 passed, 0 failed, 54 skipped, 1700 total;
  `pytest tools/seeds` 17 passed; `tests/perf.lua` exit 0. `docs/test-cases.md` Total 1694 -> 1699, the
  README badge with it.
- Smoke: `docs/smoke-tests.md` section 31.1, SM-RV124A-OR-1 to -3.


### IC-OR: the default outfit icon
- New profile setting `outfits.defaultIcon` (default `C.DEFAULT_OUTFIT_ICON`, 132724; plural, see
  `03_DECISIONS.md`), a `skipRender` row on Outfit Window > List under *Outfit rows*, drawn by Options
  minor 39's `O.IconChooser` (FileDataID-only) on `NS.IconBrowser.DefaultOpener()`, the shared lease.
- `NS.DefaultOutfitIcon()` replaces the constant at every read: `NS.OutfitIcon`'s last rung, the
  broker's idle icon, the sheet button's tab, Chonky and side-tab icons. The window, the bar, the broker
  and the sheet button follow its write and a profile switch.
- Tests (`test_window_settings`): characterization of 132724 on every surface; new cases for the row,
  its reach, a profile switch and Defaults, the chooser's spec and the drawn row over the real browser.
- Gate: `ka0s-bounded luacheck .` 0 warnings / 0 errors in 209 files; `lua tests/run.lua` 1655 passed,
  0 failed, 51 skipped, 1706 total; Forever profile 1652 passed, 0 failed, 54 skipped, 1706 total;
  `pytest tools/seeds` 17 passed; `tests/perf.lua` exit 0. `docs/test-cases.md` Total 1699 -> 1705, the
  README badge with it.
- Smoke: `docs/smoke-tests.md` section 31.2, SM-IC-OR-1 to -5.
