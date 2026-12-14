# Trigger audit and picker regroup (2026-12-14): design

**Issue:** tusharsaxena/OutfitterReborn#3, item OR-3 of Ka0sAddonsCommonTasks
`docs/2026-12-13-ISSUE_BATCH/`. **Clients:** Retail and WoW Forever (one codebase).

**Owner ruling (2026-12-13):** merge only categories with three rows or fewer after the audit, and keep
trigger ids stable. Untested triggers stay visible, with a smoke row each.

## Sources

- **R-API:** Blizzard's generated API documentation for Retail, `Gethe/wow-ui-source@ff5f9e7` (branch
  `live`, 12.1.7 build 71423), `Interface/AddOns/Blizzard_APIDocumentationGenerated/`.
- **F-API:** the same for WoW Forever, `Gethe/wow-ui-source@733304d` (branch `forever`, 1.60.1 build
  71346). This is newer than F-UI's 70862 pin and serves the same client version.
- **DB2:** the frozen wago.tools exports in `../AuraMaster/tools/spell-research/.cache/`: `SpellName`,
  `Spell` and `SkillLineAbility` for Forever 1.60.1.70938 and Retail 12.1.5.70783.
- **Probes:** `superpowers/specs/2026-11-08-forever-port-probes.md` (P1, P4, P14b, P15, P16, P19, P20),
  the open sheet `forever-probes.md` (P17, P18), and forever-quirks-§6 (one class-wide spec, one spell
  id per rank).
- **Smoke:** what the owner has passed in `smoke-tests.md`. Sections 14 to 21 passed on 2026-11-09,
  covering Forever and the Retail rows of sections 15 and 16. No row of section 6 (T1 to T13) or of
  §30.7 (R-4) has a recorded result.
- **Headless:** the `test_triggers_*` suites, which run under both kit profiles
  (`KA0S_KIT_CLIENT=forever`).

## Method

1. **Does it fire?** Every game event a trigger row registers is looked up as an event `LiteralName`
   in both R-API and F-API. All 23 events are present on both clients:
   `ACTIVE_PLAYER_SPECIALIZATION_CHANGED`, `GROUP_ROSTER_UPDATE`, `PET_BATTLE_CLOSE`,
   `PET_BATTLE_OPENING_DONE`, `PLAYER_DIFFICULTY_CHANGED`, `PLAYER_ENTERING_WORLD`,
   `PLAYER_FLAGS_CHANGED`, `PLAYER_REGEN_ENABLED`, `PLAYER_TALENT_UPDATE`, `PLAYER_TARGET_CHANGED`,
   `PLAYER_UPDATE_RESTING`, `QUEST_FINISHED`, `QUEST_LOG_UPDATE`, `QUEST_PROGRESS`, `TRADE_SKILL_CLOSE`,
   `TRADE_SKILL_SHOW`, `UNIT_ENTERED_VEHICLE`, `UNIT_EXITED_VEHICLE`, `UNIT_SPELLCAST_START`,
   `UPDATE_MOUSEOVER_UNIT`, `ZONE_CHANGED`, `ZONE_CHANGED_INDOORS` and `ZONE_CHANGED_NEW_AREA`. So are
   the state producers' events: `UNIT_AURA`, `UNIT_HEALTH`, `UNIT_POWER_UPDATE`, `UNIT_SPELLCAST_SENT`,
   `PLAYER_ALIVE` and `PLAYER_UNGHOST`. The list is pinned as `VERIFIED_EVENTS` in
   `tests/test_triggers.lua`, so a row that gains an unchecked event turns the suite red. The
   documented C APIs the conditions read are also present on both clients: `IsInInstance`,
   `GetInstanceInfo`, `UnitIsPVP`, `IsMounted`, `IsSwimming`, `IsFalling`, `IsFlying`, `IsResting`,
   `UnitOnTaxi`, `UnitInVehicle`, `HasFullControl`, `GetZoneText`, `GetMinimapZoneText`,
   `GetRealZoneText`, `C_Map.GetBestMapForUnit`, `C_UnitAuras.GetAuraDataByIndex`,
   `C_Spell.GetSpellName`, `C_Item.GetItemNameByID`, `C_TradeSkillUI.GetBaseProfessionInfo`,
   `C_TradeSkillUI.GetTradeSkillDisplayName`, `C_QuestLog.IsOnQuest`,
   `C_Minimap.GetTrackingInfo/SetTracking`, `C_ChatInfo.PerformEmote`,
   `C_ActionBar.SetActionBarPage`, `GetSpecialization` and `GetSpecializationInfo`. Three groups are
   undocumented globals on both clients, so the docs cannot settle them: `GetShapeshiftFormInfo`,
   `GetInventoryItemCooldown` and `C_PetJournal`'s summon calls. They stand on the probes instead (P3
   open; P20: companions summon on Forever).
