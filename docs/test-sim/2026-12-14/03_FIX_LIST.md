# Test and sim mode re-look, 2026-12-14: the fix list

Phase 2a. Rows are ranked P1, then P2, then P3. Each closes the cells it names in `02_COVERAGE.md`.
Files 01 to 03 freeze at approval; Phase 2b writes `04_PLAN.md` with the ledger.

## Owner approval

The owner decided this run's open questions in the conversation that launched it (2026-12-14):

> "add test mode/sim mode data for all the new features you added - e.g. in AbsorbTracker, add sim mode
> data for the new heal absorbs"

Under that instruction, as the run lead relayed it:

- **APPROVED:** every P1 row, and every P2 or P3 row that closes a gap on one of the five focus features
  (F1 to F5, `01_INVENTORY.md`) with test-mode data, a held state word, a scenario or step, a
  characterization case, a smoke row or a doc line.
- **DEFERRED** for the owner to choose later: rows about older features, and the carry-overs from
  `docs/test-sim/2026-12-09/`.
- The open-decision calls (the sample triggers, the scenario and state-word question, the smoke IDs) are
  Claude's, recorded under *Calls made* below.

| Row | Priority | Focus | Status |
|---|---|---|---|
| TS-1 | P2 | F3 | **APPROVED** |
| TS-2 | P3 | F5 | **APPROVED** |
| TS-3 | P3 | F2 | **APPROVED** |
| TS-4 | P3 | F1, F2, F3, F4 | **APPROVED** |
| TS-5 | P2 | F1, F3, F4 | **DEFERRED** (a new simulator, not one of the approved fix kinds; see the row) |
| CO-1 to CO-5 | carry-overs | older features | **DEFERRED** |

**No P1.** No marker is missing or layout-hidden: the folded bar keeps its strip in test mode, and a
folded bar draws no placeholder data anyway. Nothing sends, no sample id is unknown to either client
after the OR-3 audit, no sample field lacks a reader, and no step drives a vanished control (there is no
simulator). The baseline is green on both profiles.

## The rows

### TS-1 (P2, APPROVED): a sample's own trigger in the regrouped picker

- **Closes:** P2 on Retail and Forever, and P7's same-render-path shortfall (`02_COVERAGE.md`, F3).
- **Evidence:** the browse-only menu hands the sample to `fillAll` (`modules/OutfitMenu.lua:336`), but the
  Automation rows read `recOf(id)`, which is `NS.Outfits.Get(live(id)) or NO_RECORD`
  (`modules/OutfitMenu.lua:80`, `:214-217`, `:232-262`). A `preview:<n>` id never resolves (C28), so every
  sample's menu reads *Automation: None*, ticks *No trigger* and leaves *Turn trigger off* unticked,
  while Test Outfit 2 and 6 draw the lightning on their rows (`modules/Window_Rows.lua:283`). The OR-3
  regroup moved where a trigger sits in the picker, per client, and test mode cannot show one sitting
  there. The samples carry no trigger to show: `triggered` and `dimmed` are display flags only
  (`defaults/PreviewOutfits.lua:26`, `:32`).
- **Fix kind:** data, read on the live path. Test Outfit 2 carries `trigger = { id = "QUEST_TURNIN" }`
  and Test Outfit 6 `trigger = { id = "FISHING", disabled = true }`, replacing their `triggered` and
  `dimmed` flags. In test mode the outfit menu's record reader answers the sample's record for a
  `preview:<n>` id (the rows stay inert under `browseOnly`), and `outfitMarks` reads a sample's lightning
  through the live rule (`trigger.id` shown; dimmed by `trigger.disabled` or `auto.enabled` off), keeping
  the sample branch for `worn` and `em` only. One reader of the trigger state, as preview-mode's
  same-render-path SHOULD asks.
- **What the player sees:** Test Outfit 2's gear > *Automation: Quest Turn-in*, its radio ticked under
  *Questing* on Retail and under *Activities* on Forever (the per-client regroup, `defaults/Triggers.lua:305`).
  Test Outfit 6's gear > *Automation: Fishing* (a *Fishing...* button, a trigger with settings, under
  *Activities*), with *Turn trigger off* ticked and grayed. In passing, turning *Switch outfits
  automatically* off dims Test Outfit 2's lightning too, as it dims a real one.
