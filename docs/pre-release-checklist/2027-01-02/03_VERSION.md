# OutfitterReborn: version proposal, 2027-01-02

Carried from the record of 2027-01-01: nothing but documents changed since.

- Base: 2.2.0 (2.2.0-release, 2026-12-26)
- **Proposed: 2.3.0, minor.** The owner confirms it. The attempt file holds no version or notes of theirs.

## The commits that set it

| Commit | Level | Why |
|---|---|---|
| 9645432 RV-OR: re-vendor LibKa0s v1.148.0 and add Tool window scale | minor | a new setting, Tool window scale |
| aef0021 SIM-OR: test mode can hold a full list or an empty one | minor | new words, `/or test full` and `/or test empty` |
| 7968bb9 Add a scale and an opacity for the outfit window | minor | two new settings |
| f8de3b4 Seeds (forever): add Hyjal Summit's ids to the 20 player raids (1.60.1.71619) | minor | a trigger option now covers Hyjal Summit |

c641092 was lowered from the helper's minor to patch: it changes comments and docs. No setting path, slash verb or option
was removed or renamed, and the schema version stays at 3.

The helper's flag "default key(s) removed since the tag with no re-add: n; major unless a migration step carries the player's value" is a false alarm: `n` was a local variable in defaults/PreviewOutfits.lua, not a
stored setting.

## Every commit's level

