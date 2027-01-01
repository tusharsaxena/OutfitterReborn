# Sources: Retail seed re-validation, 2026-12-30

Written by `tools/seeds/seeds.py derive`. Do not edit by hand.

- Product: wago.tools `wow` (Retail)
- Build: `12.1.7.71586`
- Run date: 2026-12-30
- Builds API: https://wago.tools/api/builds

`raw/` holds each table this run read as `.csv.gz`. The big tables are trimmed to the rows
the derivation reads (the TRIM note in `tools/seeds/seeds.py`, class `DB`); a replay admits
the same rows. The full download's size and sha256 are recorded here so the trim can be
checked against the source.

| Table | Why | URL | Full size | Full sha256 | Rows in raw/ |
| --- | --- | --- | --- | --- | --- |
| SpellName | spell names: existence, the comment check, the same-name candidates | https://wago.tools/db2/SpellName/csv?build=12.1.7.71586 | 11466288 | cb639ff27e63c2fc3357d90abfd51c541346dae952acd9c47b0ecc4afccf7fdf | 377 |
| SpellEffect | Effect / EffectAura on DifficultyID 0: the aura, shapeshift and tracking kind checks | https://wago.tools/db2/SpellEffect/csv?build=12.1.7.71586 | 57843523 | 6e0aad1254c723b153f78266eb801ebd5a90430b5cd1f89a4f1b325f39b17486 | 720 |
| SkillLineAbility | Spell -> SkillLine: a same-name candidate must be learnable on a player line | https://wago.tools/db2/SkillLineAbility/csv?build=12.1.7.71586 | 1022277 | 876b8ac13739bc41fb3d4423e2b5c75d75194e5ab9cb5d10758c10fcfe4d71f5 | 19 |
| SkillLine | DisplayName_lang of the profession lines; the line names that fence pet lines out | https://wago.tools/db2/SkillLine/csv?build=12.1.7.71586 | 28714 | 883c81f20df80caf97c49264b6c80370a2049eaad5ff5f3de744ecaa2c79fb45 | 398 |
| Difficulty | InstanceType of each difficulty id; the difficulty candidates | https://wago.tools/db2/Difficulty/csv?build=12.1.7.71586 | 3093 | 4122b38f89bb1a106e79c0d2a70f1470afaebc29f208904e7a81591d93c34ce3 | 64 |
| Map | InstanceType 3 (battleground) / 4 (arena) of every zone row's map id; the instance candidates | https://wago.tools/db2/Map/csv?build=12.1.7.71586 | 169320 | 1348e562df6de29c96290bbae17e18d1eaf0f78406dc6bd9327c1efe55cb7f5e | 1201 |
| Item | ClassID / InventoryType: the phantom and lance kind checks | https://wago.tools/db2/Item/csv?build=12.1.7.71586 | 9576882 | f2179a48dce93662865577e6c51e26cf56c5cefe13408333e662f75d4e4d23cd | 40 |
| ItemSparse | Display_lang: item existence and the comment check | https://wago.tools/db2/ItemSparse/csv?build=12.1.7.71586 | 52329533 | c69563bbf41369f1bab87b66f5285b412f7b97d89031b7dd97313e070b9a1996 | 40 |
| ManifestInterfaceData | FilePath of each icon file id | https://wago.tools/db2/ManifestInterfaceData/csv?build=12.1.7.71586 | 9381661 | f89cf38857fdaf5323a19a8ea061e28633d6cb1222697c7b81c157cf4c932962 | 24 |
| Creature | Name_lang of the quest NPCs and the cooking pets (Retail-only lists) | https://wago.tools/db2/Creature/csv?build=12.1.7.71586 | 1576960 | cc24aac253a380c9ae2f8dc231527aaed0428f1231666d22893def77bb8c8434 | 3 |
| UiMap | Name_lang / ParentUiMapID of the Vashj'ir uiMaps (a Retail-only list) | https://wago.tools/db2/UiMap/csv?build=12.1.7.71586 | 99716 | df36149e93842dab794047381b0b7a95e47184f89f85c217b292105b1609d9cd | 1974 |
| BattlePetSpecies | CreatureID of the cooking pets' species (a Retail-only list) | https://wago.tools/db2/BattlePetSpecies/csv?build=12.1.7.71586 | 512001 | 468acc56b6ef4ae2fa4c3512cc5734ca626961120bf91793ee12bd0da683eb1d | 2 |
