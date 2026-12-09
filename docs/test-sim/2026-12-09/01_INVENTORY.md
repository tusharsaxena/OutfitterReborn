# Test and sim mode re-look, 2026-12-09: inventory

`/dev-copilot:wow-test-sim-mode-data`, Phase 1, run on branch `feat/2026-12-09-addon-polish` at
`2ab083e`. Frozen once the fix list is approved. The standard was fetched from
`tusharsaxena/WowAddonStandards` master: **v2.128.0 (2026-12-08)**, `STANDARDS.md` plus `preview-mode`
and its neighbors, all followed from the Sections list. LibKa0s is vendored at **v1.129.0** (the
`CLAUDE.md` provenance line); its Sim document at that tag is
`docs/api/Sim/version-7.3.12.5-docs.md` (Sim minor 7, the vendored `libs/LibKa0s/Sim.lua`). This addon
ships no simulator, so only that document's *Sample characters* section applies.

Inputs read before the matrix:

- **Clients:** `retail+forever` (`scripts/roster_clients.py OutfitterReborn`). The matrix carries a
  Retail and a Forever column for test mode.
- **Documented deviations** (`docs/ARCHITECTURE.md`): the `standalone-windows` row D2 carries a test-mode
  clause (D10, E3): with the sheet closed the window stands alone in the screen center, can be dragged
  for the session, saves no position, and X or Escape hide it for the session without ending test mode.
  The *Not deviations* paragraph records "no simulator ships, a MAY (H18)".
- **Earlier answers:** no `docs/test-sim/` bundle exists. The newest `docs/automated-tests/<run>/ANALYSIS.md`
  with `## Preview and simulation data` is `20261105-004501`, and it reads "Not a release run, so this
  section is not required". There is no Deferred carry-over.
- **Audit:** `docs/audits/2026-12-08/` records no preview-mode deviation. Its evidence notes no
  `Sample*`/`Mock*` person outside `tests/` (`02_DEVIATIONS.md:123`).

## 1.1 What the addon draws

Taken from the code (`modules/`, `core/`, `settings/`), checked against `docs/scope.md`,
`docs/module-map.md` and `docs/settings-panel.md`.

### Surfaces

| ID | Surface | Positionable | Test mode draws it |
|---|---|---|---|
| S-BAR | The outfit bar, `OutfitterRebornBar`: a HUD drawn as a Ka0s window (title band with title, lock and close; category labels; pooled icon buttons) (`modules/Bar.lua`, `Bar_Layout.lua`, `Bar_Chrome.lua`, `Bar_Buttons.lua`) | Yes: saved position, Master lock | Yes |
| S-WIN | The outfit window, docked to the character sheet, alone in the screen center in test mode with the sheet closed (`modules/Window.lua`, `Window_ListModel.lua`, `Window_Rows.lua`, `Dock.lua`) | Docked (D2); draggable alone in test mode only | Yes |
| S-MENU | The outfit menu (a row's or button's gear and right click) (`modules/OutfitMenu.lua`) | No | Yes, browse-only for a sample (`OutfitMenu.lua:324-325`) |
| S-OTIP | The outfit tooltip on a row or a bar button (`modules/OutfitTooltip.lua`) | No | A one-line sample tip stands in (`Bar_Buttons.lua:167-169`, `Window_Rows.lua:224-229`) |
| S-SLOTS | The slot check boxes and *Slots: All None* on the sheet (`modules/SlotEnables.lua`) | No | No: hidden while test mode is on (`SlotEnables.lua:327`, `Window.lua:68`) |
| S-SHEETBTN | The sheet button (`modules/Dock.lua`, `modules/Sheet.lua`) | No | Live only |
| S-FLYOUT | The quick slots, the flyout drawer and, on Forever, the ammo picker (`modules/QuickSlots*.lua`) | No | Live only (Blizzard's flyout over real bags) |
| S-ITIP | The item tooltip's *Used by* and compare blocks (`modules/Tooltips*.lua`) | No | Live only (real items) |
| S-BROKER | The Outfits LibDataBroker data source and its menu (`modules/Broker.lua`) | No | Live only |
| S-DLG | The outfit, trigger, rebuild and progress dialogs, the popups (`modules/Dialog_*.lua`, `UIDialogs.lua`, `Popups.lua`) | No | No: *New outfit...* is disabled in test mode (`Window.lua:205`, `:306`) |
| S-CHAT | Chat lines: test mode's refusal and its combat end (`modules/Preview.lua:59`, `core/OutfitterReborn.lua:29-30`) | No | n/a (they are the mode's own lines) |
| S-DIAG | The diagnostics report's `testMode=` line (`modules/Diagnostics.lua:73`) | No | n/a |
| S-LAUNCH | The launcher tooltip and right-click menu (`core/LauncherSetup.lua:152-164`) | No | n/a (library-drawn) |

