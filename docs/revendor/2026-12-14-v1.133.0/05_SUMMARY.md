# Summary: LibKa0s v1.132.0 -> v1.133.0

- **Tag:** v1.132.0 -> v1.133.0 (local tag, 07813e50; pushed at the run's finalize). Base v1.132.0, from the `CLAUDE.md:47` provenance line, confirmed by the v1.132.0 extract matching the payload. Per-file minors: DebugLogWindow 5 -> 6; every other file unchanged; no cross-major skew.
- **Kit:** revision 75, unchanged.
- **Span bundle:** none owed. No base correction (Step 0 `ok`).
- **Delivered for free (class A):** the debug console's minimize mark and session fold (LK-139, ruling D9).
- **Contract blockers:** none. **Re-pins:** none (no suite here pins the console's offsets, order, width or minor; `tests/test_packaging.lua`'s extras count stays 2).
- **Icons:** `LibKa0s icons: all (icon browser).` kept; the prune kept every icon and removed 362 sound files under `media/sounds/callout`. README credits unchanged; no dead stub mirrors.
- **After the copy, before the prune:** `diff -r --strip-trailing-cr` and `diff -rq` of both payloads against the extract printed nothing.
- **Adopted / declined / unreached:** nothing / nothing / nothing (no candidate in this tag).
- **Smoke row:** RV133-OR-1 in `docs/smoke-tests.md`, Result empty.
- **Gate (before commit):** `ka0s-bounded luacheck .` 0 warnings / 0 errors in 211 files; `ka0s-bounded lua tests/run.lua` 1684 passed, 0 failed, 77 skipped of 1761; `KA0S_KIT_CLIENT=forever` 1705 passed, 0 failed, 56 skipped of 1761; `python3 -m pytest -q tools/seeds` 17 passed.
