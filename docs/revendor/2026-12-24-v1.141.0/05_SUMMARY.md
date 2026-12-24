# Summary: LibKa0s v1.140.1 -> v1.141.0

- **Tag:** v1.140.1 -> v1.141.0 (pushed tag, commit `10822a12`), base from the CLAUDE.md provenance line;
  kit revision 81 unchanged. Moved minors are Forever-only (ForeverDB 10 -> 11, ForeverDBSpots new) and
  pruned here. No cross-major skew, no span bundle, no base correction.
- **Declarations:** `LibKa0s icons: all (icon browser).` and `LibKa0s forever: no.` kept. The prune removed
  362 undeclared sound files and 8 Forever files (ForeverDB, ForeverDBCreatures, ForeverDBLoad,
  ForeverDBSpots, GatherNodes, LibKa0sForever.xml, Recipes, RecipesForever). TOC unchanged. No README
  credit change, no dead stub mirror.
- **Delivered free (class A):** nothing.
- **Blockers:** none (3g).
- **Adopted / declined:** none; deferred: none; no issue filed.
- **Gate:** `ka0s-bounded lua tests/run.lua` 1792 passed, 0 failed, 83 skipped (1875) default client,
  1819 passed, 0 failed, 56 skipped (1875) `KA0S_KIT_CLIENT=forever`; the same with `--jobs auto` (16 shards)
  identical; `ka0s-bounded luacheck .` 0 warnings / 0 errors in 217 files; `python3 -m pytest -q tools/seeds`
  17 passed; `tests/perf.lua` 27 checks, 0 over on both clients (one forever run under parallel load had
  `optimizeResume` at 10.3/10 ms; a lone re-run was 0 over). No authored Lua changed, so the 1500-line cap,
  `docs/test-cases.md` and the README test badge are unaffected.
