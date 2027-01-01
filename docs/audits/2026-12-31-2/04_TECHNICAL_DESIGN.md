# 04 — Technical design: the second audit of 2026-12-31

Two independent changes, neither of which touches saved data. Both designs stand unchanged from the first run
of today, and v2.154.0 asks for nothing more.

## OR-24: check the three unmeasured surfaces

- **Before.** `tests/perf.lua` runs 27 frame-budget checks. The held test states, the search progress dialog
  and Forever's ammo picker have none, and `docs/performance.md` does not say why.
- **After.** Each has checks with ceilings on bytes, API calls, rows, builds and frames, and a table row in
  `docs/performance.md`:

| Check | Kind | What it runs |
|---|---|---|
| `testModeFull` | transition | `Preview.Hold("full")` from off, then the follow tick |
| `testModeSwap` | transition | A running session swapped between empty and full |
| `progressDialogFirstOpen`, `progressDialogReopen` | open, frame | `OPTIMIZE_STARTED` for an invented search |
| `ammoPickerFirstOpen`, `ammoPickerReopen` | open, frame | `Ammo.Open` with invented ammo, on the Forever profile only |

  If the kit cannot drive the picker, `docs/performance.md` names it with the reason, which the rule allows.
- **Ceilings.** The measured figure plus about 2%, one set per client as the others have.
- **Risk.** None for a player: a test file and a doc. A check that comes out over its budget is a new finding to
  bring back, not a ceiling to raise.

## OR-21: the search on the library's stepper

Unchanged from `docs/audits/2026-12-30/04_TECHNICAL_DESIGN.md`: a `LibKa0s-Stepper-1.0` stepper resumes the
search, the host timer goes, the search waits during combat, and *High speed* keeps up to 12 ms a frame under a
`## Documented deviations` row. The owner ruled it out of this release.