### Options that change rendering

The bar (Outfit Bar page and the Master rows): `bar.shown`, `bar.combatAlpha`, `bar.position`;
`bar.layout.mode` (grouped, collapsed), `bar.vertical`, `bar.layout.perLine` (0 to 20),
`bar.layout.growH` (auto, right, left), `bar.layout.growV` (auto, down, up), `bar.layout.padding`
(0 to 20), `bar.layout.spacing` (0 to 20); `bar.icons.size` (16 to 64), `bar.worn.style` (both, mark,
border, none), the Icons Border block (`bar.icons.border*`, `useClassColorBorder`); `bar.labels.show`
and the Labels Font block; the Frame Background and Border blocks (`bar.bgColor`, `bar.bgFromSkin`,
`bar.frame.border*`); Master `visibility` (always, inCombat, outOfCombat, never), `scale`, `alpha`,
`locked`; `outfits.defaultIcon`; the skin (`skin.*`).

The window (Outfit Window page): `window.sheetButton`, `window.slotBoxes`, `window.dockGap` (0 to 40),
`quickSlots.enabled`, `window.drawer`, `window.sections.unused`, `window.sections.warbound`,
`window.sections.boe`, `window.marks.em`, `window.marks.trigger`, `outfits.defaultIcon`; the skin.

General: `tooltip.usedBy`, `tooltip.compare` (live tooltips only); `auto.enabled` (dims the window's
automation mark, `Window_Rows.lua:283-287`).

### States, per surface

- **S-BAR.** Amount: empty (no outfit on the bar), one, typical, two categories, a wrapped line
  (`perLine`). Values: an outfit's own fileID icon, a glyph icon in a color (`NS.OutfitIcon`'s first
  rung, `modules/Outfits.lua:622-629`), a seeded spec outfit's spec icon, the default icon; a worn
  outfit under each `bar.worn.style`. Mode: locked and unlocked, dragged, dismissed for a test session,
  stood down, test mode on, every skin. Visibility: each `visibility` value, a pet battle, combat alpha.
  Client: the same bar on both; Forever's default skin is WoW Forever.
- **S-WIN.** Amount: empty (headers only), typical, more entries than the 14 rows (the scroll bar),
  item sections present. Row features: the worn box, the outfit icon (fileID, glyph, spec, default), the
  Equipment Manager mark full and dimmed, the automation lightning lit and dimmed (`auto.enabled` off
  or the trigger disabled), the name in the `disabled` (with *(Disabled)*), `missing`, `banked` and
  normal colors, a long name, a selected row. Mode: docked, alone, dragged alone, collapsed category,
  combat hide, stood down, every skin. Client: Forever's side-tab inset (`Win.SetLeftInset`); the
  Warbound section is Retail's.
- **S-MENU, S-OTIP:** a sample's grayed rows; a real outfit's tooltip with missing items (Forever: in
  quality colors with their level).
- **Combat and restriction:** test mode refuses in combat and ends on combat start
  (`modules/Preview.lua:40-42`, `:58-61`); the window hides for the length of combat (D2); the bar
  takes the combat alpha.

