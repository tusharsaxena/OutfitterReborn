# Outfitter Reborn: debug coverage, plan, 2026-12-31, second check

Status: closed

| Row | Id | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|
| DC-1 | `DEBUG:missing:modules/Dialog_Outfit.lua:Done` | yes, 2026-12-31 | `test_debug_coverage` | DBG-OR-8 | 85e12b6 |
| DC-2 | `DEBUG:missing:modules/Triggers_CondQuest.lua:summonPet` | yes, 2026-12-31 | `test_debug_coverage` | DBG-OR-8 | 85e12b6 |

Both questions are in `docs/pre-release-checklist/attempt.json`. DC-2 also says `no pet chosen` when the outfit's trigger
names no pet, so that it is not taken for a pet that is gone.

## The counts

|  | First check, 2026-12-31 | Second check | After the build |
|---|---|---|---|
| Lines in a normal session | 171 | 171 | 171 |
| Lines in a steady state of 100 passes, worst case | 1, and 200 for 100 fights | the same | the same |
| Lines in the diagnostics report, sample data | 55 | 55 | 55 |

The last column is from the check run after the build, `docs/debug-coverage/2026-12-31-3/`. Each new line comes only with a
refusal, and the measured session has none of those.
