# Test and sim mode re-look, 2026-12-14: coverage and the standards check

Rows are `01_INVENTORY.md`'s focus rows. Columns: **T** (test mode's default sample set; there is no
state word), **P** (the skin picker's preview, which is test mode through the one handler, so it adds
nothing T lacks and is folded into T), **K** (headless cases), **M** (smoke rows). There is no unlock
preview (U) and no simulator (S), so neither has a column. Each source has a Retail and a Forever cell
where the client can differ.

Marks as the command defines them: `T`, `S:<scenario>#<step>`, `K:<file>:<case line>`, `M:<ID>`, `—` (a
gap), `n/a` (with the reason in the note).

## F1. Ammo in outfits

| Row | T Retail | T Forever | K | M | Note |
|---|---|---|---|---|---|
| A1 the dialog's *Include worn ammo* check | n/a (no ammo slot) | n/a (a) | K:test_ammo_outfits:208, :224 | M:OR1-1, OR1-4 | |
| A2 the ammo slot's box | n/a | n/a (b) | K:test_ammo_outfits:296, :315; K:test_preview:772 (hidden in test mode) | M:OR1-1, OR1-4, OR1-6, OR1-7 | |
| A3 missing ammo (tooltip line, row color, `/or missing`) | n/a | T for the row's missing color (Test Outfit 5); the *Missing:* line n/a (c) | K:test_ammo_outfits:276 | M:OR1-5 | |
| A4 a wear swaps the ammo; combat; spent ammo | n/a | n/a (d) | K:test_ammo_outfits:115, :129, :137, :331 | M:OR1-2, OR1-3, OR1-7 | Event-driven, no scenario |
| A5 Birthday Suit and the EM mirror leave the slot | n/a | n/a (d) | K:test_ammo_outfits:239, :296 | M:OR1-6 | |

(a) *New outfit...* is disabled in test mode (`modules/Window.lua:306`), and a dialog is not a display
that draws placeholder data. (b) No sample is ever selected and every slot box hides while test mode is
on (`modules/SlotEnables.lua:334`, D2's test clause); a sample has no items for a box to state.
(c) A sample's tooltip is the one-line sample tip (`modules/Window_Rows.lua:225-228`); the real outfit
tooltip reads items from the store, carried over from 2026-12-09 TS-10 (Declined). (d) Test mode equips
nothing (`modules/Preview.lua:11`), by design and by preview-mode's same-render-path rule.

## F2. The window key

| Row | T Retail | T Forever | K | M | Note |
|---|---|---|---|---|---|
| K1 closed sheet: the key opens the sheet and the window | n/a (plain key, unchanged) | n/a (live) | K:test_dock_forever:277 | M:OR2-1 | |
| K2 open sheet: close, then the sheet with it | n/a | n/a (live) | K:test_dock_forever:277 | M:OR2-2 | |
| K3 stood down | n/a | n/a | K:test_dock_forever:277, K:test_keybinds:160 | M:OR2-3 | |
| K4 combat | n/a | n/a (test mode ends in combat) | K:test_dock_forever:252 | M:OR2-4 | |
| **K5 test mode's alone window, then the key** | n/a | **T reachable, unpinned** | **—** | **—** | The alone window (D2's test clause) is the state test mode is built to show; the key is the Forever player's usual way to the sheet from it. Nothing pins that the sheet opens, the window docks with the samples and test mode stays on |

## F3. The trigger audit and the picker

| Row | T Retail | T Forever | K | M | Note |
|---|---|---|---|---|---|
| P1 the picker's categories per client | T (any sample's browse-only menu draws the live picker) | T | K:test_triggers:68, :220, :664 (categories per client), K:test_outfit_menu:674 (labels); **not under test mode** | M:OR3-1, OR3-2, OR3-3 (live); M:R3T5 (test mode cascade) | `tests/test_outfit_menu.lua:599` asserts the *Automation* submenu cascades in test mode, not what it holds |
| **P2 an outfit's own trigger in the picker** (header, tick, *Turn trigger off*) | **—** | **—** | K:test_outfit_menu (live outfits only) | M:OR3-1 (live) | Every sample reads *Automation: None* (`modules/OutfitMenu.lua:80`, `:214-217`), Test Outfit 2 and 6 included, whose rows draw the lightning. In test mode no sample can show where a trigger now sits, which is the point of the regroup |
| P3 the dialog's Automation pickers | n/a (a) | n/a (a) | K:test_dialogs:157 | M:OR3-1 | |
| P4 the renamed labels | T (picker) | T (picker) | K:test_triggers_general, test_locale | M:OR3-5, OR3-8, OR3-10 | The trigger dialog's title is n/a in test mode (*Trigger settings...* is inert) |
| P5 client-only triggers | T (no *Spirit Regeneration*) | T (no *Chosen Specializations*) | K:test_triggers_parity | M:OR3-2 | |
| P6 the migration's chat line | n/a (e) | n/a (e) | K:test_database:134, :164, :186 (step 3 and OR-3b) | M:OR3-4 | Event-driven (a load step), no scenario |
| P7 the lightning: lit, dimmed by a disabled trigger | T (Test Outfit 2, 6) | T | K:test_preview_samples:117 | M:TSM-OR-2 | Through the samples' own `triggered`/`dimmed` fields, not the live rule. The live rule's other dim, *Switch outfits automatically* off, is not drawn (an older feature; TS-1 reaches it in passing) |

