# Test and sim mode re-look, 2026-12-26: Phase 2 plan and ledger

Approved fix rows, per the run lead's recorded go-ahead under the owner's "use your best judgement for this, dont wait
for my approval" (Ka0sAddonsCommonTasks `docs/2026-12-26-RELEASE/TEST_SIM_RULINGS.md`). Files 01 to 03 are frozen;
only the ledger below moves. Branch: `feat/2026-12-26-release` (the release run's branch takes precedence over
`feat/<date>-test-sim`). Commits start `TS3-<n>: `.

## Rulings

| ID | Ruling | Notes |
|---|---|---|
| TS-1 | Taken | Open decision 1, as recommended. |
| CO-1 | Deferred | Open decision 2, as recommended: the window's overflow view stays an older feature's state, no state word now. |
| TS-4, TS-5, CO-2 to CO-5 | Deferred | Carried over with their recorded reasons. |

## Claude's calls

- TS-1's case lives in `tests/test_window_render.lua`, not beside `tests/test_preview.lua:173` as the fix list
  proposed: `test_preview.lua` sits at 977 lines and the case would take it past the 1000-line file budget
  (`test_packaging`'s *file budget*). `test_window_render` already pins the list model's caches (F3), and the case
  drives the window, not the model, as the fix list asks.
- The case asserts the bag sections are read again after test mode (`NS.Inventory.ItemSections` called once) in
  place of a moved item's row, which the mock world has no simple bag move for; both go red under the same cause.
  Checked red by planting the named mutation (`LM.Invalidate` skipped while `NS.Preview.IsActive()`) and reverting it.

## Ledger

| ID | Status | Commit |
|---|---|---|
| TS-1 | Done | TS3-1 (this run's commit) |

## Smoke rows

- New: **TSM-OR-13** (both clients, section 50, Result blank). PL-OR-4 keeps its sign-off (its steps are unchanged).
