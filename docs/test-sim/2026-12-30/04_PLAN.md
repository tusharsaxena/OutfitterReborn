# Test and sim mode re-look, 2026-12-30: the plan and ledger

Approval: the owner's ruling of 2026-12-28 behind `release`. Branch: the pre-release run's,
`feat/2026-12-30-pre-release`. Files 01 to 03 are frozen; only this ledger moves.

## Claude's calls

- **The words are `full` and `empty`**, as Ka0s Aura Master (`/am test full`) and Ka0s Character Ledger
  (`/cl test empty`) already spell them.
- **A swap keeps the place.** `PREVIEW_CHANGED` carries a second value when a running session changes its state, so
  a dragged bar or window stays put. A surface closed for the session comes back.
- **The `full` set is built the first time it is asked for.** Built at the first start it took `testModeStart` over
  its byte ceiling (43,332 of 41,800). No ceiling was raised.

## Ledger

| ID | Status | Commit |
|---|---|---|
| TS-1 | Done (red first) | this run's commit, `SIM-OR: ` |
| TS-2 | Done (red first) | the same |
| TS-3 to TS-7 | Left for later | questions in `docs/pre-release-checklist/attempt.json` |

## Result

- Gate: Retail 1804 passed, 0 failed, 83 skipped; WoW Forever 1831 passed, 0 failed, 56 skipped; the same with
  `--jobs auto`; `luacheck` 0 / 0; seed tool 17 passed; perf budgets 27 checks, 0 over, under both profiles.
- The 8 rows of `02_COVERAGE.md`, per client: `T` 1 to 4, `K` only 5 to 3, `—` 1 to 0, `n/a` 1.
- Smoke rows owed, Result blank: TSM-OR-14 and TSM-OR-15 (section 51 of `docs/smoke-tests.md`).
