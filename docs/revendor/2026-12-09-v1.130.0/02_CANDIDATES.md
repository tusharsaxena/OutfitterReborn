# 02 Candidates, LibKa0s v1.129.0 -> v1.130.0

Sources, in the command's order: `git -C ../LibKa0s log --oneline v1.129.0..v1.130.0` (26 commits);
the tag's `CHANGELOG.md` v1.130.0 block, each item's *What a consumer owes* line (LG-01 to LG-13);
the `Since` and *What changed at this version* sections of the moved majors' documents
(`docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2-docs.md` against
its v1.129.0 predecessor, `docs/api/testkit/version-73-docs.md`). The run's consumer lists are
Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/GAPS.md`: OutfitterReborn is named under G-10,
G-11, G-12, G-22 and G-23. The 3g blocker (the Options stub's `RefuseInCombat`) is not a candidate:
it was fixed in the re-vendor commit.

## Class A: reached the addon on the re-vendor alone (delivered, not offered)

- OptionsComposeMaster minor 2 (LG-03): the composed Test mode row declares `default = false`, so
  Reset all settings ends test mode without the host's stamp (the host stamp is candidate
  `reset-test-default`).
- OptionsCompose minor 22's skin tooltips (LG-05): *Use the skin's font* on the Labels tab's
  `FontGroup` now ends *The skin and its font are set on the General page > Skin.*; Font flags'
  *From skin* names *the General page > Skin*. No test or smoke row quoted the old words.
- OptionsFlow minor 4 (LG-09): the stray-row report. This addon carries no such row (3g scan).
- Kit 73 (LG-13): the prose gate skips `docs/seed-research/`, `docs/test-sim/` and
  `docs/settings-rework/`, all three present here. `Kit.expose` now carries the secret simulator
  (LG-12; the runner's own threading is candidate `kit-expose`).
- LG-01: the Sim document's corrected host contract. Docs only, and this addon hosts no Sim.

## Class B: host change required

| Id | Surface | Evidence | Files it would touch | Blast radius | Recommendation |
|---|---|---|---|---|---|
| `placement` | preview-mode *Placement outranks a visibility rule out of combat* (standard v2.129.0, G-12) | `GAPS.md` G-12 *Consumers*: "Bar.ShouldShow (modules/Bar.lua:181-185) must check Preview.IsActive() before visibilityAllows() out of combat (SF-1)"; `../WowAddonStandards/standards/standards/preview-mode.md:14` | `modules/Bar.lua` (`Bar.ShouldShow`), `tests/test_bar.lua`, `docs/settings-panel.md`, `docs/smoke-tests.md` | Changes a shipped decision (one branch) | Adopt: fixes the live defect TS-SF-1 (test mode shows nothing under *Never* or *In combat*) |
| `refuse-in-combat` | Options minor 41: `O.RefuseInCombat(kind, subject[, subject2])` (LG-07, G-37) | Tag `CHANGELOG.md` *O.RefuseInCombat*; Options doc, *What changed at this version, too: O.RefuseInCombat*; options-ui-§2 *A host confirmation is refused in combat too* (MUST from the v1.130.0 re-vendor), anti-pattern #132 | `settings/OptionsSetup.lua` (`OUTFITTERREBORN_RESET_ALL`, `NS.ShowResetAll`), `modules/Popups.lua` (`OUTFITTERREBORN_DELETE_ALL`, `P.ShowDeleteAll`), `settings/General.lua` (the two settings entry points), `tests/test_reset.lua` | Replaces host code on the settings route | Adopt: Reset all settings accepted mid-pull runs unrefused today, and Delete all's settings route refuses in its own words |
| `reset-test-default` | OptionsComposeMaster minor 2 (LG-03, G-11) | `GAPS.md` G-11 *Consumers*: "each picks up the fix on re-vendor; check that the bound test-mode set is value-based ... and add a 'Reset all settings ends test mode' test" | `settings/General.lua:94-100` (the host stamp), `tests/test_reset.lua` | Removes host code | Adopt: the stamp's test-mode half is dead; the console half stays (the composer gives that row no default) |
| `act-comment` | options-ui-§7, an act on a subsectioned tab (standard v2.129.0, G-10) | `GAPS.md` G-10 *Consumers*: "Delete all outfits… is a tab-wide act with a whole-object label, so it already complies. Optionally reword the comment" | `settings/General.lua:104-107`, `:138-140` (comments) | Comment only | Adopt: the comment calls the act part of the Outfit changes subsection, the misreading the rule now forbids |
| `doc-map-stores` | documentation-§3 names `docs/test-sim/` and `docs/settings-rework/` as frozen stores (v2.129.0, G-23) | `GAPS.md` G-23 *Consumers*: "name both stores in the Documentation map's out-of-scope sentence"; tag `CHANGELOG.md` LG-13 | `docs/ARCHITECTURE.md` (*Documentation map*, first paragraph) | Docs only | Adopt: `docs/settings-rework/` exists and is unnamed |
| `kit-expose` | Kit 73 `Kit.expose` publishes `SECRET_ERROR`, `secret`, `isSecret`, `reveal`, both installers (LG-12, G-22) | `docs/api/testkit/version-73-docs.md`; tag `testkit/framework.lua` (the revision-73 loop in `Kit.expose`); `GAPS.md` G-22 *Consumers* ("Optional cleanup at next re-vendor") | `tests/run.lua:249-252` | Tests only | Adopt: four hand-threaded lines the kit now carries |
| `needs-labels` | OptionsCompose minor 22: `spec.needs` (LG-04, G-29) | Options doc, *What changed at this version, too: needs*; options-ui-§21 *Dependent rows* (SHOULD), options-ui-§16 | `settings/OutfitBar.lua` (Labels `FontGroup` and its two `extra` rows), `locales/enUS.lua`, a test | Additive (tooltip words) | Adopt: every Labels font row dims while *Show category labels* is off and none says so |

## Class C: whole-module adoption

Moved in this range and not consumed: **Sim** (LG-01, LG-02 `panel.close = "session"`), **Callout**
(LG-10, the tag line) and **WaypointArrow** (LG-11, `sampleStrip`). All three are settled from earlier
bundles (`2026-12-08-v1.129.0/02_CANDIDATES.md`, *Class C*): no simulator, no call-out, no waypoint.
No premise moved. The rest of the settled list (Charts, Feed, ForeverDB, Glow, Role, Toast,
TooltipBlock, Verdict, Recipes, Export) did not move.

## Considered and not applicable

`O.PageHeader{ layout }` (OptionsHeader 2, LG-06): no page band here builds an AceGUI bridge; the one
`SimpleGroup` (`settings/Profiles.lua:45`) is the Profiles page's body for AceConfigDialog, not a band.
`O.Section(ctx, label, { parent })` (OptionsWidgets 48, LG-08): no bespoke editor draws its own
heading. `Kit.installSecretType(env)` and `installSecretValue(env)` (kit 73): no suite shadows `type`
on a mock or installs the secret predicate (`grep -rn "installSecretValue\|installSecretType" tests
--exclude-dir=_kit` finds only the runner's threading).
