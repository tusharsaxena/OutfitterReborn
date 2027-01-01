# Summary: LibKa0s v1.149.0 -> v1.150.0

- **Base:** v1.149.0, from the provenance line. The one minor that moved is ForeverDBCreatures 5 to 6, and that file does
  not ship here. Test kit 83 to 84. No span bundle and no base correction.
- **For free:** nothing the player sees. The addon's shipped library files are the same bytes as before.
- **Blockers:** none.
- **Icons:** `all (icon browser).` kept; the prune removed no icon.
- **Sounds:** no line; the prune removed the 362 callout files the copy brought.
- **Forever:** `no.` kept. The prune removed ForeverDB, ForeverDBCreatures, ForeverDBLoad, ForeverDBSources, ForeverDBSpots,
  ForeverDBStore, GatherNodes, Recipes and RecipesForever (`.lua`), and `LibKa0sForever.xml`. No TOC line changed.
- **Credits and stub mirrors:** nothing to change.
- **Adopted:** nothing. **Declined:** nothing. **Unreached:** nothing.
- **Gate:** `lua tests/run.lua` 1798 passed, 0 failed, 83 skipped on Retail; 1825, 0, 56 on WoW Forever; the same two
  figures with `--jobs auto`. `luacheck` 0/0 in 217 files. `tools/seeds`: 17 passed.
