# Outfitter Reborn: debug coverage, fix list, 2026-12-31, second check

Two findings, both minor. Neither blocks a release: the player sees the reason each time, and the log does not. No line is
unsafe and none is noise.

### DC-1: Say why an outfit could not be made or renamed

- **Id:** `DEBUG:missing:modules/Dialog_Outfit.lua:Done`
- **Kind:** missing, minor (debug-logging-§8, refusals and no-ops, with the reason). Blocks: no.
- **Where:** `modules/Dialog_Outfit.lua:191`, the one place the dialog shows a refusal; `modules/Bar_Buttons.lua:112` and
  `:117`, the item dropped on the bar.
- **Before:** Nothing. The dialog shows "That name is already used", that the name is too long for the Equipment Manager,
  or what the stat search said. A dropped item gets a chat line.
- **After:** `[Outfit] new 'Healer': refused (That name is already used)`,
  `[Outfit] rename 'Tank' to 'Healer': refused (That name is already used)`,
  `[Outfit] item drop: refused (not equippable)`.
- **How often:** once per press of **Done** or per drop that is refused. The counts in `02_COVERAGE.md` do not change.
- **Test:** each refusal played with logging on gives one line with its reason; with logging off, nothing is written or
  built. Both clients.
- **Audit row:** none.

### DC-2: Say when a companion pet or ammo is not there

- **Id:** `DEBUG:missing:modules/Triggers_CondQuest.lua:summonPet`
- **Kind:** missing, minor (debug-logging-§8, refusals and no-ops, with the reason). Blocks: no.
- **Where:** `modules/Triggers_CondQuest.lua:94`; `modules/QuickSlots_Ammo.lua:378`, on WoW Forever.
- **Before:** Chat only: "Couldn't find that pet", "No ammo in your bags".
- **After:** `[Pet] not summoned for 'Riding': no such pet in the journal`, `[Dock] ammo refused (none to list)`.
- **How often:** once per wear of an outfit whose pet is gone, and once per click on the ammo slot with nothing to list.
- **Test:** as for DC-1. The pet on both clients, the ammo on WoW Forever.
- **Audit row:** none.

## For LibKa0s

### L-1: The open timer builds its text while logging is off

- **Id:** `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer`
- **Where:** `libs/LibKa0s/DebugLogTiming.lua:145`, `:122`, `:97`, unchanged in v1.152.0.
- Recorded on 2026-12-30 and settled there as a library matter. It is not asked again. The fix belongs in the library,
  not in this addon's copy.

## Side findings

None new.
