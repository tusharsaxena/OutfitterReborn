# Outfitter Reborn: debug coverage, plan, 2026-12-31, second check

Status: awaiting rulings

| Row | Id | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|
| DC-1 | `DEBUG:missing:modules/Dialog_Outfit.lua:Done` |  |  |  |  |
| DC-2 | `DEBUG:missing:modules/Triggers_CondQuest.lua:summonPet` |  |  |  |  |

Both questions are in `docs/pre-release-checklist/attempt.json`.

## The counts

|  | First check, 2026-12-31 | Now |
|---|---|---|
| Lines in a normal session | 171 | 171 |
| Lines in a steady state of 100 passes, worst case | 1, and 200 for 100 fights | the same |
| Lines in the diagnostics report, sample data | 55 | 55 |