| Commit | Subject | Level | Reason |
|---|---|---|---|
| 43c1ac3 | Record release checklist 2027-01-01 | none | touches only paths .pkgmeta ignores |
| 7a77b54 | Smoke tests: FF-OR-15's result in its own cell | none | touches only paths .pkgmeta ignores |
| 5d3a856 | Smoke tests: the open release checks passed, the owner's word 2027-01-01 | none | touches only paths .pkgmeta ignores |
| da6ba0b | Pre-release: the owner waives the in-game capture for this release, 2027-01-01 | none | touches only paths .pkgmeta ignores |
| ede8b7c | Record release checklist 2027-01-01 | none | touches only paths .pkgmeta ignores |
| cef3ca4 | Record automated tests 20270101-034127 for 2.3.0 | none | touches only paths .pkgmeta ignores |
| e968554 | Test and sim mode re-look, the third of 2026-12-31: nothing to fix | none | touches only paths .pkgmeta ignores |
| 600f3b9 | Debug coverage: the third 2026-12-31 check, nothing to fix | none | touches only paths .pkgmeta ignores |
| 85e12b6 | DC-1 + DC-2: log why an outfit is refused, and a missing pet or ammo | patch | player files changed, nothing new named |
| 99fc618 | OR-24: check the frame budgets of the held test states, the progress dialog and the ammo picker | none | touches only paths .pkgmeta ignores |
| 5c4a0b7 | Audit against standard v2.154.0: 2 Low deviations, both already ruled on, 0 blocking | none | touches only paths .pkgmeta ignores |
| 3f8bbfc | Docs: refresh the standard reference to v2.154.0 | none | touches only paths .pkgmeta ignores |
| f7d3b7f | Pre-release: the owner's answers to the last list, 2026-12-31 | none | touches only paths .pkgmeta ignores |
| c641092 | Docs: say 15 key bindings in four comments, and the bar's new scale message | patch | lowered from minor: it changes comments and docs only |
| 52b7c87 | Test and sim mode re-look, the second of 2026-12-31: nothing to fix | none | touches only paths .pkgmeta ignores |
| 87cdac7 | Debug coverage: the second 2026-12-31 check, two minor findings | none | touches only paths .pkgmeta ignores |
| 03ac630 | Review the settings panel again: nothing to ask | none | touches only paths .pkgmeta ignores |
| de9b346 | DEAD:modules/UIDialogs.lua:D.lastClose: remove the unused published name | patch | player files changed, nothing new named |
| a5a3807 | DEAD:modules/Triggers_Families.lua:F.GUARDS: remove the unused published name | patch | player files changed, nothing new named |
| 9aa8beb | DEAD:modules/Equip.lua:E.GATES: remove the unused published name | patch | player files changed, nothing new named |
| ed3d185 | DEAD:modules/Bar_Chrome.lua:Bar.CONTROL: remove the unused published name | patch | player files changed, nothing new named |
| 4269ca4 | DEAD:modules/Bar.lua:Bar.QUADRANT: remove the unused published name | patch | player files changed, nothing new named |
| c5a915d | DEAD:modules/Bar.lua:Bar.BAR_FADE: remove the unused published name | patch | player files changed, nothing new named |
| 9ea478d | SIM:2026-12-31:TS-2: keep the test bar beside a rescaled window | patch | player files changed, nothing new named |
| 5bf4f92 | Audit against standard v2.153.1: 2 Low deviations, 0 blocking | none | touches only paths .pkgmeta ignores |
| 341f081 | Pre-release: the owner's answers to the second list, 2026-12-31 | none | touches only paths .pkgmeta ignores |
| d4d5ad5 | SB-SET: re-vendor LibKa0s v1.152.0, with no save box on settings pages | patch | reads as a fix, re-vendor or wording change |
| 7cbbd5f | README: name swimming, not fishing, as a trigger that changes outfits | patch | player files changed, nothing new named |
| a603015 | Docs: finish the sync after the settings, debug and sim work | none | touches only paths .pkgmeta ignores |
| f590997 | Docs: part of the sync after the 2026-12-31 settings, debug and sim work | none | touches only paths .pkgmeta ignores |
| 17011e4 | SIM-OR: Re-look at test mode, and pin the window's scale and opacity in it | patch | player files changed, nothing new named |
| d836f78 | Debug coverage: the 2026-12-31 check, nothing to fix | none | touches only paths .pkgmeta ignores |
| 9a0960d | Debug coverage: waive an AceTimer field in the new suite (subject shortened) | none | touches only paths .pkgmeta ignores |
| 9ad509a | Debug coverage: build DC-1 to DC-21 of the 2026-12-30 check | patch | player files changed, nothing new named |
| f8de3b4 | Seeds (forever): add Hyjal Summit's ids to the 20 player raids (1.60.1.71619) | minor | reads as something new a player can use |
| 7c2b965 | Seeds (retail): re-validated against 12.1.7.71586 (2026-12-30) | none | touches only paths .pkgmeta ignores |
| 3d1c295 | Review the settings panel again after the changes | none | touches only paths .pkgmeta ignores |
| c910994 | Raise the /or list ceiling for the two new settings | none | touches only paths .pkgmeta ignores |
| b9b15d3 | Close the settings review of 2026-12-30 | patch | player files changed, nothing new named |
| a4bb4fd | Say the default in every tooltip, and one pattern for Defaults | patch | player files changed, nothing new named |
| 58e170d | Shorten three labels on Outfit Window > Character sheet | patch | player files changed, nothing new named |
| 8b135c8 | Reword the Outfit Bar's Layout tab | patch | player files changed, nothing new named |
| 564acfe | Name the Outfit Bar page's first tab General | patch | player files changed, nothing new named |
| ef6901d | Reword three settings on General > Behavior | patch | player files changed, nothing new named |
| 4477771 | Write down what stays fixed in the settings panel doc | none | touches only paths .pkgmeta ignores |
| 7968bb9 | Add a scale and an opacity for the outfit window | minor | reads as something new a player can use |
| bf6b7ca | Record the rulings on the settings review | none | touches only paths .pkgmeta ignores |
| d580306 | DEAD:modules/Triggers_Binder.lua:B.__gate: Remove an unused public name | patch | player files changed, nothing new named |
| 6882287 | DEAD:modules/Triggers_Families.lua:F.__hsv: Remove an unused public name | patch | player files changed, nothing new named |
| 3683af7 | DEAD:modules/Equip_Changes.lua:Opt.Classify: Remove an unused public name | patch | player files changed, nothing new named |
| 2d087d3 | DEAD:modules/Equip_Changes.lua:Opt.FindSlot: Remove an unused public name | patch | player files changed, nothing new named |
| 2e03d51 | DEAD:modules/Equip_Changes.lua:Unique.RankOf: Remove an unused public name | patch | player files changed, nothing new named |
| abc1254 | SIM:2026-12-30:TS-3: Keep a long name on one line in the outfit window | patch | player files changed, nothing new named |
| 31efb4d | OR-20: Write a long diagnostics report over a few frames | patch | player files changed, nothing new named |
| 6c90d44 | OR-23: List what stays fixed by design in the settings panel doc | none | touches only paths .pkgmeta ignores |
| cbd1f6c | OR-19: Note every module that must load after another in the TOC | patch | player files changed, nothing new named |
| 2adbd4f | OR-22: Correct the list of dated folders in the documentation map | none | touches only paths .pkgmeta ignores |
| 8bedca1 | Re-vendor LibKa0s v1.151.0 | patch | reads as a fix, re-vendor or wording change |
| cd1ef7d | Pre-release: LibKa0s findings filed upstream | none | touches only paths .pkgmeta ignores |
| 402673c | Pre-release: the owner's answers of 2026-12-31 | none | touches only paths .pkgmeta ignores |
| d1f1a34 | Record release checklist 2026-12-31 | none | touches only paths .pkgmeta ignores |
| 8937e46 | README: name the PvP Flagged trigger on WoW Forever | patch | player files changed, nothing new named |
| 9c2b04b | Sync docs with the code: test kit 84, timing lines, held test states | none | touches only paths .pkgmeta ignores |
| aef0021 | SIM-OR: test mode can hold a full list or an empty one | minor | adds default key(s) Accessory, Complete, fullRows |
| 96fe0b9 | Check debug coverage: 21 findings, 11 blocking, for the owner | none | touches only paths .pkgmeta ignores |
| 50ffed7 | Seeds (retail): froze 12.1.7.71586 (2026-12-30), 33 questions for the owner | none | touches only paths .pkgmeta ignores |
| 9351b2f | Seeds (forever): re-validated against 1.60.1.71619 (2026-12-30) | none | touches only paths .pkgmeta ignores |
| ab7dd79 | Review the settings panel: 7 questions for the owner | none | touches only paths .pkgmeta ignores |
| 6cebfc2 | Audit against standard v2.153.1: 5 Low deviations, 0 blocking | none | touches only paths .pkgmeta ignores |
| e6ad2a9 | Re-vendor LibKa0s v1.150.0 | none | touches only paths .pkgmeta ignores |
| ab1c4ac | Docs: quirks catalog at standard v2.153.1, with the right AbbreviateNumbers call | none | touches only paths .pkgmeta ignores |
| 2108bc5 | R2-OR: re-vendor LibKa0s v1.149.0 and name this addon's own tool windows | patch | reads as a fix, re-vendor or wording change |
| 9abe65c | Smoke: the owner passed the 2 checks of the 2026-12-28 issue batch | none | touches only paths .pkgmeta ignores |
| 9645432 | RV-OR: re-vendor LibKa0s v1.148.0 and add Tool window scale | minor | adds default key(s) fade, toolScale |
| a3cbe40 | Link the README's License, Standard and Tests badges (LibKa0s#174) | patch | player files changed, nothing new named |
| 249969f | Re-vendor LibKa0s v1.145.0: no change in game | patch | reads as a fix, re-vendor or wording change |
| 22f1bc5 | Re-vendor LibKa0s v1.144.0: WebP is binary, no change in game | none | touches only paths .pkgmeta ignores |
| 4ea6eea | Showcase: publish to CurseForge | patch | player files changed, nothing new named |
| 4cf6df5 | Showcase: render the deck | none | touches only paths .pkgmeta ignores |
| 6220ce6 | Re-vendor LibKa0s v1.143.0: no visible change | patch | reads as a fix, re-vendor or wording change |

## Release notes

Drafted by the chain's version step from the commits since 2.2.0-release, which ran the de-AI pass:

- Added Outfit window scale (0.5 to 2) and Outfit window opacity (20% to 100%) under Outfit Window → Character sheet; the window looks as it did until you move one<br>- Added Tool window scale under General → Window, which sizes the debug console and the copy, performance, icon and skin picker windows without touching the outfit bar<br>- On WoW Forever, the Instance Difficulty trigger's *Equip in 20 player raids* now covers Hyjal Summit<br>- Long outfit and item names in the outfit window now end in an ellipsis instead of wrapping over the rows around them<br>- The debug console now says why an outfit went on, waited or stayed off, and `/or diagnostics` shows your real settings, where it used to list every one as empty

Perf sentence: none. The perf suite ran in the battery.