- **Files:** `defaults/PreviewOutfits.lua` (the two records and the header's field list),
  `modules/OutfitMenu.lua` (the record reader and the header's *A SAMPLE'S MENU* paragraph),
  `modules/Window_Rows.lua` (`outfitMarks` and the *A SAMPLE ROW* header), `tests/test_preview_samples.lua`.
- **Characterization test:** `preview menu: a sample's Automation names its own trigger in the client's
  regrouped picker` (new, in `tests/test_preview_samples.lua`, both profiles). In test mode it opens
  `preview:2`'s menu and asserts the *Automation: Quest Turn-in* row, the *Quest Turn-in* radio ticked
  under *Questing* on Retail and under *Activities* on Forever (and no *Questing* category on Forever);
  then `preview:6`'s, asserting *Automation: Fishing* and *Turn trigger off* checked and disabled.
  `-- red under: the outfit menu's record reader answering NO_RECORD for a preview id (every sample reads Automation: None)`.
  A second case, `preview window: a sample's lightning follows the live rule, so auto off dims Test Outfit 2`,
  `-- red under: outfitMarks answering a sample's lightning from display flags`.
- **Test churn:** `tests/test_preview_samples.lua:117-133` (Test Outfit 6's dim now comes from its
  trigger; the "the dim is the sample's own field" comment and Test Outfit 2's full alpha hold while
  `auto.enabled` is on); `tests/test_preview.lua:466`'s comment ("2 triggered"); the RT1 smoke row's text
  is unchanged (it describes what is drawn, which does not change).
- **Smoke rows owed:** TSM-OR-6 (Retail) and TSM-OR-7 (WoW Forever), below.
- **Clients:** Retail and Forever.

### TS-2 (P3, APPROVED): test mode started on a folded bar, through the real path

- **Closes:** B4 on Retail and Forever, and B3's test-cannot-fail shortfall (`02_COVERAGE.md`, F5).
- **Evidence:** the one fold case under test mode (`tests/test_bar_fold.lua:132`) sets `ctl.preview` and
  a hand-built one-record `ctl.previewRows`, so it never runs `NS.Preview.Start` or the real seven
  samples. MIN-OR-6 folds after the start. Nothing pins a test session that starts on a bar the profile
  already holds folded (`bar.folded`, `modules/Bar_Chrome.lua`'s `Bar.Folded`), which is the state a
  player who folded the bar earlier meets on turning test mode on to place it.
- **Fix kind:** a characterization case and a smoke row. No data change: the fold is the profile's, and a
  test session that unfolded it would rewrite the player's choice.
- **Files:** `tests/test_bar_fold.lua` (beside `:132`; the file is 261 lines).
- **Characterization test:** `bar fold: test mode started on a folded bar shows the band and the strip,
  the seven samples come with the expand, and the end leaves it folded`. It folds the bar on live
  outfits, runs `NS.Preview.Start()`, and asserts the band height `Bar.HeaderHeight(true)`, the strip
  shown and no buttons; clicks the mark and asserts seven buttons whose outfits are `preview:1..7`;
  folds again and runs `NS.Preview.Stop()`, asserting `bar.folded` still true and no strip.
  `-- red under: a PREVIEW_CHANGED that unfolds the bar, or a folded layout that draws the sample buttons`.
  Additive: it is expected to pass before any code change, which is the intended pin (the code already
  behaves); the ledger says so.
- **Smoke row owed:** TSM-OR-8 (both clients).
- **Clients:** Retail and Forever.

### TS-3 (P3, APPROVED): the Forever window key from test mode's alone window

- **Closes:** K5 on Forever (`02_COVERAGE.md`, F2).
- **Evidence:** with the sheet closed, test mode shows the window alone in the screen center (D2's test
  clause, `modules/Dock.lua:723`). On Forever the window key's button is now a secure click on
  `CharacterMicroButton` while the sheet is closed, whose PostClick opens the window on it
  (`core/LauncherSetup.lua`, `buildWindowKey`). `tests/test_dock_forever.lua:277` presses it with test
  mode off; `tests/test_preview.lua:553` docks the alone window by opening the sheet directly. Nothing
  pins the press from the alone window, and no smoke row asks for it (OR2-1 to OR2-5 run with test mode
  off).
- **Fix kind:** a characterization case and a smoke row.
- **Files:** `tests/test_dock_forever.lua` (299 lines).
- **Characterization test:** `dock (Forever): in test mode the window key opens the sheet and docks the
  alone window on it, still the samples; a second press closes both and test mode stays on (OR#2)`.
  Forever-only (`T.skip` on Retail, like its neighbors). It starts test mode with the sheet closed,
  asserts the window alone, presses the key, and asserts the sheet shown, the window docked (not at
  `NS.Dock.AloneSpot`) and listing `preview:1..7`; presses again and asserts both hidden with
  `NS.Preview.IsActive()` still true. `-- red under: a PostClick that runs Dock.Toggle on the alone
  window (closing it) instead of opening it on the sheet the click opened`. Additive, as TS-2.
- **Smoke row owed:** TSM-OR-9 (WoW Forever).
- **Clients:** Forever.

### TS-4 (P3, APPROVED): say why test mode shows none of the batch's live-only features

- **Closes:** the *Kept current*, Coverage "or why not" shortfall for A1-A5, K1-K4, P3, P6 and R1
  (`02_COVERAGE.md`, *Event-driven features with no scenario step*, and the standards check).
- **Evidence:** `docs/scope.md:58-60` says only that no simulator ships and test mode equips nothing.
  Nothing tells a player (or the next release re-look) that the ammo slot's box, the dialog's ammo check,
  the missing-ammo line, the migration's line and the D10 ranks have no test-mode view, or why.
- **Fix kind:** a doc line.
- **Files:** `docs/scope.md` (the *No simulator* bullet gains one sentence naming what test mode does not
  show and why: it selects no outfit, opens no dialog, equips nothing and writes no saved data, so the
  ammo slot, the trigger migration and the rank matching are checked live, by the OR1, OR3-4 and D10
  smoke rows); `README.md:57` is left alone (it already says nothing is equipped).
- **Characterization test:** none (a doc line). `tests/test_packaging.lua` holds the docs' cross-links;
  nothing there changes.
- **Smoke row owed:** none.
- **Clients:** both.

### TS-5 (P2, DEFERRED): an in-game simulator for the event-driven features

- **Would close:** A4, P6 (no: a migration writes SavedVariables, which a simulator MUST NOT), R1 and
  the swaps of every trigger (`02_COVERAGE.md`, *Event-driven features with no scenario step*).
- **Why deferred, not approved:** the instruction approves data, a state word, a scenario or step, a
  case, a smoke row or a doc line. This addon has no simulator to add a scenario to (owner ruling H18,
  `docs/scope.md:58`), so the row is a new feature: a `LibKa0s-Sim-1.0` seam over `NS.Compat`, a
  descriptor and its refusals, the `/or sim` verb, the launcher's *Sim mode* entry and the
  Master-controls *Sim mode* checkbox (preview-mode, *The in-game simulator*; anti-patterns #112, #126).
  Its wear steps would also have to answer every equip, pickup and cursor read through the seam, or they
  would move the player's real items. That reverses a recorded owner ruling, so it waits on the owner's
  word. If taken, the first scenarios would be `rank` (D10: a rank-2 Prowl and Dire Bear Form aura through
  the seam) and `ammo` (F1: a wear that swaps arrows for bullets, the seam answering the inventory).
- **Clients:** both (the `rank` scenario on Forever only, with the client gate recorded).

## Smoke rows owed (with the approved rows)

A new section in `docs/smoke-tests.md`, *43. Test and sim mode re-look (2026-12-14)*, continuing the
TSM-OR IDs of section 32. Results blank.

| # | Do | See |
|---|---|---|
| TSM-OR-6 (TS-1, Retail) | `/or test`. Click Test Outfit 2's gear > *Automation*, open *Questing*; then Test Outfit 6's gear > *Automation* | Test Outfit 2's row reads *Automation: Quest Turn-in*, and *Quest Turn-in* is ticked under *Questing*. Test Outfit 6's reads *Automation: Fishing*; *Fishing...* sits under *Activities*; *Turn trigger off* is ticked. Every row is grayed with *Not available in test mode* |
| TSM-OR-7 (TS-1, WoW Forever) | The same on WoW Forever | The categories are General, Activities, PvP and your class; no *Questing*. *Quest Turn-in* is ticked under *Activities* for Test Outfit 2; Test Outfit 6 as on Retail |
| TSM-OR-8 (TS-2, both clients) | With test mode off, fold the outfit bar. `/or test`; expand the bar; fold it; end test mode | Test mode starts on the band with the amber strip under it and no buttons. Expanded, the seven sample outfits show. Folded again and test mode ended, the bar stays folded, with no strip |
| TSM-OR-9 (TS-3, WoW Forever) | The sheet closed, `/or test` (the window alone mid-screen). Press *Toggle outfit window*; press it again | The first press opens the character sheet with the outfit window docked on it, still listing the sample outfits under the strip. The second closes both. Test mode stays on (the bar keeps its strip). No Lua error |

## Docs owed (with the approved rows)

- `docs/scope.md` (TS-4).
- `docs/testing.md`'s suite rows for `test_preview_samples`, `test_bar_fold` and `test_dock_forever`, and
  the regenerated `docs/test-cases.md` and README badge, when the case count moves (testing).
- The header comments of every touched file (TS-1's three code files).
- `docs/ARCHITECTURE.md`'s Documentation map already registers `docs/test-sim/`.

## Trade-offs, and the call made

| Trade-off | Call | Why |
|---|---|---|
| One data set against many states | No state word | The two unpinned states (B4, K5) are reached by the player's own fold and key inside the one test mode; a word would hold nothing the default set cannot. TS-1's data adds two fields to existing samples, no new sample |
| Overflow without noise | Not in focus | The batch added no list; the overflow carry-over stays Deferred (CO-1) |
| Determinism | Unchanged | Literal records, stamped once |
| A scenario against a suite case | Cases (TS-2, TS-3) and a doc line (TS-4); a simulator Deferred (TS-5) | No simulator exists, and the live-only features act on real gear or saved data |
| Per-client scenarios and data | TS-1's trigger ids exist on both clients; `QUEST_TURNIN` chosen because its category differs per client | A sample that drew *Automation: None* on one client would be the gap again |
| Test churn | Listed under TS-1; TS-2 and TS-3 are additive | |
| An ammo sample (considered, not taken) | No row | No renderer a sample reaches draws ammo: the row, the bar button and the sample tip read nothing of it, and the box and the dialog are out of test mode's reach by design. A sample `ammo` field would be data no renderer reads, a fidelity break of its own (preview-mode, *Kept current*, Fidelity) |

## Calls made (the open decisions)

1. **Which rows now.** By the owner's instruction: TS-1 to TS-4 APPROVED; TS-5 and the carry-overs
   DEFERRED.
2. **The sample triggers.** Test Outfit 2: `QUEST_TURNIN`, a trigger with no settings (a radio, so the
   tick shows) that both clients keep and that the regroup files differently per client (Questing on
   Retail, Activities on Forever). Test Outfit 6: `FISHING`, matching its fishing icon (136245), with
   `disabled = true` for its *(Disabled)* look; it has settings, so it shows as *Fishing...* with the
   header and the *Turn trigger off* tick carrying the state.
3. **Scenario names and state words.** None now: no simulator and no state word. TS-5 names the
   scenarios it would add (`rank`, `ammo`) for the owner's later choice.
4. **Smoke IDs.** TSM-OR-6 to TSM-OR-9 in a new section 43, continuing section 32's TSM-OR numbering.

## Side findings, reported and left alone

| ID | Finding | Evidence | Severity |
|---|---|---|---|
| SF-1 | The bar's strip reads *Nothing is equipped or saved*, yet a fold made in test mode is saved to the profile (MIN-OR-6, by design) as a drag is (R3T3). The wording means outfits; a player folding the bar in test mode may read it as "this fold will not stick". Related to 2026-12-09's SF-3 (the two strips word the mode two ways) | `modules/Bar_Chrome.lua:285`; `docs/smoke-tests.md` MIN-OR-6, R3T3 | Nit |
| SF-2 | preview-mode's *A minimized window keeps a marker* describes the minimized window as hiding the strip and carrying the word or a badge in its title bar. The folded bar keeps the strip instead. That is still a marker on the display, and a folded bar draws no placeholder data, so it is compliant; the standard does not say which form a minimized HUD window should prefer | `02_COVERAGE.md`, the standards check | Nit (a possible wording question for the standard, not filed) |

## Upstream items

None for LibKa0s. The strip, the fold (`W.Fold`, `NS.MakeFold`) and the browse-only menu behave as their
API documents say. The kit's secret simulator is not involved: no focus path in test mode receives a
secret.

## Deferred carry-overs (older features; DEFERRED for the owner)

From `docs/test-sim/2026-12-09/04_PLAN.md`, *Left for later*, each with its reason there:

| ID | Was | Call there | Now |
|---|---|---|---|
| CO-1 | TS-4: the window's overflow and scroll bar | Deferred | DEFERRED (still needs a state word for more than 14 entries) |
| CO-2 | TS-5: the item sections in test mode | Deferred | DEFERRED (a disarmed item-row renderer the live path does not use) |
| CO-3 | TS-8: a long outfit name | Deferred | DEFERRED |
| CO-4 | TS-9: the empty bar and window | Declined | DEFERRED for the owner to revisit, call unchanged |
| CO-5 | TS-10: a real outfit tooltip in test mode (also the reason A3's *Missing:* line has no test-mode view) | Declined | DEFERRED for the owner to revisit, call unchanged |
