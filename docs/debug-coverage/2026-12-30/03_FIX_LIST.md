# Outfitter Reborn: debug coverage, fix list, 2026-12-30

21 findings: 11 block a release (1 unsafe, 10 missing) and 10 do not (8 missing, 2 noise). One more is for LibKa0s.
All hold for Retail and WoW Forever except the ammo part of DC-17, which is WoW Forever only. The newest audit
(`docs/audits/2026-12-30/`) lists none of them; its row OR-20, the report's 119 lines in one frame, has the same cause
as DC-12. There is no earlier bundle.

## Blocks a release

### DC-1: Stop four places building debug text while logging is off

- **Id:** `DEBUG:unsafe:modules/Preview.lua:Start`
- **Flow:** F13, F17. **Where:** `modules/Preview.lua:68`, `modules/Optimize_Genetic.lua:342`,
  `modules/States.lua:147`, `modules/Triggers.lua:123`. **Rule:** debug-logging-§4
- **Before:** Starting test mode, starting an outfit search and an unknown state turn their values into text before
  anything checks whether logging is on. At login a loop also checks every trigger's events, for a line that can never
  appear then because logging is always off at login.
- **After:** The three pass plain values and read as they do now. The login check moves to the test suite, where it
  can fail.
- **How often:** Once per such event. No change to the line counts.
- **Test:** Logging off: the paths are played and no text is made. The suite checks every trigger's event names.
- **Recommendation:** Yes. The cost is far too small to notice, but the standard blocks every row of this kind.

### DC-2: Say what an equipment update did, or what it waits for

- **Id:** `DEBUG:missing:modules/Equip.lua:Update`
- **Flow:** F3. **Where:** `modules/Equip.lua:261`, `modules/Equip.lua:247`, `:223`, `:388`. **Rule:**
  debug-logging-§8, §9
- **Before:** Nothing. An outfit that goes on, one that waits for combat, death, a cast or a delay, one with nothing
  to change and one whose items are not found all look the same: no line. A missing item is said in chat only, and
  only while that setting is on.
- **After:** `[Equip] waiting: combat`, once per change of reason, and one line per run that found something to do:
  `[Equip] 2 changes: MainHandSlot, HeadSlot; not found: Lost Helm (HeadSlot)`.
- **How often:** One line per run that changes gear, one per change of the waiting reason. Nothing in a steady state.
- **Test:** Each gate writes its reason once over repeated tries. A run with changes, one with a missing item and one
  with nothing to do.
- **Recommendation:** Yes. This is the first thing to look at in almost every bug report.

### DC-3: Say which outfit was worn or taken off, and by whom

- **Id:** `DEBUG:missing:modules/OutfitStack.lua:Wear`
- **Flow:** F2, F14. **Where:** `modules/OutfitStack.lua:266`, `modules/OutfitStack.lua:300`, `:323`, `:338`, `:167`.
  **Rule:** debug-logging-§8
- **Before:** Nothing by hand, by key, by command or from the bar. A trigger's own line is the only sign. A key with
  no outfit, and a second press within 0.75 seconds, are dropped in silence.
- **After:** `[Stack] wear 'Tank' (key 1), now on top` or `... already worn`, `[Stack] remove 'Tank' (by hand)`,
  `[Stack] no outfit worn is Complete: 'Normal' put on`, `[Stack] key 2: no outfit` and `[Stack] key 1: repeat
  ignored`.
- **How often:** One line per wear or removal that changes something, one per dropped key press.
- **Test:** Each caller, an outfit already on top, an unbound key and a repeat.
- **Recommendation:** Yes. Without it the log cannot tell a player's own click from the addon's work.

### DC-4: Say why a trigger did nothing

- **Id:** `DEBUG:missing:modules/Triggers_Binder.lua:Dispatch`
- **Flow:** F4, F5. **Where:** `modules/Triggers_Binder.lua:150`, `modules/Triggers_Binder.lua:105`, `:114`, `:306`,
  `:432`. **Rule:** debug-logging-§8
