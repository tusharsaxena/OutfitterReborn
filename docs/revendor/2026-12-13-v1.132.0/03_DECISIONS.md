# Decisions: LibKa0s v1.131.1 -> v1.132.0

Decision-maker: the run's brief (Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`, item RV-OR), on the owner's behalf, with no owner interview. This run makes no GitHub writes, so a decline is recorded here with its would-be issue rather than filed.

| Candidate | Class | Decision | Would-be issue |
|---|---|---|---|
| LK-138 real-name guard over test mode | B | **adopt** (RV-OR commit): a `tests/test_preview.lua` case runs a whole test session, bar and docked window, every sample tooltip opened, under `T.guardRealName` installed before load | none |
| `Sim.SampleYou` / `SampleYouAs` | B | **not applicable**: no test or sim path draws the player's name. The grep for `UnitName("player")`, `UnitFullName`, `GetRealmName`, `GetNormalizedRealmName`, `CharacterKey`, `RealmKey` outside `libs/` and `tests/_kit/` finds only `modules/Triggers_Params.lua:326` (the trigger editor's capture of a *target's* realm, a live path, not test or sim) and its fixture `tests/test_triggers_general.lua:258`. Test mode draws `defaults/PreviewOutfits.lua`'s "Test Outfit N" samples; the addon has no sim | none |
| `W.Fold` / `spec.minimize` | B | **not now**: left to the batch's follow-up issue for the minimize mark's per-addon HUD rollout | `state:triaged`, `severity:low`, "Adopt LibKa0s W.Fold and the stock minimize mark on the outfit window and bar (v1.132.0)" |
| `W.FramePick` | B | **never** (no feature anchors to another frame) | `state:will-not-do`, `severity:low`, "LibKa0s FramePick: no frame-anchoring feature in Outfitter Reborn" |
| OptionsTabs `muted` | B | **not now**: no tab here stands for a section with its own off switch | `state:triaged`, `severity:low`, "Consider OptionsTabs muted tabs (v1.132.0)" |

Nothing left unreached.
