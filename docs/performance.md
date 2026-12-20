# Performance

How much Ka0s Outfitter Reborn costs, and how to measure it. The harness is `LibKa0s-Perf-1.0`,
built in `core/PerfSetup.lua` over `OutfitterRebornPerfDB`; the shared capture protocol and record
contract live with the library and are not restated here (performance-§7, §8).

## What is bracketed

The bucket list is fixed: eleven static keys, declared in report order in the `core/PerfSetup.lua`
descriptor, each bracketed at exactly one call site with the gated idiom (performance-§2): one boolean
test when capture is off. A trigger id, an outfit name or a slot never becomes a bucket name; it goes
to `NS.Debug`.

Each call site sits in its module, and `tests/test_perf_harness.lua` drives every path on the whole
addon and asserts a non-zero count per bucket, and that `equipExecute` is only ever noted while
`E.Update` runs. The drivers are `tests/perf_scenes.lua`'s, the same ones the offline runner measures.

| Bucket | `within` | Path | Why it is hot |
|---|---|---|---|
| `auraScan` | — | `modules/States.lua`, the player `UNIT_AURA` scan | The hottest path: auras change constantly in combat |
| `statePoll` | — | `modules/States.lua`, the mounted and swimming poll (its `NS.Equip.Batch`) | Twice a second for the whole session, idle or not: the one recurring path (perf analysis 20261210-121303, Action 5) |
| `zoneUpdate` | — | `modules/States_Zone.lua`, the debounced zone producer | Every zone and subzone change |
| `bagSync` | — | `modules/Inventory.lua`, `Inv.Sync` and the event-driven partial scan | Every bag update, debounced. An event that names a bag reads that bag alone, and a worn-slot event the worn slots alone, so a Forever hunter's shot (the ammo stack's `BAG_UPDATE`) walks that one bag, plus the worn slots when the client also fires the player's `UNIT_INVENTORY_CHANGED` for the ammo slot, never every bag (PF-OR-03). What a shot costs in game is for capture PF-S-OR1 to say |
| `equipUpdate` | — | `modules/Equip.lua`, `E.Update` | Every stack change and every retry while waiting out a gate |
| `equipExecute` | `equipUpdate` | `modules/Equip.lua`, `E.Execute` when called from `E.Update` | The item moves themselves (the bank's direct call is not bracketed) |
| `triggerDispatch` | — | `modules/Triggers_Binder.lua`, `Binder.Dispatch` | Every event every bound trigger listens to |
| `optimizeStep` | — | `modules/Optimize*.lua`, one coroutine resume of the genetic search | A long search spread over frames |
| `dockFollow` | — | `modules/Dock.lua`, one throttled follow tick (the layer sync and the render) | 20 Hz while the window is shown; the corner compare runs every frame outside the bucket (Forever smoke feedback 2, R2-5), a few edge reads that move nothing while the sheet stands still |
| `barRender` | — | `modules/Bar.lua`, `Bar.Render` | Every stack and outfit change while the bar shows |
| `tooltipUsedBy` | — | `modules/Tooltips.lua`, `Tooltips.OnItem` past its gates | Every item tooltip |

**State edges overlap `triggerDispatch`.** `auraScan`, `statePoll` and `zoneUpdate` are roots, but
on a tick where a state flips, `States.Set` inside them sends `STATE_CHANGED` synchronously and
`modules/Triggers_Binder.lua` runs `Binder.Dispatch` at once, so that `triggerDispatch` time is also
inside the producer's bracket. On edge ticks those buckets overlap `triggerDispatch`; never add them
together. On a tick with no edge the producer only schedules work and there is no overlap.

`equipExecute` only ever runs inside `equipUpdate`, so a report never adds the two. Its bracket passes
`equipUpdate` as the parent, so a record that holds it carries `observedWithin` and the declared
nesting is measured, not only declared.

**`equipExecute` is measured offline only.** An in-game arm records only while combat lasts, and
`E.Update`'s `combat` gate (`GATES` in `modules/Equip.lua`) holds every automated swap until
`PLAYER_REGEN_ENABLED`, after the arm has stopped recording. A combat-time request reaches the record
as one `equipUpdate` call that stops at the gate, never as an `equipExecute`. So an in-game report
that has no `equipExecute` row is the protocol working, not a missing bracket. The item moves are
measured by `tests/perf.lua`'s `equipPlan` scenario, and `test_perf_harness` proves the bracket is
reached (perf analysis 20261210-121303, Action 2).

While idle, out of combat with the window closed, the addon runs its event handlers on the edges it
listens to and one 0.5 s States poll (`POLL_PERIOD` in `modules/States.lua`: mounted and swimming),
bracketed as `statePoll`; the window's follow tick exists only while the window is shown. The poll's
offline cost is under [Measured costs](#measured-costs).

## Taking a capture

All in game, through the reserved `perf` verb (`/or perf help` lists the words):

- `/or perf start [label]`: begin a run; records who and where you are.
- `/or perf measure a`: arm experiment A, the addon active. It records only while combat lasts.
- Fight, then leave combat.
- `/or perf measure b`: arm experiment B, the same with the addon suspended through the latch's
  `perf` hold.
- Fight the same way for about as long, then leave combat.
- `/or perf finish`, `/reload`, then `/or perf report`: prints the summary and the one JSON line.

Run both arms back to back, in the same place, with the same outfits and triggers. While suspended the
addon is inert: every registration is dropped, and its feature verbs refuse.

A capture worth keeping becomes a bundle under [`perf-analysis/`](perf-analysis/README.md), written
by `/dev-copilot:wow-perf-analysis` from the report and the JSON line.

## Reading a report

- The **buckets** are the addon's own cost, measured directly. Read them first.
- The frame-time delta between the arms is a difference of two noisy aggregates. Below about
  0.5 ms per frame on a 60 to 80 s arm it is **unresolved**, not zero (performance-§8).
- A suspended arm that reads slower than the active one means the environment moved between arms.

## Offline scenarios

`tests/perf.lua` is the offline scenario runner (performance-§9). It measures bytes allocated and
bracket notes per iteration, never wall-clock time, and sits outside the commit gate. Each scenario
runs on a whole addon of its own (every module real, items moving in the gear mock) and is measured
with capture off and on:

| Scenario | One step | Notes per step, capture on |
|---|---|---|
| `equipPlan` | A full-bag Warrior's weapon outfit worn or taken off at once: one `E.Update` with one change, the moved items' events, `Inv.Sync` | 3: `equipUpdate`, `equipExecute`, `bagSync` |
| `zoneFlips` | 50 battleground zone flips (Warsong Gulch and the open world in turn) through the zone producer, a battleground outfit bound | 100: 50 `zoneUpdate`, 50 `triggerDispatch` |
| `triggerFanout` | One `PLAYER_UPDATE_RESTING` edge through 40 outfits on the Resting trigger | 40 `triggerDispatch` |
| `tooltips` | The "Used by outfits" line on 100 bag items | 100 `tooltipUsedBy` |
| `gaGeneration` | One genetic generation: 275 children over whole resumes of the ticker, the search restarted every 20 steps | 3 `optimizeStep` |
| `dockIdle` | The docked window shown on full bags with nothing changing: one States poll tick (0.5 s) and one follow tick. The idle bracket announces nothing, so the list is not rebuilt (about 190 bytes a step, against 180 KB if it redrew) | 2: `statePoll`, `dockFollow` |
| `tooltipsAbsent` | The `tooltips` step with `Tooltips.OnItem`'s bracket removed from the source, measured with capture off only (the instrumentation-absent arm, below) | 0: there is no bracket |

Each carries a byte ceiling a little above its measured figure and a pinned note count, and each
pair must agree: capture off allocates nothing over capture on, and on no more than 64 bytes per
step over off. Capture off alone may carry a one-off of up to 8 KB per measured window, granted only
while it spreads to under 16 bytes per bracket call, so it can never hide a per-call allocation
(`Scenes.pairFailures` in `tests/perf_scenes.lua`; `tests/perf.lua`'s header has the figures).

The pair alone cannot show that capture off is free: a dormant bracket that allocates pays the same
bytes in both halves. So one more arm, `tooltipsAbsent`, measures the `tooltips` step on an instance
with no instrumentation at all: its `modules/Tooltips.lua` is the TOC's own file with
`Tooltips.OnItem`'s two bracket lines blanked before it loads (`Scenes.ABSENT`; the load list stays
TOC-derived). `tooltipsCaptureOff` must allocate no more than it (within 1 byte per step, the float's
noise), and the arm must note nothing with capture on, which proves the strip took the bracket.

A ceiling is raised only by re-measuring and saying why. The runs are kept in
[`automated-tests/`](automated-tests/README.md), not in `perf-analysis/`.

**Re-pinned 2026-11-05: `equipPlan` 229000 → 234000.** The scenario rose from 224208 to 229584
bytes a step when the Outfits broker (`modules/Broker.lua`) registered its six bus messages. None of
those bytes are the addon's. A line-level allocation profile of the step, with and without the six
registrations, puts the whole 5376 bytes on one line of the vendored recorder. For every game event
it fires, `M.__fire` (`tests/_kit/mock_record.lua`) builds `M.__registrations()`, one row per live
registration, so each registration costs 896 bytes a step whether or not its message is ever sent.
The client's own dispatch has no such cost. `triggerFanout` rose from 104748 to 106104 for the same
reason and stays under its 107000 ceiling.

**Re-pinned again 2026-11-05: `equipPlan` 234000 → 240000 and `triggerFanout` 107000 → 109500.**
Smoke round 3's Outfit Window settings (E11, `702e299`) added four bus registrations, a
SETTINGS_CHANGED and a PROFILE_CHANGED subscriber each in `modules/Dock.lua` and
`modules/SlotEnables.lua`. `equipPlan` rose from 232272 to 235856 bytes a step (4 × 896) and
`triggerFanout` from 106776 to 107672 (896), over both ceilings; bundle `20261105-124114` recorded
the amber run. With only those four lines commented out, the live registration count goes back from
99 to 95 and both scenarios return to their previous figures to the byte, so the rise is the same
recorder cost and none of it is the addon's. Each new ceiling is about 2% over its figure, and
`triggerFanout`'s stays well under the 119534 the old vararg table and closures cost.

**Measured 2026-12-08, no re-pin: `equipPlan` 237647.9, `triggerFanout` 108091.2.** The default
outfit icon setting (IC-OR, `c0fa7ca`) added two bus registrations in `modules/Broker.lua`, a
SETTINGS_CHANGED subscriber and PROFILE_CHANGED in its redraw list. `equipPlan` rose from 235856 to
237647.9 bytes a step (+1791.9, two registrations at the recorder's ~896 each), the same recorder
cost as the two entries above. `triggerFanout` rose from 107672 to 108091.2 (+419.2), not separately
attributed. Both stay under their ceilings, with 2352.1 bytes of headroom against 240000 and 1408.8
against 109500, so about two more bus registrations put `equipPlan` over its ceiling and call for the
next re-measure (review 2026-12-08 F-009, ORB-14).

**Re-pinned down 2026-12-08: `equipPlan` 240000 → 135000 and `triggerFanout` 109500 → 63000.**
The LibKa0s v1.129.0 re-vendor brought test kit revision 72, whose `M.__fire` walks only the fired
event's own registrations instead of building `M.__registrations()` on every fire (LibKa0s
LIB-ORB-3, from this addon's review 2026-12-08 U-001, item ORB-3). The recorder cost the three
entries above describe is gone: `equipPlan` fell from 237647.9 to 132279.9 bytes a step and
`triggerFanout` from 108091.2 to 61715.2, in both halves of each pair, and a bus registration no
longer costs a step anything. The other scenarios did not move (`zoneFlips` 118019.8, `tooltips`
138493.6, `gaGeneration` 468126.7, `dockIdle` 192.3, each within a byte or two of bundle
`20261106-010454`), which is the cross-check that the drop is the recorder's and not the addon's.
Each new ceiling is about 2% over its figure, as before; `triggerFanout`'s red-under (the old vararg
table and closures, about 14.8 KB a step) now clears it by a wide margin.

## Frame budgets

`tests/perf.lua` also runs the frame-budget checks (performance-§13, LibKa0s#149) through the kit's
`tests/_kit/perf_budget.lua`. Each check prints one `budget:` line and is judged two ways:

- **Wall clock** against the owner's budgets (a first open 50 ms; a transition, a repaint or any other
  frame 16 ms), times the kit's machine factor (2; `KA0S_PERF_FACTOR` widens it). The largest
  iteration counts, never the mean.
- **Deterministic counts** strictly against `BUDGET_CEIL`, one row per check and kit profile: bytes
  allocated, client API calls, `CreateFrame` calls, list-model builds, window rows bound and bag-slot
  reads, plus console and chat lines for a report verb. The ceilings are the figures measured on
  2026-12-20 plus about 2%; nine runs per profile gave identical figures.

Any breach exits 1. Run it on both kit profiles (`lua tests/perf.lua` and
`KA0S_KIT_CLIENT=forever lua tests/perf.lua`), since the ceilings differ by client.

The checks run on one stress world: the `geared` Warrior with five full 16-slot bags of fixture gear
(80 bag slots) and 120 outfits, every third an accessory and every tenth holding a helm the player
does not own. The login's first-run skin picker is held, so the window is not built before its first
open and test mode is off.

| Check | Kind | What it measures |
|---|---|---|
| `windowFirstOpen` | open | `Dock.Open` on the shown sheet: the window built (14 pooled rows) and the whole list rendered |
| `barFirstShow` | open | `/or bar show`: the write and the bar's first refresh, one button per outfit |
| `barRender` | frame | A later render of the live bar |
| `testModeStart` | transition | `/or test` on the shown window: the strip and the sample list |
| `outfitMenuFirstOpen`, `outfitMenuOpen` | open, frame | The outfit context menu, first and later |
| `newOutfitDialog…`, `triggerDialog…`, `rebuildDialog…` | open, frame | Each dialog's first open and a reopen |
| `iconBrowserFirstOpen`, `iconBrowserReopen` | open, frame | The library's icon browser through the host's lease, with the host tabs' lists |
| `reportDiagnostics`, `reportList`, `reportZone`, `reportMissing` | frame | The report verbs, `missing` over an open bank |

The settings pages have no check. They are drawn by the library's schema renderer, with the
library's IconChooser and skin picker, and hold no host-built list, maker or custom widget.

**Held back until their fix** (the kit cannot mark a check expected-OVER). Each of these is a full
list-model rebuild today, 20-22 ms offline on this world, which is over the 16 ms frame budget before
the factor:

- the window's close-and-reopen and test mode's stop, both with the status cache wiped and both bag
  walks;
- the scroll step, the dirty repaint after a select, wear or inventory change, and the fold (the perf
  audit's ranks 1, 2 and 4).

Also held back:

- the Outfits broker's hover menu (rank 8): 7-17 ms offline and about 114 frames a hover;
- the genetic optimizer's 20 ms resume (rank 3);
- the simple Rebuild's one-frame scoring (rank 5).

**Watch:**

- `/or diagnostics` writes 113 console lines in one frame, past the library's `REPORT_SYNC_LINES` of
  100.
- `/or bar show` with 120 outfits builds 639 frames in one frame (12-23 ms offline). That is under the
  50 ms first-open budget offline, but the client's frame cost is not in that figure.

## Measured costs

**ForeverDB: nothing.** This addon never loads or reads ForeverDB (ISF-OR-01, 2026-11-25; from
SF-OR-02 until then, the outfit tooltip's missing list loaded it on its first hover). The tooltip
describes a missing item from the client's answer alone, so its cost is the same few string builds
as the plain list. `test_missing_items` pins that a hover loads nothing with ForeverDB installed.

**The idle docked window: about 192 bytes a step.** Measured 2026-11-04 by `tests/perf.lua`'s
`dockIdle` scenario (Lua 5.1, the same figure with capture off and on, ceiling 200). One step is one
States poll tick (the 0.5 s mounted and swimming repeater) and one follow tick. The poll runs twice
a second whenever the addon is up, window or not; the follow tick runs only while the window is
shown. Of the 192 bytes:

| Share | Where it goes |
|---|---|
| 0 | The poll's `NS.Equip.Batch` bracket. With up to three arguments, `run()` in `modules/Equip.lua` passes them through file-scope slots to a file-scope trampoline, and the flush goes through a file-scope function too. Only a call with four or more arguments still builds a table and a closure. `test_equip_bracket` pins the bracket at zero bytes |
| About 96 | The follow tick (`dockFollow`) |
| About 96 | `Scenes.quiet`, the recorder's own housekeeping, not the addon's |

The idle bracket announces nothing (the C-01 gate), so nothing redraws; with that gate reverted the
same step costs about 180 KB. The 200 ceiling catches that, and it also catches the bracket going
back to allocating: the old vararg table and its two `xpcall` closures cost 344 bytes a step.

The same change cut the busy paths that run through the bracket on every call. A zone flip and
each binding's dispatch go through `E.Batch`, so `zoneFlips` fell from 149134 to 118023 bytes a step
and `triggerFanout` from 119534 to 104748; their ceilings moved down with them (120500 and 107000),
and the old bracket now fails both.

The figure before this was 1256 bytes. It also counted about 720 bytes the idle client never pays:
the scene settled on a frozen clock, so the update its setup asked for stayed throttled, and every
poll's flush canceled and re-armed that update's timer. The scene now moves the clock past the 1.5 s
throttle before it settles, and it asserts that no update is pending (`test_perf_harness`). The
re-arm still happens in game while an update is genuinely waiting (inside the throttle, or behind
the dead or casting gate): each Batch close cancels the timer and arms a new one.

## Complexity

Measured by the runner's sighted `complexity` suite at release (automated-tests-§3). The release is
gated on zero functions above CCN 15; the trend line is `automated-tests/RESULTS.md`. The design's
CCN risk register (§5.17) names the functions most likely to need one of the four sanctioned shapes.
