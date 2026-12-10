# Execution plan: LibKa0s v1.130.1 -> v1.131.0

No candidate was adopted (03_DECISIONS.md), so there is no candidate commit. The commits are:

1. **Step 4's re-vendor** (`PF-RV-OR: re-vendor LibKa0s v1.131.0`): both payloads whole from the local tag (four files change: `TooltipBlock.lua`, `OptionsSkinPicker.lua`, `OptionsSkinPickerQueue.lua`, `Perf.lua`; `tests/_kit/` unchanged at revision 74), the declaration-driven prune (`media/sounds/callout`, as at v1.130.1), the provenance line rolled to v1.131.0 in `CLAUDE.md:47` with `LibKa0s icons: all (icon browser).` kept under it, and the class A confirmation test for the skin picker close default in `tests/test_skinsetup.lua`. That test is a confirmation, not a red-first characterization: this addon's `get` already answered the client default under v1.130.1, so it pins the outcome (the close control and Escape, after a preview of another skin, leave the client's default worn and stored and the picker seen) rather than a change of behavior.
2. **This bundle** (`PF-RV-OR: revendor bundle v1.131.0`).

Gate before each: `ka0s-bounded luacheck .` 0/0, `ka0s-bounded lua tests/run.lua` under the Retail and Forever kit profiles, `python3 -m pytest -q tools/seeds`, the 1500-line cap.
