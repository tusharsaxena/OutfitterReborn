# Candidates: LibKa0s v1.149.0 -> v1.150.0

Read from the library's `CHANGELOG.md` block v1.150.0 and `docs/api/ForeverDB/version-12.6.3.1.1.2-docs.md`.

## Delivered by the copy alone

Test kit 84. Nothing the player sees: the one library file that moved does not ship here.

## Candidates

None.

| Surface | What it is | Why it is not offered |
|---|---|---|
| `ForeverDB.RecipeTaught(spellID)` (TradeCraft#8) | Who and what teaches a recipe | It lives in `ForeverDBCreatures.lua`, which `LibKa0s forever: no.` prunes. This addon stopped reading ForeverDB on purpose (ISF-OR-01, `core/Database.lua:15`), and it shows no recipes. |
