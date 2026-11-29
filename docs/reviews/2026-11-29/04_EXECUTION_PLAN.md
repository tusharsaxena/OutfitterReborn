# Execution plan: review 2026-11-29

There are no upstream or cross-addon milestones: every change lands in this repo. Branch first (for
example `fix/2026-11-29-review`). Never auto-stage, auto-commit or bump the version (`CLAUDE.md`).

**Gate after every task:** `lua tests/run.lua`, `KA0S_KIT_CLIENT=forever lua tests/run.lua`,
`~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` (0/0) and `python3 -m pytest -q tools/seeds`.

## M0: owner ruling (blocking for M1)

- **Task:** decide F-001's trade-off. Either drop click-to-open on sheet slots (recommended; C-1), or
  keep it and record an accepted taint risk in `docs/ARCHITECTURE.md` → `## Documented deviations`
  (not recommended).
- **Done when:** the ruling is written into the design doc or the issue, with a date.

## M1: taint (F-001)

| Task | Role | Implements | Files |
|---|---|---|---|
| T1.1 | taint-fixer | C-1 `postClick` and `showArrows` deferred hide; header comment | `modules/QuickSlots.lua` |
| T1.2 | test-author | C-1 guard case and drawer case; remove the four forced-open cases; regenerate `docs/test-cases.md`; update the README badge | `tests/test_quickslots.lua`, `tests/test_drawer.lua`, `docs/test-cases.md`, `README.md` |
| T1.3 | doc-sync | correct `docs/taint.md` (flyout section) and any ARCHITECTURE or known-limitations text naming click-to-open | `docs/taint.md`, `docs/ARCHITECTURE.md` |

T1.1 → T1.2 → T1.3 run in order (T1.2 asserts T1.1's shape).

**Done when:** the gate is green on both profiles, the badge equals the `--list` Total, and smoke
T-1 passes in-client on both clients.

**Checkpoint A:** a human runs T-1 before M2 starts.

## M2: stand-down completeness (F-002, F-003)

| Task | Role | Implements | Files |
|---|---|---|---|
| T2.1 | lifecycle-fixer | C-2: queue the drawer put-back; gate the ammo arrow and `Ammo.Open` | `modules/QuickSlots.lua`, `modules/QuickSlots_Ammo.lua`, `docs/taint.md` |
| T2.2 | lifecycle-fixer | C-3: broker overlay registration through `SafeRegisterEvent`, dropped in Suspend | `modules/Broker.lua` |
| T2.3 | test-author | C-2's new disabled case; C-3's change to "Disabled 2+3"; inventory and badge | `tests/test_disabled.lua`, `docs/test-cases.md`, `README.md` |

**Concurrency:**
- T2.1 touches `modules/QuickSlots.lua` and `docs/taint.md`, which T1.1 and T1.3 also touch, so it
  must come after M1.
- T2.2 is **parallelizable** with T2.1 (disjoint files).
- T2.3 serializes after both, and owns `docs/test-cases.md` and `README.md` (as does T1.2, which
  M1 has already finished).

**Done when:** the gate is green, and smoke T-2 and T-3 pass.

**Checkpoint B:** after M2, before the Low items.

## M3: low items (F-004, F-005, F-006)

| Task | Role | Implements | Files |
|---|---|---|---|
| T3.1 | lua-refactorer | C-4 and its bracket case | `modules/Equip.lua`, `tests/test_equip_bracket.lua` |
| T3.2 | lua-refactorer | C-5 | `core/Database.lua` |
| T3.3 | lua-refactorer | C-6 | `modules/Bank.lua`, `modules/Commands.lua` |
| T3.4 | test-author | regenerate the inventory and badge for T3.1's case | `docs/test-cases.md`, `README.md` |

T3.1, T3.2 and T3.3 are **parallelizable** (disjoint files). T3.4 runs last.

**Done when:** the gate is green, and smoke T-4 and T-5 pass.

## Commits (one per task)

1. `QS-TAINT-01: the slot click opens no Blizzard flyout; a locked flyout's arrow waits for its own close` (T1.1)
2. `QS-TAINT-01: pin that no flyout global is called from the slot hooks; inventory 1684 -> N` (T1.2)
3. `QS-TAINT-01: sync docs (taint.md: the flyout is opened by the player's own arrow click)` (T1.3)
4. `SD-DRAWER-01: a stand-down in lockdown puts the drawer back when lockdown lifts; the ammo arrow refuses while down` (T2.1)
5. `SD-BROKER-01: the broker's secure click drops its combat registration at stand-down` (T2.2)
6. `SD-OR-TESTS: disabled-state cases for the combat stand-down and the broker overlay` (T2.3)
7. `EQ-COMBAT-01: the combat gate waits on the regen edge` (T3.1)
8. `DB-01: drop the reset migration call that could never run a step` (T3.2)
9. `BANK-01: /or missing routes on a flag, not on the translated sentence` (T3.3)
10. `Tests: inventory and badge` (T3.4, if not already folded into 7)

End each message with the attribution lines the session asks for. Do not bump the version. Do not
regenerate `docs/automated-tests/`: that happens at release.
