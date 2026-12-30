# OutfitterReborn: owed before the next release, 2026-12-31

## The owner, in game

- **REL-LOAD-1** (docs/smoke-tests.md:1250, B7): log in and `/reload` on Retail and on WoW Forever with Lua errors on. Its
  passes are from 2026-12-25, before the last release.
- **FF-OR-15** (docs/smoke-tests.md:1133, B8), blank, new since the tag: the Tool window scale tooltip and the five windows it names, both
  clients.
- **TSM-OR-14** (docs/smoke-tests.md:1245, B8), blank, new since the tag: `/or test full`, both clients.
- **TSM-OR-15** (docs/smoke-tests.md:1246, B8), blank, new since the tag: `/or test empty`, both clients.
- **D2** (docs/smoke-tests.md:91, B8), no Result line, reworded since the tag: `/or diagnostics` shows eight sections and no error. Its table has no
  Result column, so write the result in its first cell, as S2 does.

Best run after the accepted fixes are in: DC-1 to DC-18 change what the log and the report say.

## The owner, a decision

- The version: 2.3.0 is proposed (03_VERSION.md).
- The Retail Interface number 120107 was worked out by the chain; confirm it if you can.
- Warnings to read: W1 (older smoke rows), W3 (screenshots), W6 (5 Low audit rows), W7 (10 debug rows). See 01_CHECKLIST.md.

### Questions that block the release (11)

| Id | Question | Evidence | Recommendation |
|---|---|---|---|
| `DEBUG:unsafe:modules/Preview.lua:Start` | Stop four debug lines doing work while logging is off (DC-1)? | modules/Preview.lua:68 | Yes. The cost is far too small to notice, but the standard blocks every row of this kind. |
| `DEBUG:missing:modules/Equip.lua:Update` | Write a debug line for each equipment update, and for what holds it (DC-2)? | modules/Equip.lua:261 | Yes. This is the first thing to look at in almost every bug report. |
| `DEBUG:missing:modules/OutfitStack.lua:Wear` | Write a debug line when an outfit is worn or taken off, with who asked, and when a key does nothing (DC-3)? | modules/OutfitStack.lua:266 | Yes. Without it the log cannot tell a player's own click from the addon's work. |
| `DEBUG:missing:modules/Triggers_Binder.lua:Dispatch` | Write why a trigger did nothing, and name the outfit in its line (DC-4)? | modules/Triggers_Binder.lua:150 | Yes. "My riding outfit did not go on" cannot be answered today. |
| `DEBUG:missing:modules/Outfits.lua:Create` | Write a debug line when an outfit is created, renamed, edited, deleted or given a key (DC-5)? | modules/Outfits.lua:255 | Yes. |
| `DEBUG:missing:modules/OutfitStack_Watch.lua:absorb` | Write a debug line when an item swapped by hand is saved into an outfit or a temporary one (DC-6)? | modules/OutfitStack_Watch.lua:138 | Yes. It is the one way an outfit changes with no command from the player. |
| `DEBUG:missing:modules/EquipmentManager.lua:Sync` | Write a debug line for what the Equipment Manager sync added, removed and gave up on (DC-7)? | modules/EquipmentManager.lua:403 | Yes. It answers "my outfit disappeared". |
| `DEBUG:missing:modules/Dock.lua:Open` | Write why the outfit window was shown, hidden or refused (DC-8)? | modules/Dock.lua:605 | Yes. |
| `DEBUG:missing:modules/Bar.lua:Refresh` | Write why the outfit bar was shown or hidden (DC-9)? | modules/Bar.lua:405 | Yes. |
| `DEBUG:missing:modules/Outfits_Seed.lua:LoadPass` | Write what login changed: data upgraded, outfits repaired or added, the old Outfitter found (DC-10)? | modules/Outfits_Seed.lua:201 | Yes. |
| `DEBUG:missing:core/Database.lua:InitDB:OnProfileDeleted` | Write a line when a profile is deleted, and say switched, copied or reset in words (DC-11)? | core/Database.lua:47 | Yes. |

### The other open questions (67)

