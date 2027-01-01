# OutfitterReborn: release checklist, 2027-01-02

Last release: 2.2.0-release (2026-12-26), 90 commits since, merges included. HEAD ef6f9bca on feat/2026-12-30-pre-release. Moment: check. Standard v2.154.0.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0; on feat/2026-12-30-pre-release |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:49 v1.152.0 = newest remote tag v1.152.0; byte identity passed in the commit gate (B4) |
| releasing-§2.B3 | Standard reference current | pass | TOC X-Standard, README badge and CLAUDE.md section present; both quirks stamps v2.154.0 = current |
| releasing-§2.B4 | Four-suite battery | pass | The gate at HEAD ef6f9bca, in a clone of that commit: Total: 0 warnings / 0 errors in 218 files; Retail 1853 passed, 0 failed, 84 skipped, 1937 total (4 shards); Forever 1881 passed, 0 failed, 56 skipped, 1937 total (4 shards). The battery, docs/automated-tests/20270101-034127 for 2.3.0, still covers the tree (`holds --step tests` prints `holds`): only documents changed since |
| releasing-§2.B5 | Interface numbers current | pass | OutfitterReborn.toc:1 `120107, 16001`, shape matches Clients Retail · Forever; Retail 120107 = `retail=120107`, worked out by the chain, not confirmed by the owner; Forever 16001 = clients-§1 and `forever=16001`; badges match |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md and docs/forever-quirks.md present, both stamped v2.154.0 |
| releasing-§2.B7 | Loads clean on each client | pass | REL-LOAD-1, docs/smoke-tests.md:1308: "Retail: owner reported pass (2027-01-01); Forever: owner reported pass (2027-01-01)", both after 2.2.0-release (2026-12-26) |
| releasing-§2.B8 | No smoke debt since the last release | pass | `smoke.blocking` is empty. All 25 checks that blocked at cef3ca4 now read "pass (the owner's word, 2027-01-01)" (below) |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/OutfitterReborn --state open --label bug` with severity:critical and severity:high: both empty |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | NS.SCHEMA_VERSION is 3 at the tag and at HEAD (core/Database.lua:6). The diff of core/Database.lua only adds debug lines and a profile-deleted callback; no migration step was added |
| releasing-§2.B11 | Changed hot paths have a fresh capture | block (waived by the owner 2027-01-01: "skip perf", no further reason given) | The player `UNIT_AURA` scan changed after the newest capture (docs/perf-analysis/20261210-121303, 2026-12-10): `readAuras` modules/States.lua:240 and `S.Set` :147, and the trigger dispatch behind it, modules/Triggers_Binder.lua:167 (below). The waiver is in the attempt file |
| releasing-§2.B12 | Version named everywhere | owed | Read after the bump |
| releasing-§2.B13 | No doc drift outside the README | pass | The sync-docs analysis was run over the whole addon again on 2027-01-02. What it found wrong in the live docs is fixed in the commits named below the table |
| releasing-§2.B14 | CurseForge page matches the repo | owed | docs/curseforge.json exists; published (X-Curse-Project-ID 1698220). After the bump: `/dev-copilot:wow-update-curseforge-project apply` |
| releasing-§2.B15 | Test and sim data re-looked at | pass | The battery's ANALYSIS.md, *Preview and simulation data*: Deferred, two P2 rows the owner ruled `leave`. No P1 open (docs/test-sim/2026-12-31-3/03_FIX_LIST.md) |
| releasing-§2.B16 | README passes the README check | pass | No finding. Its changed lines were read against the code. 198 lines, Usage 1415 words (cap 1500), no sub-section over 300 |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | docs/audits/2026-12-31-2 (standard v2.154.0): 2 MUST rows, both Low |
| releasing-§2.B18 | The log explains a bug, no unsafe debug line | pass | docs/debug-coverage/2026-12-31-3: "Nothing to fix"; `holds --step debug` prints `holds`. Its one library row, L-1, is under W7 |
| releasing-§2.W1 | Older smoke debt | warn | 39 older checks not cleared by the helper's count, and more it cannot read (below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | pass | No open issue of any kind on GitHub |
| releasing-§2.W3 | Screenshots older than the look | warn | Newest media/screenshots commit 2026-12-27. Later commits changed the look (below). Showcase: captured at 1f475e6 (2026-12-12), 63 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | `nothing_for_players` false: core/, modules/, settings/, defaults/, locales/ and libs/ changed |
| releasing-§2.W5 | Seed lists checked against the current build | pass | `seeds.py status`: retail CURRENT 12.1.7.71586, forever CURRENT 1.60.1.71619 |
| releasing-§2.W6 | Open MUST deviations graded Low | warn | 1: OR-21, the outfit search runs on its own timer instead of the library stepper (modules/Optimize_Genetic.lua:341); the owner ruled `leave` on 2026-12-31 |
| releasing-§2.W7 | Noisy debug output and small gaps | warn | 2 small gaps and 1 library row, below. Lines: 171 in a normal session, 1 in a steady state of 100 passes, 55 in the report |

## What changed since the last record (2027-01-01, at 43c1ac33)

Only documents. Every row but B1, B4, B13 and B16 is carried, and the facts behind them were read again for this record.

- ef6f9bc Docs: last sync before 2.3.0 (README named no Tool window scale; the skin default on WoW Forever)

## The last docs sync

- docs/schema.md and docs/settings-panel.md gave one default skin; it is `forever` on WoW Forever and `ka0s` on Retail (defaults/Profile.lua:55).
- README.md did not name Tool window scale (settings/General.lua:162).
- Note, not a finding: T.IsPseudo is called by tests only.

# The lists of the last record, carried

Where these name a count, a line or a HEAD, they speak of 43c1ac33.

Verdict: ready. B11 is waived by the owner. No question in the attempt file is open.

No id in the fetched list is missing from the command or new to it, and none of the command's descriptions is stale.

## B4: the commit gate at 43c1ac3

| Command | Result |
|---|---|
| `ka0s-bounded lua tests/run.lua` | 1853 passed, 0 failed, 84 skipped, 1937 total |
| the same with `KA0S_KIT_CLIENT=forever` | 1881 passed, 0 failed, 56 skipped, 1937 total |
| each with `--jobs 4` (CLAUDE.md says `auto`; this run was held to 4) | the same figures, 4 shards |
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 218 files |
| `python3 -m pytest -q tools/seeds` | 17 passed |

The battery's perf suite ran under the Retail profile, so WoW Forever's two ammo picker budgets are not in it.

## B8: the smoke checks new since 2.2.0-release, all cleared

The 25 below were recorded as passed in 5d3a856 and 7a77b54, on the owner's word of 2027-01-01.

| Check | Where | State | Why it counts | What it checks |
|---|---|---|---|---|
| FF-OR-15 | docs/smoke-tests.md:1134 | cleared, 2027-01-01 | new id | the Tool window scale tooltip and the five windows it names |
| TSM-OR-14 | docs/smoke-tests.md:1246 | cleared, 2027-01-01 | new id | `/or test full`: the window scrolls to Test Outfit 18, the bar holds eighteen, a long name stays on one line |
| TSM-OR-15 | docs/smoke-tests.md:1247 | cleared, 2027-01-01 | new id | `/or test empty`, a swap to full, then `/or test` |
| FX-OR-1 | docs/smoke-tests.md:1256 | cleared, 2027-01-01 | new id | `/or diagnostics` with Copy at once, and a disable while it writes |
| FX-OR-2 | docs/smoke-tests.md:1257 | cleared, 2027-01-01 | new id | long outfit and item names end in an ellipsis |
| FX-OR-3 | docs/smoke-tests.md:1258 | cleared, 2027-01-01 | new id | the test bar stays beside a rescaled window |
| SET-OR-1 | docs/smoke-tests.md:1267 | cleared, 2027-01-01 | new id | Outfit window scale, in and out of a fight |
| SET-OR-2 | docs/smoke-tests.md:1268 | cleared, 2027-01-01 | new id | Outfit window opacity |
| SET-OR-3 | docs/smoke-tests.md:1269 | cleared, 2027-01-01 | new id | the reworded General > Behavior rows |
| SET-OR-4 | docs/smoke-tests.md:1270 | cleared, 2027-01-01 | new id | the Outfit Bar page's General tab |
| SET-OR-5 | docs/smoke-tests.md:1271 | cleared, 2027-01-01 | new id | the reworded Layout tab |
| SET-OR-6 | docs/smoke-tests.md:1272 | cleared, 2027-01-01 | new id | the Outfit Window page's layout |
| SET-OR-7 | docs/smoke-tests.md:1273 | cleared, 2027-01-01 | new id | defaults in the tooltips |
| SEED-OR-1 | docs/smoke-tests.md:1283 | cleared, 2027-01-01 | new id | Hyjal Summit puts the 20 player raid outfit on (WoW Forever only, once the raid is open to you) |
| DBG-OR-1 | docs/smoke-tests.md:1293 | cleared, 2027-01-01 | new id | log lines for wearing an outfit |
| DBG-OR-2 | docs/smoke-tests.md:1294 | cleared, 2027-01-01 | new id | log lines for a trigger |
| DBG-OR-3 | docs/smoke-tests.md:1295 | cleared, 2027-01-01 | new id | log lines for edits, swaps by hand and equipment sets |
| DBG-OR-4 | docs/smoke-tests.md:1296 | cleared, 2027-01-01 | new id | log lines for the window, the bar, the bank and a search |
| DBG-OR-5 | docs/smoke-tests.md:1297 | cleared, 2027-01-01 | new id | log lines for login and profiles |
| DBG-OR-6 | docs/smoke-tests.md:1298 | cleared, 2027-01-01 | new id | the settings and worn outfits in `/or diagnostics` |
| DBG-OR-7 | docs/smoke-tests.md:1299 | cleared, 2027-01-01 | new id | a quiet log while nothing changes |
| DBG-OR-8 | docs/smoke-tests.md:1300 | cleared, 2027-01-01 | new id | log lines for refusals |
| D2 | docs/smoke-tests.md:92 | cleared, 2027-01-01 | its line was reworded since the tag | `/or diagnostics` shows ten sections and no error |
| RB4 | docs/smoke-tests.md:356 | cleared, 2027-01-01 | its line was reworded since the tag | the Layout tab: vertical, icons per line, padding, spacing, growth |
| FS1-9 | docs/smoke-tests.md:543 | cleared, 2027-01-01 | its line was reworded since the tag | turning off the outward flyouts gives Blizzard's own back |

The helper reads 21 of them; FF-OR-15, D2, RB4 and FS1-9 were read from the file. Two notes, neither of which blocks:

- D2, RB4 and FS1-9 hold their result in a fourth cell under a three-column header, which GitHub does not show.
- SEED-OR-1 asks for the third value of `GetInstanceInfo()` (242 or 255). Its result does not say which.

Cleared earlier: FF-OR-13 and FF-OR-14 (docs/smoke-tests.md:1132, :1133), S2 (:68), RB3 (:355), R3S4 (:393), R3W1 (:437),
OR4-3 (:955) and OR4-7 (:959).

## B11: the hot paths

**Changed, and why the row blocks without the waiver.** docs/performance.md:20 calls the aura scan the hottest path. All of this code runs
in normal play; only the text of the new lines waits for logging to be on.

- `readAuras` (modules/States.lua:240), run by the `UNIT_AURA` handler `onAura` (:317) through `scanAuras`: one new
  comparison per scan, and a debug call when the auras turn unreadable or readable again. In combat the scan runs at most
  once every 2 seconds.
- `S.Set` (modules/States.lua:147): a table lookup and a debug call each time a state turns on or off.
- `B.Dispatch` (modules/Triggers_Binder.lua:167), which each state edge and trigger event reaches: it clears `ctx.why`,
  and it traces an answer only while logging is on.
- `Cond.HAS_BUFF` (modules/Triggers_CondGeneral.lua:109), read after each scan: its three guards run from a list.
- `set` (modules/PlayerState.lua:48), at the start and end of combat, death and a spec change: one debug call.

The changes are small, and the offline perf suite is green, but releasing-§2.B11 has no exception for a small change and
says the offline suite does not stand in for a capture. The owner waived B11 for this release on 2027-01-01.

**Not a hot path.**

- modules/Dock.lua and modules/Bar.lua: the window's scale and opacity, the reasons for a hidden window or bar, the test
  place. The `OnUpdate` handler `followTick` in Dock.lua is outside the diff.
- modules/States_Zone.lua, modules/Companion.lua, core/SecureQueue.lua, modules/Equip.lua, modules/OutfitStack.lua and
  its Watch, and the other modules: a zone move, a pet, or an equipment change, not a combat event or a frame.
- No tooltip fill changed: modules/Tooltips.lua is not in the diff.
- libs/LibKa0s/: no line of the diff names an `OnUpdate`, an event registration or a tooltip hook. The changed Charts,
  Verdict, Stepper and TooltipBlock files belong to libraries this addon does not use.

**Files changed since the tag (81).** Own (49): core/Bus.lua, core/Database.lua, core/DebugLogSetup.lua, core/LifecycleSetup.lua, core/OutfitterReborn.lua, core/SecureQueue.lua, core/WidgetsSetup.lua, defaults/PreviewOutfits.lua, defaults/Profile.lua, defaults/TriggerData.lua, locales/enUS.lua, locales/enUS_Window.lua, modules/Bank.lua, modules/Bar.lua, modules/Bar_Buttons.lua, modules/Bar_Chrome.lua, modules/Commands.lua, modules/Companion.lua, modules/Diagnostics.lua, modules/Dialog_Outfit.lua, modules/Dock.lua, modules/Equip.lua, modules/Equip_Changes.lua, modules/EquipmentManager.lua, modules/Optimize.lua, modules/Optimize_Genetic.lua, modules/OutfitStack.lua, modules/OutfitStack_Watch.lua, modules/Outfits.lua, modules/Outfits_Seed.lua, modules/PlayerState.lua, modules/Preview.lua, modules/QuickSlots_Ammo.lua, modules/States.lua, modules/States_Zone.lua, modules/Triggers.lua, modules/Triggers_Binder.lua, modules/Triggers_CondGeneral.lua, modules/Triggers_CondQuest.lua, modules/Triggers_CondTrade.lua, modules/Triggers_Families.lua, modules/UIDialogs.lua, modules/Window.lua, modules/Window_ListModel.lua, modules/Window_Rows.lua, settings/General.lua, settings/OutfitBar.lua, settings/OutfitWindow.lua, settings/Slash.lua.

Vendored (32): libs/LibKa0s/CalloutSettings.lua, libs/LibKa0s/Charts.lua, libs/LibKa0s/ChartsHeatmap.lua, libs/LibKa0s/ChartsRender.lua, libs/LibKa0s/DebugLog.lua, libs/LibKa0s/DebugLogWindow.lua, libs/LibKa0s/ExportWindow.lua, libs/LibKa0s/IconBrowser.lua, libs/LibKa0s/Options.lua, libs/LibKa0s/OptionsAppearance.lua, libs/LibKa0s/OptionsCompose.lua, libs/LibKa0s/OptionsComposeMaster.lua, libs/LibKa0s/OptionsDefaultLine.lua, libs/LibKa0s/OptionsSkinPicker.lua, libs/LibKa0s/OptionsWidgets.lua, libs/LibKa0s/OptionsWindowTab.lua, libs/LibKa0s/PerfPanel.lua, libs/LibKa0s/SimPanel.lua, libs/LibKa0s/SimPanelRender.lua, libs/LibKa0s/StepperIndex.lua, libs/LibKa0s/TooltipBlockRoles.lua, libs/LibKa0s/Verdict.lua, libs/LibKa0s/VerdictCollect.lua, libs/LibKa0s/VerdictConstants.lua, libs/LibKa0s/VerdictFacts.lua, libs/LibKa0s/VerdictScore.lua, libs/LibKa0s/VerdictSettings.lua, libs/LibKa0s/WaypointArrowSettings.lua, libs/LibKa0s/WidgetsCopyWindow.lua, libs/LibKa0s/WidgetsMarker.lua, libs/LibKa0s/WidgetsSaveBox.lua, libs/LibKa0s/WidgetsToolScale.lua.

## B13: what was checked

- Path, line and symbol citations in the comments of every own `.lua`, `.xml` and `.toc` file, `.luacheckrc` and
  `.pkgmeta`. What does not resolve here names the legacy Outfitter, Blizzard's or another addon's files, or another repo.
- Links and paths in README.md, CLAUDE.md, DEPENDENCIES.md and the live files of docs/, outside the vendored quirks blocks.
- The documentation map against docs/, in both directions; module-map.md against every own Lua file.
- Counts: 36 slash verbs, 15 key bindings, 23 messages, 6 translations, all as the docs say.
- Published names nothing reads: the rest are library stubs, `NS.API.v1` members or names the tests use.
- docs/debug.md, docs/performance.md and docs/testing.md against the code changed after the last docs commit (c641092).

docs/test-cases.md and the badge say 1936 where the runner says 1937, because the inventory lists its one skipped case
apart. The suite accepts that.

## B16: the README check

| Part | Words |
|---|---|
| Lead | 0 |
| Getting started | 238 |
| The outfit window | 205 |
| The outfit menu | 156 |
| Triggers | 78 |
| The outfit bar | 136 |
| Minimap button, broker and keys | 191 |
| Test mode and skins | 128 |
| WoW Forever | 239 |
| Configuration line (README.md:93) | 26 |
| Total | 1397 |

No table in Usage, no numbered list, no angle-bracket placeholder; LICENSE and docs/automated-tests/RESULTS.md are tracked.
Every player-facing verb is named, and the badges match the TOC and docs/test-cases.md.

## B17 and W6: the newest audit

| Row | Grade | State |
|---|---|---|
| OR-24, three surfaces without a frame budget | Low | closed by 99fc618; read at tests/perf.lua:687, :753 and :801, and docs/performance.md:187 to :191 |
| OR-21, the search's own timer | Low | open, `leave` |

## W1: older smoke checks not cleared

- Icon styling: ISF-OR-1, ISF-OR-2, ISF-OR-3, ISF-OR-4, GLYPH-1, SM-IC-OR-1, SM-IC-OR-2, SM-IC-OR-3, SM-IC-OR-4, SM-IC-OR-5, SM-IC-OR-6.
- Flyouts, ammo and taint: FLY-TAINT-1, AMMO-1, AMMO-2, AMMO-3, AMMO-4, AMMO-5, AMMO-6, TAINT-1.
- Older re-vendors and performance: SM-RV124A-OR-1, SM-RV124A-OR-2, SM-RV124A-OR-3, PF-S-OR1.
- Review and audit fixes: T-2a, T-2b, T-2c, T-3a, T-3b, T-3c, T-4, R-1, R-2, R-3, R-4, R-5, R-6, R-7, R-8, R-9.

The helper cannot read these:

- 15 more with a blank Result cell: FB1 to FB3 (docs/smoke-tests.md:664), MS1 to MS4 (:679), T-5.1 and T-5.2 (:804),
  S1.5a to S1.5f (:813).
- Most rows of sections 1 to 9 and 11 to 25 are in tables with no Result column. The Sign-off table (:38) names a few as
  passed; its full first pass still reads "Not run yet".

## W3: commits after the newest screenshot that change the look

- 7968bb9, two new rows on Outfit Window > Character sheet; 9645432, a new row on General > Window.
- 564acfe, 8b135c8, 58e170d, ef6901d: a renamed tab and reworded labels.
- abc1254: a long name in the outfit window ends in an ellipsis.

## W7: what the debug check left

- No line when the Cooking trigger's pet is not owned (modules/Triggers_CondTrade.lua:184).
- No line when Delete all outfits is refused in combat (modules/Popups.lua:81, :135).
- L-1, the library's open timer builds its text while logging is off (libs/LibKa0s/DebugLogTiming.lua:145). The fix belongs
  in LibKa0s: the owner said yes to reporting it, and cd1ef7d records it as filed. It is still there in v1.152.0.

## Commits since 2.2.0-release, without merges

- 43c1ac3 2027-01-01 Record release checklist 2027-01-01
- 7a77b54 2027-01-01 Smoke tests: FF-OR-15's result in its own cell
- 5d3a856 2027-01-01 Smoke tests: the open release checks passed, the owner's word 2027-01-01
- da6ba0b 2027-01-01 Pre-release: the owner waives the in-game capture for this release, 2027-01-01
- ede8b7c 2027-01-01 Record release checklist 2027-01-01
- cef3ca4 2027-01-01 Record automated tests 20270101-034127 for 2.3.0
- e968554 2027-01-01 Test and sim mode re-look, the third of 2026-12-31: nothing to fix
- 600f3b9 2027-01-01 Debug coverage: the third 2026-12-31 check, nothing to fix
- 85e12b6 2027-01-01 DC-1 + DC-2: log why an outfit is refused, and a missing pet or ammo
- 99fc618 2026-12-31 OR-24: check the frame budgets of the held test states, the progress dialog and the ammo picker
- 5c4a0b7 2026-12-31 Audit against standard v2.154.0: 2 Low deviations, both already ruled on, 0 blocking
- 3f8bbfc 2026-12-31 Docs: refresh the standard reference to v2.154.0
- f7d3b7f 2026-12-31 Pre-release: the owner's answers to the last list, 2026-12-31
- c641092 2026-12-31 Docs: say 15 key bindings in four comments, and the bar's new scale message
- 52b7c87 2026-12-31 Test and sim mode re-look, the second of 2026-12-31: nothing to fix
- 87cdac7 2026-12-31 Debug coverage: the second 2026-12-31 check, two minor findings
- 03ac630 2026-12-31 Review the settings panel again: nothing to ask
- de9b346 2026-12-31 DEAD:modules/UIDialogs.lua:D.lastClose: remove the unused published name
- a5a3807 2026-12-31 DEAD:modules/Triggers_Families.lua:F.GUARDS: remove the unused published name
- 9aa8beb 2026-12-31 DEAD:modules/Equip.lua:E.GATES: remove the unused published name
- ed3d185 2026-12-31 DEAD:modules/Bar_Chrome.lua:Bar.CONTROL: remove the unused published name
- 4269ca4 2026-12-31 DEAD:modules/Bar.lua:Bar.QUADRANT: remove the unused published name
- c5a915d 2026-12-31 DEAD:modules/Bar.lua:Bar.BAR_FADE: remove the unused published name
- 9ea478d 2026-12-31 SIM:2026-12-31:TS-2: keep the test bar beside a rescaled window
- 5bf4f92 2026-12-31 Audit against standard v2.153.1: 2 Low deviations, 0 blocking
- 341f081 2026-12-31 Pre-release: the owner's answers to the second list, 2026-12-31
- d4d5ad5 2026-12-31 SB-SET: re-vendor LibKa0s v1.152.0, with no save box on settings pages
- 7cbbd5f 2026-12-31 README: name swimming, not fishing, as a trigger that changes outfits
- a603015 2026-12-31 Docs: finish the sync after the settings, debug and sim work
- f590997 2026-12-31 Docs: part of the sync after the 2026-12-31 settings, debug and sim work
- 17011e4 2026-12-31 SIM-OR: Re-look at test mode, and pin the window's scale and opacity in it
- d836f78 2026-12-31 Debug coverage: the 2026-12-31 check, nothing to fix
- 9a0960d 2026-12-31 Debug coverage: waive an AceTimer field in the new suite (subject shortened)
- 9ad509a 2026-12-31 Debug coverage: build DC-1 to DC-21 of the 2026-12-30 check
- f8de3b4 2026-12-31 Seeds (forever): add Hyjal Summit's ids to the 20 player raids (1.60.1.71619)
- 7c2b965 2026-12-31 Seeds (retail): re-validated against 12.1.7.71586 (2026-12-30)
- 3d1c295 2026-12-31 Review the settings panel again after the changes
- c910994 2026-12-31 Raise the /or list ceiling for the two new settings
- b9b15d3 2026-12-31 Close the settings review of 2026-12-30
- a4bb4fd 2026-12-31 Say the default in every tooltip, and one pattern for Defaults
- 58e170d 2026-12-31 Shorten three labels on Outfit Window > Character sheet
- 8b135c8 2026-12-31 Reword the Outfit Bar's Layout tab
- 564acfe 2026-12-31 Name the Outfit Bar page's first tab General
- ef6901d 2026-12-31 Reword three settings on General > Behavior
- 4477771 2026-12-31 Write down what stays fixed in the settings panel doc
- 7968bb9 2026-12-31 Add a scale and an opacity for the outfit window
- bf6b7ca 2026-12-31 Record the rulings on the settings review
- d580306 2026-12-31 DEAD:modules/Triggers_Binder.lua:B.__gate: Remove an unused public name
- 6882287 2026-12-31 DEAD:modules/Triggers_Families.lua:F.__hsv: Remove an unused public name
- 3683af7 2026-12-31 DEAD:modules/Equip_Changes.lua:Opt.Classify: Remove an unused public name
- 2d087d3 2026-12-31 DEAD:modules/Equip_Changes.lua:Opt.FindSlot: Remove an unused public name
- 2e03d51 2026-12-31 DEAD:modules/Equip_Changes.lua:Unique.RankOf: Remove an unused public name
- abc1254 2026-12-31 SIM:2026-12-30:TS-3: Keep a long name on one line in the outfit window
- 31efb4d 2026-12-31 OR-20: Write a long diagnostics report over a few frames
- 6c90d44 2026-12-31 OR-23: List what stays fixed by design in the settings panel doc
- cbd1f6c 2026-12-31 OR-19: Note every module that must load after another in the TOC
- 2adbd4f 2026-12-31 OR-22: Correct the list of dated folders in the documentation map
- 8bedca1 2026-12-31 Re-vendor LibKa0s v1.151.0
- cd1ef7d 2026-12-31 Pre-release: LibKa0s findings filed upstream
- 402673c 2026-12-31 Pre-release: the owner's answers of 2026-12-31
- d1f1a34 2026-12-31 Record release checklist 2026-12-31
- 8937e46 2026-12-30 README: name the PvP Flagged trigger on WoW Forever
- 9c2b04b 2026-12-30 Sync docs with the code: test kit 84, timing lines, held test states
- aef0021 2026-12-30 SIM-OR: test mode can hold a full list or an empty one
- 96fe0b9 2026-12-30 Check debug coverage: 21 findings, 11 blocking, for the owner
- 50ffed7 2026-12-30 Seeds (retail): froze 12.1.7.71586 (2026-12-30), 33 questions for the owner
- 9351b2f 2026-12-30 Seeds (forever): re-validated against 1.60.1.71619 (2026-12-30)
- ab7dd79 2026-12-30 Review the settings panel: 7 questions for the owner
- 6cebfc2 2026-12-30 Audit against standard v2.153.1: 5 Low deviations, 0 blocking
- e6ad2a9 2026-12-30 Re-vendor LibKa0s v1.150.0
- ab1c4ac 2026-12-30 Docs: quirks catalog at standard v2.153.1, with the right AbbreviateNumbers call
- 2108bc5 2026-12-29 R2-OR: re-vendor LibKa0s v1.149.0 and name this addon's own tool windows
- 9abe65c 2026-12-29 Smoke: the owner passed the 2 checks of the 2026-12-28 issue batch
- 9645432 2026-12-28 RV-OR: re-vendor LibKa0s v1.148.0 and add Tool window scale
- a3cbe40 2026-12-28 Link the README's License, Standard and Tests badges (LibKa0s#174)
- 249969f 2026-12-27 Re-vendor LibKa0s v1.145.0: no change in game
- 22f1bc5 2026-12-27 Re-vendor LibKa0s v1.144.0: WebP is binary, no change in game
- 4ea6eea 2026-12-27 Showcase: publish to CurseForge
- 4cf6df5 2026-12-27 Showcase: render the deck
- 6220ce6 2026-12-27 Re-vendor LibKa0s v1.143.0: no visible change
