# OutfitterReborn: version proposal, 2026-12-31

- Base: 2.2.0 (2.2.0-release, 2026-12-26)
- **Proposed: 2.3.0, minor.** The owner confirms it.

## The commits that set it

| Commit | Level | Why |
|---|---|---|
| 9645432 RV-OR: re-vendor LibKa0s v1.148.0 and add Tool window scale | minor | a new setting, General > Window |
| aef0021 SIM-OR: test mode can hold a full list or an empty one | minor | two new words, `/or test full` and `/or test empty` |

The diffs bear both out. No level was raised or lowered. No setting, slash verb or option was removed.

The helper's flag "default key(s) removed since the tag with no re-add: n" is a false alarm: `n` was a local variable in
defaults/PreviewOutfits.lua, not a stored setting.

## Every commit's level

| Commit | Subject | Level | Reason |
|---|---|---|---|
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

Drafted by the chain's version step, which ran the de-AI pass. They must be read again if an accepted answer changes
what players see, such as the outfit window's own scale and opacity.

- Added a Tool window scale setting (General > Window, 0.5 to 2) that sizes the debug console, copy, performance, icon and skin picker windows, separate from the outfit bar's Master scale<br>- Added `/or test full`, which fills test mode with eighteen sample outfits so the outfit window scrolls, and `/or test empty`, which shows the bar and window with no outfits<br>- Added the default value to the tooltips of many settings, such as Master scale, the fade durations and the bar's font size

Perf sentence: none yet. It is settled by the battery; the trial run measured perf.
