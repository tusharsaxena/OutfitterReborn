# Ka0s Outfitter Reborn — final summary (2026-12-08 review cycle)

*Written ahead of time, assuming every change in `02_PROPOSED_CHANGES.md` landed and every check in
`03_SMOKE_TESTS.md` passed. Correct it against what actually shipped.*

## Headline

This cycle closed the rough edges the Default outfit icon feature (IC-OR) left behind. Before it, the
icon chooser in Settings offered a Glyphs tab whose picks were silently thrown away. Now it either
says why or, after the library update, does not offer glyphs at all. The character-sheet button now
shows the right default icon after the addon is turned back on, and closing the outfit window no
longer closes a chooser opened from Settings. Two small state bugs went: a stand-down could freeze
the sheet button's strip-following, and a failed bank move reported success. The test evidence got
tighter: one negative assertion now proves its reach, the library floor names all eighteen majors,
and the perf write-up carries today's figure. Two upstream LibKa0s changes (a per-request
FileDataID-only browser, and a cheaper kit event recorder) were handed off and re-vendored.

## Counts

Critical fixed: 0, High fixed: 0, Medium fixed: 3 (F-001, F-002, U-001), Low fixed: 8 (F-003..F-010).

- **U-001** is fixed upstream and lands here as a re-vendor.
- **U-002** is a library feature, not a finding. It enables C-001b.
- **Deferred:** none planned. If the owner declines a change, the decline is collated in
  `docs/ARCHITECTURE.md` → *Documented deviations*, not filed as an issue (owner instruction,
  2026-12-08).

## Changes by theme

### A. The shared icon browser serves a FileDataID-only opener honestly

- **What changed:** at first, the Default outfit icon chooser printed a line when given a glyph.
  After the LibKa0s update it opens the shared browser FileDataID-only, with no Glyphs tab. Closing
  the outfit window now closes only a browser the outfit menu opened.
- **Why it mattered:** one tab of the picker was a dead end that looked like it worked.
- **Findings:** F-001, F-003, U-002. **Changes:** C-001a, C-001b, C-003.
- **Files:** `modules/IconBrowserSetup.lua`, `settings/OutfitWindow.lua`, `locales/*.lua`,
  `tests/test_window_settings.lua`.

### B. The sheet button rebuilds from current state at the stand-up

- **What changed:** the stand-up repaints the sheet button's default icon, and the stand-down clears
  the strip-follow flag.
- **Why it mattered:** a setting changed while disabled showed late, and a rare race froze the
  button's placement until `/reload`.
- **Findings:** F-002, F-004. **Changes:** C-002, C-004.
- **Files:** `modules/Dock.lua`, `tests/test_dock.lua`.

### C. Evidence that can go red

- **What changed:** the glyph case asserts its Choose ran. The runner's library floor names
  `Tooltip.lua`. `docs/performance.md` records 2026-12-08's figures and headroom. The kit recorder
  no longer charges about 896 B per registration per step, and both ceilings were re-pinned down.
- **Why it mattered:** a green case should prove something, and a perf ceiling should measure the
  addon, not the mock.
- **Findings:** F-006, F-007, F-009, U-001. **Changes:** C-006, C-007, C-009, U4.
- **Files:** `tests/test_window_settings.lua`, `tests/run.lua`, `tests/perf.lua`,
  `docs/performance.md`, plus `tests/_kit/` by re-vendor only.

### D. Hygiene

- **What changed:** a bank move answers its bracket's result. Standard citations name headings, not
  lines. One host FileDataID test.
- **Findings:** F-005, F-008, F-010. **Changes:** C-005, C-008, C-010.
- **Files:** `modules/Bank.lua`, `tests/test_bank.lua`, `settings/Slash.lua`, `.luacheckrc`,
  `core/Compat.lua`, `modules/Outfits.lua`.

## API / behavior changes

- One new chat line, under a new locale key: a glyph refused as the default outfit icon (C-001a;
  removed again by C-001b).
- No slash, schema, saved-variable or public API change. The `OutfitterReborn.API.v1` events are
  unchanged, except that a bank move whose body raised no longer sends `OUTFIT_EDITED`.

## Saved-variable / migration notes

None. `NS.SCHEMA_VERSION` stays at 2.

## Deprecated-API migrations

None needed. The runtime-scope sweep found no deprecated global.

## Dependency changes

| Dependency | Old | New | Why |
|---|---|---|---|
| LibKa0s (vendored) | v1.124.1 | the tag carrying U-001 and U-002 | per-request `fileIdOnly`; a cheaper kit recorder |

## Performance impact

Offline only (`tests/perf.lua`). `equipPlan` and `triggerFanout` fall by about 896 B per live
registration once U-001 lands. Record the exact before/after from the U4 run here. Do not estimate.
No in-client bracket changed.

## Test and complexity movement

- **Pass count:** 1705 → 1709 (+4: C-002, C-003, C-004, C-005). `docs/test-cases.md` and the README
  badge moved in the same change.
- **Complexity:** no watch-list movement is expected. The next release regeneration confirms it
  (`RESULTS.md` is 137 commits stale as of this review, which is normal between releases).

## Known follow-ups

- `DEV-TAINT-QS-CLICK` (#4) stays open by owner ruling. Smoke T-1 remains its check.

## Verification evidence

- `03_SMOKE_TESTS.md` with its sign-off table filled in.
- Commit range: `RV1208-1..RV1208-6`, plus the re-vendor pair `RV<tag>-OR` and `RV<tag>A-OR`.

## Suggested PR description

```
Review 2026-12-08 remediation: the default icon chooser, stand-up repaint, test evidence

- Default outfit icon chooser no longer swallows a glyph pick silently (F-001); after LibKa0s <tag>
  it opens the shared browser FileDataID-only (U-002)
- Closing the outfit window leaves a Settings-opened chooser alone (F-003)
- Sheet button repaints its default icon at the stand-up; strip-follow flag reset at the stand-down
  (F-002, F-004)
- Bank moves answer the bracket's result (F-005)
- Test evidence: the glyph case proves its reach, the library floor names Tooltip, perf write-up
  current; kit recorder fixed upstream and ceilings re-pinned (F-006, F-007, F-009, U-001)
- Citations by heading; one FileDataID test (F-008, F-010)

Tests 1705 -> 1709, both kit profiles green, luacheck 0/0.
```
