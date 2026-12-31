# Outfitter Reborn: debug coverage, inventory, 2026-12-31, second check

- **Standard:** v2.154.0
- **Evaluated:** 03ac63093dc6287920df6c11ef691d8d8ee68796
- **Clients:** Retail and WoW Forever (`standards/ADDONS.md`)
- **LibKa0s:** v1.152.0, vendored
- **The standard's text** was read from the sibling checkout, clean and equal to `origin/master` (e0d5927b).

Why a second check on one day: seven Lua files changed after `docs/debug-coverage/2026-12-31/`. Six edits took out
names nothing read, and the settings save boxes went with LibKa0s v1.152.0. One adds behavior: in test mode the outfit
bar moves beside the window when *Outfit window scale* changes. The standard's debug-logging section has not changed.
`main` marks a class
debug-logging-§8 names, or the work the addon exists for. The rest is `minor`.

## The flows

| # | Flow | Where | Kind |
|---|---|---|---|
| F1 | Login: saved data opened and upgraded, built-in outfits added or repaired, the old Outfitter found | `core/Database.lua:54`, `:74`, `modules/Outfits_Seed.lua:223`, `core/OutfitterReborn.lua:21` | main |
| F2 | An outfit worn, taken off or toggled: window, bar, menu, key, command, broker | `modules/OutfitStack.lua:287`, `:323`, `:346`, `:361` | main |
| F3 | The equipment update: gates, the change list, the moves, items not found | `modules/Equip.lua:247`, `:280`, `:294`, `:398` | main |
| F4 | A trigger: set up, asked, refused, acting, failing | `modules/Triggers_Binder.lua:106`, `:130`, `:167`, `:371`, `:467` | main |
| F5 | The states triggers use: mounted, stealth, forms, dining, zone, combat, death, spec, buffs | `modules/States.lua:147`, `:240`, `modules/States_Zone.lua:120`, `modules/PlayerState.lua:48` | minor |
| F6 | Outfits made, renamed, edited, deleted, given a key | `modules/Outfits.lua:254`, `:282`, `:310`, `:338`, `:419`, `:632` | main |
| F7 | Gear changed by hand, saved into an outfit or a temporary one | `modules/OutfitStack_Watch.lua:96`, `:129`, `:167` | main |
| F8 | The Equipment Manager: sync, save, take out | `modules/EquipmentManager.lua:422`, `:513`, `:542`, `:643` | main |
| F9 | The outfit window opened, closed, hidden, refused | `modules/Dock.lua:142`, `:594`, `:626`, `:647` | main |
| F10 | The outfit bar shown, hidden, drawn | `modules/Bar.lua:195`, `:420` | main |
| F11 | A setting changed, a page reset | `settings/Schema.lua:170`, `modules/Outfits_Schema.lua:107` | main |
| F12 | A profile switched, copied, reset, deleted | `core/Database.lua:39`, `:63` | main |
| F13 | An outfit built or rebuilt for stats | `modules/Optimize.lua:227`, `:297`, `:366`, `modules/Optimize_Genetic.lua:335` | minor |
| F14 | Turned off and on; work held for combat; keys while off | `core/LifecycleSetup.lua:79`, `core/SecureQueue.lua:73`, `:91` | main |
| F15 | Bank deposits and withdrawals | `modules/Bank.lua:74`, `:120`, `:163` | minor |
| F16 | Trigger effects: pets, titles, game settings; ammo on WoW Forever | `modules/Companion.lua:133`, `modules/Triggers_Effects.lua:69`, `modules/QuickSlots_Ammo.lua:374` | minor |
| F17 | Test mode, and the bar's place in it; commands that say no | `modules/Preview.lua:61`, `:100`, `modules/Bar.lua:128`, `:574`, `modules/Commands.lua:58` | minor |
| F18 | Tooltips, the bar's look, icons, slot check boxes | `modules/Bar_Chrome.lua`, `modules/Outfits.lua:802` | minor, not traced on purpose (`docs/debug.md`) |
| F19 | An outfit refused: a name in use or too long, a stat with no items, an item that cannot be worn dropped on the bar | `modules/Dialog_Outfit.lua:180`, `modules/Outfits.lua:282`, `modules/Bar_Buttons.lua:109` | minor |
| F20 | A side feature with nothing to act on: a companion pet not in the journal, no ammo to list | `modules/Triggers_CondQuest.lua:94`, `modules/QuickSlots_Ammo.lua:378` | minor |

There is no simulator. F19 and F20 are refusals the two earlier checks did not list.

## The lines

`docs/debug.md`, Tags, lists every tag with what it says. `tests/test_skeleton.lua` fails when the code writes a tag
that is not there. How often each may come:

| Tag | How often |
|---|---|
| `[Init]`, `[Launcher]`, `[Broker]` | once, when logging turns on or at login, held until then |
| `[Set]`, `[Skin]`, `[Cfg]`, `[Cmd]` | per change or command |
| `[Lifecycle]`, `[Test]`, `[States]`, `[Zone]` | per edge |
| `[Stack]`, `[Outfit]`, `[Bank]`, `[Opt]` | per request; none for an edit or a trigger that changes nothing |
| `[Equip]` | per update that changes something; a wait or a missing item once per change |
| `[Trigger]` | per change of a trigger's answer, and per answer that will change what is worn |
| `[EM]` | per sync that adds or removes; a sync held back once |
| `[Dock]`, `[Bar]` | per change of shown, hidden or the reason |
| `[Queue]` | once per piece of held work, once when it runs |
| `[Pet]` | once per reason |
| `[TIMING]`, `[Perf]` | per opening; while a performance run is on |

## The report

`/or diagnostics`, sections from `modules/Diagnostics.lua`.

| Section | Shows |
|---|---|
| `identity` | data version, profile, on or off and what holds it |
| `settings` | the settings that differ from their default, with both values, and `enabled` |
| `state` | outfit and trigger counts, the old Outfitter, test mode, the states that are on, the window and the bar with the reason, the work held for combat |
| `worn` | the worn outfits in order, temporary ones by slot, the one selected |
| `outfits` | each outfit with its trigger, on or off, its missing items and its key; at most 40 |
| `zone` | instance, map id, the zone outfits that apply; while turned off, that zones are not followed |
| `equip` | whether an update is wanted, its delay, errors this session |
| `bindings` | triggers that failed or are unavailable |
| `rejected` | events the client refused |
| `timing` | openings and their times |
