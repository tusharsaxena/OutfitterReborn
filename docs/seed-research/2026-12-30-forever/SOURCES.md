# Sources: WoW Forever seed re-validation, 2026-12-30

Written by `tools/seeds/seeds.py derive`. Do not edit by hand.

- Product: wago.tools `wowf` (WoW Forever)
- Build: `1.60.1.71619`
- Run date: 2026-12-30
- Builds API: https://wago.tools/api/builds

`raw/` holds each table this run read as `.csv.gz`. The big tables are trimmed to the rows
the derivation reads (the TRIM note in `tools/seeds/seeds.py`, class `DB`); a replay admits
the same rows. The full download's size and sha256 are recorded here so the trim can be
checked against the source.

| Table | Why | URL | Full size | Full sha256 | Rows in raw/ |
| --- | --- | --- | --- | --- | --- |
| SpellName | spell names: existence, the comment check, the same-name candidates | https://wago.tools/db2/SpellName/csv?build=1.60.1.71619 | 868743 | 3df83e98df82e4cdc55b6a62c4e932aa3b74b7f11d268a5409dd4240290a430f | 68 |
| SpellEffect | Effect / EffectAura on DifficultyID 0: the aura, shapeshift and tracking kind checks | https://wago.tools/db2/SpellEffect/csv?build=1.60.1.71619 | 4019908 | fb676144a6abfbfa233d99daecbd91b0200f9678d08ad90bd739a3abf2e54306 | 130 |
| SkillLineAbility | Spell -> SkillLine: a same-name candidate must be learnable on a player line | https://wago.tools/db2/SkillLineAbility/csv?build=1.60.1.71619 | 407573 | daaf05cbf00eeabc75701fbfb294bc679734a046bbcf13a1e3fd1881ead41603 | 21 |
| SkillLine | DisplayName_lang of the profession lines; the line names that fence pet lines out | https://wago.tools/db2/SkillLine/csv?build=1.60.1.71619 | 14266 | f3867d43ab42d1f5278e6e5028d0151bc06e4ef8e5cbd790a20df6ee57aa654d | 154 |
| Difficulty | InstanceType of each difficulty id; the difficulty candidates | https://wago.tools/db2/Difficulty/csv?build=1.60.1.71619 | 1167 | ffc9b9a62579ae3330d062c2c0f412f14d3bd500fa522b358fdcd7ce40146b78 | 22 |
| Map | InstanceType 3 (battleground) / 4 (arena) of every zone row's map id; the instance candidates | https://wago.tools/db2/Map/csv?build=1.60.1.71619 | 12633 | ad019a2827a030f5c9774a8557d2c2a69f37ad6d3182e18df417cf18b6725887 | 81 |
| Item | ClassID / InventoryType: the phantom and lance kind checks | https://wago.tools/db2/Item/csv?build=1.60.1.71619 | 1447079 | f7c180615ed4d4f25087c22777a81eda38f51009f501d9d9a6d79c5335d48b40 | 16 |
| ItemSparse | Display_lang: item existence and the comment check | https://wago.tools/db2/ItemSparse/csv?build=1.60.1.71619 | 5388724 | b77a6e6d12f484bb5f46d40ee8afd432e2e7751d8a3c43a35edad22ad00b92bc | 15 |
| ManifestInterfaceData | FilePath of each icon file id | https://wago.tools/db2/ManifestInterfaceData/csv?build=1.60.1.71619 | 8780683 | 71b82f75741b87ad38c82bb73cba99b3e3bdeb6c0c00e09dde1298dafce31441 | 23 |
