# Outfitter Reborn: debug coverage, fix list, 2026-12-31

Nothing to fix. The 21 rows of `docs/debug-coverage/2026-12-30/` are built, and this check found no new ones.

## For LibKa0s

### L-1: The open timer builds its text while logging is off

- **Id:** `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer`
- **Where:** `libs/LibKa0s/DebugLogTiming.lua:145`, `:122`, `:97`, unchanged in v1.151.0.
- Recorded on 2026-12-30 and settled there as a library matter. It is not asked again. The fix belongs in the library,
  not in this addon's copy.

## Side findings

- The suite's stand-in for the profile library does not report a deleted profile. The test in
  `tests/test_debug_coverage.lua` calls the handler itself. A stand-in that reports it would belong in LibKa0s's test kit.