### Event-driven features

A trigger wears or removes an outfit; the stack puts back what was worn; an Equipment Manager set
change mirrors into an outfit; a wear from a key binding is announced; a bank deposit or withdrawal
moves items; the window hides on combat start and returns after; the bar hides in a pet battle; a
profile switch redraws the bar; test mode ends on combat start.

## 1.2 The inventory of test and sim data

Discovery ran both of the command's patterns over tracked files outside `libs/`, `tests/_kit/` and
`docs/`. Name hits: `defaults/PreviewOutfits.lua`, `modules/Preview.lua`, and test fixtures and mocks
under `tests/` and `tools/seeds/fixtures/`. Code hits are listed per group below. No `Mock*` data file
outside `tests/` exists.

### A. Test mode

- **The one handler:** `NS.Preview.Start`/`Stop`/`Toggle` (`modules/Preview.lua:55-93`). Its surfaces:
  - the `test` verb, `feature(...)`, so refused while disabled (`settings/Slash.lua:87`);
  - the Master-controls *Test mode* row, `testModePath = "state.testMode"`, get and set onto the handler
    (`settings/General.lua:34`, `:41`, `:70-72`);
  - the launcher's `isTestMode`/`toggleTestMode` (`core/LauncherSetup.lua:163-164`);
  - the skin picker's `enter`/`exit`/`isActive` (`core/SkinSetup.lua:293-297`);
  - the strip's right-click end (`core/WidgetsSetup.lua:279-283`).
