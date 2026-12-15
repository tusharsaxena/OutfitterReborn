# Summary: LibKa0s v1.133.0 -> v1.134.0

- **Tag:** v1.133.0 -> v1.134.0 (local tag, a7d4b3a8; pushed at the run's finalize). Base v1.133.0 from the `CLAUDE.md:47` provenance line. Per-file minors: WidgetsFade new (1), WidgetsHeader 6, WidgetsCopyWindow 9, OptionsAppearance 9, OptionsSkinPicker 14, DebugLog 25, ExportWindow 2, PerfPanel 15, SimPanelRender 8, IconBrowser 5, WaypointArrow 5; no cross-major skew.
- **Kit:** revision 75 -> 76 (instant fade mode in the mock).
- **Span bundle:** none owed. No base correction (Step 0 `ok`).
- **Delivered for free (class A):** the library windows fade.
- **Contract blockers:** one, the Options stub's missing `FadeRows`, fixed in the re-vendor commit. **Re-pins:** none.
- **Icons:** `LibKa0s icons: all (icon browser).` kept; the prune removed 362 sound files under `media/sounds/callout`. README credits unchanged; no dead stub mirrors.
- **After the copy, before the prune:** both diffs of both payloads printed nothing.
- **Adopted:** the fade (FF-2). The fold's marker has no hand-built word to replace here (FF-3 skipped). Declined / unreached: nothing.
- **Gate (before commit):** `ka0s-bounded luacheck .` 0 warnings / 0 errors in 212 files; `ka0s-bounded lua tests/run.lua` 1702 passed, 0 failed, 78 skipped of 1780; `KA0S_KIT_CLIENT=forever` 1724 passed, 0 failed, 56 skipped of 1780; `python3 -m pytest -q tools/seeds` 17 passed.
