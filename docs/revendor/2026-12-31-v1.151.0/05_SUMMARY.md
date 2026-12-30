# Summary: LibKa0s v1.150.0 -> v1.151.0

- **Base:** v1.150.0, from the provenance line. Options 43 to 44, OptionsWidgets 49 to 50; OptionsSaveBox 1 and
  WidgetsSaveBox 1 are new. Test kit 84, unchanged. No span bundle and no base correction.
- **For free:** nothing the player sees. The save box reaches text rows, and this addon has none.
- **Blockers:** what the release says a consumer owes, fixed with the copy. A profile switch, copy or reset now drops the
  settings page's unsaved text (`NS.OnProfileChanged`, `core/Database.lua`), and the library-absent Options stub carries
  the three new members.
- **Smoke:** no new row. The release asks for one on text rows only.
- **Icons:** `all (icon browser).` kept; the prune removed no icon.
- **Sounds:** no line; the prune removed the 362 callout files the copy brought.
- **Forever:** `no.` kept. The prune removed ForeverDB, ForeverDBCreatures, ForeverDBLoad, ForeverDBSources, ForeverDBSpots,
  ForeverDBStore, GatherNodes, Recipes and RecipesForever (`.lua`), and `LibKa0sForever.xml`. No TOC line changed.
- **Credits and stub mirrors:** nothing to change.
- **Adopted:** nothing beyond the above. **Declined:** nothing. **Unreached:** nothing.
- **Gate:** `lua tests/run.lua` 1805 passed, 0 failed, 83 skipped on Retail; 1832, 0, 56 on WoW Forever; the same two
  figures with `--jobs 4`. `luacheck` 0/0 in 217 files. `tools/seeds`: 17 passed.
