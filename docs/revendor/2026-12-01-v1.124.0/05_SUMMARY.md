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
