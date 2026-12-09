# Test and sim mode re-look, 2026-12-09: the plan

Phase 2b. Files 01 to 03 are frozen from approval on; only the ledger below moves.

## Approval

**Decision: approve, with the recommended rows.** The run lead approved `03_FIX_LIST.md` on the owner's
behalf (the run's standing ruling: the lead approves, nothing waits on the owner). I recorded it here
and answered the open decisions below with the lead's delegated judgment.

Spot-checked before approval, each citation holding at `45ac426`:

- `modules/Bar_Buttons.lua:314` paints the bar's worn highlight as
  `not rec.placeholder and NS.Stack.IsWorn(rec.id) == true`, so a sample's `worn` never draws (TS-1).
- `modules/Window_Rows.lua:283` answers `dim = false` for every sample (TS-2).
- `defaults/PreviewOutfits.lua:17-27` holds five samples, none `disabled` or `banked`, and no glyph
  (TS-2, TS-3, TS-7).
- `modules/Triggers.lua:171-173` stores `false` for a spec with no icon, so Forever's class-wide spec
  draws the default (TS-6).

The branch is the run's own, `feat/2026-12-09-addon-polish`, which takes precedence over
`feat/<date>-test-sim` as the command allows.

## Open decisions, answered

1. **Which rows to take now.** As recommended: TS-1, TS-2, TS-3, TS-6 and TS-7. The rest are below
   under *Left for later*.
2. **The new samples' names.** As recommended: `Test Outfit 6` and `Test Outfit 7`, through `L`,
   in the Accessory row after Test Outfit 5, keyed in `locales/enUS_Window.lua` after
   `L["Test Outfit 5"]`.
3. **The glyph.** As recommended: on Test Outfit 7, beside its banked name. An eighth sample would
   move every pinned name list again for no new reading.
4. **SF-1.** As recommended: not a data fix. The standard question is already a gap row
   (`Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/plan-data/gaps/OutfitterReborn.md`), and the
   addon-side finding goes to the run's side-findings ledger.

## Claude's calls

- **Test Outfit 6's icon is 136245**, the Fishing trigger row's icon (`defaults/Triggers.lua:210`).
  Every trigger row's `icon` is under the seed contract on both clients (`docs/validate-seeds.md:38`,
  `ManifestInterfaceData`), so the release currency check covers it, and a fishing outfit with its
  trigger switched off is a plausible disabled outfit.
- **Test Outfit 7's glyph is `ph:t-shirt`** in `33ccff`. It ships in the vendored Phosphor set
  (`libs/LibKa0s/media/icons/phosphor/t-shirt.tga`; the addon declares `LibKa0s icons: all`), so it
  draws on both clients. It is resolved through `NS.Icon` when the file loads (`core/MediaSetup.lua`
  loads before `defaults/PreviewOutfits.lua` in the TOC). With the library absent `NS.Icon` answers
  nil and the sample falls to the default icon, as a real glyph outfit does.
- **The dimmed mark is a sample field, `dimmed`.** `outfitMarks` reads it as it reads `triggered`. The
  bar draws no automation mark, so the bar is unchanged by TS-2.
- **TS-1 reads a sample's `worn` on the bar's own paint path.** `paintWorn` is unchanged; only the
  worn answer `SetButton` hands it switches to the sample's field for a placeholder. No click handler
  changes: each still refuses a placeholder first.
- **TS-2, TS-3 and TS-7 land as one commit.** They add two records to the same file and move the same
  pinned name and count lists (`03_FIX_LIST.md`, *Test churn*); separate commits would churn those
  pins twice.
- **SF-4 is fixed in passing.** RT1 is edited anyway for its sample count, carries no sign-off, and
  its "It cannot be dragged" is stale since smoke round 3 E3 (R3T1 to R3T3). Correcting the sentence in
  the same edit costs nothing and leaves no sign-off to clear.
- **Side findings SF-1, SF-2 and SF-3 go to the run's side-findings ledger**
  (`Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/plan-data/side-findings/OutfitterReborn.md`), the
  run's stand-in for an issue; this run makes no GitHub writes.

## Left for later

