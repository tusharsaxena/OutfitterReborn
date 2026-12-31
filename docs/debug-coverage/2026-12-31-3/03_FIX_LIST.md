# Outfitter Reborn: debug coverage, fix list, 2026-12-31, third check

Nothing to fix. The two rows of the second check are built, and no line is unsafe or noise.

## Small leftovers, not asked

Two refusals in side features still leave no line. Neither blocks a release, and a log is not needed to explain either,
so they are named here without a question.

- **A cooking fire pet the character does not own** (`modules/Triggers_CondTrade.lua:184`). The Cooking trigger puts the
  outfit on and no pet comes. The outfit's own lines are there.
- **Delete all outfits, refused in combat** (`modules/Popups.lua:81`, `:135`). Chat says why, and the log has the
  `[States] combat on` line before it.

## For LibKa0s

### L-1: The open timer builds its text while logging is off

- **Id:** `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer`
- **Where:** `libs/LibKa0s/DebugLogTiming.lua:145`, `:122`, `:97`, unchanged in v1.152.0.
- Recorded on 2026-12-30 and settled there as a library matter. It is not asked again. The fix belongs in the library,
  not in this addon's copy.

## Side findings

None new.