- **Before:** A trigger that is off, off in combat, failed, unavailable or never set up leaves no line, and neither
  does one whose own option says no (in a dungeon, in PvP). The line of one that acts names the outfit by a number:
  `[Trigger] RIDING on o8: equip`.
- **After:** `[Trigger] RIDING 'Riding': nothing (off in combat)`, on change only; `[Trigger] 6 set up, 1 off, 1
  unavailable` when they are set up; `[Trigger] RIDING 'Riding' failed: ...`; and the outfit's name in every line.
- **How often:** On change of the answer per outfit. One line per set-up. Nothing in a steady state.
- **Test:** Each refusal once over ten events; the name in the line; the counts at login and after `/or auto on`.
- **Recommendation:** Yes. "My riding outfit did not go on" cannot be answered today.

### DC-5: Say when an outfit is made, renamed, changed or deleted

- **Id:** `DEBUG:missing:modules/Outfits.lua:Create`
- **Flow:** F1, F6. **Where:** `modules/Outfits.lua:255`, `modules/Outfits.lua:276`, `:302`, `:329`, `:450`, `:510`,
  `:598`. **Rule:** debug-logging-§8, data mutations
- **Before:** Nothing. Only an outfit's own settings leave a `[Set]` line, and that line does not name the outfit.
- **After:** `[Outfit] created 'Tank' (o6, Accessory)`, `[Outfit] renamed 'Tank' to 'Tanking'`, `[Outfit] 'Tanking':
  HeadSlot off`, `[Outfit] deleted 'Tanking'`, `[Outfit] deleted all 7`, `[Outfit] 'Tank': key 1`.
- **How often:** One line per edit. *Update to equipped items* writes one line, not one per slot.
- **Test:** Each edit writes one line; an edit that changes nothing writes none.
- **Recommendation:** Yes.

### DC-6: Say when gear changed by hand is saved into an outfit

- **Id:** `DEBUG:missing:modules/OutfitStack_Watch.lua:absorb`
- **Flow:** F7. **Where:** `modules/OutfitStack_Watch.lua:138`, `modules/OutfitStack_Watch.lua:96`, `:127`. **Rule:**
  debug-logging-§8, data mutations
- **Before:** Nothing. With the window open the swapped item is written into the selected outfit; with it closed a
  temporary outfit is made.
- **After:** `[Stack] worn by hand: MainHandSlot, saved into 'Tank'` or `[Stack] worn by hand: MainHandSlot, kept as a
  temporary outfit`.
- **How often:** One line per swap by hand.
- **Test:** A swap with the window open, with it closed, and one undone.
- **Recommendation:** Yes. It is the one way an outfit changes with no command from the player.

### DC-7: Say what the Equipment Manager sync added, removed or gave up on

- **Id:** `DEBUG:missing:modules/EquipmentManager.lua:Sync`
- **Flow:** F8. **Where:** `modules/EquipmentManager.lua:403`, `modules/EquipmentManager.lua:363`, `:380`, `:477`,
  `:502`, `:517`, `:567`. **Rule:** debug-logging-§8, data mutations
- **Before:** Nothing. A set deleted in Blizzard's window deletes its outfit here with no line. Saving an outfit
  there, taking it out, a sync held for combat and a save that gave up after 10 seconds are silent in the log too.
- **After:** `[EM] 3 sets: added 'Raid', removed 'Old'`, on change only; `[EM] saved 'Tank' as a set`; `[EM] held for
  combat`; `[EM] gave up saving 'Tank': not worn in 10 s`.
- **How often:** One line per sync that changed something, one per save. A sync that changes nothing writes none.
- **Test:** A set added, removed, saved, taken out, held and given up; ten syncs with no change write nothing.
- **Recommendation:** Yes. It answers "my outfit disappeared".

### DC-8: Say why the outfit window is shown or hidden

- **Id:** `DEBUG:missing:modules/Dock.lua:Open`
- **Flow:** F9. **Where:** `modules/Dock.lua:605`, `modules/Dock.lua:576`, `:132`, `:786`, `:795`. **Rule:**
  debug-logging-§8, windows
