# Outfitter Reborn: debug coverage, plan, 2026-12-30

Status: awaiting rulings

## The rulings

None yet. The 21 questions and the library report are in `docs/pre-release-checklist/attempt.json`, under the `debug`
step, with these ids. No addon code has changed.

## The ledger

| Row | Id | Blocks | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/Preview.lua:Start` | yes |  |  |  |  |
| DC-2 | `DEBUG:missing:modules/Equip.lua:Update` | yes |  |  |  |  |
| DC-3 | `DEBUG:missing:modules/OutfitStack.lua:Wear` | yes |  |  |  |  |
| DC-4 | `DEBUG:missing:modules/Triggers_Binder.lua:Dispatch` | yes |  |  |  |  |
| DC-5 | `DEBUG:missing:modules/Outfits.lua:Create` | yes |  |  |  |  |
| DC-6 | `DEBUG:missing:modules/OutfitStack_Watch.lua:absorb` | yes |  |  |  |  |
| DC-7 | `DEBUG:missing:modules/EquipmentManager.lua:Sync` | yes |  |  |  |  |
| DC-8 | `DEBUG:missing:modules/Dock.lua:Open` | yes |  |  |  |  |
| DC-9 | `DEBUG:missing:modules/Bar.lua:Refresh` | yes |  |  |  |  |
| DC-10 | `DEBUG:missing:modules/Outfits_Seed.lua:LoadPass` | yes |  |  |  |  |
| DC-11 | `DEBUG:missing:core/Database.lua:InitDB:OnProfileDeleted` | yes |  |  |  |  |
| DC-12 | `DEBUG:missing:diagnostics:settings` | no |  |  |  |  |
| DC-13 | `DEBUG:missing:modules/States.lua:Set` | no |  |  |  |  |
| DC-14 | `DEBUG:missing:core/SecureQueue.lua:Run` | no |  |  |  |  |
| DC-15 | `DEBUG:missing:modules/Bank.lua:run` | no |  |  |  |  |
| DC-16 | `DEBUG:missing:modules/Optimize.lua:deliver` | no |  |  |  |  |
| DC-17 | `DEBUG:missing:modules/QuickSlots_Ammo.lua:Open` | no |  |  |  |  |
| DC-18 | `DEBUG:missing:diagnostics:state` | no |  |  |  |  |
| DC-19 | `DEBUG:noise:modules/Triggers_Binder.lua:Dispatch` | no |  |  |  |  |
| DC-20 | `DEBUG:noise:modules/Companion.lua:reconcile` | no |  |  |  |  |
| DC-21 | `DEBUG:missing:docs/debug.md:not-traced-on-purpose` | no |  |  |  |  |
| L-1 | `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer` | no |  |  |  |  |

Build order, once ruled: DC-12 and DC-1 first, then DC-2, DC-3 and DC-4 with DC-19 (the same function), then the rest.
DC-18 last, because its sections use the reasons the other rows work out.

## The counts

|  | Before | After |
|---|---|---|
| Lines in a normal session | 58 |  |
| Lines in a steady state of 100 passes, worst case | 100 |  |
| Lines in the diagnostics report, sample data | 114 |  |
