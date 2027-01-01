# Test and sim mode re-look, 2026-12-31, third run: coverage and the standards check

The matrix of `docs/test-sim/2026-12-31-2/02_COVERAGE.md` stands as written, on Retail and WoW Forever alike:
nothing the addon draws has changed since. Its nine rows, per client: 6 `T`, 2 `K` only, 1 with no `T` (the
event-driven features). The `full` and `empty` states also have a frame-budget check now, which adds no mark.

The five new debug lines are not matrix rows. They are log text, held by cases in `tests/test_debug_coverage.lua` and
smoke row DBG-OR-8, and belong to the debug coverage check.

## The standards check (v2.154.0)

The standard is at the commit the last bundle was checked against, so its verdicts stand. Looked at again:

| Rule | Finding | Verdict |
|---|---|---|
| preview-mode, *Sample characters* and the simulator | None | n/a |
| preview-mode, *Kept current*: Coverage | Nothing new to draw | Current |
| preview-mode, *Kept current*: Currency | `01_INVENTORY.md` 1.4 | Current |
| preview-mode, *Kept current*: Fidelity | No sample field, option or control was changed or removed | Current |