- **Before:** The only sign of an opening is a `[TIMING]` line. Hidden by combat, put away with its X, wished for
  while the character sheet is closed and pressed twice in combat leave nothing.
- **After:** `[Dock] shown`, `[Dock] hidden (combat)`, `[Dock] hidden (closed)`, `[Dock] wanted, waiting: combat` or
  `... the sheet is closed`, on change only.
- **How often:** One line per change of state.
- **Test:** Each reason, once over repeated redraws.
- **Recommendation:** Yes.

### DC-9: Say why the outfit bar is shown or hidden

- **Id:** `DEBUG:missing:modules/Bar.lua:Refresh`
- **Flow:** F10. **Where:** `modules/Bar.lua:405`, `modules/Bar.lua:193`, `:150`, `:568`. **Rule:** debug-logging-§8,
  windows
- **Before:** `[Set]` lines when the player changes the switch. Hidden by General visibility at the start of a fight,
  by a pet battle or by closing it in test mode leaves nothing.
- **After:** `[Bar] shown` and `[Bar] hidden (visibility: outOfCombat)`, `(pet battle)` or `(switched off)`, on change
  only.
- **How often:** One line per change of state.
- **Test:** Each reason, once over repeated redraws; a hundred fights with visibility *always* write nothing.
- **Recommendation:** Yes.

### DC-10: Say what login did to the saved outfits

- **Id:** `DEBUG:missing:modules/Outfits_Seed.lua:LoadPass`
- **Flow:** F1. **Where:** `modules/Outfits_Seed.lua:201`, `core/Database.lua:65`, `modules/Outfits_Seed.lua:109`,
  `:229`, `core/OutfitterReborn.lua:21`. **Rule:** debug-logging-§8, initialization
- **Before:** `[Init]` gives the counts and nothing else. A data upgrade, a repaired store, the built-in outfits being
  added, that work waiting for combat, and the old Outfitter running beside this addon leave no line.
- **After:** Held until logging is turned on: `[Init] data upgraded 2 -> 3`, `[Init] added 5 built-in outfits`,
  `[Init] repaired: 1 lost outfit dropped`, `[Init] waiting for combat to end`, `[Init] the old Outfitter is loaded`.
- **How often:** At most once each per login, and only when it happened.
- **Test:** An old store, a fresh character, a damaged store and a login in combat, each read after turning logging
  on.
- **Recommendation:** Yes.

### DC-11: Say when a profile is deleted, and word the other profile lines

