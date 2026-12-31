# Debug

The debug surfaces of Ka0s Outfitter Reborn: the console, the logging flag, and the diagnostics
report (documentation-§3, Tier 2; debug-logging-§14). The console is `LibKa0s-DebugLog-1.0`'s, built
from the descriptor in `core/DebugLogSetup.lua`; its window, buffer, formatting and Copy/Clear are the
library's and are documented there.

## The console and the flag

| Command | Effect |
|---|---|
| `/or debug on` / `off` | Turns logging on or off. The flag is `NS.State.debug`: session-only, never saved, off after every `/reload` |
| `/or debug` | Shows or hides the console window; the flag is untouched |
| `/or debug diagnostics` | Runs the diagnostics report (below) |
| *Debug console* checkbox | General › Master controls: the same window toggle |

Trace lines go through the gated sink `NS.Debug(tag, fmt, …)`, which costs nothing while the flag is
off. A repeating path uses `NS.DebugChanged` or `NS.DebugOnce` (`NS.DebugForget(key)` re-arms a key,
so its next line is written whatever it says), and a state line written at
`OnEnable` uses `NS.DebugAtEnable`, held until logging is turned on (debug-logging-§8, §9). With the
library absent, a stub keeps the flag and the acknowledgment and says once that the window is
unavailable.

When logging turns on, the console writes one `Init` line from the host's `initSummary`: brand,
version, schema version, profile, and how many outfits this character has and how many carry a
trigger.

## Tags

A tag is one word; a trigger id, an outfit name or a slot goes in the message, never in the tag.

