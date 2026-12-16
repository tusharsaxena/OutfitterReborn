# Execution plan: LibKa0s v1.134.0 -> v1.135.0

1. **R8B-RV1** re-vendor: both payloads whole from the local tag, the declaration-driven prune (`media/sounds/callout`), the provenance line rolled to v1.135.0 in `CLAUDE.md:47` with `LibKa0s icons: all (icon browser).` kept under it, and the vendored quirks blocks restamped to standard v2.134.0 (content unchanged).
2. **R8B-GRIP** skipped: no grip of this addon's own (03_DECISIONS.md).

Gate: `ka0s-bounded lua tests/run.lua`, the same under `KA0S_KIT_CLIENT=forever`, `ka0s-bounded luacheck .`, `python3 -m pytest -q tools/seeds`.