- **Id:** `DEBUG:missing:core/Database.lua:InitDB:OnProfileDeleted`
- **Flow:** F12. **Where:** `core/Database.lua:47`, `core/Database.lua:34`. **Rule:** debug-logging-§8, §10
- **Before:** Deleting a profile writes nothing. The others print the program's own event name: `[Set] OnProfileCopied
  'Default'`.
- **After:** `[Set] deleted profile 'Alt'`, `[Set] switched to profile 'Alt'`, `[Set] copied profile 'Default'`,
  `[Set] reset profile 'Alt'`.
- **How often:** Once per event. One line added for a deletion.
- **Test:** Each of the four events writes its own words.
- **Recommendation:** Yes.

## Does not block

### DC-12: Make the report show the real settings

- **Id:** `DEBUG:missing:diagnostics:settings`
- **Flow:** F11. **Where:** `modules/Diagnostics.lua:65`, `tests/test_diagnostics.lua:51`. **Rule:** debug-logging-§14
- **Before:** The settings part of `/or diagnostics` is wrong. It lists all 75 settings as `nil`, whatever the player
  chose: with the addon turned off it still reads `enabled = nil (true)`. The section hands the library a reader that
  takes a setting's path, and the library gives it the whole row. The suite replaces that part of the report with a
  stand-in, so nothing failed.
- **After:** Only the settings that differ from their defaults, with their values: `scale = 1.2 (1)`. `enabled` is
  always shown.
- **How often:** The report drops from 114 lines to 41 with the same data. That also takes it under the 100 lines a
  frame of audit row OR-20 for most players.
- **Test:** The real report, with one setting changed: it shows that value and no default.
- **Recommendation:** Yes, first of all. The rule does not let it block a release, because the log itself still has
  every change, but the report misleads whoever reads it.

### DC-13: Say when the character's state changes

- **Id:** `DEBUG:missing:modules/States.lua:Set`
- **Flow:** F5. **Where:** `modules/States.lua:145`, `modules/PlayerState.lua:48`, `modules/States_Zone.lua:103`,
  `modules/States.lua:168`. **Rule:** debug-logging-§8
- **Before:** Nothing. Mounted, stealth, forms, dining, the zone, combat, death and spec change without a line, and
  neither does a time when the game refuses to say which buffs are on.
- **After:** `[States] RIDING on`, `[Zone] Warsong Gulch (pvp)`, `[States] combat on`, `[States] buffs can't be read
  now`, on change only.
- **How often:** One line per change. A long fight or flight adds nothing.
- **Test:** Each edge once; a hundred polls with nothing changing write nothing.
- **Recommendation:** Yes. With DC-4 it separates "the game did not say so" from "the trigger said no".

### DC-14: Say what waits for combat to end

- **Id:** `DEBUG:missing:core/SecureQueue.lua:Run`
- **Flow:** F9, F14. **Where:** `core/SecureQueue.lua:73`, `core/SecureQueue.lua:88`. **Rule:** debug-logging-§8
- **Before:** Nothing for work held by the queue that holds the window, the quick slots and the action bar page.
- **After:** `[Queue] held for combat: dock.hide`, once per item, and `[Queue] done after combat: 2`.
- **How often:** One line per item held, one when combat ends and something was held.
- **Test:** An item held twice writes once; an empty queue writes nothing.
- **Recommendation:** Yes.

### DC-15: Say what a bank move did

- **Id:** `DEBUG:missing:modules/Bank.lua:run`
- **Flow:** F15. **Where:** `modules/Bank.lua:70`, `modules/Bank.lua:36`, `:63`. **Rule:** debug-logging-§8
- **Before:** Chat only, for a refusal. The log has nothing.
- **After:** `[Bank] deposit 'Riding': 1 item` or `[Bank] deposit 'Riding': refused (the bank is closed)`.
- **How often:** One line per command or menu choice.
- **Test:** The bank open, closed, and full.
- **Recommendation:** Yes.

### DC-16: Say how an outfit search ended

- **Id:** `DEBUG:missing:modules/Optimize.lua:deliver`
- **Flow:** F13. **Where:** `modules/Optimize.lua:212`, `modules/Optimize.lua:88`, `:364`, `:372`. **Rule:**
  debug-logging-§8
- **Before:** `[Opt] genetic search for Riding over 18 slots` at the start of a search for several stats, and nothing
  at its end. A search for one stat, an unknown stat and a canceled search leave no line of their own.
- **After:** `[Opt] 'Riding' (Stamina): 14 items`, `... : nothing found`, `... : canceled` or `... : stopped, the
  addon was turned off`.
- **How often:** One line per search.
- **Test:** Each ending.
- **Recommendation:** Yes.

### DC-17: Say why a click or a command was refused

- **Id:** `DEBUG:missing:modules/QuickSlots_Ammo.lua:Open`
- **Flow:** F16, F17. **Where:** `modules/QuickSlots_Ammo.lua:373`, `modules/Preview.lua:59`,
  `modules/Commands.lua:54`. **Rule:** debug-logging-§8
- **Before:** Three refusals reach chat and not the log: ammo in combat (WoW Forever), test mode in combat, and a
  command with an outfit name that does not exist.
- **After:** `[Dock] ammo refused (combat)`, `[Test] refused (combat)`, `[Stack] no outfit named 'Nobody'`.
- **How often:** One line per refusal.
- **Test:** Each refusal writes one line beside its chat message.
- **Recommendation:** Yes. Small, and it completes the picture in a pasted log.

### DC-18: Put the worn outfits and the live state in the report

- **Id:** `DEBUG:missing:diagnostics:state`
- **Flow:** F2 to F10. **Where:** `modules/Diagnostics.lua:68`, `modules/Diagnostics.lua:75`, `:76`. **Rule:**
  debug-logging-§14
- **Before:** The report counts outfits and triggers and lists neither. It does not show which outfits are worn, which
  states are on, whether the window or the bar is up and why not, or what waits for combat. Turned off, its zone part
  still reads "No zone outfits apply here" instead of saying the addon is off.
- **After:** A `worn` section (the order, temporary outfits named as such, the selected one), an `outfits` section
  (name, trigger, on or off, missing items, key), a line of active states, one line each for the window and the bar
  with the reason, the work held for combat, and "turned off" where that is the answer.
- **How often:** Only when the report is asked for. About 10 lines and one per outfit, with a limit of 40 outfits.
- **Test:** The real report with outfits worn, none worn, and turned off.
- **Recommendation:** Yes, together with DC-12.

### DC-19: Stop a trigger repeating the same line

- **Id:** `DEBUG:noise:modules/Triggers_Binder.lua:Dispatch`
- **Flow:** F4. **Where:** `modules/Triggers_Binder.lua:161`. **Rule:** debug-logging-§9, anti-pattern #91
- **Before:** The same line on every tick or event while nothing changes. Measured over 100 passes: 100 lines for one
  long fall, 100 for buff changes with a *Has Buff* outfit already on, and 100 for casts of other spells with a
  *Spellcast* outfit already off.
- **After:** One line when the answer changes for that outfit.
- **How often:** 0 lines over the same 100 passes, in each of the three cases.
- **Test:** The three cases, 100 passes each.
- **Recommendation:** Yes. Otherwise these lines push the useful ones out of the log.

### DC-20: Stop the pet line repeating every second

- **Id:** `DEBUG:noise:modules/Companion.lua:reconcile`
- **Flow:** F16. **Where:** `modules/Companion.lua:132`. **Rule:** debug-logging-§9, anti-pattern #91
- **Before:** `[Pet] dismiss ...: blocked (combat)` every second until combat ends: 100 lines in 100 seconds.
- **After:** The line once per reason.
- **How often:** 1 line over the same 100 seconds.
- **Test:** A pet waiting through 100 seconds of combat, then a second reason.
- **Recommendation:** Yes.

### DC-21: List what is left out on purpose

- **Id:** `DEBUG:missing:docs/debug.md:not-traced-on-purpose`
- **Flow:** F18. **Where:** `docs/debug.md:27`. **Rule:** debug-logging-§8
- **Before:** `docs/debug.md` has no such list, so each check asks again.
- **After:** A `## Not traced on purpose` section naming tooltips, the bar's look and layout, outfit icons, and the
  slot checkboxes and flyout tint, with the reason: what they show can be seen, and their settings are in the report.
- **How often:** No line in the log.
- **Test:** None. It is a document.
- **Recommendation:** Yes. None of the four is a main flow.

## For LibKa0s

### L-1: The open timer builds its text while logging is off

- **Id:** `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer`
- **Where:** `libs/LibKa0s/DebugLogTiming.lua:145`, `:122`, `:97`
- **Before:** every timed opening makes its line's text before it checks whether logging is on: 15 openings, 60 such
  calls in the measured session.
- **After:** the check comes first. `libs/LibKa0s/Lifecycle.lua:149` and `libs/LibKa0s/Slash.lua:516` build their
  lines the same way.
- The fix belongs in the library, not in this addon's copy. The same finding came up in other addons on the same day,
  so one library issue is enough.

## Side findings

- The suite's stand-in for the report (`tests/test_diagnostics.lua:51`) answers `true` for the settings part, which is
  how DC-12 went unseen. Its test should run the library's own report.
- The header comment of `core/DebugLogSetup.lua` names four tags nothing writes. DC-3, DC-7, DC-9 and DC-13 would make
  it true.
