# Summary: LibKa0s v1.137.0 -> v1.138.0

- Moved v1.137.0 -> v1.138.0 (base from `CLAUDE.md:48`); kit revision 78 -> 81. 34 files moved a minor,
  seven new files (CoreIcon, TooltipBlockRoles, WaypointArrowProvider, SkinPaintTitle,
  WidgetsReorderPool, WidgetsVirtualBand, LibKa0sForever.xml). No skew, no span bundle, no base
  correction.
- Delivered free: the 0.08 icon crop through `S.IconBorder` and `W.IconText`, kept Options bodies across
  switches with stepped first visits, bounded header titles.
- Blockers fixed in the re-vendor commit: the Options stub gained `KeepProbe` (no-op); two suites
  re-pinned to the 0.08 crop (`tests/test_rows_secure.lua`, `tests/test_broker.lua`).
- `LibKa0s icons: all (icon browser).` kept; `LibKa0s forever: no.` added under it. Prune removed 0
  icons, 362 sound files (no sounds line) and the 7 Forever files (`LibKa0sForever.xml` and the six it
  lists). README credits unchanged. No dead stub mirror.
- Adopted: the crop sites and zoom floor in `IR-R-OutfitterReborn` (this run). Declined: none. No issue
  filed; other candidates deferred, out of scope.
- Gate: default profile 1790 passed / 0 failed / 81 skipped (serial and `--jobs auto`); Forever profile
  1815 / 0 / 56 (serial and `--jobs auto`); luacheck 0 warnings / 0 errors in 217 files;
  `tests/perf.lua` exit 0 (27 budget checks, 0 over); `tools/seeds` 17 passed.
