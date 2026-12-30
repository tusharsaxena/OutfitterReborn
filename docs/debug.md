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
off. A repeating path uses `NS.DebugChanged` or `NS.DebugOnce`, and a state line written at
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
| `Init` | The console, once, when logging turns on |
| `Set` | `core/Database.lua` on a profile switch, copy or reset; the schema write seam |
| `Skin` | `core/SkinSetup.lua`: the skin choice and the picker |
| `Perf` | The performance harness |
| `Diag` | The diagnostics report |
| `Report` | `modules/Commands.lua`: the report verbs' lines (`missing`, `zone`, `iteminfo`; see *Reports* below) |
| `Equip` | `modules/Equip.lua`: a surfaced bracket error (`update`, `flush`, `batch`, `execute`, or a depth stranded at `PLAYER_ENTERING_WORLD`), with its message |
| `Trigger` | The trigger binder (`modules/Triggers_Binder.lua`): each dispatch that returns an action, with the trigger, the outfit and the action; the catalog (`modules/Triggers.lua`): an event that is neither a pseudo key nor a game event; `modules/Triggers_Effects.lua`: an action bar page effect on a client with no page function |
| `States` | `modules/States.lua`: a write to an unknown state |
| `Dock` | `modules/Dock.lua`: the follow fallback, when the window's anchor is refused and it sits in the sheet holder |
| `Opt` | `modules/Optimize.lua` and `modules/Optimize_Genetic.lua` |
| `Test` | `modules/Preview.lua`: test mode on (and whether it opened the bar), a swap of its held state (`full`, `empty`), and off (and why) |
| `TIMING` | `NS.OpenTimer` (`core/DebugLogSetup.lua`, the library's timer): one line per timed open or transition, and a long frame's ([`performance.md`](performance.md#timing-marks)) |
| `Pet` | `modules/Companion.lua`: a blocked pass and its reason, a finished or canceled wish, a give-up at the cap or the deadline |
| `Broker` | `modules/Broker.lua`: once at load, when LibDataBroker-1.1 is absent and there is no Outfits broker object |

The library writes the latch's stand-down and stand-up edges with their holds, and the launcher's
registration lines, through the same sink.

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
| `state` | Outfit count and how many carry a trigger; whether the old Outfitter is loaded; test mode |
| `zone` | What `/or zone` shows first: the instance with its map id, a map the zone table misses, and the zone outfits in force or "No zone outfits apply here" |
| `equip` | The equipment bracket's depth and pending update, the next update, the last error, and the STUCK line when the count outruns the running batches |
| `bindings` | Every trigger binding switched off for the session with the error that did it (`outfitId:triggerId`), and the trigger ids no descriptor answers |
| `rejected` | Every event name the client refused at registration, the core's and the trigger binder's |
| `timing` | `large data loads: none`, then each timed open or transition this session: how many, the first, the last and the largest in ms ([`performance.md`](performance.md#timing-marks)) |

To send a report: `/or debug on`, reproduce the bug, `/or diagnostics`, then open the console with
`/or debug` if it is not open, press **Copy** and send the whole text. The report redacts nothing, so
it goes to the maintainer privately rather than into a public issue.