2. **Does it mean anything there?** This looks for a Retail-only activity on Forever, a Forever-only
   one on Retail, or a spec or form the client lacks.
3. **Does it work end to end?** The headless suites drive each family and each bespoke condition
   under both profiles. A trigger is *works* only where the owner's smoke has passed it on that client.
   Otherwise it is *untested*, and a smoke row in `smoke-tests.md` §39 covers it.

**Verdicts:** *works* (in-game pass recorded), *untested* (events and APIs verified, covered
headlessly, no in-game pass), *broken* (the data or API shows it cannot fire, in full or in part),
*meaningless* (the premise is absent on that client). A *meaningless* trigger is absent from that
client (clients-§4): it has no picker entry, no schema row and no descriptor.

## Verdicts: the catalog (`defaults/Triggers.lua`, 40 rows)

| Trigger | Category, before → after | Retail | WoW Forever | Action |
|---|---|---|---|---|
| `IN_DUNGEON` *Instance Type* (was *In Dungeon*) | General | untested | untested (no `enableArena`, D3) | renamed: it also covers raids and battlegrounds |
| `INSTANCE_DIFFICULTY` *Instance Difficulty* | General | untested | works (F2-3, F2-4); the ids wait on P17 and P18 | none |
| `HAS_BUFF` *Has Buff* | General | untested; in combat an aura may read as secret and not match (T12) | untested | none |
| `TARGET` *Target* (was *Equip on target*) | General | works (F4-5) | works (F4-2) | renamed |
| `TRINKET_QUEUE` *Trinket Queue* | General | untested | untested | none |
| `FEET_QUEUE` *Boot Queue* (was *Rocket Boots*) | General | untested | untested | renamed to pair with Trinket Queue |
| `IN_ZONES` *In Zones* | General | untested | untested | none |
| `TALENT_TREE` *Chosen Specializations* (was *Talent Tree*) | General → Specialization | untested | **meaningless**: one class-wide spec (forever-quirks-§6, P1) | `clients = RETAIL`; renamed; filed with the spec rows |
| `SPIRIT_REGEN` *Spirit Regeneration* (was *Spirit Regen*) | General | **meaningless**: Retail has no five-second rule (removed in Cataclysm) and no Spirit (removed in Legion); mana regenerates while you cast | untested | `clients = FOREVER` |
| `SPELLCAST` *Spellcast* | Activities → General | untested | untested; a ranked spell lists each rank (D10) | refiled: it is not an activity |
| `DANCE` *Dance When Worn* (was *Dance on equip*) | Entertainment → General | works (F4-5) | works (F4-3) | refiled, renamed |
| `COMPANION` *Summon Pet When Worn* (was *Summon pet on equip*) | Entertainment → General | untested | untested (P20: companions exist and summon) | refiled, renamed |
| `GATHER_HERBALISM` *Herbalism* | Activities | untested; the node tooltip's wording on Retail is not verified | untested (P15: skill line names exist) | none |
| `GATHER_MINING` *Mining* | Activities | untested, as Herbalism | untested (P15) | none |
| `GATHER_SKINNING` *Skinning* | Activities | untested | untested (P14b: the `Skinnable` line exists; a gray, trivial one is not orange or red by design) | none |
| `RIDING` *Riding* | Activities | untested | untested | none |
| `SWIMMING` *Swimming* | Activities | untested | untested (no `disableVashjir`, D5) | none |
| `FISHING` *Fishing* | Activities | untested (T7) | works (F3-3); no Find Fish (P19) | none |
| `DINING` *Dining* | Activities | untested | untested; the food and drink aura icons are not verified | none |
| `FALLING` *Falling* | Activities | untested | untested | none |
| `RESTING` *Resting* | Activities | untested | untested | none |
| `COOKING` *Cooking* | Activities | untested | works (F3-4); profession 185 (P16) | none |
| `PET_BATTLE` *Pet Battle* | Questing → Activities | untested | meaningless (D5), absent | refiled: a pet battle is not a quest |
| `PVP_FLAGGED` *PvP Flagged* | PvP | untested | untested | none |
| `QUEST_ARGENT_TOURNAMENT` *Argent Tournament* | Questing | untested | meaningless (D6), absent | none |
| `QUEST_VIGILANCE_ON_WINGS` *Vigilance on Wings* | Questing | untested | meaningless (D6), absent | none |
| `QUEST_FLAME_LEVIATHAN` *Flame Leviathan* | Questing | untested | meaningless (D6), absent | none |
| `QUEST_MULTIPHASE_SURVEY` *The Multiphase Survey* | Questing | untested | meaningless (D6), absent | none |
| `QUEST_TURNIN` *Quest Turn-in* | Questing (Retail); Questing → Activities (Forever) | untested | untested | on Forever Questing's only row, so filed under Activities there; description rewritten |
| `DRUID_CASTER` *Druid: Caster Form* | the class | untested | untested | none |
| `DRUID_BEAR` *Druid: Bear Form* | the class | untested | **broken from level 40**: Dire Bear Form is its own spell, 9634, superseding 5487 (DB2 SkillLineAbility, skill line 134), and `FORM_SPELL_STATE` has no 9634 | kept visible: it works below 40. The id waits on the owner's D10 ruling (see *Owed to the owner*). *D10 ruled 2026-12-14: 9634 ships as a Forever key (OR-D10); the verdict is now untested* |
| `DRUID_CAT`, `DRUID_TRAVEL`, `DRUID_MOONKIN` | the class | untested | untested; each is one rank on Forever (768, 783, 24858 in the DB2) | descriptions made consistent |
| `DRUID_TREE` *Druid: Tree of Life* | the class | untested | meaningless (a TBC talent), absent | description: "Tree of Life form" |
| `DRUID_PROWL` *Druid: Prowl* | the class | untested | works for Prowl rank 1 and Shadowmeld (F2-6); **broken for Prowl ranks 2 and 3** (6783, 9913) | kept visible; the ids wait on D10. *Ruled 2026-12-14: both ship as Forever keys (OR-D10); now untested* |
| `LOCKPICKING` *Rogue: Lockpicking* | Activities → the class | untested; the lockbox tooltip's wording since Legion's lockpicking change is not verified | untested (P15: skill line 633 has a name) | refiled beside the rogue's Stealth, under the class's name |
| `ROGUE_STEALTH` *Rogue: Stealth* | the class | untested | **broken past rank 1**: Stealth is 1784 to 1787 (skill line 39), and only 1784 maps | kept visible; the ids wait on D10. *Ruled 2026-12-14: 1785 to 1787 ship as Forever keys (OR-D10); now untested* |
| `SHAMAN_GHOST_WOLF` *Shaman: Ghost Wolf* | the class | untested | untested (2645 is the Forever spell) | none |
| `HUNTER_FEIGN_DEATH` *Hunter: Feign Death* | the class | untested | untested (5384) | none |

