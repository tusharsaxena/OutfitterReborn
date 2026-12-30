# OutfitterReborn: release checklist, 2026-12-31 (check)

Standard v2.153.1. HEAD 8937e46 on feat/2026-12-30-pre-release. Last release 2.2.0-release (2026-12-26), 27 commits since, 19 without merges.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty (record left out); `git rev-list --count HEAD..origin/master` 0 after `git fetch`; on feat/2026-12-30-pre-release |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:49 v1.150.0 = newest remote tag v1.150.0; byte identity passed in the commit gate (B4) |
| releasing-§2.B3 | Standard reference current | pass | TOC X-Standard, README badge and CLAUDE.md section present; both quirks stamps v2.153.1 = current |
| releasing-§2.B4 | Four-suite battery | block | Commit gate green at 8937e46 (figures below). No battery: `holds --step tests --version 2.3.0` prints "there is no release battery for 2.3.0 under docs/automated-tests/". Held back for the 11 blocking debug questions (B18) |
| releasing-§2.B5 | Interface numbers current | pass | OutfitterReborn.toc `120107, 16001`, shape matches Clients Retail · Forever; Retail 120107 = `retail=120107`, worked out by the chain, not yet confirmed by the owner; Forever 16001 = clients-§1; badges match |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md and docs/forever-quirks.md present, both stamped v2.153.1 |
| releasing-§2.B7 | Loads clean on each client | block | REL-LOAD-1, docs/smoke-tests.md:1254: Retail and Forever both passed 2026-12-25, one day before `2.2.0-release` (2026-12-26). Each needs a date on or after the tag |
| releasing-§2.B8 | No smoke debt since the last release | block | Blank: FF-OR-15 (docs/smoke-tests.md:1133), TSM-OR-14 (:1245), TSM-OR-15 (:1246). No Result line: D2 (:91). The helper lists only the two TSM rows; see below |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/OutfitterReborn --state open --label bug` with severity:critical and severity:high: both empty |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | NS.SCHEMA_VERSION is 3 at the tag and at HEAD (core/Database.lua:6); no migration file changed |
| releasing-§2.B11 | Changed hot paths have a fresh capture | n/a | No hot path changed since the tag; every changed file was judged from its diff (below) |
| releasing-§2.B12 | Version named everywhere | owed | Read after the bump |
| releasing-§2.B13 | No doc drift outside the README | block | Seven findings with an open question and two with none (below) |
| releasing-§2.B14 | CurseForge page matches the repo | owed | docs/curseforge.json exists; published (X-Curse-Project-ID 1698220). After the bump: `/dev-copilot:wow-update-curseforge-project apply` |
| releasing-§2.B15 | Test and sim data re-looked at | block | The re-look ran today and left no P1 (docs/test-sim/2026-12-30/03_FIX_LIST.md), but its record belongs in the release battery's ANALYSIS.md, and there is no battery yet (B4) |
| releasing-§2.B16 | README passes the README check | block | One finding: README.md:13 and :99 say a cast of the fishing line changes the outfit; defaults/Triggers.lua:227 says the trigger never equips. Usage 1385 words, largest sub-section 239, in budget |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | docs/audits/2026-12-30 (standard v2.153.1): 5 MUST rows, all Low |
| releasing-§2.B18 | The log explains a bug, no unsafe debug line | block | docs/debug-coverage/2026-12-30/ still covers the tree (`holds`); 11 blocking rows open, DC-1 to DC-11 (below) |
| releasing-§2.W1 | Older smoke debt | warn | 39 older checks not cleared by the helper's count, and more it cannot read (below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | pass | No open issue of any kind on GitHub |
| releasing-§2.W3 | Screenshots older than the look | warn | Newest media/screenshots commit 2026-12-27. Since then 9645432 added a settings row (Tool window scale). Showcase: captured at 1f475e6 (2026-12-12), 38 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | `nothing_for_players` false: core/, modules/, settings/, defaults/, locales/ and libs/ changed |
| releasing-§2.W5 | Seed lists checked against the current build | pass | `seeds.py status`: retail CURRENT 12.1.7.71586, forever CURRENT 1.60.1.71619. The Retail bundle is frozen but not ruled: 33 seed questions are open (16 Retail, 17 Forever) |
| releasing-§2.W6 | Open MUST deviations graded Low | warn | 5: OR-19 load-order notes in the TOC, OR-20 long report in one frame, OR-21 search off the library stepper, OR-22 documentation map, OR-23 Fixed by design list |
| releasing-§2.W7 | Noisy debug output and small gaps | warn | 10 open rows: 8 missing (DC-12 to DC-18, DC-21), 2 noise (DC-19, DC-20), listed below. Lines: 58 in a normal session, 100 in a steady state of 100 passes, 114 in the report |

Verdict: blocked by B4, B7, B8, B13, B15, B16, B18; and by 77 open questions in the attempt file that change files or block the release (named in 02_OWED.md).

No id in the fetched list is missing from the command or new to it, and none of the command's descriptions is stale.

## B4: the commit gate at 8937e46

| Command | Result |
|---|---|
| `ka0s-bounded lua tests/run.lua` | 1804 passed, 0 failed, 83 skipped, 1887 total |
| the same with `KA0S_KIT_CLIENT=forever` | 1831 passed, 0 failed, 56 skipped, 1887 total |
| each with `--jobs auto` | the same figures, 16 shards |
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 217 files |
| `python3 -m pytest -q tools/seeds` | 17 passed |

## B8: the smoke checks new since 2.2.0-release

| Check | Where | State | Why it counts |
|---|---|---|---|
| FF-OR-13, FF-OR-14 | docs/smoke-tests.md:1131, :1132 | cleared 2026-12-29 | new id |
| FF-OR-15 | docs/smoke-tests.md:1133 | blank | new id |
| TSM-OR-14 | docs/smoke-tests.md:1245 | blank | new id |
| TSM-OR-15 | docs/smoke-tests.md:1246 | blank | new id |
| S2 | docs/smoke-tests.md:67 | cleared 2026-12-10, in its first cell | its line was reworded by 9c2b04b |
| D2 | docs/smoke-tests.md:91 | no Result line | its line was reworded by 9c2b04b |

`prerelease.py` does not see FF-OR-13 to FF-OR-15, because their first cell holds words after the id, nor S2 and D2,
because their table has no Result column. They were read from the file and from
`git diff 2.2.0-release..HEAD -- docs/smoke-tests.md`. D2's text only went from seven report sections to eight.

## B11: the files changed since the tag

No change adds or edits an `OnUpdate` handler, a combat event handler or a tooltip fill that this addon runs.

- modules/Bar.lua and modules/Dock.lua: only `onPreviewChanged`, which runs when test mode starts, ends or swaps. The
  `OnUpdate` in Dock.lua is outside the diff.
- modules/Preview.lua, defaults/PreviewOutfits.lua, modules/Window_ListModel.lua, settings/Slash.lua: test mode's
  samples and its two new words. core/Bus.lua, core/WidgetsSetup.lua: comments.
- settings/General.lua, defaults/Profile.lua, locales/: the Tool window scale row and its text.
- libs/LibKa0s/TooltipBlockRoles.lua adds tooltip lines (`Header`, `Gap`, `Hint`), and the Charts, Verdict and Stepper
  files changed too, but no file of this addon uses those four libraries.
- libs/LibKa0s/OptionsSkinPicker.lua: its `OnUpdate` is outside the diff. The other library files are settings and tool
  windows.

All 42 files are in facts.json, `hot_paths.files`.

## B13: doc drift outside the README

The docs step analyzed the whole tree today at 9c2b04b. Since then only README.md and the attempt file changed, so its
findings were checked again at HEAD and stand.

| Finding | Where | Question |
|---|---|---|
| `Unique.RankOf` is never used | modules/Equip_Changes.lua:191 | `DEAD:modules/Equip_Changes.lua:Unique.RankOf` |
| `Opt.FindSlot` is never used | modules/Equip_Changes.lua:270 | `DEAD:modules/Equip_Changes.lua:Opt.FindSlot` |
| `Opt.Classify` is never used | modules/Equip_Changes.lua:395 | `DEAD:modules/Equip_Changes.lua:Opt.Classify` |
| `F.__hsv` is never used | modules/Triggers_Families.lua:143 | `DEAD:modules/Triggers_Families.lua:F.__hsv` |
| `B.__gate` is never used | modules/Triggers_Binder.lua:112 | `DEAD:modules/Triggers_Binder.lua:B.__gate` |
| The documentation map leaves out docs/pre-release-checklist/ and names docs/investigations/, which does not exist | docs/ARCHITECTURE.md:248 | `OR-22` |
| docs/debug.md says the report lists only the settings that differ; today it lists all of them as nil | docs/debug.md:80 | `DEBUG:missing:diagnostics:settings` |
| Four comments say 14 key bindings; there are 15 | core/LifecycleSetup.lua:138, tests/test_disabled.lua:35, :568, tests/test_api.lua:350 | none |
| Six published names nothing reads: `Bar.BAR_FADE`, `Bar.QUADRANT`, `Bar.CONTROL`, `E.GATES`, `F.GUARDS`, `D.lastClose` | modules/Bar.lua:89, :95, modules/Bar_Chrome.lua:75, modules/Equip.lua:244, modules/Triggers_Families.lua:27, modules/UIDialogs.lua:228 | none |

The runner counts 1887 cases where docs/test-cases.md:2275 and the README badge say 1886. The suite's own check
accepts that; the cause was not looked into.

## B16: the README check

README.md, 198 lines. Usage by the counter:

| Part | Words |
|---|---|
| Lead | 0 |
| Getting started | 238 |
| The outfit window | 193 |
| The outfit menu | 156 |
| Triggers | 78 |
| The outfit bar | 136 |
| Minimap button, broker and keys | 191 |
| Test mode and skins | 128 |
| WoW Forever | 239 |
| Configuration line (README.md:93) | 26 |
| Total | 1385 |

No table in Usage, no numbered list, no angle-bracket placeholder; the badge files LICENSE and
docs/automated-tests/RESULTS.md are tracked. The section order and the badges read clean. The only finding is the
fishing claim, `README:casting your fishing line changes outfits`.

## B17 and W6: the newest audit

No commit after the audit claims one of its rows, so none is closed.

## B18 and W7: the debug rows

No row has a fix commit, and `docs/debug.md` has no *Not traced on purpose* list.

| Row | Blocks | Where | Question |
|---|---|---|---|
| DC-1: Stop four places building debug text while logging is off | yes | modules/Preview.lua:68 | `DEBUG:unsafe:modules/Preview.lua:Start` |
| DC-2: Say what an equipment update did, or what it waits for | yes | modules/Equip.lua:261 | `DEBUG:missing:modules/Equip.lua:Update` |
| DC-3: Say which outfit was worn or taken off, and by whom | yes | modules/OutfitStack.lua:266 | `DEBUG:missing:modules/OutfitStack.lua:Wear` |
| DC-4: Say why a trigger did nothing | yes | modules/Triggers_Binder.lua:150 | `DEBUG:missing:modules/Triggers_Binder.lua:Dispatch` |
| DC-5: Say when an outfit is made, renamed, changed or deleted | yes | modules/Outfits.lua:255 | `DEBUG:missing:modules/Outfits.lua:Create` |
| DC-6: Say when gear changed by hand is saved into an outfit | yes | modules/OutfitStack_Watch.lua:138 | `DEBUG:missing:modules/OutfitStack_Watch.lua:absorb` |
| DC-7: Say what the Equipment Manager sync added, removed or gave up on | yes | modules/EquipmentManager.lua:403 | `DEBUG:missing:modules/EquipmentManager.lua:Sync` |
| DC-8: Say why the outfit window is shown or hidden | yes | modules/Dock.lua:605 | `DEBUG:missing:modules/Dock.lua:Open` |
| DC-9: Say why the outfit bar is shown or hidden | yes | modules/Bar.lua:405 | `DEBUG:missing:modules/Bar.lua:Refresh` |
| DC-10: Say what login did to the saved outfits | yes | modules/Outfits_Seed.lua:201 | `DEBUG:missing:modules/Outfits_Seed.lua:LoadPass` |
| DC-11: Say when a profile is deleted, and word the other profile lines | yes | core/Database.lua:47 | `DEBUG:missing:core/Database.lua:InitDB:OnProfileDeleted` |
| DC-12: Make the report show the real settings | no | modules/Diagnostics.lua:65 | `DEBUG:missing:diagnostics:settings` |
| DC-13: Say when the character's state changes | no | modules/States.lua:145 | `DEBUG:missing:modules/States.lua:Set` |
| DC-14: Say what waits for combat to end | no | core/SecureQueue.lua:73 | `DEBUG:missing:core/SecureQueue.lua:Run` |
| DC-15: Say what a bank move did | no | modules/Bank.lua:70 | `DEBUG:missing:modules/Bank.lua:run` |
| DC-16: Say how an outfit search ended | no | modules/Optimize.lua:212 | `DEBUG:missing:modules/Optimize.lua:deliver` |
| DC-17: Say why a click or a command was refused | no | modules/QuickSlots_Ammo.lua:373 | `DEBUG:missing:modules/QuickSlots_Ammo.lua:Open` |
| DC-18: Put the worn outfits and the live state in the report | no | modules/Diagnostics.lua:68 | `DEBUG:missing:diagnostics:state` |
| DC-19: Stop a trigger repeating the same line | no | modules/Triggers_Binder.lua:161 | `DEBUG:noise:modules/Triggers_Binder.lua:Dispatch` |
| DC-20: Stop the pet line repeating every second | no | modules/Companion.lua:132 | `DEBUG:noise:modules/Companion.lua:reconcile` |
| DC-21: List what is left out on purpose | no | docs/debug.md:27 | `DEBUG:missing:docs/debug.md:not-traced-on-purpose` |

L-1, the library's open timer, belongs to LibKa0s: `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer`.

## W1: older smoke checks not cleared

The helper's 39: ISF-OR-1, ISF-OR-2, ISF-OR-3, ISF-OR-4, GLYPH-1, FLY-TAINT-1, AMMO-1, AMMO-2, AMMO-3, AMMO-4, AMMO-5, AMMO-6, T-2a, T-2b, T-2c, T-3a, T-3b, T-3c, T-4, R-1, R-2, R-3, R-4, R-5, R-6, R-7, R-8, R-9, TAINT-1, SM-RV124A-OR-1, SM-RV124A-OR-2, SM-RV124A-OR-3, SM-IC-OR-1, SM-IC-OR-2, SM-IC-OR-3, SM-IC-OR-4, SM-IC-OR-5, SM-IC-OR-6, PF-S-OR1.

It cannot read these:

- 15 more with a blank Result cell: FB1 to FB3 (docs/smoke-tests.md:663), MS1 to MS4 (:678), T-5.1 and T-5.2 (:803),
  S1.5a to S1.5f (:812).
- Most rows of sections 1 to 9 and 11 to 25 are in tables with no Result column. The Sign-off table (:37) names a few as
  passed; its full first pass still reads "Not run yet".

## Commits since 2.2.0-release, without merges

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
