# Capture — 20261210-121303

What the client printed, copied out of the debug console after `/or perf finish`. The report, the
run log and the dump line are unedited and keep the client's own `HH:MM:SS | [Tag]` prefixes. The
JSON record the summary was built from is beside it in [`dump.json`](dump.json).

The report carries no `(buckets nest: …)` footer. The library prints that line only when a bucket in
the record declares or observes a parent, and the only nested bucket this addon declares,
`equipExecute`, never fired in this run.

## The report

```
12:13:03 | [Perf] capture: 2026-12-10 12:10  (OutfitterReborn, schema 2, v1.1.0)
12:13:03 | [Perf] who:       Traxex-, level 48 Hunter Hunter
12:13:03 | [Perf] where:     Desolace
12:13:03 | [Perf] group:     solo
12:13:03 | [Perf] active:       41.6s    3924 frames    94.2 fps   10.61 ms/frame
12:13:03 | [Perf] suspended:    38.7s    6002 frames   155.1 fps    6.45 ms/frame
12:13:03 | [Perf] delta:                                                   +4.16 ms/frame
12:13:03 | [Perf]
12:13:03 | [Perf] bucket            calls   total ms       ms/s    max ms
12:13:03 | [Perf] auraScan              1       0.07      0.002     0.071
12:13:03 | [Perf] zoneUpdate            1       0.01      0.000     0.011
12:13:03 | [Perf] bagSync               3       1.47      0.035     0.527
12:13:03 | [Perf] tooltipUsedBy        30       0.07      0.002     0.003
```

## The run log

The capture's provenance (`performance-§7`): both arms combat-gated, arm B genuinely suspended, no
`/reload` between them. Every line in the run is a `[Perf]` line; debug logging was off.

```
12:10:50 | [Perf] run started — 2026-12-10 12:10
12:10:50 | [Perf] who:       Traxex-, level 48 Hunter Hunter
12:10:50 | [Perf] where:     Desolace
12:10:50 | [Perf] group:     solo
12:10:50 | [Perf] perf run STARTED — 2026-12-10 12:10
12:11:18 | [Perf] experiment A armed (addon active) — waiting for combat
12:11:22 | [Perf] Experiment A RECORDING — combat started
12:12:04 | [Perf] Experiment A ENDED — 41.6s, 3924 frames, 94.2 fps
12:12:08 | [Perf] addon SUSPENDED — inert
12:12:08 | [Perf] experiment B armed (addon SUSPENDED) — waiting for combat
12:12:19 | [Perf] Experiment B RECORDING — combat started
12:12:58 | [Perf] Experiment B ENDED — 38.7s, 6002 frames, 155.1 fps
12:13:03 | [Perf] run finished — A 41.6s / 3924 frames, B 38.7s / 6002 frames
12:13:03 | [Perf] addon RESUMED — events and frames restored
12:13:03 | [Perf] perf run FINISHED — saved; `Report` or `Dump` in the panel to read it, `/reload` to flush it to SavedVariables
```

## The dump line

```
12:13:03 | [Perf] {"addon":"OutfitterReborn","buckets":{"auraScan":{"calls":1,"maxMs":0.0707,"totalMs":0.0707},"bagSync":{"calls":3,"maxMs":0.5272,"totalMs":1.4736},"tooltipUsedBy":{"calls":30,"maxMs":0.0032,"totalMs":0.0658},"zoneUpdate":{"calls":1,"maxMs":0.0113,"totalMs":0.0113}},"context":{"character":"Traxex","class":"Hunter","group":"solo","level":48,"realm":"","spec":"Hunter","subZone":"","zone":"Desolace"},"fps":{"active":{"avgFps":94.2408,"frames":3924,"msPerFrame":10.6111,"seconds":41.6380},"deltaMsPerFrame":4.1646,"suspended":{"avgFps":155.1225,"frames":6002,"msPerFrame":6.4465,"seconds":38.6920}},"interface":16001,"label":"2026-12-10 12:10","schema":2,"source":"ingame","timestamp":1796884983,"version":"1.1.0"}
```
