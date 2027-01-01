# Outfitter Reborn: debug coverage, plan, 2026-12-30

Status: closed 2026-12-31

## The rulings

2026-12-31, the owner, through the pre-release run (`docs/pre-release-checklist/attempt.json`): "yes, as recommended" on
all 21 rows, DC-1 to DC-21. Built the same day. The library report L-1 is for LibKa0s and changes nothing here.

## The ledger

| Row | Id | Blocks | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/Preview.lua:Start` | yes | yes, 2026-12-31 | read in the code; `test_triggers` holds the event names | none | 9ad509a |
| DC-2 | `DEBUG:missing:modules/Equip.lua:Update` | yes | yes, 2026-12-31 | `test_debug_coverage` | DBG-OR-1, DBG-OR-7 | 9ad509a |
| DC-3 | `DEBUG:missing:modules/OutfitStack.lua:Wear` | yes | yes, 2026-12-31 | `test_debug_coverage` | DBG-OR-1 | 9ad509a |
| DC-4 | `DEBUG:missing:modules/Triggers_Binder.lua:Dispatch` | yes | yes, 2026-12-31 | `test_debug_coverage` | DBG-OR-2 | 9ad509a |
| DC-5 | `DEBUG:missing:modules/Outfits.lua:Create` | yes | yes, 2026-12-31 | `test_debug_coverage` | DBG-OR-3 | 9ad509a |
| DC-6 | `DEBUG:missing:modules/OutfitStack_Watch.lua:absorb` | yes | yes, 2026-12-31 | `test_debug_coverage` | DBG-OR-3 | 9ad509a |
| DC-7 | `DEBUG:missing:modules/EquipmentManager.lua:Sync` | yes | yes, 2026-12-31 | `test_debug_coverage` | DBG-OR-3 | 9ad509a |
| DC-8 | `DEBUG:missing:modules/Dock.lua:Open` | yes | yes, 2026-12-31 | `test_debug_coverage` | DBG-OR-4 | 9ad509a |
| DC-9 | `DEBUG:missing:modules/Bar.lua:Refresh` | yes | yes, 2026-12-31 | `test_debug_coverage` | DBG-OR-4, DBG-OR-7 | 9ad509a |
| DC-10 | `DEBUG:missing:modules/Outfits_Seed.lua:LoadPass` | yes | yes, 2026-12-31 | `test_debug_coverage` | DBG-OR-5 | 9ad509a |
| DC-11 | `DEBUG:missing:core/Database.lua:InitDB:OnProfileDeleted` | yes | yes, 2026-12-31 | `test_debug_coverage` | DBG-OR-5 | 9ad509a |
| DC-12 | `DEBUG:missing:diagnostics:settings` | no | yes, 2026-12-31 | `test_debug_coverage` | DBG-OR-6 | 9ad509a |
| DC-13 | `DEBUG:missing:modules/States.lua:Set` | no | yes, 2026-12-31 | `test_debug_coverage` | DBG-OR-2 | 9ad509a |
| DC-14 | `DEBUG:missing:core/SecureQueue.lua:Run` | no | yes, 2026-12-31 | `test_debug_coverage` | DBG-OR-1 | 9ad509a |
| DC-15 | `DEBUG:missing:modules/Bank.lua:run` | no | yes, 2026-12-31 | `test_debug_coverage` | DBG-OR-4 | 9ad509a |
| DC-16 | `DEBUG:missing:modules/Optimize.lua:deliver` | no | yes, 2026-12-31 | `test_debug_coverage` | DBG-OR-4 | 9ad509a |
| DC-17 | `DEBUG:missing:modules/QuickSlots_Ammo.lua:Open` | no | yes, 2026-12-31 | `test_debug_coverage`; the ammo part read in the code | DBG-OR-4 | 9ad509a |
| DC-18 | `DEBUG:missing:diagnostics:state` | no | yes, 2026-12-31 | `test_debug_coverage` | DBG-OR-6 | 9ad509a |
| DC-19 | `DEBUG:noise:modules/Triggers_Binder.lua:Dispatch` | no | yes, 2026-12-31 | `test_debug_coverage` | DBG-OR-2 | 9ad509a |
| DC-20 | `DEBUG:noise:modules/Companion.lua:reconcile` | no | yes, 2026-12-31 | `test_debug_coverage` | DBG-OR-7 | 9ad509a |
| DC-21 | `DEBUG:missing:docs/debug.md:not-traced-on-purpose` | no | yes, 2026-12-31 | none, a document | none | 9ad509a |
| L-1 | `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer` | no | for the library | none | none | none |

Build order, once ruled: DC-12 and DC-1 first, then DC-2, DC-3 and DC-4 with DC-19 (the same function), then the rest.
DC-18 last, because its sections use the reasons the other rows work out.

## The counts

|  | Before | After |
|---|---|---|
| Lines in a normal session | 58 | 171 |
| Lines in a steady state of 100 passes, worst case | 100 | 1, and 200 for 100 fights |
| Lines in the diagnostics report, sample data | 114 | 55 |

The After counts are from the check run after the build, `docs/debug-coverage/2026-12-31/`. Commit 9a0960d follows
9ad509a with a waiver the prose gate needs for the new suite. The worst steady case is now one line over 100 casts, when
the answer changes. A fight writes two lines, combat on and off, so 100 fights write 200; that is a change each time,
as DC-13 asks, and not a repeat.
