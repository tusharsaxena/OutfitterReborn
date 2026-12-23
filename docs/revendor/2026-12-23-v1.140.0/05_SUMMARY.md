# Summary: LibKa0s v1.139.1 -> v1.140.0

- **Tag:** v1.139.1 -> v1.140.0 (local tag, commit `2aebed8f`), base from the CLAUDE.md provenance line;
  kit revision 81 unchanged. Stepper 1 -> 2 shipped; ForeverDBCreatures 4, ForeverDBLoad 3 and Recipes 4
  moved upstream (under `LibKa0s forever: no.` the prune removed the 7 Forever paths the copy brought back, `kept 0, removed 7`; no icon and no sound pack removed beyond what was already absent). No cross-major skew, no span bundle, no base correction.
- **Declarations:** `LibKa0s icons: all (icon browser).` and `LibKa0s forever: no.` kept. No README credit change, no dead stub mirror, no provenance split.
- **Delivered free (class A):** nothing visible; the announcer is silent without a host.
- **Blockers:** none (3g). No suite needed re-pinning.
- **Adopted / declined:** none; `Stepper.Announce` deferred: none needed. No issue filed.
- **Gate:** `ka0s-bounded lua tests/run.lua` 1792 passed, 0 failed, 83 skipped (1875) on the default client and 1819 passed, 0 failed, 56 skipped (1875) on `KA0S_KIT_CLIENT=forever`; `ka0s-bounded luacheck .` 0 warnings / 0 errors in 217 files; `tests/perf.lua` exit 0 on both clients (27 checks, 0 over); the 1500-line cap holds (no authored Lua changed).
