# Summary: LibKa0s v1.141.0 -> v1.142.0

- **Tag:** v1.141.0 -> v1.142.0 (pushed tag, commit `5c3c73b7`), base from the CLAUDE.md provenance line;
  kit revision 81 unchanged. Moved minors: Callout 9, CalloutSettings 8, WaypointArrow 6,
  WaypointArrowSettings 4, Toast 6, Feed 6, FeedModel 10, FeedInput 4, none of them consumed here. No
  cross-major skew, no span bundle, no base correction.
- **Declarations:** `LibKa0s icons: all (icon browser).` and `LibKa0s forever: no.` kept. The prune kept
  every icon and removed 362 undeclared sound files and 8 Forever files (ForeverDB, ForeverDBCreatures,
  ForeverDBLoad, ForeverDBSpots, GatherNodes, LibKa0sForever.xml, Recipes, RecipesForever). TOC unchanged.
  No README credit change (icon sets unchanged), no dead stub mirror.
- **Delivered free (class A):** nothing visible.
- **Blockers:** none (3g).
- **Adopted / declined:** none. Deferred to the next settings coverage pass: the call-out, waypoint arrow,
  toast and feed opacity/sound/tag-size settings (02_CANDIDATES.md). No issue filed.
- **Gate:** `ka0s-bounded lua tests/run.lua` 1792 passed, 0 failed, 83 skipped (1875) default client;
  1819 passed, 0 failed, 56 skipped (1875) `KA0S_KIT_CLIENT=forever`; `ka0s-bounded luacheck .` 0 warnings
  / 0 errors in 217 files; `tests/perf.lua` 27 checks, 0 over, on both clients. No authored Lua changed, so
  the 1500-line cap, `docs/test-cases.md` and the README test badge are unaffected.
