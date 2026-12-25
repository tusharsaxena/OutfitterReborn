# Test and sim mode re-look, 2026-12-26: coverage and the standards check

Marks as the command defines them (`T`, `S`, `P`, `K:<file>:<case>`, `M:<ID>`, `—`, `n/a`). Columns
come in pairs, Retail / Forever, where a source can differ; here none does (one code path, both kit
profiles run every case), so one mark stands for both unless a cell says otherwise. There is no
simulator, so no `S` column. Every older row keeps the mark the 2026-12-09, 2026-12-14 and 2026-12-16
matrices gave it.

## The matrix

### The cached outfit list

| Row | T | K | M | Note |
|---|---|---|---|---|
| L1 test mode's start and stop through the cached build | T | K:perf `testModeStart`/`testModeStop` (timing, not content); K:test_preview:173 (the **uncached** `LM.Build`) | M:PL-OR-4 | Drawn and checked in game; headless only on the uncached path |
| L2 a live change during test mode shows in the real list after | T (the player can loot or swap gear in test mode) | **—** | **—** | `Window.lua:384-388` invalidates whatever the mode, but no case sends a message while the samples show and then ends test mode, and no smoke row asks for it. **Gap: TS-1** |
| L3 rebind without rebuild; test mode clears the selection | T | K:test_window_render:48, :65 (live); K:test_preview:772 | M:PL-OR-2 | Covered |

### The icon crop on the samples

| Row | T | K | M | Note |
|---|---|---|---|---|
| I1 bar: art cropped 0.08, glyph whole, pooled reset | T (Test Outfits 1, 2, 4, 6 art; 7 glyph) | K:test_bar_look "a glyph outfit icon is drawn whole, a fileID one cropped 0.08, through a pooled button and a skin change" (live outfits, the same `Bar.SetButton`); K:test_preview_samples:150 (the glyph's texture and color) | M:IR-OR-1, IR-OR-7 | Covered: the samples ride the pinned path |
| I2 window rows: art and glyph regions | T | K:test_preview_samples:150 | M:IR-OR-1 | Covered |

### The sample's menu

| Row | T | K | M | Note |
|---|---|---|---|---|
| M1 the Title submenu on a sample's browse-only menu | T | K:test_outfit_menu (the kept list, live) | M:PL-OR-7 (live) | Browse-only; the list is the player's own titles, as before |

## Totals (rows of this bundle)

| | Rows | T | K only | `—` | n/a |
|---|---|---|---|---|---|
| Cached list | 3 | 3 | 0 | **1 (L2, on case and smoke)** | 0 |
| Icon crop | 2 | 2 | 0 | 0 | 0 |
| Sample menu | 1 | 1 | 0 | 0 | 0 |
| **All** | **6** | **6** | **0** | **1** | **0** |

The same on Retail and WoW Forever.

## Event-driven features with no scenario step

L2 (a live change during test mode). There is no simulator (H18, carried TS-5), so the case is the pin.

## The standards check (v2.142.0)

| Rule | Finding | Verdict |
|---|---|---|
| preview-mode, test mode (session-only, ended by combat, refused in it, not ended by re-locking; the Master-controls row, launcher, skin picker) | Unchanged since 2026-12-16 | Compliant |
| preview-mode, the marker and *Where the strip sits* (#97, #118) | Bar and window strips unchanged (`dock = "title"` on the window, the bar's band strip); the no-library title fallback keeps its word after WT-OR (`test_preview.lua:744`) | Compliant |
| preview-mode, *A minimized window keeps a marker* (the fold's own word from v1.134.0) | The folded bar keeps its docked strip and builds no folded word of its own; the fold-word form stays the 2026-12-16 TS-4 question (deferred, call B2) | Compliant; form question carried |
| preview-mode, *A display fades in and out* (#134) | Unchanged; pinned by the TS2 block in `tests/test_fade.lua` | Compliant |
| preview-mode, *MUST NOT hand an invented game-content id to the client* | The samples use shipped fileIDs and a vendored glyph; no id is invented; a sample's hover is a text tooltip (`Bar_Buttons.lua:170`) | Compliant |
| preview-mode, *Sample characters* | No sample people; the player's name never drawn (`test_preview.lua:939`) | Compliant (n/a for rules 1 to 6) |
| preview-mode, the simulator | None ships (a MAY; H18) | n/a |
| *Kept current at every release*: Coverage | One state on a feature this release changed (L2) has no pin | TS-1 |
| *Kept current*: Currency | Interface 120107, 16001 unchanged; the sample fileIDs are seeded trigger icons (`docs/validate-seeds.md`) | Current |
| *Kept current*: Fidelity | Every sample field is still read (`name`, `icon`, `iconColor`, `worn`, `em`, `trigger`, `status`); the list builder still reads `sampleEntries`; no removed option or control | Current |
| events-frames-taint (sends) | Test mode sends nothing and equips nothing (`test_preview.lua:197`) | Compliant |
