# Summary: LibKa0s v1.138.0 -> v1.139.0

- Moved v1.138.0 -> v1.139.0 (base from `CLAUDE.md:48`); kit revision 81 unchanged. Eight files moved
  a minor (TooltipBlock 5, TooltipBlockRoles 2, WidgetsReorder 9, WidgetsReorderPool 2,
  WidgetsVirtualBand 2, ExportWindow 4, OptionsTabbed 6) and one is new (ExportChat 1). No skew, no span
  bundle, no base correction.
- Delivered free: the VirtualBand re-entrant redraw fix and the tooltip role-font guard (neither drawn
  by this addon today).
- Blocker fixed in the re-vendor commit: the Options stub gained `KeepOwn` (answers false) and
  `KeepDefer` (part runs the fill, no-op done, false), red before under the surface-parity case.
- `LibKa0s icons: all (icon browser).` and `LibKa0s forever: no.` kept. Prune removed 0 icons, the 362
  sound files (no sounds line) and the 7 Forever files. README credits unchanged. No dead stub mirror.
- Adopted: none. Declined: none. Every candidate deferred, out of scope; no issue filed.
- Gate: default profile 1792 passed / 0 failed / 81 skipped (serial and `--jobs auto`); Forever profile
  1817 / 0 / 56 (serial and `--jobs auto`); luacheck 0 warnings / 0 errors in 217 files;
  `tests/perf.lua` exit 0 (27 budget checks, 0 over); `tools/seeds` 17 passed; largest own file 999
  lines.