(e) The migration runs once per stored character at the schema step and writes SavedVariables; test
mode has no stored outfit to migrate and writes nothing. A simulator could not play it either: it MUST
NOT write SavedVariables (preview-mode, *The in-game simulator*).

## F4. Spell ranks on WoW Forever

| Row | T Retail | T Forever | K | M | Note |
|---|---|---|---|---|---|
| R1 a higher rank wears the outfit | n/a (unchanged) | n/a (d) | K:test_triggers_class:234 (the D10 case) | M:D10-1, D10-2, D10-3, D10-4 | Event-driven, no scenario |

## F5. The fold

| Row | T Retail | T Forever | K | M | Note |
|---|---|---|---|---|---|
| B1 the mark and its tips | T | T | K:test_bar_fold:94, :218 | M:MIN-OR-1 | |
| B2 folded, expanded, kept per profile | T | T | K:test_bar_fold:82, :105, :147, :168 | M:MIN-OR-2, MIN-OR-4 | |
| B3 folded in test mode: the band and the strip | T | T | K:test_bar_fold:132 (a hand-built one-record preview, not `NS.Preview`) | M:MIN-OR-6 | |
| **B4 test mode started on a folded bar** | **T reachable, unpinned** | **T reachable, unpinned** | **—** | **—** | MIN-OR-6 folds after the start. A player who folded the bar earlier and turns test mode on to place it sees a band and a strip and no samples until expanding; nothing pins that the samples come on expand from the real set, or that the end leaves the fold |
| B5 a bottom corner; a drag while folded | T | T | K:test_bar_fold:181 | M:MIN-OR-3 | |
| B6 combat | n/a (test mode ends) | n/a | K:test_bar_fold:208 | M:MIN-OR-5 | |
| B7 the library absent | n/a | n/a | K:test_bar_fold:231 | — | A degraded load is not an in-game check |
| B8 the window has no mark | T (alone window) | T | K:test_titlebar:180, :209 | M:MIN-OR-7 | |

## Totals (focus rows only)

