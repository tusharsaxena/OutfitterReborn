# Execution plan: LibKa0s v1.137.0 -> v1.138.0

1. `IR-RV-OutfitterReborn: re-vendor LibKa0s v1.138.0`: both payloads, the provenance line, the
   `LibKa0s forever: no.` line, the prune, and the 3g blocker fixes (the Options stub's `KeepProbe`,
   the two 0.08 crop re-pins). Gate: both kit profiles, serial and `--jobs auto`, luacheck 0/0,
   `tests/perf.lua`, the seed tool's pytest.
2. Adoption: `IR-R-OutfitterReborn` commits, each with its characterization test first.
