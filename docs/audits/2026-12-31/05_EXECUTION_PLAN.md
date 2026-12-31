# 05 — Execution plan: the 2026-12-31 audit

Keyed to `02_DEVIATIONS.md`: **2 roots, 0 dependents, both Low, both failing a MUST.** Nothing blocks a
release.

Gate for every row: both suite profiles, `ka0s-bounded luacheck .` and `ka0s-bounded lua tests/perf.lua` on
both profiles. Files stay CRLF.

| Row | ID | Step | Done when |
|---|---|---|---|
| 1 | OR-24 | Add the held-state, progress dialog and ammo picker checks to `tests/perf.lua`, and their rows to `docs/performance.md` | Every new check prints `ok` with its ceilings, on both profiles, or the doc names the surface and the reason it cannot be driven |
| 2 | OR-21 | Not in this release (the owner's `leave`). When it is taken: move the search onto the library's stepper and write the *High speed* row | No `ScheduleRepeatingTimer` in `modules/Optimize_Genetic.lua`, the combat pause case is green |

Row 1 waits for the owner's ruling and is one commit, with a subject that starts `OR-24:`.

## Not in this plan

- **Smoke rows** added since the last audit (`docs/smoke-tests.md`). They are the owner's to run.
- **The automated-test record.** The release step refreshes it.
- **Pushing the LibKa0s v1.152.0 tag.** It belongs to the LibKa0s repository.
