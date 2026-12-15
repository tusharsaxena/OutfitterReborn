# Test and sim mode re-look, 2026-12-14: inventory

`/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.30.0), Phase 1, run on branch
`feat/2026-12-14-test-sim` at `7f327e3`. Frozen once the fix list is approved.

**Focus area:** the features the 2026-12-13 issue batch added (Ka0sAddonsCommonTasks
`docs/2026-12-13-ISSUE_BATCH/`, merged 2026-12-14, `e6a7e54`):

| Focus | Item | Commits |
|---|---|---|
| F1. WoW Forever outfits hold the ammo slot, opt-in per outfit | OR-1 (#1), OR-REV | `22095be`, `035dd2e` |
| F2. The window key opens a closed sheet on WoW Forever | OR-2 (#2) | `d05cb6f` |
| F3. The trigger picker regrouped, every trigger audited per client, a removed trigger's chat line | OR-3 (#3), OR-3b | `2209d43`, `7f327e3` |
| F4. Every spell rank matches on WoW Forever | OR-D10 | `02bd9f7`, `4ad4af1` |
| F5. The outfit bar minimizes (folds to its band) | MIN-OR | `7a58b9d`, `5f28111` |

OR-4 (quick slots without click-to-open, `37cf2d6`) and the v1.132.0/v1.133.0 re-vendors are in the
same batch but outside the focus list. Quick slots are live-only (Blizzard's flyout over real bags), so
they have no test-mode surface; the re-vendor's real-name guard over test mode is pinned by
`tests/test_preview.lua:939`. OR-3b (`7f327e3`) is the migration fix on this branch; nothing here touches
it.

**The standard** is the sibling `../WowAddonStandards` checkout, clean and at `8980ee5`, equal to
`git ls-remote origin master`: **v2.132.0 (2026-12-14)**. `STANDARDS.md` was fetched from raw GitHub as
well and names the same version. Sections read by following its Sections list: `preview-mode` whole, and
the neighbors `options-ui`, `launcher`, `slash-commands`, `skinning`, `standalone-windows`,
`frame-layering`, `compat`, `clients`, `client-quirks`, `forever-quirks`, `events-frames-taint`,
`localization`, `savedvariables`, `library-stack`, `testing`, `automated-tests`, `documentation` and
`anti-patterns` where the inventory reaches them.

**LibKa0s** is vendored at **v1.133.0** (the `CLAUDE.md` provenance line). The vendored Sim major is minor 9
(`libs/LibKa0s/Sim.lua:117`); its document at that tag is `docs/api/Sim/version-9.3.13.7-docs.md`. This
addon ships no simulator (H18), so only that document's *Sample characters* applies, and no sample
person is drawn.

Inputs read before the matrix:

- **Clients:** `retail+forever` (`scripts/roster_clients.py OutfitterReborn`). Every source has a Retail
  and a Forever column.
- **Documented deviations** (`docs/ARCHITECTURE.md`): the `standalone-windows` row D2 carries the test-mode
  clause (D10, E3: alone in the screen center with the sheet closed, draggable for the session, nothing
  saved, X or Escape hiding it for the session). AF-WVR-OR: the window has no lock mark. The *Not
  deviations* paragraph records "no simulator ships, a MAY (H18)". None of them touches a focus feature
  beyond the alone window (F2).
- **Earlier answers.** The last deep re-look is `docs/test-sim/2026-12-09/` (TS-1, TS-2, TS-3, TS-6 and
  TS-7 landed; TS-4, TS-5 and TS-8 Deferred; TS-9 and TS-10 Declined, reasons in its `04_PLAN.md`). The
  newest release answer is `docs/automated-tests/20261210-233427/ANALYSIS.md`, *Refreshed*, citing that
  bundle. Both predate every focus feature. The carry-overs are in `03_FIX_LIST.md`.

## 1.1 What the addon draws (focus rows)

The whole-addon surface list is unchanged since `docs/test-sim/2026-12-09/01_INVENTORY.md` (S-BAR,
S-WIN, S-MENU, S-OTIP, S-SLOTS, S-SHEETBTN, S-FLYOUT, S-ITIP, S-BROKER, S-DLG, S-CHAT, S-DIAG,
S-LAUNCH), apart from what the batch added below. The rows that follow are the focus area's, with every
state category kept.

### F1. Ammo in outfits (WoW Forever only)

`NS.ItemData.STACK_SLOTS.AmmoSlot` is true on Forever only (`defaults/Items.lua`), so every row below is
`n/a` on Retail, which has no ammo slot.

| Row | Surface | States |
|---|---|---|
| A1 | The new-outfit dialog's *Include worn ammo* check (`modules/Dialog_Outfit.lua:241-245`, `OD.SetAmmo`) | Opens ticked for a hunter or a ranged weapon that fires ammo (`NS.Outfits.AmmoByDefault`, `modules/Outfits.lua`), unticked otherwise; enabled for *Current items* only (`OD.SetBuild`); the dialog one row (24 px) taller than on Retail; hidden in the rename form |
| A2 | The ammo slot's box on the sheet (`modules/SlotEnables.lua:65-72`, `SE.Update`) | On, off; hidden for an Equipment Manager outfit; with no ammo worn a tick records nothing and *All* leaves the slot out (OR-REV) |
| A3 | Missing ammo: the outfit tooltip's *Missing:* line, the row's missing color, `/or missing`, and the wear's "can't find" line | A type no bag carries |
| A4 | Wearing an outfit swaps the ammo (`NS.Moves.EquipStack`) | A wear out of combat; one asked for in combat (deferred to `PLAYER_REGEN_ENABLED`); an outfit without the slot leaves the worn ammo alone; spent ammo makes no temporary outfit (`modules/OutfitStack_Watch.lua`, OR-REV) |
| A5 | Birthday Suit and the Equipment Manager mirror | Neither touches the ammo slot |

### F2. The window key on WoW Forever

On Retail the key's button is the plain one it always was (`core/LauncherSetup.lua`, `SECURE_WINDOW_KEY`
false), so the Retail rows are the unchanged path.

| Row | Surface | States |
|---|---|---|
| K1 | *Toggle outfit window* with the sheet closed | The secure click on `CharacterMicroButton` opens the sheet, and the PostClick opens the window on it (`buildWindowKey`) |
| K2 | The key with the sheet open | Closes the window, then (second press) the sheet with it |
| K3 | Stood down | The action cleared; the plain refusal line |
| K4 | Combat | The attribute change waits in `NS.SecureQueue`; one stale press is accepted |
| K5 | **Test mode:** the window alone in the screen center with the sheet closed, then the key | The sheet opens and the alone window docks on it, still the samples, test mode still on (D2's test clause, F2's secure click) |

### F3. The trigger audit and the picker regroup

| Row | Surface | States |
|---|---|---|
| P1 | The outfit menu's *Automation* picker (`modules/OutfitMenu.lua:232-242`) | Categories per client in `C.CATEGORY_ORDER` (`defaults/Triggers.lua:46`) then SPEC: Retail General, Activities, PvP, Questing, the class, Specialization; Forever General, Activities, PvP, the class (Quest Turn-in under Activities, the one spec row under the class). No Entertainment |
| P2 | The same picker for an outfit **with a trigger** | The header *Automation: <name>*; the trigger's radio ticked in its category, or a *Name...* button for one with settings; *Turn trigger off* and *Disable outfit in combat* ticked from the trigger's flags, enabled only with a trigger |
| P3 | The new-outfit dialog's *Automation:* category and trigger pickers | The same per-client grouping |
| P4 | The renamed labels (Instance Type, Target, Boot Queue, Chosen Specializations, Spirit Regeneration, the two *When Worn* rows) in the picker and the trigger dialog's title | Per client |
| P5 | Client-only triggers | TALENT_TREE (Chosen Specializations) Retail's alone; SPIRIT_REGEN (Spirit Regeneration) Forever's alone; absent, never hidden |
| P6 | The migration's chat line (`modules/Outfits_Schema.lua:117-152`, `core/Database.lua` step 3) | One line per stored outfit whose trigger left this client, at the first login on the new schema; a renamed id followed silently; an outfit with no trigger or an unlisted one untouched (OR-3b) |
| P7 | The window row's lightning (`modules/Window_Rows.lua:281-287`) | Lit; dimmed by a disabled trigger or by *Switch outfits automatically* off (`auto.enabled`) |

### F4. Every spell rank on WoW Forever

| Row | Surface | States |
|---|---|---|
| R1 | Druid: Bear Form, Druid: Prowl, Rogue: Stealth triggers (`defaults/TriggerData.lua`, Forever-only rank keys) | Rank 1; a higher rank (Dire Bear 9634, Prowl 6783/9913, Stealth 1785-1787) wears the outfit; Retail unchanged |

F4 draws nothing new. It is an event-driven feature: a form or aura appears and the outfit goes on.

### F5. The outfit bar folds to its band

| Row | Surface | States |
|---|---|---|
| B1 | The stock minimize mark on the bar's band (`modules/Bar_Chrome.lua`, `spec.minimize`) | Lock, minimize, settings, close; the *Minimize window* / *Expand window* tips; full alpha under the pointer |
| B2 | Folded: the band alone at the expanded width (`modules/Bar_Layout.lua`, `spec.folded`) | Folded, expanded; `bar.folded` a profile row, kept over `/reload` and per profile |
| B3 | Folded in test mode | The band with the amber strip under it (`Bar.HeaderHeight(true)`) and no sample buttons; the fold written to the profile, kept after test mode |
| B4 | Test mode **started on an already-folded bar** | The band and the strip; expanding shows the seven samples; test mode's end leaves it folded on the live outfits |
| B5 | A bottom corner | The band stays put; a drag while folded saves the expanded bar's place |
| B6 | Combat | Folds and expands (the bar has no secure child) |
| B7 | The library absent | No mark, no fold, whatever the profile says |
| B8 | The outfit window | No minimize mark, docked or alone in test mode (ruling D2) |

### Event-driven features in the focus area

In the player's words: an outfit with arrows swaps them in when worn (A4); a wear asked for in combat
puts the ammo on when combat ends (A4); the last arrows shot away leave the outfit alone (A4); an outfit
whose trigger left the client loses it with one line at login (P6); Dire Bear Form, Prowl rank 2 and
Stealth rank 2 wear their outfits on Forever (R1); the window key opens a closed sheet (K1).

## 1.2 The inventory of test and sim data

Discovery by name (`git ls-files … | grep -iE '(preview|test_?mode|…|sim)'`) and by code
(`git grep -nE 'TestStrip|SetTestMode|…|showcase'`) outside `libs/`, `tests/_kit/` and `docs/` finds the
same set as on 2026-12-09: `defaults/PreviewOutfits.lua`, `modules/Preview.lua`, the strips built by
`NS.MakeTestStrip` (`core/WidgetsSetup.lua:297`) in `modules/Bar_Chrome.lua:285` and
`modules/Window.lua:141`, the skin picker's `PICKER_PREVIEW` (`core/SkinSetup.lua:293`), the showcase
captures (`media/screenshots/`), and the suites below. The batch added no data set, no state word and
no preview.

### A. Test mode

- **The switch and its one handler:** `NS.Preview.Start/Stop/Toggle` (`modules/Preview.lua:55-93`),
  reached from `/or test`, the Master-controls *Test mode* row (`settings/General.lua:34-41`,
  `state.testMode`), the launcher's entry (`core/LauncherSetup.lua:235`) and the skin picker's eye.
  Session-only (`NS.State.testMode`, `core/State.lua:8`). It ends on its own switch, on combat
  (`onPlayerState`, `modules/Preview.lua:40-42`), on *Reset all*, and silently on the stand-down; it is
  refused in combat with one line. Re-locking does not end it.
- **The data set:** `defaults/PreviewOutfits.lua:23-35`, seven literal samples in two rows, stamped
  `placeholder = true` and `id = "preview:<n>"` once (`:40-49`). Deterministic (no PRNG). Display fields:
  `worn` (Test Outfit 1), `triggered` (2 and 6), `builtin = "SPEC_1"` (3), `em` (4), `status = "missing"`
  (5), `dimmed` and `status = "disabled"` (6), a glyph with `iconColor` and `status = "banked"` (7).
  **No sample carries a `trigger` table, items, ammo or a fold state.**
- **The read paths:** the bar's `Preview.Source` (`modules/Preview.lua:26`, `modules/Bar.lua`), the
  window's list model (`modules/Window_ListModel.lua`), and the browse-only outfit menu
  (`modules/OutfitMenu.lua:322-337`, `NS.PreviewOutfits.Get`). The menu passes the sample to `fillAll`,
  but its trigger rows read `recOf(id)`, which is `NS.Outfits.Get(live(id)) or NO_RECORD`
  (`modules/OutfitMenu.lua:79-80`, `:214-217`): **every sample's picker reads *Automation: None***, Test
  Outfit 2 and 6 included, though their rows draw the lightning (`modules/Window_Rows.lua:283`, the
  sample branch of `outfitMarks`).
- **State words:** none. `/or test` takes no argument.
- **Focus-feature reach.** Test mode draws the bar, so the fold (B1-B4) is reachable in it. The sample
  menu draws the live picker (P1, P4, P5). New outfit is disabled (`modules/Window.lua:306`), so the
  dialog (A1, P3) is out of reach. No slot box shows (`modules/SlotEnables.lua:334`), so A2 is out of
  reach. Nothing is equipped, so A4 and R1 are out of reach. The alone window reaches K5 on Forever.

### B. The unlock preview

Not the preview here. Unlocking the bar only lets it drag; test mode is the explicit mode
(preview-mode's *Exception* is not taken).

### C. The simulator

None (H18, `docs/scope.md:58-60`; `docs/ARCHITECTURE.md`'s *Not deviations*). `LibKa0s-Sim-1.0` is
loaded only by three suites (`tests/test_trigger_dialog.lua`, `tests/test_triggers.lua`,
`tests/test_triggers_general.lua`) as a headless helper, never by shipped code.

### D. One-shot previews and showcases

- The skin picker's preview (`core/SkinSetup.lua:293-316`) enters test mode through the one handler; it
  draws the same samples.
- The showcase deck (`media/screenshots/showcase.json`) is captures, not code. No `debug hold`.

### E. Sample people

None. The samples are outfits named `L["Test Outfit N"]`; no `Sample…`/`Mock…` literal outside `tests/`,
pinned by `tests/test_packaging.lua` ("no named sample person is typed outside tests/"). The
real-name guard (`tests/_kit/real_name.lua`, RV-OR) runs over test mode in `tests/test_preview.lua:939`.

### F. Suites (focus area)

| Suite | Cases that reach a focus feature | Under test mode? | Would it go red if the data stopped reaching the renderer? |
|---|---|---|---|
| `tests/test_ammo_outfits.lua` | 20 cases (A1-A5), Forever profile, one Retail case | No | n/a: live path only |
| `tests/test_slot_enables.lua` | The ammo box (A2) | No | n/a |
| `tests/test_preview.lua:772` | "entering test mode clears the selection, and no slot box or Slots button acts" (all boxes, so the ammo box on the Forever profile) | Yes | Yes, for the frame's hide |
| `tests/test_dock_forever.lua:252`, `:277` | The key's secure action and the open/close (K1-K3) | No | n/a |
| `tests/test_keybinds.lua:119`, `:160` | The secure button's shape and the refusal | No | n/a |
| `tests/test_outfit_menu.lua:599`, `:632`, `:659` | The sample's browse-only menu: every data row disabled, the submenus cascade, nothing reaches a seam | Yes | It asserts the *Automation* submenu cascades, but not its categories or any trigger's tick, so the picker's grouping and a sample's trigger are unpinned in test mode |
| `tests/test_outfit_menu.lua:674` | Category labels (no ENTERTAIN) | No | n/a |
| `tests/test_triggers.lua`, `test_triggers_parity.lua`, `test_triggers_class.lua`, `test_triggers_general.lua`, `test_triggers_quest.lua`, `test_triggers_trade.lua` | The per-client catalog, categories and absent rows (P1, P4, P5); the D10 ranks (R1, `test_triggers_class.lua`) | No | n/a |
| `tests/test_database.lua` | The step 2 -> 3 migration and its line (P6), OR-3b's skip | No | n/a |
| `tests/test_bar_fold.lua` | Eleven fold cases (B1-B8); `:132` "in test mode the bar folds to its band and the strip under it" | `:132` only, with a **hand-built preview** (`ctl.preview = true`, one record in `ctl.previewRows`), not `NS.Preview` and not the real samples | `:132` would not see a change in the real sample set or in `NS.Preview.Start` |
| `tests/test_preview_samples.lua:117` | Test Outfit 6's dimmed lightning (P7), through the sample's `dimmed` field | Yes | Yes |

### G. Smoke rows (focus area)

| Rows | Client | Signed off |
|---|---|---|
| OR1-1 to OR1-7 (§38, ammo) | Forever | No (blank) |
| OR2-1 to OR2-5 (§37, the window key) | Forever; OR2-5 both | No |
| OR3-1 to OR3-45 (§39, the audit and the picker) | per row | No |
| D10-1 to D10-4 (§40, ranks) | Forever; D10-4 Retail | No |
| MIN-OR-1 to MIN-OR-7 (§42, the fold); MIN-OR-6 is the one under test mode, MIN-OR-7 the alone window | both | No |
| R3T5 (test mode's sample menu cascades, §13) | both | Owner smoke round 3, older |
| RT1 (the seven samples) | both | pass (owner-marked 2026-12-10) |

No focus row checks a sample's trigger in the picker, test mode on a bar already folded, or the window
key from test mode's alone window.

### H. Docs

`README.md:57` (test mode's usage line), `docs/scope.md:36-39` (Ka0s surfaces) and `:58-60` (*No
simulator*), `docs/slash-dispatch.md:90-93`, `docs/debug.md:44`, `docs/testing.md:195-207` (suite
rows). None says what test mode does not show of the focus features, or why no scenario can.

## 1.4 The client split

- **F1** exists on Forever only. Every test-mode cell is `n/a` on Retail. On Forever, test mode reaches
  none of A1-A5 by design (no selection, New outfit off, nothing equipped); see `02_COVERAGE.md`.
- **F2** is Forever's secure button; Retail keeps the plain one (OR2-5). K5 is Forever only.
- **F3** differs per client by design (P1, P5). The sample menu draws the running client's live
  catalog, so a Retail and a Forever column each read their own grouping. A sample trigger chosen for
  TS-1 must exist on both clients, and should sit where the regroup differs: `QUEST_TURNIN` is under
  Questing on Retail and Activities on Forever (`defaults/Triggers.lua:305`).
- **F4** is Forever's alone; Retail is unchanged (D10-4).
- **F5** is the same on both clients.
- **Currency.** The sample icons are still trigger icons on both clients after the OR-3 audit, so the
  seed contract (`docs/validate-seeds.md:40`, `ManifestInterfaceData`) still covers them: 132276
  (`DRUID_BEAR`), 1376041 (`C.ZONE_ICONS.PVP_BATTLEGROUND`, a row both clients keep,
  `defaults/Zones.lua:32`), 132261 (`RIDING`), 136245 (`FISHING`), and the default 132724. The trigger
  ids TS-1 proposes (`QUEST_TURNIN`, `FISHING`) are on both clients (`defaults/Triggers.lua:223`,
  `:305`). The glyph is `ph:t-shirt` from the vendored set. No sample names an item, spell or currency
  id that reaches a client read.

## 1.5 Secret values and combat

- Test mode ends at `PLAYER_REGEN_DISABLED` and is refused in combat (`modules/Preview.lua:40-42`, `:58-61`;
  `tests/test_preview.lua:226`, `:244`), so no combat state of a focus feature can be shown in it. There
  is no simulator to refuse.
- **A4 in combat** (a wear deferred to regen): `tests/test_ammo_outfits.lua:137`, plain values; the path
  reads no secret (item ids and slot ids are plain on both clients). M: OR1-3.
- **K4 in combat**: `tests/test_dock_forever.lua:252` (the attribute change queued in lockdown). M: OR2-4.
- **B6**: `tests/test_bar_fold.lua:208`. M: MIN-OR-5.
- **R1 on Forever:** aura reads there are plain (forever-quirks); Retail's form triggers, unchanged by
  D10, already run their secret cases in `tests/test_secrets_states.lua`.
- **P2/P7:** no secret reaches the picker or the row's lightning.

No focus feature has a combat path fed only plain numbers where a secret can arrive.

## 1.7 The baseline

Run once at `7f327e3`, output in the session scratchpad:

| Gate | Result |
|---|---|
| `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | 0 warnings / 0 errors in 212 files |
| `ka0s-bounded lua tests/run.lua` (Retail profile) | 1699 passed, 0 failed, 77 skipped, 1776 total |
| `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` | 1720 passed, 0 failed, 56 skipped, 1776 total |

The baseline is green, so Phase 2 can show what it changes.
