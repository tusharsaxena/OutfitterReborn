# Test and sim mode re-look, 2026-12-09: the fix list

Phase 2a. Rows are ranked P1, then P2, then P3. Each closes the matrix cells it names in
`02_COVERAGE.md`. Files 01 to 03 freeze at approval; Phase 2b writes `04_PLAN.md` with the ledger.

**No P1.** No preview surface breaks a MUST: both strips are the library's, docked under the title bar,
and test mode's lifetime, refusals and three surfaces are compliant. There is no simulator and no
sample person. No sample field lacks a reader, and no sample id is unknown to either client.

## The rows

### TS-1 (P2): the outfit bar draws a sample's worn highlight

- **Closes:** B10 on Retail and Forever.
- **Evidence:** `Bar.SetButton` paints the worn highlight as
  `not rec.placeholder and NS.Stack.IsWorn(rec.id) == true` (`modules/Bar_Buttons.lua:314`). Test
  Outfit 1 carries `worn = true` (`defaults/PreviewOutfits.lua:19`), and the window draws it
  (`modules/Window_Rows.lua:283`), but the bar never does, so `bar.worn.style` (both, mark, border,
  none) changes nothing a player can see in test mode. The settings rework of 2026-12-09 moved that row
  to Outfit Bar > Icons > *Size and highlight*.
- **Fix kind:** data, read on the live render path. A sample's own `worn` field feeds the same
  `paintWorn`, and a live outfit still asks `NS.Stack`. No write path changes, since every click
  handler still refuses a placeholder first.
- **Files:** `modules/Bar_Buttons.lua` (`SetButton`, and the header's PLACEHOLDER paragraph and
  `SetButton`'s doc line), `defaults/PreviewOutfits.lua` (the header's "the bar ignores them"),
  `tests/test_preview.lua`.
- **Characterization test:** `preview: the bar draws Test Outfit 1's worn highlight under each
  bar.worn.style, and none on the other samples`. Under `both` it asserts the worn mark and the accent
  edge shown on sample 1's button; under `mark` the mark alone; under `border` the edge alone; under
  `none` neither; and neither shown on samples 2 to 5 under `both`.
  `-- red under: SetButton's not rec.placeholder guard (the bar ignores a sample's worn field)`.
- **Smoke row owed:** TSM-OR-1 (both clients). Under `/or test`, Outfit Bar > Icons > *Worn outfit
  highlight* set to each value marks Test Outfit 1, and only it, accordingly.
- **Clients:** Retail and Forever.

### TS-2 (P2): the window draws the dimmed automation mark and the Disabled name

- **Closes:** W12 and W14 on Retail and Forever.
- **Evidence:** `outfitMarks` answers `dim = false` for every sample (`modules/Window_Rows.lua:283`),
  and no sample carries `status = "disabled"` (`defaults/PreviewOutfits.lua:17-27`). A live outfit whose
  trigger is disabled, or any triggered outfit while *Switch outfits automatically* is off, draws a
  dimmed lightning at `DIM_ALPHA` and its name as *Name (Disabled)* in `of.outfit.disabled`
  (`Window_Rows.lua:286`, `:317-319`). Only `tests/test_rows_secure.lua:454-477` reaches it.
- **Fix kind:** data. A new sample, **Test Outfit 6**, joins the Accessory row: `triggered = true`,
  `dimmed = true`, `status = "disabled"`, and a seeded trigger-row icon present in both seed bundles'
  `ManifestInterfaceData`. `outfitMarks` reads a sample's `dimmed` as it reads `triggered`. Like a real
  disabled outfit, it is the one sample that shows two marks; the file's other samples show one feature
  each.
