# 05 — Execution plan: the 2026-12-30 audit

Keyed to `02_DEVIATIONS.md`: **5 roots, 0 dependents, all Low, all failing a MUST.** Nothing blocks a release.
Each row waits for the owner's ruling and is its own commit, with a subject that starts with its ID.

Gate for every row: both suite profiles, `ka0s-bounded luacheck .` and `ka0s-bounded lua tests/perf.lua`.
Files stay CRLF. When a case is added or renamed, regenerate `docs/test-cases.md` and the README badge in the
same commit.

| Row | ID | Step | Done when |
|---|---|---|---|
| 1 | OR-22 | Correct the frozen-store paragraph in `docs/ARCHITECTURE.md` | Every store it names exists, and `docs/pre-release-checklist/` is among them |
| 2 | OR-19 | Add the load-order notes to `OutfitterReborn.toc`, pin them in `tests/test_loadorder.lua`, extend the table in `docs/module-map.md` | The new cases are green, and red with a note removed |
| 3 | OR-23 | Add `## Fixed by design` to `docs/settings-panel.md` with the rows of 04 | It is the last section, with no empty *Why* or *Re-open when* cell |
| 4 | OR-20 | Set `stepReports`, cancel at the stand-down, add the stub member, adjust the tests and the perf check | The first frame of `/or diagnostics` writes under 100 lines, and a stand-down during a fill leaves no timer |
| 5 | OR-21 | Move the search onto the library's stepper and write the *High speed* row | No `ScheduleRepeatingTimer` in `modules/Optimize_Genetic.lua`, the combat pause case is green, the high-speed check is within its recorded figure |

Rows 4 and 5 each add a smoke row with a blank Result, for the owner to run.

## Not in this plan

- **The settings coverage and panel review runs** (`/dev-copilot:wow-settings`). They need the owner's
  rulings gap by gap.
- **Adopting `LibKa0s-TooltipBlock-1.0`.** Owed at adoption only.
- **The automated-test record.** The release step refreshes it.