## Verdicts: the generated rows

| Rows | Retail | WoW Forever | Action |
|---|---|---|---|
| `PVP_BATTLEGROUND`, generic, by instance type | untested (T4) | works (F2-5) | none |
| `PVP_ARENA`, generic | untested (T4) | meaningless (D3), absent | none |
| `BG_AV`, `BG_AB`, `BG_WSG` | untested (T4) | works (F2-5); the map ids wait on P17 | none |
| The other 12 battleground and 16 arena rows | untested (T4); the map table was last confirmed on 2026-11-03 against wago.tools `Map` and has not been re-derived for 12.1.7 | meaningless (D3), absent | a `validate-seeds retail` run is owed |
| `SPEC_1..N` | untested (T5) | untested: one class-wide spec, so the one row matches at login and never changes (F6-3) | on Forever filed under the class (`T.SPEC_CATEGORY`), not a category of one |

## The regroup

`CATEGORY_ORDER` was `GENERAL, TRADE, PVP, QUEST, ENTERTAIN, CLASS`, then SPEC. It is now
`GENERAL, TRADE, PVP, QUEST, CLASS`, then SPEC. The labels are unchanged: General, Activities, PvP,
Questing, the class's own name, and Specialization.

- **Entertainment** (2 rows on both clients) merged into **General**. Dance and Summon Pet are things
  the outfit does when worn, not activities.
- **Questing on Forever** (1 row, Quest Turn-in) merged into **Activities** through `NS.PerClient`, so
  Forever has no Questing category. On Retail, Questing keeps its four content quests and Quest
  Turn-in.
- **Specialization on Forever** (1 row) is filed under **the class** through `T.SPEC_CATEGORY`. On
  Retail it keeps the spec rows and gains *Chosen Specializations*.