- **Files:** `defaults/PreviewOutfits.lua` (the record and the header's feature list),
  `modules/Window_Rows.lua` (`outfitMarks`, one field), `locales/enUS_Window.lua`
  (`L["Test Outfit 6"]`, after `L["Test Outfit 5"]`), `tests/test_preview.lua`.
- **Characterization test:** `preview window: Test Outfit 6 draws the dimmed automation mark and the
  Disabled name`. It asserts the row's `trig` shown at alpha 0.4, and the name reading
  `Test Outfit 6 (Disabled)` in the `of.outfit.disabled` token.
  `-- red under: a sample set without Test Outfit 6, or outfitMarks answering dim = false for a sample`.
- **Smoke row owed:** TSM-OR-2 (both clients). Under `/or test`, the sixth sample shows a dimmed
  lightning and *(Disabled)* after its name, in the skin's disabled color.
- **Clients:** Retail and Forever.

### TS-3 (P2): the window draws the banked name color

- **Closes:** W15 on Retail and Forever.
- **Evidence:** no sample carries `status = "banked"` (`defaults/PreviewOutfits.lua:17-27`). A live
  outfit whose items sit in the bank draws its name in `of.outfit.banked` (`Window_Rows.lua:55`,
  `:319`). Only `tests/test_outfits.lua:543` and the skin table (`tests/test_skinsetup.lua:28`) reach
  it.
- **Fix kind:** data. A new sample, **Test Outfit 7**, joins the Accessory row with
  `status = "banked"`. Under TS-7 it also carries the glyph icon.
- **Files:** `defaults/PreviewOutfits.lua`, `locales/enUS_Window.lua` (`L["Test Outfit 7"]`, after
  `L["Test Outfit 6"]`), `tests/test_preview.lua`.
- **Characterization test:** `preview window: Test Outfit 7's name draws in the banked color`. It
  asserts the row's name in the `of.outfit.banked` token, and that no other sample takes it.
  `-- red under: a sample set without a banked sample`.
- **Smoke row owed:** TSM-OR-3 (both clients). Under `/or test`, the seventh sample's name is in the
  skin's banked color.
- **Clients:** Retail and Forever.

### TS-4 (P2, proposed Deferred): the window's overflow and scroll bar

- **Closes:** W19.
- **Evidence:** test mode lists seven entries today (nine after TS-2 and TS-3), and the list has 14
  rows (`modules/Window_Rows.lua:47`), so the scroll bar never shows in test mode.
- **Why defer:** showing it takes more than 14 entries. A default sample set that long crowds the view
  the player positions and skins, and the trade-off below prefers a held state word. But `/or test`
  takes no state word today, and adding one (`/or test full`) brings a new verb grammar, locale keys,
  `docs/slash-dispatch.md` rows and smoke rows. The list is the stock virtualized scroll the live
  window already draws for any player with many outfits, so the risk this would catch is low.
- **Re-check:** a second state worth holding appears, which would make a state word worth its cost.

### TS-5 (P2, proposed Deferred): the item sections in test mode

- **Closes:** W21: the three sections and the three `window.sections.*` rows.
- **Evidence:** test mode lists no item section by design. An item row arms its secure child with a
  real bag slot (`modules/Window_ListModel.lua:19-20`, `modules/Window_Rows.lua:18-26`), and a sample
  list must never do that.
- **Why defer:** a sample item row would need a disarmed item-row branch that the live path does not
  use. That is not "the same render path as live data" (preview-mode), and it would be a second item-row
  renderer to keep in step. The sections show on the live window as soon as the player has such items.
- **Re-check:** the list stops needing secure buttons (deviation D2's own trigger).

### TS-6 (P3): Test Outfit 3 on Forever's spec shape

- **Closes:** B12 on Forever, kept `n/a` with a pin, and the testing-§12 finding in `02_COVERAGE.md`.
- **Evidence:** on Forever, `GetSpecializationInfo` answers a class-wide pseudo spec with no icon
  (`docs/forever-quirks.md:296-307`). So `SPEC_1.icon` is false (`modules/Triggers.lua:171-173`), and
  Test Outfit 3 draws the default icon, as a real spec outfit does there, matching Test Outfit 5. The
  Forever kit profile's mock answers a Retail-shaped spec with an icon (`tests/mock_world.lua:161-166`,
  `tests/wow_mock.lua:326-335`). `tests/test_preview.lua:152-155` therefore passes under
  `KA0S_KIT_CLIENT=forever` on a shape the client never answers.
- **Fix kind:** a suite-only case, a doc line and a smoke row. No data change: the sample draws what a
  live spec outfit draws on each client, which is the point of the same render path.
- **Files:** `tests/test_preview.lua`, and `defaults/PreviewOutfits.lua`'s header ("on WoW Forever the
  class-wide spec has no icon, so Test Outfit 3 draws the default").
- **Characterization test:** `preview: on Forever's spec shape (no spec icon) Test Outfit 3 draws the
  default icon on the bar and the window`. It sets the mock's `GetSpecializationInfo` to answer no icon,
  starts test mode, and asserts sample 3's button and row texture equal `NS.DefaultOutfitIcon()`.
  `-- red under: a spec rung that answers a stale or invented icon when the client gives none`. It is
  additive, so it may pass before any code change. That is the intended pin, because the code already
  degrades correctly: the case guards a regression and does not mark a gap closed by code. The ledger
  says so.
- **Smoke row owed:** TSM-OR-4 (Forever). Under `/or test`, Test Outfit 3 shows the default chest icon,
  like Test Outfit 5, and no blank or question-mark icon.
- **Clients:** Forever (the case runs on both profiles; the smoke row is Forever's).

### TS-7 (P3): a glyph icon in a color in test mode

- **Closes:** B14 and W18 on Retail and Forever.
- **Evidence:** every sample icon is a fileID or the resolver's fallback (`defaults/PreviewOutfits.lua:17-27`).
  A glyph, the icon browser's Ka0s set with a color, draws whole and borderless on a window row
  (`modules/Window_Rows.lua:309-313`) and through the bar's button (`modules/Bar_Buttons.lua:281`,
  `:309-312`). Neither look can be seen before the player picks one. Only `tests/test_outfit_icons.lua`
  and `tests/test_glyphs.lua` reach it.
- **Fix kind:** data. Test Outfit 7 (TS-3) carries `icon` = one glyph from the vendored set and
  `iconColor` = a six-digit hex. `NS.OutfitIcon`'s first rung, `drawn(rec.icon, rec.iconColor)`
  (`modules/Outfits.lua:622-623`), already draws it for a sample. The glyph must be one the vendored
  `LibKa0s icons: all` set ships on both clients.
- **Files:** `defaults/PreviewOutfits.lua`, `tests/test_preview.lua`.
- **Characterization test:** `preview: Test Outfit 7 draws its glyph in its color on the bar and the
  window`. It asserts the button's and the row's texture equal the glyph path, with the vertex color
  equal to `NS.Glyph.Tint(<hex>)`.
  `-- red under: a sample set whose seventh record carries no glyph (it draws the default icon)`.
- **Smoke row owed:** TSM-OR-5 (both clients). Under `/or test`, the seventh sample's icon is the
  colored glyph, whole, on the window and the bar. Record whether the bar crops its edges: see SF-2.
- **Clients:** Retail and Forever.

### TS-8 (P3, proposed Deferred): a long outfit name

- **Closes:** W22.
- **Why defer:** the row truncates through the client's font string. A long sample name is an eighth
  record or a renamed key, which churns every pinned name list for one truncation. The live window
  shows it the moment a player types one.

### TS-9 (P3, proposed Declined): the empty bar and the empty window

- **Closes:** B4 and W20.
- **Why decline:** an empty view is what a first-run player sees at once, with nothing at stake.
  Showing it in test mode needs a state word (TS-4's cost) for a view with no data to judge.

### TS-10 (P3, proposed Declined): a real outfit tooltip in test mode

- **Closes:** B16.
- **Why decline:** the outfit tooltip reads the outfit's items from the store and the inventory
  (`modules/OutfitTooltip.lua`). Drawing one for a sample needs fake item data, which is not the live
  render path. The sample tip says plainly that nothing is equipped, and the tooltip's placement, the
  part a player judges in test mode, is checked by M:TP5 and SD7.

## Owed with the accepted rows

- **Docs.** In `docs/ARCHITECTURE.md` → `## Documentation map`, register `docs/test-sim/` once as a
  repo-own frozen store, named as a directory. Update the headers named per row. If the five-sample
  wording moves, change `docs/scope.md`'s Ka0s surfaces line (it names no count today, so likely
  nothing). Regenerate `docs/test-cases.md` and the README badge when the count moves (testing-§5),
  and update `docs/testing.md`'s suite rows if it lists `test_preview.lua`'s cases.
- **Smoke.** Add a new section, *32. Test and sim mode re-look (2026-12-09)*, with TSM-OR-1 to TSM-OR-5,
  each with its client and the Result left blank. RT1 (`docs/smoke-tests.md:353`) says "Five samples"
  and carries no sign-off, so its count is updated in place and no sign-off is cleared.
- **Test churn.** These cases pin the sample set and move with TS-2 and TS-3:
  - `tests/test_preview.lua:15-19` (`SAMPLES`), `:109` (two rows, `n == 5`, `preview:1..5`), `:135`
    (the names and icons concat), `:160`, `:334` (the source answers five), `:427` (the window's
    entries) and `:467`;
  - `tests/test_list_model.lua:134-139`, if it counts entries.

  Each case's title changes where it says "five".

## Trade-offs, and the call made

| Trade-off | Call | Why |
|---|---|---|
| One data set against many states | Two new default samples (TS-2, TS-3), no state word | Each new state is one row in a list that today shows seven entries in a window built for 14, so nothing crowds. A state word is held back for overflow and empty (TS-4, TS-9), which only a separate state could show |
| Overflow without noise | Not taken (TS-4) | Overflow needs more than 14 entries, which is noise in the default view |
| Determinism | Already deterministic | A literal table with ids stamped once (`defaults/PreviewOutfits.lua:32-41`). The new records follow it |
| A scenario against a suite case | No scenario | There is no simulator (H18). Edge paths go to cases (TS-6) |
| Per-client scenarios | Not applicable | No scenario exists. Per-client data is TS-6's pin; no sample is gated by client |
| Test churn | Accepted for TS-2 and TS-3, listed above | The alternative, overloading existing samples with statuses, breaks the file's one-feature-per-row rule, which RT1 and the smoke rows read by |
| Glyph on a new sample or an existing one | On Test Outfit 7, beside its banked name (TS-7) | Icon and name color are separate dimensions, as sample 1 pairs an icon with the worn box. An eighth sample would add churn for no new reading |

## Side findings, reported and left alone

| ID | Finding | Evidence | Severity |
|---|---|---|---|
| SF-1 | With General visibility set to *In combat* or *Never*, test mode cannot show the outfit bar. `Bar.ShouldShow` applies the visibility rule before test mode, and test mode cannot run in combat, so a player with either value can never see or place the bar through test mode. The standard is silent on whether test mode overrides a Master visibility rule (gap row filed). | `modules/Bar.lua:181-185`, `:128-139` | Medium |
| SF-2 | The bar crops every icon by 8 % on each edge (`SetTexCoord(0.08, 0.92, 0.08, 0.92)`, set once at build), a glyph included, while the window draws a glyph whole and borderless. A glyph picked as an outfit icon may lose its edges on the bar. Plausible, not confirmed in game; TSM-OR-5 records it. For `/dev-copilot:review`. | `modules/Bar_Buttons.lua:281`, `:309-312`; `modules/Window_Rows.lua:309-313` | Low |
| SF-3 | The two strips word one mode two ways: the bar's *Test mode: sample outfits. Nothing is equipped or saved* and the window's *Test mode: sample outfits, nothing equipped*. | `locales/enUS_Window.lua:60`, `:152` | Nit |
| SF-4 | RT1's "It cannot be dragged" (the bar) predates smoke round 3's E3, under which the test bar drags and saves (R3T1 to R3T3). The row text is stale. | `docs/smoke-tests.md:353`, `:414-416` | Nit |

## Upstream items

None for LibKa0s. The strips, the launcher entry and the picker preview behave as their API documents
say. The kit's secret simulator is not involved, since no preview path receives a secret.

The standard gap behind SF-1 is recorded in Ka0sAddonsCommonTasks
`docs/2026-12-09-ADDON_POLISH/plan-data/gaps/OutfitterReborn.md`.

## Deferred carry-overs

None. This is the first `docs/test-sim/` bundle, and no release answer has deferred anything.

## Open decisions (recommendations)

1. **Which rows to take now.** Recommended: TS-1, TS-2, TS-3, TS-6 and TS-7. TS-4 and TS-5 are
   Deferred and TS-8 to TS-10 are Declined or Deferred as written, with their reasons recorded in
   `04_PLAN.md`.
2. **The new samples' names.** Recommended: `Test Outfit 6` and `Test Outfit 7`, through `L` like the
   others, in the Accessory row after Test Outfit 5.
3. **The glyph.** Recommended: on Test Outfit 7, which carries the banked name, rather than an eighth
   sample.
4. **SF-1.** Recommended: left to a standard ruling on the gap row, then to a review or fix outside
   this command. It is not a data fix.