Those that change files hold the release until they are answered, `leave` included. The five `DEAD:` ones also stand in
B13, and the `README:` one in B16.

| Id | Question | Evidence | Recommendation |
|---|---|---|---|
| `OR-19` | Should the 14 module files that depend on an earlier file get a load-order note in the TOC (plan row 2, toc-file-§5, Low)? | OutfitterReborn.toc:92 | yes: comments, a test and a doc, with no risk in game |
| `OR-20` | Should /or diagnostics write its report over a few frames instead of all at once (plan row 4, performance-§13, Low)? | core/DebugLogSetup.lua:102 | yes: a small change that uses the library's own option |
| `OR-21` | Should the search behind a multi-stat outfit rebuild run on the shared library's stepper, with High speed kept as a recorded exception (plan row 5, performance-§13, Low)? | modules/Optimize_Genetic.lua:341 | leave it for the next release: it rewires working code, and no stutter has been reported |
| `OR-22` | Should the documentation map's list of dated folders be corrected (plan row 1, documentation-§3, Low)? | docs/ARCHITECTURE.md:248 | yes: one paragraph |
| `OR-23` | Should docs/settings-panel.md get the required list of things that stay fixed, starting with the four rows drafted in the audit (plan row 3, options-ui-§27, Low)? | docs/settings-panel.md:270 | yes: a later settings coverage run can add rows or turn any of them into settings |
| `SETTINGS:gap:modules/Window.lua:scale-and-opacity` | Should the outfit window get its own scale and opacity sliders? | modules/Window.lua:361 | Yes, both: size is the most common thing a player wants to change, and this is the addon's main window. |
| `SETTINGS:gap:docs/settings-panel.md:fixed-by-design` | Do you agree with the list of things that stay fixed on purpose, and should it be written into the settings doc? | docs/settings-panel.md:270 | Yes. Name any row you would rather have as a setting and it comes out of the list. |
| `SETTINGS:words:General/Behavior` | Should three settings on General > Behavior be reworded? | settings/General.lua:128 | Yes: words only. |
| `SETTINGS:words:Outfit Bar/Display` | Should the Outfit Bar page's first tab be called General instead of Display? | settings/OutfitBar.lua:25 | Yes: no setting moves. |
| `SETTINGS:words:Outfit Bar/Layout` | Should the Outfit Bar's Layout tab use the same words as your other addons? | settings/OutfitBar.lua:142 | Yes: words only. |
| `SETTINGS:words:Outfit Window/Character sheet` | Should three labels on Outfit Window > Character sheet be shortened? | settings/OutfitWindow.lua:65 | Yes: labels only. |
| `SETTINGS:words:all/defaults` | Should every setting's tooltip say its default value, and the pages' Defaults buttons follow one pattern? | libs/LibKa0s/OptionsDefaultLine.lua:107 | Yes: tooltip text only. |
| `SEED:retail:DIFFICULTY_GROUPS.NONE:234` | Keep the new Veteran mode of Tales of the Storyteller out of the Instance Difficulty trigger on Retail (difficulty 234)? | docs/seed-research/2026-12-30-retail/candidates.json:152 | Yes, reject it: it is one small 1 to 3 player instance, and the raid toggles mean 10 or more players. There is no Veteran toggle either. |
| `SEED:retail:DIFFICULTY_GROUPS.NONE:238` | Keep the new Heroic mode of Tales of the Storyteller out of the Instance Difficulty trigger on Retail (difficulty 238)? | docs/seed-research/2026-12-30-retail/candidates.json:176 | Yes, reject it: it is one small 1 to 3 player instance, and the raid toggles mean 10 or more players. |
| `SEED:retail:DIFFICULTY_GROUPS.NONE:239` | Keep the new Mythic mode of Tales of the Storyteller out of the Instance Difficulty trigger on Retail (difficulty 239)? | docs/seed-research/2026-12-30-retail/candidates.json:188 | Yes, reject it: it is one small 1 to 3 player instance, and the raid toggles mean 10 or more players. |
| `SEED:retail:DIFFICULTY_GROUPS.NONE:240` | Keep the new Normal mode of Tales of the Storyteller out of the Instance Difficulty trigger on Retail (difficulty 240)? | docs/seed-research/2026-12-30-retail/candidates.json:200 | Yes, reject it: it is one small 1 to 3 player instance, and the raid toggles mean 10 or more players. |
| `SEED:retail:DIFFICULTY_GROUPS.NONE:18` | Keep the Event raid mode out of the Instance Difficulty trigger on Retail (difficulty 18)? | docs/seed-research/2026-12-30-retail/candidates.json:20 | Yes, reject it: no toggle describes an event raid. |
| `SEED:retail:DIFFICULTY_GROUPS.NONE:19` | Keep the Event dungeon mode out of the Instance Difficulty trigger on Retail (difficulty 19)? | docs/seed-research/2026-12-30-retail/candidates.json:32 | Yes, reject it: no toggle describes an event dungeon. |
| `SEED:retail:DIFFICULTY_GROUPS.NONE:150` | Keep Normal Scaling (1-5) out of the Instance Difficulty trigger on Retail (difficulty 150)? | docs/seed-research/2026-12-30-retail/candidates.json:68 | Yes, reject it: only a new character's first dungeon uses it. |
| `SEED:retail:DIFFICULTY_GROUPS.NONE:216` | Keep the Quest dungeon mode out of the Instance Difficulty trigger on Retail (difficulty 216)? | docs/seed-research/2026-12-30-retail/candidates.json:104 | Yes, reject it: it is a quest version, not a normal group run. |
| `SEED:retail:DIFFICULTY_GROUPS.NONE:232` | Keep the Dastardly Dome event out of the Instance Difficulty trigger on Retail (difficulty 232)? | docs/seed-research/2026-12-30-retail/candidates.json:128 | Yes, reject it: no toggle describes an event dungeon. |
| `SEED:retail:DIFFICULTY_GROUPS.NONE:236` | Keep Lorewalking dungeons out of the Instance Difficulty trigger on Retail (difficulty 236)? | docs/seed-research/2026-12-30-retail/candidates.json:164 | Yes, reject it: these are story runs, like Follower and Story, which you already leave out. |
| `SEED:retail:DIFFICULTY_GROUPS.NONE:241` | Keep Lorewalking raids out of the Instance Difficulty trigger on Retail (difficulty 241)? | docs/seed-research/2026-12-30-retail/candidates.json:212 | Yes, reject it: these are story runs, like Follower and Story, which you already leave out. |
| `SEED:retail:DIFFICULTY_GROUPS.NONE:250` | Keep the World raid mode out of the Instance Difficulty trigger on Retail (difficulty 250)? | docs/seed-research/2026-12-30-retail/candidates.json:224 | Yes, reject it: it is one raid, and none of the toggles is named for it. |
| `SEED:retail:AURA_SPELL_STATE:102547` | Keep the second Prowl spell (102547) out of the Druid: Prowl trigger on Retail? | docs/seed-research/2026-12-30-retail/candidates.json:7 | Yes, reject it for now: ordinary Prowl passed your check (docs/smoke-tests.md, D10-4). Say no if Prowl during Incarnation misses the outfit. |
| `SEED:retail:shipped:gone:SKILL_LINES:633` | Keep the Lockpicking id (633) on Retail, although the game data no longer has it? | docs/seed-research/2026-12-30-retail/candidates.json:279 | Yes, keep it: you passed Rogue: Lockpicking on both clients on 2026-12-16 (docs/smoke-tests.md, OR3-38), and WoW Forever still has the id. |
| `SEED:retail:shipped:renamed:ITEM.CORRECTIONS:27503` | Keep the item correction for 27503, which the game calls Scroll of Strength V? | docs/seed-research/2026-12-30-retail/candidates.json:329 | Yes, keep it: 27503 is a scroll too, so the correction is right whichever one the old addon meant. |
| `SEED:retail:shipped:wrong-kind:FORM_SPELL_STATE:1784` | Keep the Rogue: Stealth trigger on spell 1784 on Retail? | docs/seed-research/2026-12-30-retail/candidates.json:266 | Yes, keep it: you passed the trigger in game on Retail on 2026-12-16 (docs/smoke-tests.md, OR3-39 and D10-4). |
| `SEED:forever:DIFFICULTY_GROUPS.NONE:184` | Keep the second Normal dungeon id out of the Instance Difficulty trigger on WoW Forever (difficulty 184)? | docs/seed-research/2026-12-30-forever/candidates.json:7 | Yes, reject it until a reading says otherwise: /dump GetInstanceInfo() inside a dungeon shows the id as its third value. |
| `SEED:forever:DIFFICULTY_GROUPS.NONE:198` | Keep the 10-player Normal dungeon id out of the Instance Difficulty trigger on WoW Forever (difficulty 198)? | docs/seed-research/2026-12-30-forever/candidates.json:55 | Yes, reject it until a reading says otherwise: /dump GetInstanceInfo() inside a dungeon shows the id as its third value. |
| `SEED:forever:DIFFICULTY_GROUPS.NONE:201` | Keep the third Normal dungeon id out of the Instance Difficulty trigger on WoW Forever (difficulty 201)? | docs/seed-research/2026-12-30-forever/candidates.json:67 | Yes, reject it until a reading says otherwise: /dump GetInstanceInfo() inside a dungeon shows the id as its third value. |
| `SEED:forever:DIFFICULTY_GROUPS.NONE:207` | Keep the 1-player Normal dungeon id out of the Instance Difficulty trigger on WoW Forever (difficulty 207)? | docs/seed-research/2026-12-30-forever/candidates.json:115 | Yes, reject it until a reading says otherwise: /dump GetInstanceInfo() inside a dungeon shows the id as its third value. |
| `SEED:forever:DIFFICULTY_GROUPS.NONE:215` | Keep the 20-player Normal dungeon id out of the Instance Difficulty trigger on WoW Forever (difficulty 215)? | docs/seed-research/2026-12-30-forever/candidates.json:151 | Yes, reject it until a reading says otherwise: /dump GetInstanceInfo() inside a dungeon shows the id as its third value. |
| `SEED:forever:DIFFICULTY_GROUPS.NONE:185` | Keep the second 20-player raid id out of the Instance Difficulty trigger on WoW Forever (difficulty 185)? | docs/seed-research/2026-12-30-forever/candidates.json:19 | Yes, reject it until a reading says otherwise: /dump GetInstanceInfo() inside the raid shows the id as its third value. |
| `SEED:forever:DIFFICULTY_GROUPS.NONE:226` | Keep the third 20-player raid id out of the Instance Difficulty trigger on WoW Forever (difficulty 226)? | docs/seed-research/2026-12-30-forever/candidates.json:163 | Yes, reject it until a reading says otherwise: /dump GetInstanceInfo() inside the raid shows the id as its third value. |
| `SEED:forever:DIFFICULTY_GROUPS.NONE:186` | Keep the second 40-player raid id out of the Instance Difficulty trigger on WoW Forever (difficulty 186)? | docs/seed-research/2026-12-30-forever/candidates.json:31 | Yes, reject it until a reading says otherwise: /dump GetInstanceInfo() inside the raid shows the id as its third value. |
| `SEED:forever:DIFFICULTY_GROUPS.NONE:242` | Should Equip in 20 player raids also cover Hyjal Summit on WoW Forever (difficulty 242)? | docs/seed-research/2026-12-30-forever/candidates.json:187 | Yes, accept it, and answer 242 and 255 the same way: no other 20-player id is listed for this raid, and an unused id does no harm. Your seed rules wait for an in-game reading on such ids, so a yes here is your exception. |
| `SEED:forever:DIFFICULTY_GROUPS.NONE:255` | Should Equip in 20 player raids also cover Hyjal Summit on WoW Forever (difficulty 255)? | docs/seed-research/2026-12-30-forever/candidates.json:211 | Yes, accept it, and answer 242 and 255 the same way: no other 20-player id is listed for this raid, and an unused id does no harm. Your seed rules wait for an in-game reading on such ids, so a yes here is your exception. |
| `SEED:forever:DIFFICULTY_GROUPS.NONE:202` | Keep Difficulty A out of the Instance Difficulty trigger on WoW Forever (difficulty 202)? | docs/seed-research/2026-12-30-forever/candidates.json:79 | Yes, reject it: no player can meet it. |
| `SEED:forever:DIFFICULTY_GROUPS.NONE:203` | Keep Difficulty B out of the Instance Difficulty trigger on WoW Forever (difficulty 203)? | docs/seed-research/2026-12-30-forever/candidates.json:91 | Yes, reject it: no player can meet it. |
| `SEED:forever:DIFFICULTY_GROUPS.NONE:204` | Keep Difficulty C out of the Instance Difficulty trigger on WoW Forever (difficulty 204)? | docs/seed-research/2026-12-30-forever/candidates.json:103 | Yes, reject it: no player can meet it. |
| `SEED:forever:DIFFICULTY_GROUPS.NONE:213` | Keep the Infinite dungeon mode out of the Instance Difficulty trigger on WoW Forever (difficulty 213)? | docs/seed-research/2026-12-30-forever/candidates.json:127 | Yes, reject it: it is a special mode of one dungeon, not a normal run. |
| `SEED:forever:DIFFICULTY_GROUPS.NONE:231` | Keep the 1-player raid mode out of the Instance Difficulty trigger on WoW Forever (difficulty 231)? | docs/seed-research/2026-12-30-forever/candidates.json:175 | Yes, reject it: the raid toggles are for 20 and 40 players. |
| `SEED:forever:Zones.NEW:2997` | Leave Darkspear Islands without its own battleground trigger on WoW Forever? | docs/seed-research/2026-12-30-forever/candidates.json:235 | Yes, leave it out until players can queue for it. |
| `SEED:forever:Zones.NEW:3005` | Leave Battle for Gilneas without its own battleground trigger on WoW Forever? | docs/seed-research/2026-12-30-forever/candidates.json:247 | Yes, leave it out until players can queue for it. |
| `DEBUG:missing:diagnostics:settings` | Fix the diagnostics report, which shows every setting as empty (DC-12)? | modules/Diagnostics.lua:65 | Yes, first of all. The rule does not let it block a release, because the log itself still has every change, but the report misleads whoever reads it. |
| `DEBUG:missing:modules/States.lua:Set` | Write a line when a state the triggers use changes, such as mounted, resting or the zone (DC-13)? | modules/States.lua:145 | Yes. With DC-4 it separates "the game did not say so" from "the trigger said no". |
| `DEBUG:missing:core/SecureQueue.lua:Run` | Write a line when work is held for combat and when it is done (DC-14)? | core/SecureQueue.lua:73 | Yes. |
| `DEBUG:missing:modules/Bank.lua:run` | Write a line for each deposit or withdrawal, with its count or the reason it was refused (DC-15)? | modules/Bank.lua:70 | Yes. |
| `DEBUG:missing:modules/Optimize.lua:deliver` | Write how an outfit search ended (DC-16)? | modules/Optimize.lua:212 | Yes. |
| `DEBUG:missing:modules/QuickSlots_Ammo.lua:Open` | Write a line for three refusals that only chat shows today (DC-17)? | modules/QuickSlots_Ammo.lua:373 | Yes. Small, and it completes the picture in a pasted log. |
| `DEBUG:missing:diagnostics:state` | Add the worn outfits, each outfit's trigger and the live state to the diagnostics report (DC-18)? | modules/Diagnostics.lua:68 | Yes, together with DC-12. |
| `DEBUG:noise:modules/Triggers_Binder.lua:Dispatch` | Write a trigger's line only when its answer changes something (DC-19)? | modules/Triggers_Binder.lua:161 | Yes. Otherwise these lines push the useful ones out of the log. |
| `DEBUG:noise:modules/Companion.lua:reconcile` | Write the pet's waiting line once instead of every second (DC-20)? | modules/Companion.lua:132 | Yes. |
| `DEBUG:missing:docs/debug.md:not-traced-on-purpose` | Record that four small features are left without debug lines on purpose (DC-21)? | docs/debug.md:27 | Yes. None of the four is a main flow. |
| `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer` | Report to LibKa0s that its open timer builds text while logging is off (L-1)? | libs/LibKa0s/DebugLogTiming.lua:145 | Yes, one LibKa0s issue. Other addons raised the same finding today, so it needs filing once. Nothing changes in this repo. |
| `SIM:2026-12-30:TS-3` | Should a long outfit or item name in the outfit window be cut off on one line? | docs/test-sim/2026-12-30/03_FIX_LIST.md:28 | yes: a two-line fix with a case |
| `SIM:2026-12-16:TS-4` | Should the minimized outfit bar mark test mode with a word in its title band instead of the amber strip under it? | docs/test-sim/2026-12-30/03_FIX_LIST.md:38 | leave: only the look differs |
| `SIM:2026-12-14:TS-5` | Should Outfitter Reborn get a simulator that plays events such as mounting, a zone change or a spell rank, so you can watch outfits change? | docs/test-sim/2026-12-30/03_FIX_LIST.md:43 | leave: a large feature, and your earlier ruling was no |
| `SIM:2026-12-09:TS-5` | Should test mode also show sample items in the outfit window's item sections? | docs/test-sim/2026-12-30/03_FIX_LIST.md:47 | leave: a second row type to keep in step, for a view the live window already gives |
| `SIM:2026-12-09:TS-10` | Should hovering a sample outfit show a full outfit tooltip with sample items? | docs/test-sim/2026-12-30/03_FIX_LIST.md:52 | leave: it needs invented items, and any real outfit shows the tooltip |
| `DEAD:modules/Equip_Changes.lua:Unique.RankOf` | Remove Unique.RankOf, a function nothing uses? | modules/Equip_Changes.lua:191 | Yes: no addon file and no test calls it by this name. |
| `DEAD:modules/Equip_Changes.lua:Opt.FindSlot` | Remove Opt.FindSlot, a function nothing uses? | modules/Equip_Changes.lua:270 | Yes: no addon file and no test calls it by this name. |
| `DEAD:modules/Equip_Changes.lua:Opt.Classify` | Remove Opt.Classify, a function nothing uses? | modules/Equip_Changes.lua:395 | Yes: no addon file and no test calls it by this name. |
| `DEAD:modules/Triggers_Families.lua:F.__hsv` | Remove F.__hsv, a function nothing uses? | modules/Triggers_Families.lua:143 | Yes: no addon file and no test calls it by this name. |
| `DEAD:modules/Triggers_Binder.lua:B.__gate` | Remove B.__gate, a function nothing uses? | modules/Triggers_Binder.lua:112 | Yes: no addon file and no test calls it by this name. |
| `README:casting your fishing line changes outfits` | Should the README stop saying that casting your fishing line changes your outfit? | README.md:13 | Yes, change the text: swimming is a trigger that does work this way. The published screenshot Hands-free outfit swaps also names fishing (media/screenshots/showcase.json:134), and /dev-copilot:wow-screenshot-showcase would have to redo it. If you would rather have fishing change the outfit, say so: that is a code change. |

## A command

- `/dev-copilot:wow-debug-coverage fix`: the approved rows of DC-1 to DC-21 (B18, W7).
- `/dev-copilot:wow-apply-fixes`: the accepted audit, sim and unused-function answers (W6, B13).
- `/dev-copilot:sync-docs`: the two B13 findings with no question yet, the four comments that say 14 key bindings and
  the six published names nothing reads (01_CHECKLIST.md, B13).
- `/dev-copilot:wow-readme apply`: README.md:13 and :99, the fishing claim (B16).
- `/dev-copilot:wow-automated-tests release=2.3.0 commit`: the battery, once the blocking questions are answered and
  built (B4, B15).
- `/dev-copilot:wow-screenshot-showcase`: the screenshots, if you want them redone (W3).

`/dev-copilot:wow-pre-release OutfitterReborn` runs all of these but the last, in order.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply` (releasing-§4), then `/dev-copilot:wow-release-checklist after-bump`.