- **What ends it:** its own switch; combat start through `PLAYER_STATE_CHANGED "combat"`, with one line
  (`Preview.lua:40-42`, `:78`); *Reset all* (the row's `default = false`); the stand-down, silently
  (`Preview.lua:97-101`). Re-locking does not. A start is refused in combat with one line and is silent
  while stood down (`Preview.lua:55-61`).
- **The store:** session-only `NS.State.testMode` (`core/State.lua:7-8`) and the module's `active`
  flag; the bar's `st.testDismissed`/`st.testPlace` and the dock's `Dock.testDismissed`/`testSpot`, all
  session-only.
- **The one data set:** `NS.PreviewOutfits` (`defaults/PreviewOutfits.lua:17-27`). There are five records
  in two category rows, deterministic (a literal table, no PRNG), stamped `placeholder = true` and
  `id = "preview:<n>"` on the first read (`:32-41`):

  | # | Category | Name | Icon | Display field |
  |---|---|---|---|---|
  | 1 | Complete | `L["Test Outfit 1"]` | 132276 | `worn = true` |
  | 2 | Complete | `L["Test Outfit 2"]` | 1376041 | `triggered = true` |
  | 3 | Complete | `L["Test Outfit 3"]` | none: `builtin = "SPEC_1"` (the spec icon) | — |
  | 4 | Accessory | `L["Test Outfit 4"]` | 132261 | `em = true` |
  | 5 | Accessory | `L["Test Outfit 5"]` | none: the default icon | `status = "missing"` |

- **The read paths that switch to it:** the bar's `Bar.Refresh` → `Bar.Render(NS.Preview.Source)`
  (`modules/Bar.lua:386-391`); the window's `LM.Build` → `sampleEntries` (`Window_ListModel.lua:105-123`);
  the menu's `NS.PreviewOutfits.Get` (`OutfitMenu.lua:324-325`). The samples never reach `NS.Outfits` or
  `NS.Stack` (`modules/Outfits.lua:610`; `Bar_Buttons.lua:130`, `:153`; `Window_Rows.lua:159`, `:181`).
- **State words:** none. `/or test` takes no argument.

### B. The unlock preview

None. Unlocking the bar (`locked`) only lets it drag; it draws the live outfits. The addon ships an
explicit test mode, so the preview-mode exception does not apply.

### C. The simulator

None. `docs/scope.md` "No simulator" (H18), `docs/ARCHITECTURE.md`'s *Not deviations* ("no simulator
ships, a MAY"), and `core/LauncherSetup.lua:152` ("No Sim row (H18)"). There is no `LibKa0s-Sim-1.0`
lease, no seam, no `/or sim` verb and no *Sim mode* row. Every sim column of the matrix is `n/a`.

### D. One-shot previews and showcases

- The skin picker's preview enters test mode (`core/SkinSetup.lua:274-297`). It is the same handler,
  so it is not a separate data set.
- There is no `debug hold` and no showcase screen.

### E. Sample people

None. The only names test mode draws are outfit names (`L["Test Outfit 1..5"]`, `locales/enUS_Window.lua:143-147`),
which are not people. `tests/test_packaging.lua:441-487` asserts that no `Sample…`/`Mock…` person literal
lives outside `tests/` (the *Sample characters* SHOULD). The suites that need people take them from
`LibStub("LibKa0s-Sim-1.0").Sample(...)` (`tests/test_triggers.lua:16`, `tests/test_trigger_dialog.lua:16`,
`tests/test_triggers_general.lua:24-25`).

### F. Suites

| Suite | What it asserts about test mode | Red if the data stopped reaching the renderer |
|---|---|---|
| `tests/test_preview.lua` (32 cases, `:98`-`:902`) | The surface; the five samples and their stamps; the bar's five buttons, their icons (spec icon included) and the strip text; the window's same samples, no item section, nothing armed; refusal and combat end with the exact lines; stand-down, Reset all, re-lock; one `PREVIEW_CHANGED` per edge; the panel repaint; the alone window, docking, X and Escape, the combat hide; the strip push; the degraded title; *New outfit* disabled; selection cleared; the bar's test dismissal | Yes: names and icons are read off the drawn buttons (`:135-158`) and rows |
| `tests/test_preview_place.lua` (8 cases) | The alone window's center, drag and drop; the test bar's place left of the window; Reset position in test mode | Yes (placement) |
| `tests/test_bar.lua:905` | Samples with the strip with the bar off; a sample does nothing | Yes |
| `tests/test_bar_look.lua:73` | Without the library no strip room, and the title says test mode | Yes |
| `tests/test_list_model.lua:134-139` | The model lists samples marked `placeholder` | Yes |
| `tests/test_outfit_menu.lua:605`-`:752` | A sample's browse-only menu | Yes |
| `tests/test_skinsetup.lua:354-434` | The picker enters, toggles and restores test mode; refused in combat | Handler-level |
| `tests/test_window_settings.lua:267-275` | The window's settings during test mode | Yes |
| `tests/test_reset.lua`, `tests/test_slash.lua`, `tests/test_launcher.lua:87` | Reset all ends it; the verb; no Sim row on the launcher | Handler-level |

No case asserts the bar's worn highlight on a sample, the window's dimmed lightning or the disabled
and banked colors on a sample, a glyph icon on a sample, or Test Outfit 3 on Forever's spec shape.

### G. Smoke rows

`docs/smoke-tests.md`: B2 (`:120`); RT1 to RT6 (§12.7, `:349-358`); R3T1 to R3T5 (§13.5, `:410-418`);
R3M5 (`:442`); WCF1 to WCF3 (§22, `:587-589`, WCF3 Forever); TP5 (`:605`); SD7 (`:637`); S1.5a to
S1.5f (§30.6, `:795-806`); K2 (`:67`, the launcher's *Test mode* entry). The sign-off table
(`:24-29`) records passes for S6, SD1 to SD12 and SEEDS-OR-1 to 3 only, so none of the test-mode rows
is signed off as a row. §30's tables carry an empty Result column.

### H. Docs

`docs/scope.md` (the Ka0s surfaces line, "No simulator"); `docs/slash-dispatch.md` (`test`);
`docs/settings-panel.md` (the Master row); `docs/window-chrome.md` (both strips);
`docs/ARCHITECTURE.md` (deviation D2's test clause); the headers of `modules/Preview.lua`,
`defaults/PreviewOutfits.lua`, `modules/Bar.lua`, `modules/Dock.lua` and `modules/Window_ListModel.lua`.

## 1.4 The client split

- **What exists on each client.** Test mode, both surfaces and the data set are the same on both clients.
  No sample is gated by client. The window's Warbound section is Retail-only, but test mode lists no
  item section on either client.
- **What differs.**
  - The Forever window's side-tab inset (`Win.SetLeftInset`), drawn in test mode once docked (WCF3).
  - Forever's default skin (WoW Forever).
  - **Test Outfit 3's icon.** On Retail `SPEC_1` carries the specialization's icon
    (`modules/Triggers.lua:163-178`). On Forever a class has one class-wide spec and
    `GetSpecializationInfo` answers a pseudo spec with **no icon** (`docs/forever-quirks.md:296-307`,
    the owner's probe of 2026-11-10). So `SPEC_1.icon` is false and Test Outfit 3 falls to the default
    icon, the same art as Test Outfit 5. The forever kit profile's mock answers a Retail-shaped spec
    with an icon (`tests/mock_world.lua:161-166`, `tests/wow_mock.lua:326-335`), so
    `tests/test_preview.lua:152-155` passes under `KA0S_KIT_CLIENT=forever` on a shape the real client
    never answers.
- **Currency.** The three sample icons are trigger-row icons the seed tool validates per client.
  132276 is FORM_BEAR's (`defaults/Triggers.lua:320`), 132261 RIDING's (`:190`) and 1376041 the PvP
  zone icon (`:355`). Each is present in both seed bundles' `ManifestInterfaceData`
  (`docs/seed-research/2026-11-15-retail/raw/`, `2026-11-15-forever/raw/`: Ability_Racial_BearForm,
  Ability_Mount_RidingHorse, Ability_Hunter_HatchetToss). The default icon 132724
  (`core/Constants.lua:75`) is not in the seed tool's icon list; smoke SM-IC-OR-1 reads it in game on
  both clients. The data names no item, spell, encounter, instance, currency, affix or season content.

## 1.5 Secret values and combat

- **S-BAR in combat.** The bar's render reads only its own frames' geometry, each through
  `Secrets.UnsecretNumber` (`modules/Bar.lua:96`), and outfit records from the store. No client
  value its render path receives is listed as secret in `client-quirks-§2`. The combat transition is
  the alpha (`tests/test_bar.lua:758`, plain, which is correct for a setting) and the pet-battle hide
  (`:819`).
- **S-OTIP and S-ITIP in combat.** Item links can arrive secret on Retail. `tests/test_secrets.lua:831`
  ("tooltip, compare, quick slots and /or iteminfo refuse a secret link quietly") drives these paths
  with the kit's `secret` simulator, and `:813` drives the live scan. Both are `K`.
- **S-WIN in combat:** hidden for the length of combat (D2). `tests/test_preview.lua:599`, `:628` and
  `tests/test_preview_place.lua:129` cover the combat edge in test mode. M: RT5, R3T4.
- **The combat transition:** test mode ends on combat start (`tests/test_preview.lua:231`, `:599`) and
  refuses in combat (`:213`, `:628`). There is no simulator, so no simulated combat edge exists.
- **The restriction model:** none applies to a preview surface. The trigger states' restrictions are
  driven by `tests/test_secrets_states.lua:91`.

## 1.7 The baseline

Run on `2ab083e`, output in the session scratchpad:

| Check | Result |
|---|---|
| `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | 0 warnings / 0 errors in 209 files |
| `~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` (Retail) | 1662 passed, 0 failed, 52 skipped, 1714 total |
| `KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` | 1660 passed, 0 failed, 54 skipped, 1714 total |
| `python3 -m pytest -q tools/seeds` | 17 passed |

The baseline is green, so Phase 2 does not wait on it.
