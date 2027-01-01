# Outfitter Reborn: debug coverage, inventory, 2026-12-30

- **Standard:** v2.153.1
- **Evaluated:** 50ffed772cbe1496c8fb48d2d5f46315cec56d88
- **Clients:** Retail and WoW Forever (`standards/ADDONS.md`)
- **LibKa0s:** v1.150.0, vendored
- **The standard's text** was read from the sibling checkout, clean and equal to `origin/master` (2a41941c).

`main` marks a class debug-logging-§8 names, or the work the addon exists for. The rest is `minor`.

## The flows

| # | Flow | Where | Kind |
|---|---|---|---|
| F1 | Login: saved data opened and upgraded, built-in outfits added or repaired, the old Outfitter found | `core/Database.lua:47`, `:65`, `modules/Outfits_Seed.lua:201`, `core/OutfitterReborn.lua:21` | main |
| F2 | An outfit worn, taken off or toggled: window, bar, menu, key, command, broker | `modules/OutfitStack.lua:266`, `:300`, `:323`, `:338` | main |
| F3 | The equipment update: gates, the change list, the moves, items not found | `modules/Equip.lua:261`, `:247`, `:362`, `:388` | main |
| F4 | A trigger: set up, asked, refused, acting, failing | `modules/Triggers_Binder.lua:344`, `:150`, `:105`, `:114` | main |
| F5 | The states triggers use: mounted, stealth, forms, dining, zone, combat, death, spec, buffs | `modules/States.lua:145`, `modules/States_Zone.lua:103`, `modules/PlayerState.lua:48` | minor |
| F6 | Outfits made, renamed, edited, deleted, given a key | `modules/Outfits.lua:255`, `:276`, `:302`, `:510`, `:598` | main |
| F7 | Gear changed by hand, saved into an outfit or a temporary one | `modules/OutfitStack_Watch.lua:138`, `:96`, `:127` | main |
| F8 | The Equipment Manager: sync, save, take out | `modules/EquipmentManager.lua:403`, `:477`, `:502`, `:573` | main |
| F9 | The outfit window opened, closed, hidden, refused | `modules/Dock.lua:576`, `:605`, `:624` | main |
| F10 | The outfit bar shown, hidden, drawn | `modules/Bar.lua:193`, `:405` | main |
| F11 | A setting changed, a page reset | `settings/Schema.lua:170`, `modules/Outfits_Schema.lua:107` | main |
| F12 | A profile switched, copied, reset, deleted | `core/Database.lua:32`, `:47` | main |
| F13 | An outfit built or rebuilt for stats | `modules/Optimize.lua:281`, `:347`, `modules/Optimize_Genetic.lua:335` | minor |
| F14 | Turned off and on; work held for combat; keys while off | `core/LifecycleSetup.lua:76`, `core/SecureQueue.lua:73` | main |
| F15 | Bank deposits and withdrawals | `modules/Bank.lua:107`, `:150` | minor |
| F16 | Trigger effects: pets, titles, game settings; ammo on WoW Forever | `modules/Companion.lua:128`, `modules/Triggers_Effects.lua:69`, `modules/QuickSlots_Ammo.lua:370` | minor |
| F17 | Test mode; commands that say no | `modules/Preview.lua:55`, `modules/Commands.lua:54` | minor |
| F18 | Tooltips, the bar's look, icons, slot checkboxes | `modules/Bar_Chrome.lua`, `modules/Outfits.lua:723` | minor |

There is no simulator.

## The lines

| Tag | Where | What it says | How often |
|---|---|---|---|
| `[Init]` | `core/DebugLogSetup.lua:117` | version, data version, profile, outfit and trigger counts | once, when logging turns on |
| `[Set]` | `settings/Schema.lua:170`, `modules/Outfits_Schema.lua:107` | setting = value | per change |
| `[Set]` | `core/Database.lua:34` | the raw profile event and the profile | per switch, copy or reset |
| `[Lifecycle]` | library, `core/LifecycleSetup.lua:76` | turned off or on, and what holds it | per edge |
| `[Launcher]`, `[Cmd]`, `[Cfg]` | library, `core/LauncherSetup.lua:250`, `settings/Slash.lua:215`, `settings/OptionsSetup.lua:65` | registered; command refusals; panel opened | per event |
| `[Trigger]` | `modules/Triggers_Binder.lua:161` | trigger, outfit number, action | per answer, **repeats** (DC-19) |
| `[Trigger]` | `modules/Triggers_Effects.lua:69` | an effect's result | per edge |
| `[Trigger]` | `modules/Triggers.lua:126` | a bad event name in the catalog | login only, so never seen (DC-1) |
| `[Equip]`, `[Opt]` | `modules/Equip.lua:74`, `modules/Optimize.lua:63` | an error the addon caught; written even with logging off, on purpose, and chat points to it | per error |
| `[Opt]` | `modules/Optimize_Genetic.lua:342` | a search started | per search |
| `[Pet]` | `modules/Companion.lua:49` | waiting, done, gave up, canceled | **every second** while waiting (DC-20) |
| `[Dock]` | `modules/Dock.lua:202` | the window's anchor was refused | per refusal |
| `[Broker]` | `modules/Broker.lua:355` | no broker library | once |
| `[States]` | `modules/States.lua:147` | an unknown state | per write |
| `[Skin]` | `core/SkinSetup.lua:540` | skin choices | per change |
| `[Test]` | `modules/Preview.lua:68`, `:81` | test mode on, off and why | per edge |
| `[Perf]` | `core/PerfSetup.lua:58` | the performance runs | while one runs |
| `[TIMING]` | library, through `NS.OpenTimer` | how long an opening took: window, list, menus, search | per opening |

The header comment of `core/DebugLogSetup.lua` also names `Stack`, `Zone`, `Bar` and `EM`. No line uses them today.

## The report

`/or diagnostics`, sections from `modules/Diagnostics.lua:54`.

| Section | Shows |
|---|---|
| `identity` | data version, profile, on or off and what holds it |
| `settings` | meant to be the settings that differ; prints all 75 as `nil` (DC-12) |
| `state` | outfit and trigger counts, the old Outfitter, test mode |
| `zone` | instance, map id, the zone outfits that apply |
| `equip` | whether an update is wanted, its delay, errors this session |
| `bindings` | triggers that failed or are unavailable |
| `rejected` | events the client refused |
| `timing` | openings and their times |