| Row | Call | Reason |
|---|---|---|
| TS-4 (overflow and scroll bar) | Deferred | As `03_FIX_LIST.md` gives: needs more than 14 entries, which a default sample set cannot carry without noise, and a held state word is a new verb grammar for one stock scroll. Re-check when a second state is worth holding. |
| TS-5 (item sections) | Deferred | A sample item row would need a disarmed item-row renderer the live path does not use (preview-mode's same render path). Re-check when the list stops needing secure buttons (deviation D2's trigger). |
| TS-8 (long name) | Deferred | One truncation through the client's font string, at the cost of renaming or adding a record and churning every pinned name list. |
| TS-9 (empty bar and window) | Declined | A first-run player sees the empty views at once with nothing at stake; showing them would need TS-4's state word. |
| TS-10 (outfit tooltip) | Declined | The real tooltip reads items from the store and the inventory; a sample would need fake item data, not the live render path. Placement is covered by M:TP5 and SD7. |

## Ledger

| Fix | Kind | Clients | Characterization case (`tests/test_preview_samples.lua`) | Smoke | Status | Commit |
|---|---|---|---|---|---|---|
| TS-1 | data, read on the live paint path | Retail, Forever | `preview: the bar draws Test Outfit 1's worn highlight under each bar.worn.style, and none on the other samples` (red before the fix) | TSM-OR-1 | Done | `b59cb07` (the case landed in `test_preview.lua` and moved in `266f9f0`) |
| TS-2 | data | Retail, Forever | `preview window: Test Outfit 6 draws the dimmed automation mark and the Disabled name` (red before the fix) | TSM-OR-2 | Done | `266f9f0` |
| TS-3 | data | Retail, Forever | `preview window: Test Outfit 7's name draws in the banked color` (red before the fix) | TSM-OR-3 | Done | `266f9f0` |
| TS-7 | data | Retail, Forever | `preview: Test Outfit 7 draws its glyph in its color on the bar and the window` (red before the fix) | TSM-OR-5 | Done | `266f9f0` |
| TS-6 | suite-only case, doc line, smoke row | Forever (the case runs on both profiles) | `preview: on Forever's spec shape (no spec icon) Test Outfit 3 draws the default icon on the bar and the window` (additive: it passes with no code change and guards a regression, as `03_FIX_LIST.md` foresaw) | TSM-OR-4 | Done | `266f9f0` |
| Docs | smoke rows, RT1 (count and SF-4), README usage, Documentation map, `docs/testing.md`, design 9.3 | both | | TSM-OR-1 to TSM-OR-5 | Done | the commit that closes this ledger |

### Notes on execution

- **A new suite file.** The cases were planned for `tests/test_preview.lua`, but with them that file
  went to 1029 lines, past the kit's 1000-line file budget. They moved to
  `tests/test_preview_samples.lua`, registered after `test_preview_place` in `tests/run.lua`,
  `docs/testing.md` and design 9.3 (`docs/superpowers/specs/2026-11-03-design.md`), which
  `test_packaging` holds in step. TS-6 therefore landed in the same commit as TS-2, TS-3 and TS-7.
- **Test churn as foreseen.** `tests/test_preview.lua`'s sample list and counts, `tests/test_list_model.lua`
  (the last sample is now banked, so it reads the missing and disabled samples by id), and
  `tests/test_outfit_menu.lua`'s browse-only loop (now over every sample) moved from five samples to
  seven. `tests/test_packaging.lua`'s comment names Test Outfit 1 to 7.
- **Case count.** 1713 at approval, 1718 after (`docs/test-cases.md`, the README badge).
- **Matrix totals.** Before: per client 33 `T`/`P`, 14 `K` only, 6 `—`, 5 `n/a` (`02_COVERAGE.md`).
  After: B10, B14, W12, W14, W15 and W18 move from `K` to `T` on both clients, so per client 39
  `T`/`P`, 8 `K` only, 6 `—`, 5 `n/a`. B12 stays `n/a` on Forever, now pinned by TS-6's case.
- **Side findings.** SF-1, SF-2 and SF-3 are rows TS-SF-1 to TS-SF-3 in the run's side-findings
  ledger. SF-4 is fixed in RT1.
