# Execution plan: LibKa0s v1.133.0 -> v1.134.0

1. **FF-1** re-vendor: both payloads whole from the local tag, the declaration-driven prune (`media/sounds/callout`), the provenance line rolled to v1.134.0 in `CLAUDE.md:47` with `LibKa0s icons: all (icon browser).` kept under it, the Options stub's `FadeRows` (the 3g blocker), and the vendored quirks blocks restamped to standard v2.133.0 (content unchanged).
2. **FF-2** the fade: tests first, then the General > Window tab, `W.RegisterFade`, the outfit window, the outfit bar and the dialogs through the fader; smoke rows; docs.
3. **FF-3** skipped: no hand-built folded mode word (03_DECISIONS.md).

Gate: `ka0s-bounded lua tests/run.lua`, the same under `KA0S_KIT_CLIENT=forever`, `ka0s-bounded luacheck .`, `python3 -m pytest -q tools/seeds`.