| Tag | Written by |
|---|---|
| `Init` | The console, once, when logging turns on; what login did, held until then: a data upgrade, the built-in outfits added, a repair, a wait for combat to end, the old Outfitter loaded (`core/Database.lua`, `modules/Outfits_Seed.lua`, `core/OutfitterReborn.lua`) |
| `Set` | `core/Database.lua`: a profile switched, copied, reset or deleted, in words; the schema write seam |
| `Skin` | `core/SkinSetup.lua`: the skin choice and the picker |
| `Perf` | The performance harness |
| `Diag` | The diagnostics report |
| `Report` | `modules/Commands.lua`: the report verbs' lines (`missing`, `zone`, `iteminfo`; see *Reports* below) |
| `Equip` | `modules/Equip.lua`: what an update changed, by slot, and the items it did not find; what a wanted update waits for (combat, death and the rest of its gates), once per change; a surfaced bracket error (`update`, `flush`, `batch`, `execute`, or a depth stranded at `PLAYER_ENTERING_WORLD`), with its message |
| `Stack` | `modules/OutfitStack.lua`: an outfit worn or removed, and who asked (by hand, a key, its trigger, the addon), the Complete outfit put back on, a key's ignored repeat and a key with no outfit; `modules/OutfitStack_Watch.lua`: gear changed by hand, by slot, and where it went; `modules/Commands.lua`: a name no outfit has |
| `Outfit` | `modules/Outfits.lua`: an outfit created, renamed, edited, bound to a key or deleted. An edit that changes nothing writes nothing; `modules/Dialog_Outfit.lua`: an outfit the dialog refused to make or rename, with the reason; `modules/Bar_Buttons.lua`: an item dropped on the bar that can make no outfit, and why |
| `Trigger` | The trigger binder (`modules/Triggers_Binder.lua`): each answer of a trigger, with its outfit, when it differs from the last or will change what is worn, and the reason when the trigger's own options said no; how many triggers were set up, off, unavailable and refused; an outfit whose trigger was not set up; a trigger that failed, with the error; `modules/Triggers_Effects.lua`: an action bar page effect on a client with no page function |
| `States` | `modules/States.lua`: each state that turns on or off (mounted, swimming, a form), the auras turning unreadable and readable again, a write to an unknown state; `modules/PlayerState.lua`: combat, death and the specialization |
| `Zone` | `modules/States_Zone.lua`: one line per move, with the instance type, the map id and the zone outfits' states it turned on |
| `Dock` | `modules/Dock.lua`: the outfit window shown, hidden or waiting, and why, once per change; the follow fallback, when the window's anchor is refused and it sits in the sheet holder; `modules/QuickSlots_Ammo.lua`: the ammo flyout refused in combat, or with no ammo to list |
| `Bar` | `modules/Bar.lua`: the outfit bar shown or hidden, and why, once per change |
| `Queue` | `core/SecureQueue.lua`: work held until combat ends, once per key, and how much ran or was dropped |
| `EM` | `modules/EquipmentManager.lua`: the sets a sync added or removed, a sync held back and why, an outfit saved as a set or taken out of it, and why one was not |
| `Bank` | `modules/Bank.lua`: each deposit or withdrawal, with how many items were to move, or why it was refused |
| `Opt` | `modules/Optimize.lua`: how a search ended (how many items, nothing found, canceled, stopped, failed) or why it was refused; `modules/Optimize_Genetic.lua`: a search over several stats starting |
| `Test` | `modules/Preview.lua`: test mode on (and whether it opened the bar), a swap of its held state (`full`, `empty`), off (and why), and refused in combat |
| `TIMING` | `NS.OpenTimer` (`core/DebugLogSetup.lua`, the library's timer): one line per timed open or transition, and a long frame's ([`performance.md`](performance.md#timing-marks)) |
| `Pet` | `modules/Companion.lua`: a wish held back and its reason, once per reason, a finished or canceled wish, a give-up at the cap or the deadline; `modules/Triggers_CondQuest.lua`: a Companion outfit whose pet was not summoned, and why |
| `Broker` | `modules/Broker.lua`: once at load, when LibDataBroker-1.1 is absent and there is no Outfits broker object |

The library writes the latch's stand-down and stand-up edges with their holds, and the launcher's
registration lines, through the same sink.

## Not traced on purpose

The owner ruled on 2026-12-31 that these write no line:

| Surface | Why |
|---|---|
| Tooltips | What they show can be seen |
| The outfit bar's look and layout | They can be seen, and every setting off its default is in the report |
| Outfit icons | They can be seen |
| The slot check boxes and the flyout tint | They can be seen, and the outfit edit they make has its own line |

## Reports

A report is a multi-line read-out a player asks for by name (debug-logging-§15, LibKa0s#79). Three
verbs write one, through `NS.DebugLog:Report`, into the debug console under the `Report` tag after a
`/or <verb>` header: **ungated** (it lands with logging off and leaves it off), the console opens if
it is hidden, and chat gets exactly one pointer line, `<verb>: N lines written to the debug console.
Use Copy to share it.` (N counts the header).

| Verb | The report | Stays in chat instead |
|---|---|---|
| `/or missing` | The intro and one line per missing item of every outfit | The bank-closed refusal; *No items are missing* (a one-line answer) |
| `/or zone` | What the zone detection sees (instance, map id, a map the zone table misses, the zone outfits in force), then the equipment bracket's state with its STUCK line | Nothing: it always reports |
| `/or iteminfo <link>` | The link, then every parsed field through the secret-safe reader | *Not a readable item link.* (no link, a non-item, a secret link) |

Without the library the stub streams the same lines to chat, with no pointer. Everything else a verb
says (acknowledgments, refusals, usage, `/or help`, `/or list`) stays in chat.

## The diagnostics report

`/or diagnostics` (or `/or debug diagnostics`) writes a report into the debug console, after
whatever the console already holds, and turns logging on for the session. It reads state and never
acts: no hold, no event, safe in combat, and it runs while the addon is disabled. A report past 100
lines writes its first line at once and the rest at up to 50 lines a frame (`stepReports`,
performance-§13); **Copy** writes what is left first, and disabling the addon stops it with one line
that says how many lines were not written. The
library writes the markers (the full brand in both), the identity header, the per-section `pcall` and
the cap; `modules/Diagnostics.lua` supplies this addon's sections:

| Section | Lines |
|---|---|
| `identity` | Stored and code schema versions; the profile; `enabled` and whether the latch is down; the active holds |
| `settings` | Every setting that differs from its default, and `enabled` always |
| `state` | Outfit count and how many carry a trigger; whether the old Outfitter is loaded; test mode; the states that are on; the outfit window and the outfit bar, shown or hidden and why; the work held for combat |
| `worn` | The worn outfits from the bottom up, a temporary one by its slots, and the outfit selected in the window |
| `outfits` | Each outfit's id, name and category, its trigger and whether that is on, how many of its items are missing (not read for an Equipment Manager outfit, or while the addon is disabled), and its key. At most 40, then how many are left out |
| `zone` | What `/or zone` shows first: the instance with its map id, a map the zone table misses, and the zone outfits in force or "No zone outfits apply here"; while the addon is disabled, the instance and that zones are not followed |
| `equip` | The equipment bracket's depth and pending update, the next update, the last error, and the STUCK line when the count outruns the running batches |
| `bindings` | Every trigger binding switched off for the session with the error that did it (`outfitId:triggerId`), and the trigger ids no descriptor answers |
| `rejected` | Every event name the client refused at registration, the core's and the trigger binder's |
| `timing` | `large data loads: none`, then each timed open or transition this session: how many, the first, the last and the largest in ms ([`performance.md`](performance.md#timing-marks)) |

To send a report: `/or debug on`, reproduce the bug, `/or diagnostics`, then open the console with
`/or debug` if it is not open, press **Copy** and send the whole text. The report redacts nothing, so
it goes to the maintainer privately rather than into a public issue.
