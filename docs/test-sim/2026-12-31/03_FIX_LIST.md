# Test and sim mode re-look, 2026-12-31: the fix list

Run with `release`: the owner's ruling of 2026-12-28 is the approval for every row that test data, a state word, a
case, a smoke row or a doc line can close. **No P1.** Both clients unless a row says otherwise.

## Taken now

### TS-1 (P3): no case drew the test window at another scale or opacity

- **Closes:** R1 and R2 in test mode. The settings' own cases use the docked window, or read the alone spot alone.
- **Fix:** a **suite-only** case. Test mode already draws both settings, so no sample or state word is needed.
- **Case:** `test_preview_place`, *the test window takes Outfit window scale and opacity, and the bar starts beside it*.
  It characterizes what the code does, so it passed at once; each of three breaks in `modules/Dock.lua` turned it red
  (the alone spot at a fixed 1.25, the fader without its alpha, the scale written with no new placing).
- **Smoke:** SET-OR-2, unrun, now sets the scale to 2 before `/or test`, and expects the strip and the bar beside it.

### TS-3 (P3): a smoke row that describes a control instead of naming it

- **Fix:** TSM-OR-14, unrun, names *Maximum icons per line (0 = no limit)*, the row's label since `8b135c8`.

## Left for later (each needs a change to what the addon draws or offers)

### TS-2 (P3): a larger window scale set during test mode can cover the outfit bar

- **Id:** `SIM:2026-12-31:TS-2`. New: the scale is a setting only since `7968bb9`.
- **Evidence:** the bar's test place is worked out once, at the session's first draw (`modules/Bar.lua:128-136`), from
  the window's spot. A new scale centers the window again (`modules/Dock.lua`, `applyWindowLook`), and the bar stays.
  Measured in the suite's scene, 1920 wide: a session started at 0.5 and set to 2 has the window's left edge at 700
  and the bar's right edge at 887, so 187 px of overlap; from the default 1.25 to 2 it works out at about 90.
- **Fix:** work the bar's test place out again when the window's scale changes, unless the player has dragged either
  one; with a case.
- **Way round:** drag either one, or turn test mode off and on.
- **Why not now:** it changes where the bar is drawn.

### Carried, each ruled `leave` by the owner on 2026-12-31, reason unchanged

| Id | Row |
|---|---|
| `SIM:2026-12-16:TS-4` (P3) | The folded bar's test marker as the fold's own word |
| `SIM:2026-12-14:TS-5` (P2) | An in-game simulator |
| `SIM:2026-12-09:TS-5` (P2) | The item sections in test mode |
| `SIM:2026-12-09:TS-10` (P3) | A real outfit's tooltip in test mode |

`SIM:2026-12-30:TS-3` (a long name over the rows beside it) is built: `abc1254`.

## Side findings, reported and left alone

SF-1 and SF-2 of `docs/test-sim/2026-12-30/03_FIX_LIST.md`, both nits, unchanged. No new one.

## Upstream items

None.

## Trade-offs, and the calls

| Trade-off | Call |
|---|---|
| A state word for a scale or an opacity | None: the sliders show both live in test mode |
| A case against a scenario | A case: placement is an edge path |
