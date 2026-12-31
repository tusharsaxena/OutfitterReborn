# Perf analysis: the in-game capture store

**In-game captures only.** A person runs `/or perf` in a live client and copies the result out; no
script can produce one, which is why this store exists (performance-§8). **Offline** scenario runs
come from `tests/perf.lua`, are driven by `tests/_kit/run-automated-tests.sh`, and live in that run's
bundle under [`../automated-tests/`](../automated-tests/README.md) (automated-tests-§7). An offline
run says nothing about frame time and an in-game capture says nothing about allocation, so the two
are kept apart.

Which paths are bracketed, how a capture is taken and how to read one:
[../performance.md](../performance.md).

This directory is **standing and cumulative**, not tied to one investigation, so captures compare
across addon versions. Bundles are committed as evidence: the raw capture outlives the write-up,
and an interpretation without its record is an assertion.

## Bundle naming

```
docs/perf-analysis/<YYYYMMDD-HHMMSS>/
```

One directory per capture, stamped in **local time from the record's own `timestamp`** field: when
the capture happened, not when it was written up. A bundle is never renamed afterward.

## The three artifacts

Each bundle carries exactly three files:

| File | What it is |
|---|---|
| `report.md` | The report the client printed, with the run's lifecycle log lines (start, arm, recording, end, suspend, resume) as its provenance |
| `dump.json` | The JSON record, committed **byte for byte** as the client emitted it: one line, keys as sorted, never pretty-printed or rounded |
| `ANALYSIS.md` | The write-up, following the uniform prompt in the standard's `PERF_ANALYSIS.md` playbook, citing only files in the same bundle |

Bundles are frozen once written and never pruned. If a reading turns out wrong, the next capture's
`ANALYSIS.md` says so.

## Schema

The record is `LibKa0s-Perf-1.0`'s own versioned schema, not this addon's. The field-by-field
contract is [LibKa0s `docs/record-schema.md`](https://github.com/tusharsaxena/LibKa0s/blob/master/docs/record-schema.md),
and that document is the source of truth. In outline: `schema` (the version stamp), `addon`
(`OutfitterReborn`), `source` (`ingame` here), `version`, `interface`, `timestamp`, `label`, a
`context` block (character, spec, zone, group), one set of per-bucket totals for the run (the
suspended arm adds nothing to them), and an `fps` block with one entry per arm and their delta.
In-game buckets may nest through `within` (`equipExecute` inside `equipUpdate`); never add a parent to
its children.

## How a capture is taken here

`/or perf start [label]` → `/or perf measure a` → a fight → `/or perf measure b` → the same fight →
`/or perf finish` → `/reload` → `/or perf report`. Copy the report and the JSON line, then run
`/dev-copilot:wow-perf-analysis` with both. The steps in full are in
[../performance.md](../performance.md#taking-a-capture).

## Captures

One capture so far, on WoW Forever. It measured an idle profile (no triggers, bar off, window
closed), so six of the ten paths bracketed then are still unmeasured in game; its `ANALYSIS.md`
lists them and what a retake needs. The eleventh, `statePoll`, was bracketed after it and has no in-game
figure either.

| Bundle | Addon version | Label | Context | Headline |
|---|---|---|---|---|
| [`20261210-121303`](20261210-121303/ANALYSIS.md) | 1.1.0 | `2026-12-10 12:10` | WoW Forever (16001), solo level-48 hunter, Desolace, 41.6 s active arm | First capture, of the addon **idling**: **0.039 ms/s** of accounted cost, 91% of it three `bagSync` calls (0.49 ms each). `triggerDispatch`, `equipUpdate`, `equipExecute`, `barRender`, `dockFollow` and `optimizeStep` never fired (no triggers, bar off, window closed). Delta +4.16 ms/frame (94 against 155 fps) is about 10,000 times the bucket total and **not attributable** to the addon. |

## Field notes

- **The delta's floor is wider on Forever.** The ±0.3 ms/frame run-to-run spread behind the
  "below ~0.5 ms/frame is unresolved" rule was calibrated on 60–80 s arms. Forever arms here run
  about 40 s, so the floor is wider by an amount no capture has measured. Read the buckets first.
- **`equipExecute` is out of reach of a combat-gated arm.** Automated swaps wait out combat, and the
  arm ends when combat does, so the swap runs after the arm. The offline `equipPlanCapture` scenario
  in `tests/perf.lua` is where its cost is measured.
