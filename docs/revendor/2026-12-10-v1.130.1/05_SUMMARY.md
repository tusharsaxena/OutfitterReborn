# Summary: LibKa0s v1.130.0 -> v1.130.1

- **Tag:** v1.130.0 -> v1.130.1. Base v1.130.0, from the `CLAUDE.md:47` provenance line, confirmed by the v1.130.0 extract matching the payload (01_DELTA.md 3a). Per-file minors: all 113 files unchanged; no LibStub minor moved, no file added or removed, no cross-major skew.
- **Kit:** revision 73 -> 74 (`tests/_kit/framework.lua:20`); `README.md`, `framework.lua`, `run-automated-tests.sh` changed. Pairing rule held by construction.
- **Span bundle / base correction:** none owed (3h prints nothing; Step 0 `ok`).
- **Delivered for free (class A):** the runner's wider perf-row reader. This addon prints five columns (`tests/perf.lua:334`), so its recorded perf output does not change.
- **Contract blockers:** none.
- **Icons:** `LibKa0s icons: all (icon browser).` kept; no provenance split. The prune kept every icon and removed 362 sound files under `media/sounds/callout` (no `LibKa0s sounds:` line). README credits unchanged; no dead stub mirrors; no README provenance line.
- **After the copy, before the prune:** `diff -rq --strip-trailing-cr` of both payloads against the extract printed nothing; `diff -rq` (bytes) of the kit printed nothing.
- **Adopted:** nothing (no candidate). **Declined:** nothing. **Unreached:** nothing.
- **Gate (re-vendor commit):** `ka0s-bounded luacheck .` 0 warnings / 0 errors in 210 files; `ka0s-bounded lua tests/run.lua` 1673 passed, 0 failed, 52 skipped of 1725; `KA0S_KIT_CLIENT=forever` 1671 passed, 0 failed, 54 skipped of 1725; `python3 -m pytest -q tools/seeds` 17 passed. Test count unchanged by this re-vendor.
- **Noted, not acted on:** the README Tests badge reads `1724/1724` (`README.md:7`) while the harness totals 1725; this re-vendor moves no addon test and the kit edit to `framework.lua` is the `Kit.VERSION` constant alone, so the drift predates this run and is left to the next count-moving commit or a docs sync.
