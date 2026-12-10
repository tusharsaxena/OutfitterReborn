# Analysis — 20261210-121303

- **Addon:** OutfitterReborn 1.1.0 (record schema 2, client interface 16001 — WoW Forever)
- **Record validated:** dump `addon` = `OutfitterReborn`, the repository this bundle sits in; dump
  `version` = `1.1.0`, matching `OutfitterReborn.toc:5` (`## Version: 1.1.0`); dump `schema` = 2,
  matching the vendored `libs/LibKa0s/Perf.lua:54` (`lib.SCHEMA = 2`); dump `interface` 16001 is the
  Forever half of the TOC's `## Interface: 120105, 16001` (`OutfitterReborn.toc:1`). Both arms have
  frames (3924 and 6002), so the delta was computed rather than zeroed. Every rounded figure in
  [`report.md`](report.md) reconciles with the four-decimal figure in [`dump.json`](dump.json): the
  arms (41.6380 s → 41.6s, 94.2408 → 94.2 fps, 10.6111 → 10.61; 38.6920 s → 38.7s, 155.1225 → 155.1,
  6.4465 → 6.45), the delta (10.6111 − 6.4465 = 4.1646 → +4.16), and each bucket's total, max and
  `ms/s` (`bagSync` 1.4736 / 41.6380 = 0.0354 → 0.035; `zoneUpdate` 0.0113 / 41.6380 = 0.0003 →
  0.000; `tooltipUsedBy` max 0.0032 → 0.003). Nothing failed. The lead session checked addon,
  version, schema and frames when it split the paste; the rounding was re-checked here.
- **Captured:** 2026-12-10 12:13 local (the record's `timestamp` 1796884983, which is when the run
  finished), label `2026-12-10 12:10`
- **Who / where:** Traxex (realm blank in the record), level 48 Hunter · Desolace (no subzone) · solo
- **Delta:** +4.16 ms/frame — **nominally above the floor, and not attributable to the addon** (see
  The arms)
- **Previous capture:** none — this is the first

## Headline

The first in-game capture of OutfitterReborn, on WoW Forever and on 1.1.0. The addon's bracketed code
cost **0.0389 ms per second of combat** (1.6214 ms of Lua over a 41.638 s arm,
[`dump.json`](dump.json)), about **0.0004 ms of a 10.61 ms frame**, and 91% of that was three bag
syncs. What it measured is the addon **idling**: six of the ten declared buckets never fired, because
the profile had no triggers, the bar was off and the outfit window was closed. The frame-time delta
(+4.16 ms/frame, 94 fps against 155 fps) is about 10,000 times what the buckets account for and
cannot be the addon's Lua. Nothing here calls for a code change. The actions are a retake that
exercises the trigger and equip paths, and one missing nesting argument at a bracket.

## The arms

Both figures come from [`dump.json`](dump.json)'s `fps` block; the rounded forms are in
[`report.md`](report.md).

| Arm | Seconds | Frames | Avg fps | ms/frame |
|---|---|---|---|---|
| active (addon running) | 41.6380 | 3924 | 94.2408 | 10.6111 |
| suspended (addon inert) | 38.6920 | 6002 | 155.1225 | 6.4465 |
| **delta** (active − suspended) | +2.946 | −2078 | −60.8817 | **+4.1646** |

The magnitude is well above the ~0.5 ms/frame line at which `performance-§8` says a delta starts to
carry information, so "unresolved" is the wrong word. "Not attributable" is the right one:

1. **The buckets account for almost none of it.** The addon's bracketed Lua cost 0.000413 ms/frame in
   arm A (1.6214 ms over 3924 frames). The delta is about 10,000 times that. The paths left
   unbracketed (below) are small, event-driven or idle, and none could plausibly add 4 ms to every
   frame.
2. **The arms are short for the floor.** The ±0.3 ms/frame run-to-run spread was calibrated on 60–80 s
   arms. These are 41.6 s and 38.7 s, about half that, so the spread here is wider by an amount no
   capture has measured. Forever arms of this length are the most the owner can get on that client,
   so this is a property of every Forever capture, not a protocol slip to correct.