- **Moved without a merge:** Spellcast to General, Pet Battle to Activities, and Rogue: Lockpicking to
  the class. Each moved to where a player would look, and the owner's ruling limits only merges.
- **Not merged:** the class category is per class by nature (one row for a shaman or a hunter, none
  for a mage), so merging it would scatter class rows into the shared lists. Every shared category
  stays above three rows on each client, and `tests/test_triggers.lua` pins that.

Row counts after the regroup, for a druid:

| Category | Retail | WoW Forever |
|---|---|---|
| General | 10 | 11 (Spirit Regeneration) |
| Activities | 11 | 11 (Quest Turn-in; no Pet Battle) |
| PvP | 34 | 5 |
| Questing | 5 | — |
| Druid | 7 | 6 + the spec row |
| Specialization | 4 specs + Chosen Specializations | — |

## Labels

The plain-English pass renamed seven triggers: *Instance Type*, *Target*, *Boot Queue*, *Chosen
Specializations*, *Spirit Regeneration*, *Dance When Worn* and *Summon Pet When Worn*. It rewrote the
descriptions that did not say what the trigger does (Quest Turn-in, Spellcast, Chosen Specializations,
Pet Battle, Dance, Summon Pet, and the five form, Prowl and Stealth rows, which now open "Equips the
outfit when you're …"). A description whose legacy translation is still in use was left as written,
so that translation keeps showing. Those are Instance Type's, Spirit Regeneration's, Caster Form's,
Ghost Wolf's and Feign Death's. The legacy translations of *In Dungeon* and *Entertainment* (ruRU,
zhCN, zhTW) are retired with their English (`tests/test_locale.lua` `LEGACY_RETIRED`).

## Migration

Ids stay stable, so nothing is renamed. Two stored ids can now be absent on the client that holds them.
`C.MOVED` in `defaults/Triggers.lua` maps each id per client: `false` means removed, and a string names
the id it is renamed to. `core/Database.lua` step 3 (`scope = "char"`, `NS.SCHEMA_VERSION = 3`) runs
`NS.MigrateOutfitTriggers` (`modules/Outfits_Schema.lua`) once over every stored character:

- On WoW Forever an outfit on `TALENT_TREE`, and on Retail one on `SPIRIT_REGEN`, loses the trigger, its
  params and its saved state. One chat line names the outfit, so nothing is dropped silently. The
  outfit's items, icon and the rest are unchanged.
- A renamed id (none today) would be followed, and its params and saved state would move with it.
- Any other unknown id keeps the binder's existing once-a-session line, "Trigger %s is not available".

Retail and Forever keep separate SavedVariables, so each client's step only ever sees outfits saved
on that client.

## Tests

- `test_triggers`: `AUDIT_CLIENTS` pins each catalog row's clients against this table. A row must be
  verified against `VERIFIED_EVENTS` before it may register a new event. Every shared category stays
  above three rows. `C.MOVED` may remove an id only on a client the catalog leaves it off.
- `test_database`: step 3 removes a trigger that left this client from a character nobody is logged in
  on, with one chat line per outfit and the other client's id untouched. A renamed id is followed with
  its params and state.
- The family and condition suites (`test_triggers_general`, `_trade`, `_quest`, `_class`, `_pvp`,
  `_parity`) run per client. A case that drives an absent trigger skips on that client, and the parity
  table records each refile and rename.
- `test_states`: `SPIRIT_REGEN` is a state on WoW Forever only. Its demand-driven watch is the same
  code on both clients.

## Owed to the owner

- **D10 ranks:** Dire Bear Form 9634, Stealth 1785 to 1787, and Prowl 6783 and 9913 are verified
  Forever player spells in the DB2 tables. `tools/seeds/rulings_forever.json` holds them as `needs
  owner review` rejects, waiting on D10, so this audit did not add them. Accepting them is a
  per-client addition to `FORM_SPELL_STATE` and `AURA_SPELL_STATE` plus a re-ruling, and would turn
  the three *broken* verdicts into *untested*. *Ruled 2026-12-14 ("need more than just rank 1"): done
  in OR-D10, the rejects re-ruled accept citing owner ruling D10; smoke `smoke-tests.md` §40.*
- **Every *untested* verdict** has a smoke row in `smoke-tests.md` §39, one per trigger. The zone
  rows share one family and one table, so a battleground, an arena and the generic rows stand for the
  rest.
- **`validate-seeds retail`** for 12.1.7: the zone map table and the difficulty ids were last derived
  on 2026-11-15.
