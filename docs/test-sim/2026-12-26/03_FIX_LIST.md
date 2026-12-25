# Test and sim mode re-look, 2026-12-26: the fix list

Phase 2a. Cells are `02_COVERAGE.md`'s. Both clients unless a row says otherwise.

**Status: proposed, awaiting the owner's rulings.** Nothing is approved; Phase 2 has not run.

**In one line:** the seven samples, the strips and the fade are current (nothing in them changed since
TS2, Interface 120107, 16001 is unchanged, and every new render path the samples reach is pinned on the
same code). The release's changes add **one row**: a cheap pin on the cached list.

**No P1, no P2.** No marker, send, saved-data, fidelity or currency finding; test mode draws every new
state it can.

## The rows

### TS-1 (P3): pin the window's cached list across test mode

- **Closes.** L2 (`—` on case and smoke), and L1's headless pin on the cached path.
- **Evidence.** Since PL-R F3 the outfit window always builds from the list model's caches
  (`Win.Render` → `LM.Build(Win.collapsed, statuses, true)`, `modules/Window.lua:92-101`). The caches
  are dropped by `Win.Install`'s handlers on every message whatever the mode (`:384-388`, `INVALIDATES`
  at `:62`), so a loot, a bag move or an equipment-manager sync while test mode shows the samples is in
  the real list when test mode ends. Nothing pins it: `tests/test_window_render.lua`'s nine cases run
  on live outfits, and `tests/test_preview.lua:173` checks the real list after test mode through the
  **uncached** `LM.Build({}, {})`. A future "skip the work while the samples show" in those handlers
  would leave every suite green and the window stale after test mode.
- **Fix kind.** Suite-only case (and one smoke row).
- **Files.** `tests/test_preview.lua` (beside `:173`, through the window, not the model).
- **Characterization test.** "preview window: a change made while test mode shows the samples is in the
  real list when it ends": the window open on one real outfit (the cached entries primed);
  `NS.Preview.Start()`, settle; create a second outfit and fire `INVENTORY_CHANGED` (an item moved into a
  bag section); assert the window's `Win.entries` are still the samples; `NS.Preview.Stop()`, settle;
  assert both real outfits and the moved item's section are listed. `-- red under:` a handler that skips
  `LM.Invalidate` while `NS.Preview.IsActive()`.
- **Smoke.** New TSM-OR-13 (both clients), Result blank: `/or test` with the sheet open; move an item an
  outfit uses into another bag, then `/or test` again → the real list shows the item where it now is,
  with no `/reload`. (PL-OR-4 keeps its sign-off: its steps are unchanged.)
- **Effort.** S.
- **Recommendation.** Take it (additive, on a feature this release adds).

## Side findings, reported and left alone

| ID | Finding | Severity |
|---|---|---|
| SF-1 (carried) | The bar's strip reads *Nothing is equipped or saved*, yet a fold or a drag made in test mode is saved | Nit |
| SF-2 (carried) | The standard's minimized-window marker bullet does not say whether a folded HUD window may keep a docked strip | Nit (a wording question for the standard) |

## Upstream items

None. The library's crop (`NS.SetIcon`, `Core.CropIcon`), the strip, the fold and the fader behave as
documented.

## Deferred carry-overs

| ID | From | Now |
|---|---|---|
| TS-4 | 2026-12-16: the folded bar's marker as the fold's own word | DEFERRED, call B2 unchanged |
| TS-5 | 2026-12-14: an in-game simulator | DEFERRED (H18); the release adds no event-driven feature it would play |
| CO-1 | 2026-12-09 TS-4: the window's overflow and scroll bar (a state word for more than 14 entries) | DEFERRED. PL-R F1 (rows bound from the cached entries on a scroll step) makes this view more worth a sample than before, but it stays an older feature's state |
| CO-2 | 2026-12-09 TS-5: the item sections in test mode | DEFERRED (an item row arms a real bag slot; samples must not) |
| CO-3 | 2026-12-09 TS-8: a long outfit name | DEFERRED |
| CO-4 | 2026-12-09 TS-9: the empty bar and window | DEFERRED, call unchanged |
| CO-5 | 2026-12-09 TS-10: a real outfit tooltip in test mode | DEFERRED, call unchanged |

## Trade-offs, and the calls

| Trade-off | Call | Why |
|---|---|---|
| One data set against many states | No state word, no data change | The new rows are render paths the seven samples already reach |
| Overflow without noise | Not taken (CO-1 stays deferred) | No new list; noted that F1 raises its value |
| Determinism | Unchanged | Literal samples |
| A scenario against a suite case | A case | No simulator |
| Per-client | TS-1 runs under both kit profiles; one smoke row on both clients | One code path |
| Test churn | Additive, one case; the README badge and `docs/test-cases.md` move | |

## Open decisions (for the owner)

1. **TS-1**: take it now (recommended).
2. **CO-1**: keep deferred (recommended), or take a `/or test many` state word for the scroll view now.