| | Retail | Forever |
|---|---|---|
| Rows | 26 | 26 |
| `T`: drawn by test mode | 9 (P1, P4, P5, P7, B1, B2, B3, B5, B8) | 10 (as Retail, plus A3's missing color) |
| `T` reachable but unpinned (no case, no smoke row) | 1 (B4) | 2 (B4, K5) |
| `—`: a gap, drawn wrong or not at all | 1 (P2) | 1 (P2) |
| `n/a` for test mode (covered by `K` and `M` only, with the reason above) | 15 | 13 |
| `S` | 0 (no simulator) | 0 |

The `n/a` rows are the honest majority: F1, F4 and most of F2 act on real gear, a real sheet or a
SavedVariables migration, which test mode is built never to touch, and the addon ships no simulator.

## Event-driven features with no scenario step

There is no simulator (H18), so none has a step. Why not, per feature:

| Feature | The step it would be | Why not |
|---|---|---|
| A4 an outfit with arrows swaps them in; a combat wear deferred; spent ammo | A wear through the engine with the seam answering the inventory | A sim's wear would move the player's real items (preview-mode: a simulation acts on no real player and sends nothing). The seam would have to answer every equip, pickup and cursor read. Covered by K and OR1-2/3/7 |
| P6 a removed trigger's line at login | The step 3 migration | A SavedVariables write, which a simulator MUST NOT make. Covered by K and OR3-4 |
| R1 Dire Bear, Prowl rank 2, Stealth rank 2 wear their outfits | An aura or form event with the seam answering the aura | Possible in a simulator, but none exists; building one reverses H18 (TS-5, Deferred). Covered by K and D10-1..4 |
| K1 the key opens a closed sheet | A secure click | A secure action cannot be simulated in game. Covered by K and OR2-1 |

## The standards check (standard v2.132.0)

Cited by heading; nothing restated.

| Rule | Where | Verdict |
|---|---|---|
| preview-mode, test mode's lifetime (session-only, combat end and refusal, not ended by re-locking) | `modules/Preview.lua:14-18`, `:55-93`; `tests/test_preview.lua:226-334` | Compliant, unchanged by the batch |
| preview-mode, the Master-controls row, the launcher entry and the skin picker onto one handler | `settings/General.lua:34-41`, `core/LauncherSetup.lua:235`, `core/SkinSetup.lua:293-316` | Compliant, unchanged |
| preview-mode, *A test mode MUST say so on the display*, and *Where the strip sits*: **a minimized window keeps a marker** | The folded bar keeps the amber strip under its band in test mode (`modules/Bar_Layout.lua`, `Bar.HeaderHeight(true)`; `tests/test_bar_fold:132`; MIN-OR-6) | Compliant. Folded, the bar draws no placeholder data, so the bullet owes no marker; it keeps the strip (rather than a title word), which is still on the display and readable without hovering, and the one-marker rule holds (no title word beside it). Noted, not a finding |
| preview-mode, *One marker per mode on screen* | Both strips, no header word while they show | Compliant |
| preview-mode, *Placement outranks a visibility rule out of combat* | `modules/Bar.lua:190-210` (G-12) | Compliant, unchanged |
| preview-mode, *MUST NOT hand an invented game-content id to the client* | Sample icons are real trigger icons on both clients (inventory 1.4); a sample's click and hover resolve no id (`modules/Bar_Buttons.lua:132`, `:169`; `modules/Window_Rows.lua:225`) | Compliant. TS-1's trigger ids are catalog ids the client never resolves (they name rows of the addon's own catalog, not game content) |
| preview-mode, *SHOULD feed the preview through the same render path as live data* | The window row's lightning reads the samples' `triggered`/`dimmed` display fields, not the live rule (`modules/Window_Rows.lua:283`); the menu reads no sample trigger at all (`modules/OutfitMenu.lua:80`) | **Short of the SHOULD** for the trigger marks and the picker: two readers of one trigger state, one of them blind to samples. TS-1 |
| preview-mode, *Kept current at every release*, **Coverage**: every element the release adds that the preview draws appears in the placeholder data | The picker regroup is drawn (P1) but no sample has a trigger to place in it (P2); the fold is drawn (B1-B3) | **P2 short**: TS-1. B4 and K5 are reachable and unpinned: TS-2, TS-3 |
| preview-mode, *Kept current*, Coverage: every event-driven feature a scenario could exercise is in a step, **or the scenario list says why it is not** | No simulator; `docs/scope.md:58-60` says so generally, but nothing records why the batch's event-driven features (A4, P6, R1, K1) have no test-mode or scenario view | **Doc short**: TS-4. The release answer (`ANALYSIS.md`) is bump-version's to write |
| preview-mode, *Kept current*, **Currency** | Inventory 1.4: every sample id still exists on both clients after the OR-3 audit | Compliant |
| preview-mode, *Kept current*, **Fidelity**: no field the display stopped reading | `triggered`, `dimmed`, `worn`, `em`, `status`, `iconColor` are all read; no field is dead. The OR-3 audit removed no locale key a sample uses | Compliant |
| preview-mode, *The in-game simulator* (MAY) | None ships (H18) | Not applicable. TS-5 records the option |
| preview-mode, *Sample characters* rules 1-6 | No sample person; `tests/test_packaging.lua` pins it | Compliant |
| standalone-windows, *The minimize mark* | The bar carries it; the window (D2) does not, as ruled | Compliant (MIN-OR's own audit note in `docs/ARCHITECTURE.md`) |
| slash-commands (the `test` verb; no state word) | `/or test` takes none | Compliant. No state word is proposed: the two unpinned states (B4, K5) are reached by the player's own fold and key, not held by a word |
| events-frames-taint-§11 (sends under test mode) | Test mode sends nothing; the window key's secure click is a hardware press, not a send | Compliant |
| localization (new labels through `L`, names never) | TS-1 adds no label: the trigger names are the catalog's own `L` strings | Compliant |
| savedvariables (session-only stores) | `NS.State.testMode`; a fold or a drag made in test mode writes `bar.folded` / `bar.position`, as MIN-OR-6 and R3T3 rule (placement is the player's own) | Compliant. See side finding SF-1 on the strip's wording |
| testing (a case that cannot fail) | `tests/test_bar_fold.lua:132` builds its own one-record preview, so it would stay green if `NS.Preview` or the real sample set stopped reaching the folded bar | **P3**: TS-2 adds the real-path case beside it |
| documentation (the Documentation map registers `docs/test-sim/`) | `docs/ARCHITECTURE.md`'s map registered the store on 2026-12-09 | Compliant |
