# 04 — Technical design: closing the 2026-12-31 deviations

Two independent changes. Neither touches saved data.

## OR-24: check the three unmeasured surfaces

- **Before.** `tests/perf.lua` runs 27 frame-budget checks. The held test states, the search progress dialog
  and Forever's ammo picker have none, and `docs/performance.md` does not say why.
- **After.** New checks, each with ceilings on bytes, API calls, rows, builds and frames:

| Check | Kind | What it runs |
|---|---|---|
| `testModeFull` | transition | `Preview.Hold("full")` from off, then the follow tick |
| `testModeSwap` | transition | A running session swapped between empty and full |
| `progressDialogFirstOpen`, `progressDialogReopen` | open, frame | `OPTIMIZE_STARTED` for an invented search |
| `ammoPickerFirstOpen`, `ammoPickerReopen` | open, frame | `Ammo.Open` with invented ammo in the bags, on the Forever profile only |

  The held-state checks run with the bar and the window both shown, since both draw the samples. If the kit
  cannot drive the picker, `docs/performance.md` names it with the reason instead, which the rule allows.
  `docs/performance.md` gains the matching table rows.
- **Ceilings.** The measured figure plus about 2%, with the date, one set per client as the others have.
- **Risk.** None for a player: a test file and a doc. If a check comes out over its budget, that is a new
  finding to bring back, not a ceiling to raise.

## OR-21: the search on the library's stepper

Unchanged from `docs/audits/2026-12-30/04_TECHNICAL_DESIGN.md`. In short: a `LibKa0s-Stepper-1.0` stepper
resumes the coroutine, the host timer goes, the search waits during combat, and *High speed* keeps up to 12 ms
a frame under a `## Documented deviations` row. The owner ruled it out of this release.
