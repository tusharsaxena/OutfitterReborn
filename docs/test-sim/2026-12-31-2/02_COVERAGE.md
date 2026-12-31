# Test and sim mode re-look, 2026-12-31, second run: coverage and the standards check

Marks as the command defines them. Every cell holds on Retail and WoW Forever alike. Rows not listed keep the mark
their own bundle gave them.

| Row | Now | Open? |
|---|---|---|
| R1 window scale, R2 window opacity | `T`; `K:test_preview_place`; `M:SET-OR-1`, `M:SET-OR-2` | no |
| R3 the scale changed in a test session | `T`, window and bar; `K:test_preview_place`; `M:FX-OR-3` | **closed** by `9ea478d` |
| W22 a name longer than its row | `T` (`full`); `M:TSM-OR-14`, `M:FX-OR-2` | no |
| W19, B4, W20 the full and the empty list | `T` (`full`, `empty`); `M:TSM-OR-14`, `M:TSM-OR-15` | no |
| W21 the item sections | `K` | left: 2026-12-09 TS-5 |
| B16 a real outfit's tooltip | `K` | left: 2026-12-09 TS-10 |
| GT10 the folded bar's marker form | `T` | left: 2026-12-16 TS-4 |
| Event-driven features | `K` and `M`; no simulator | left: 2026-12-14 TS-5 |

The last bundle's nine rows, per client: 6 `T`, 2 `K` only, 1 with no `T` (the events). R3 no longer has a gap in
what it draws.

**R3's two cases can fail.** Each condition of the fix was taken out in turn, in a copy of the repo. Keeping the first
place, or not redrawing on the setting's write, turned the *moves the bar beside the window again* case red. Forgetting
that the window, or the bar, was dragged turned the *leaves the bar alone* case red.

## The standards check (v2.154.0)

The `preview-mode` section is the same text as in v2.153.1. What v2.154.0 adds is the save box for an addon's own
windows, which draws nothing in test mode. So the last bundle's verdicts stand, with these looked at again:

| Rule | Finding | Verdict |
|---|---|---|
| preview-mode, test mode's lifetime | The bar's new place is held for the session and never saved; a dragged bar is still saved as before | Compliant |
| preview-mode, *Where the strip sits* | The strip is docked on the bar and moves with it | Compliant |
| preview-mode, *Sample characters* and the simulator | None | n/a |
| preview-mode, *Kept current*: Coverage | Nothing new to draw | Current |
| preview-mode, *Kept current*: Currency | `01_INVENTORY.md` 1.4 | Current |
| preview-mode, *Kept current*: Fidelity | No sample field, option or control was removed; the six names removed are read by no sample | Current |
