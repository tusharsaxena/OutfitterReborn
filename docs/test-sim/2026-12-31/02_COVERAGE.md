# Test and sim mode re-look, 2026-12-31: coverage and the standards check

Marks as the command defines them. Every cell holds on Retail and WoW Forever alike. Rows not listed keep the mark
their own bundle gave them. *Before* is this run's start.

| Row | Before | Fix |
|---|---|---|
| R1 window scale | `T` (test mode draws the live window at it); `M:SET-OR-1`, `M:SET-OR-2`; no case in test mode | TS-1 |
| R2 window opacity | `T`; `M:SET-OR-2`; no case in test mode | TS-1 |
| R3 the scale changed in a test session | The window: `T`. The bar beside it: — (it stays, and can end under the window) | left: TS-2 |
| W22 a name longer than its row | `T` (`/or test full`, Test Outfit 8, now with an ellipsis); `M:TSM-OR-14`, `M:FX-OR-2` | none |
| W19, B4, W20 the full and the empty list | `T` (`full`, `empty`); `M:TSM-OR-14`, `M:TSM-OR-15` | TS-3 (words) |
| W21 the item sections | `K` | left: 2026-12-09 TS-5 |
| B16 a real outfit's tooltip | `K` | left: 2026-12-09 TS-10 |
| GT10 the folded bar's marker form | `T` | left: 2026-12-16 TS-4 |
| Event-driven features | `K` and `M`; no simulator | left: 2026-12-14 TS-5 |

Totals of the 9 rows, per client: 6 `T`, 2 `K` only, 1 with no `T` (the events, `K` and `M`). R3 counts as `T` with a
gap in what it draws. The release adds no event-driven feature.

## The standards check (v2.153.1)

`preview-mode` has not changed since the last bundle, and no commit since moved a rule's surface except these:

| Rule | Finding | Verdict |
|---|---|---|
| preview-mode, test mode's lifetime, its three switches and the skin picker | One handler, session-only, ended by combat, refused in it; the refusal is now logged too | Compliant |
| preview-mode, *Where the strip sits* (anti-patterns #97, #118) | The strip is docked by the library and scales with its window. At a low Outfit window opacity it is as faint as the samples it marks, as the bar's is under Master opacity | Compliant |
| preview-mode, *A display fades in and out* | The window's fade-in ends at its opacity, in test mode too (TS-1) | Compliant |
| preview-mode, *MUST NOT hand an invented game-content id to the client* | No sample changed | Compliant |
| preview-mode, *Sample characters* and the simulator | None | n/a |
| preview-mode, *Kept current*: Coverage | The two new settings reach test mode; R3 is the one gap | TS-1, TS-2 |
| preview-mode, *Kept current*: Currency | `01_INVENTORY.md` 1.4 | Current |
| preview-mode, *Kept current*: Fidelity | Every sample field is still read; no removed option. One unrun smoke row named a control by its old description | TS-3 |
