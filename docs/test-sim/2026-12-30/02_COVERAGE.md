# Test and sim mode re-look, 2026-12-30: coverage and the standards check

Marks as the command defines them. Every cell holds on Retail and WoW Forever alike. Rows not listed keep the mark
their own bundle gave them: nothing since has moved a renderer they ride. *Before* is this run's start; the fixes'
result is in `04_PLAN.md`.

| Row | Before | Fix |
|---|---|---|
| Tool window scale (new) | n/a in test mode (the library's own windows); `K:test_fade`, `M:FF-OR-13`, `M:FF-OR-15` | none |
| W19 the list overflows | `K` (live outfits, `test_window_render`) | TS-1 |
| W22 a name longer than its row | — | TS-1 |
| B4, W20 the empty bar and window | `K` | TS-2 |
| W21 the item sections | `K`; live at once for any player with such items | left: 2026-12-09 TS-5 |
| B16 a real outfit's tooltip | `K` | left: 2026-12-09 TS-10 |
| GT10 the folded bar's marker form | `T` (the strip stays) | left: 2026-12-16 TS-4 |
| Event-driven features | `K` and `M`; no simulator | left: 2026-12-14 TS-5 |

Totals of the rows above, per client: 8 rows; 1 `T`, 5 `K` only, 1 `—`, 1 `n/a`.

**Event-driven features with no scenario step.** The release adds none. The older ones are named, with the reason,
in `docs/scope.md`'s *No simulator* entry.

## The standards check (v2.153.1)

| Rule | Finding | Verdict |
|---|---|---|
| preview-mode, test mode's lifetime, the Master-controls row, the launcher and the skin picker | One handler, session-only, ended by combat, refused in it | Compliant |
| preview-mode, *A test mode MUST say so on the display* and *Where the strip sits* (anti-patterns #97, #118) | The library's strip docked on the window and the bar, folded bar included | Compliant |
| preview-mode, *A minimized window keeps a marker* | The folded bar keeps its strip; no hand-built folded word | Compliant; the form is the carried 2026-12-16 TS-4 question |
| preview-mode, *A display fades in and out* | Pinned by `test_fade`'s test-mode block | Compliant |
| preview-mode, *MUST NOT hand an invented game-content id to the client* | Four real icon files, two real trigger ids | Compliant |
| preview-mode, *Sample characters* | No sample person | n/a |
| preview-mode, the simulator | None ships (a MAY) | n/a |
| standalone-windows, *A window that shows samples says so* (v2.152.0) | This addon has no export of sample rows | n/a |
| preview-mode, *Kept current*: Coverage | The release adds nothing test mode draws. The carried rows above are older states | TS-1, TS-2 |
| preview-mode, *Kept current*: Currency | `01_INVENTORY.md` 1.4 | Current |
| preview-mode, *Kept current*: Fidelity | Every sample field is still read; no removed option | Current |