3. **The suspended arm looks like a different scene, not an addon removed.** 155 fps is far above
   anything the same character reached in the same zone 20 minutes earlier: AbsorbTracker's capture
   at 11:49 read 100.1 fps active and 118.8 fps suspended
   ([AbsorbTracker 20261210-115114](../../../../AbsorbTracker/docs/perf-analysis/20261210-115114/report.md)).
   A 60 fps swing is the size of a camera angle, a mob count or a draw distance, not of an addon whose
   measured Lua is 1.6 ms across 42 seconds.

Nothing visible was removed by the suspend either. `barRender` and `dockFollow` never fired, and the
post-run diagnostics say `bar.shown` was at its default `false`, so neither the outfit bar nor the
docked window was on screen in arm A. The arms differ by 7.1% in length (B shorter) and ran 15 s
apart.

## The buckets — what the addon actually cost

Every figure from [`dump.json`](dump.json)'s `buckets`; `ms/s` is `totalMs` over the **active** arm's
41.6380 s, as [`report.md`](report.md) computes it. Buckets nest — **do not sum the column**.

| Bucket | Calls | Total ms | ms/s | Max ms | Parent |
|---|---|---|---|---|---|
| `bagSync` | 3 | 1.4736 | 0.0354 | 0.5272 | none declared — a root (`core/PerfSetup.lua:42`) |
| `auraScan` | 1 | 0.0707 | 0.0017 | 0.0707 | none declared — a root (`core/PerfSetup.lua:40`) |
| `tooltipUsedBy` | 30 | 0.0658 | 0.0016 | 0.0032 | none declared — a root (`core/PerfSetup.lua:49`) |
| `zoneUpdate` | 1 | 0.0113 | 0.0003 | 0.0113 | none declared — a root (`core/PerfSetup.lua:41`) |
| `equipUpdate` | — | — | — | — | declared at `core/PerfSetup.lua:43`, **absent: never fired** |
| `equipExecute` | — | — | — | — | declares `within: equipUpdate` (`core/PerfSetup.lua:44`); **absent: never fired** |
| `triggerDispatch` | — | — | — | — | declared at `core/PerfSetup.lua:45`, **absent: never fired** |
| `optimizeStep` | — | — | — | — | declared at `core/PerfSetup.lua:46`, **absent: never fired** |
| `dockFollow` | — | — | — | — | declared at `core/PerfSetup.lua:47`, **absent: never fired** |
| `barRender` | — | — | — | — | declared at `core/PerfSetup.lua:48`, **absent: never fired** |

**Total accounted cost: 0.0389 ms per second of combat**: 1.6214 ms of Lua across the four buckets
that fired, all of them roots, over 41.6380 s. That is 0.000413 ms per frame against a 10.6111 ms
frame, or 0.004%. No bucket in the record carries `within`, `observedWithin` or `observedMixed`, so
the four can be added without double counting, and the figure is exact for bracketed code (it is not
a bound). It is not the addon's whole Lua cost; see the unbracketed paths below.

**Nesting, declared against observed.** The descriptor declares one containment, `equipExecute`
inside `equipUpdate`, and neither fired, so nothing about it was observed. It could not have been
observed even if both had fired: the bracket at `modules/Equip.lua:277` calls
`Perf.Note("equipExecute", debugprofilestop() - t1)` with no third argument, and the library records
`observedWithin` only when the call site passes a parent key (`libs/LibKa0s/Perf.lua:689`,
`:706-715`). As written, the nesting will stay a declaration in every capture. It is Action 3.

The ratios that survive a change of combat duration:

- **`bagSync`: 0.4912 ms per sync, 0.072 syncs per second.** One sync walks every worn slot and every
  bag slot, comparing links with the last scan (`modules/Inventory.lua:323-335`, `:337-353`,
  `:375-386`). When anything changed, it sends `INVENTORY_CHANGED`, and the bus is AceEvent's
  synchronous `SendMessage` (`core/Bus.lua:154-157`). So the receivers run **inside** the bracket:
  the stack watcher's `Batch` (`modules/OutfitStack_Watch.lua:171-173`), `SlotEnables`' update
  (`modules/SlotEnables.lua:371`) and the tooltip cache wipe (`modules/Tooltips.lua:200`,
  `:214-216`). Its worst call, 0.5272 ms, is 5.0% of one frame and the largest single figure in the
  capture. Three syncs is few for a hunter on Forever, where every shot spends ammo from a bag stack
  (`docs/forever-quirks.md:262`). The scan events are debounced 0.01 s
  (`modules/Inventory.lua:37`, `:395-399`), so a shot per second would still give one sync per shot
  if each shot reached `BAG_UPDATE` or `UNIT_INVENTORY_CHANGED` (`modules/Inventory.lua:416`,
  `:447-450`). The capture cannot tell whether the arm had few shots or whether ammo use does not
  reach a scan event on this client. It is Action 4.
- **`tooltipUsedBy`: 0.0022 ms per call, 0.72 calls per second.** Thirty item-tooltip draws passed
  every gate (GameTooltip or a shopping tooltip, the player's own item, a plain link:
  `modules/Tooltips.lua:168-185`) during combat. The capture does not say what was hovered, so
  whether it was an action-bar item, a bag item or one tooltip refreshing is open. At 0.0022 ms the
  line was almost certainly served from its per-link cache, not rebuilt.
- **`auraScan`: one scan, 0.0707 ms.** In combat, `UNIT_AURA` does not scan at once. It schedules a
  single scan 2 s out (`modules/States.lua:293-302`, `COMBAT_SCAN_DELAY = 2.0` at `:38`), so one call
  means the player's auras changed in one 2 s window of the arm, or the burst was coalesced into one
  scan. The scan's `Batch` (`modules/States.lua:278-290`) asked for no equipment update. That matches
  `equipUpdate` being absent, since no outfit had a trigger to react.
- **`zoneUpdate`: one update, 0.0113 ms.** A zone or subzone event in Desolace. The update's early-out
  compares instance type, map id and zone text (`modules/States_Zone.lua:97-115`), and the post-run
  diagnostics say no zone outfit applies, so nothing downstream ran.

### What the absent buckets say about the run

Each absence is explained by the profile, which the post-run diagnostics describe: profile `Default`
at defaults, one outfit, none with triggers, `bar.shown` false.

- **`triggerDispatch`**: no outfit had a trigger, so no binding was registered to call
  `B.Dispatch` (`modules/Triggers_Binder.lua:150-158`). Its timer tickers
  (`modules/Triggers_Binder.lua:77`) did not exist either.
- **`equipUpdate` / `equipExecute`**: nothing called `E.Request`, so `E.Update`
  (`modules/Equip.lua:261-285`) never ran. Note what that bracket would show in combat if something
  did ask. The bracket opens before the gates (`:263-266`), so a combat request records one
  `equipUpdate` call that stops at the `combat` gate (`:215-242`), and the swap itself runs after
  `PLAYER_REGEN_ENABLED`, when the combat-gated arm has already ended. A combat-gated capture can
  reach `equipUpdate`'s gate check, but `equipExecute` is structurally out of its reach.
- **`barRender`**: the bar was off, so `Bar.Refresh` hid it rather than rendering it
  (`modules/Bar.lua:383-388`).
- **`dockFollow`**: the follow tick is the driver's `OnUpdate`, set only while the outfit window is
  shown (`modules/Dock.lua:516-528`). With it absent, the window was closed for the whole arm.
- **`optimizeStep`**: no optimizer run was started (`modules/Optimize_Genetic.lua:297-301`, `:323`).

### What is not bracketed

`modules/States.lua:489` arms a 0.5 s repeating poll (`POLL_PERIOD`, `:41`) that runs an
`Equip.Batch` for the mounted and swimming states (`:357-360`). Over arm A that is about 83 calls with
no bucket. It is idle work of the kind this capture measured, and it is the one recurring path left
outside the harness. Also unbracketed, and none of them active here: the dining and spirit handlers
(`modules/States.lua:365-374`), the compare tooltip's `OnUpdate` (`modules/Tooltips_Compare.lua:166`)
and the broker's hover watcher (`modules/Broker.lua:221-260`). None of these can carry a 4 ms/frame
delta, but they are why 0.0389 ms/s is "bracketed cost", not "total cost". Action 5.

