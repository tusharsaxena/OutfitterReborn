# Execution plan: LibKa0s v1.132.0 -> v1.133.0

1. **Step 4's re-vendor** (`RV133-OR: re-vendor LibKa0s v1.133.0`): both payloads whole from the local tag (only `DebugLogWindow.lua` changes; the kit stays at revision 75), the declaration-driven prune (`media/sounds/callout`), the provenance line rolled to v1.133.0 in `CLAUDE.md:47` with `LibKa0s icons: all (icon browser).` kept under it. No re-pin owed.
2. Smoke row RV133-OR-1 in `docs/smoke-tests.md`: the debug console's minimize mark.

Gate: `ka0s-bounded lua tests/run.lua`, the same under `KA0S_KIT_CLIENT=forever`, `ka0s-bounded luacheck .`, `python3 -m pytest -q tools/seeds`.
