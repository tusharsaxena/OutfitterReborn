# Test and sim mode re-look, 2026-12-31: the plan and ledger

Approval: the owner's ruling of 2026-12-28 behind `release`. Branch: the pre-release run's,
`feat/2026-12-30-pre-release`. Files 01 to 03 are frozen; only this ledger moves.

## Claude's calls

- **No new state word.** Test mode draws both new settings live.
- **No new smoke row.** SET-OR-2 already looks at the test window at another scale and was unrun, so it says more.
- **TS-2 is asked, not fixed:** it moves the bar, which is the addon's code and not its sample data.

## Ledger

| ID | Status | Commit |
|---|---|---|
| TS-1 | Done (red under three breaks) | this run's commit, `SIM-OR: ` |
| TS-3 | Done | the same |
| TS-2 | Left for later | question `SIM:2026-12-31:TS-2` in `docs/pre-release-checklist/attempt.json` |

## Result

- Gate: Retail 1849 passed, 0 failed, 83 skipped; WoW Forever 1876 passed, 0 failed, 56 skipped; the same with
  `--jobs 4` and serial; `luacheck` 0 / 0; seed tool 17 passed.
- The 9 rows of `02_COVERAGE.md` keep their marks; R1 and R2 gain a case.
- Smoke rows owed, Result blank: SET-OR-2 and TSM-OR-14, both reworded here, and TSM-OR-15.