## What the capture did not hold constant

From the context block and run log in [`report.md`](report.md):

- **Arm length.** A ran 41.638 s, B ran 38.692 s, 7.1% shorter. Both are about half the 60–80 s the
  resolution figure assumes, which is the most a Forever arm can be here.
- **The pulls.** Nothing ties the two arms to the same mob or the same count of mobs. A 15 s gap
  separates them (`Experiment A ENDED` 12:12:04, `Experiment B RECORDING` 12:12:19), with the suspend
  landing at 12:12:08. The 60 fps jump in arm B is the strongest sign the scene changed.
- **No `/reload` and no zone change.** One `run started` banner and no world transition in the log.
  The `where:` line is taken once, at 12:10:50, so arm B's zone is inferred from the absence of a
  transition. Arm A did see one `zoneUpdate`, so a zone event (most likely a subzone edge) landed
  inside it.
- **Solo, open world, both arms.** Desolace is a quiet zone, which is what `performance-§7` asks for.
- **The suspend is clean in the log.** `addon SUSPENDED — inert` before arm B armed and `addon
  RESUMED — events and frames restored` before the save, as `performance-§6` requires. `dump.json`
  carries one aggregate `buckets` object for the run, so "arm B contributed nothing" is the design
  (every bracketed path checks `NS.IsStoodDown()` first) rather than something this record shows.
- **Debug logging was off during the run.** Every run line is `[Perf]`. The post-run diagnostics
  were taken after debug was turned on at 12:13:04, one second after the report, so the profile
  facts quoted above describe the state just after the run. Nothing in the log suggests it changed
  during it.

## What moved

First capture — nothing to diff against; every figure above is a baseline reading. It is a baseline
for **an idle profile on Forever**: no triggers, no bar, no window. A later capture with triggers
configured will not be comparable on accounted cost, only on the per-call ratios of the four buckets
that fired here.

## Actions

1. **Retake with the addon doing its job.** Configure at least one outfit with triggers (a combat or
   aura trigger, and a zone trigger), turn the bar on, and keep the outfit window open for part of
   arm A. That reaches `triggerDispatch`, `barRender` and `dockFollow`, and puts a combat-time
   `equipUpdate` gate call in the record. Keep the arms as long as Forever allows and judge the delta
   against the wider floor described above. **New here.**
2. **Measure `equipExecute` out of combat, or accept it as offline-only.** A combat-gated arm ends
   before the deferred swap runs (`modules/Equip.lua:215-242`), so no in-game capture as the protocol
   stands will ever record `equipExecute`. Either say so in `docs/performance.md` and rely on the
   offline scenario for it, or take a non-gated arm that swaps outfits by hand. **New here.**
3. **Pass the parent at the `equipExecute` bracket.** Change `modules/Equip.lua:277` to
   `Perf.Note("equipExecute", debugprofilestop() - t1, "equipUpdate")`, so the record carries
   `observedWithin` and the declared nesting (`core/PerfSetup.lua:44`) becomes a measurement once it
   fires. An instrumentation gap, **new here**.
4. **Find out whether a Forever hunter's shots reach `Inv.Sync`.** With debug on during a fight, count
   `BAG_UPDATE` / `UNIT_INVENTORY_CHANGED` per shot. If each shot does reach it, a hunter at one shot a
   second pays one ~0.49 ms sync a second, about 12 times this run's whole accounted cost, and
   `bagSync` becomes the path to look at (an ammo-only short-cut that skips the full slot walk). If
   not, three syncs in 42 s is simply what the run did. **New here.**
5. **Consider a bucket for the 0.5 s state poll** (`modules/States.lua:357-360`, `:489`). It is the one
   recurring path outside the harness. The fixed bucket list (`core/PerfSetup.lua:5-7`) means adding
   one is a design change, so this is a judgment call, not a defect. **New here.**

**Baseline for Forever, idle profile:** 0.0389 ms/s accounted cost; `bagSync` 0.4912 ms per sync,
0.5272 ms worst; `tooltipUsedBy` 0.0022 ms per call; `auraScan` 0.0707 ms; `zoneUpdate` 0.0113 ms.
