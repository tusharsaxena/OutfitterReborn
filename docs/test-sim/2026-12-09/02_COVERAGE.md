# Test and sim mode re-look, 2026-12-09: coverage and the standards check

The rows come from `01_INVENTORY.md` section 1.1. The **Retail** and **Forever** columns say how a player
can see the row before meeting it live, one mark per client:

- `T` means test mode draws it.
- `P` means the skin picker's preview draws it, through test mode.
- `K` means only a headless case reaches it: the player cannot see it first.
- `—` means nothing covers it. That is a gap.
- `n/a` means the row cannot apply, with the reason in the note.

There is no unlock preview (`U`) and no simulator (`S`), so neither has a column; both are `n/a`
addon-wide (`01_INVENTORY.md` B and C). **Suites** names the covering cases and **Smoke** the in-game
rows (`M:`). A row whose player column reads `K` or `—` while a cheap `T` exists is a fix-list
candidate.

## The outfit bar (S-BAR)

| # | Row | Retail | Forever | Suites | Smoke | Note |
|---|---|---|---|---|---|---|
| B1 | Amber test strip under the title band | T | T | `test_preview.lua:135` | M:B2, WCF2 | Docked by the library, `dock = "title"` (`Bar_Chrome.lua:236-243`) |
| B2 | No library: no strip room; the title reads *Outfits (test mode)* | K | K | `test_bar_look.lua:73` | — | The library is vendored, so a player meets this only on a broken install |
| B3 | Typical: five outfits in two categories | T | T | `test_preview.lua:135` | M:RT1 | |
| B4 | Empty: no outfit on the bar | — | — | — | — | A first-run bar with nothing on it |
| B5 | Grouping: Grouped, Collapsed | T | T | `test_bar_look.lua:374`, `:416` | — | Two categories, so both modes draw differently |
| B6 | Category labels on and off; the Labels font block | T | T | `test_bar.lua:408`, `test_bar_look.lua:19` | — | |
| B7 | Vertical, per-line wrap, grow H and V, padding, spacing, icon size (min and max) | T | T | `test_bar.lua:98`-`:240` | — | Five samples wrap at `perLine` 1 to 4 |
| B8 | The Icons Border block: skin edge, own edge, off | T | T | `test_bar.lua:555`, `test_bar_look.lua:149`, `:179` | — | `paintEdge` runs for a sample (`Bar_Buttons.lua:313`) |
| B9 | The Frame Background and Border blocks | T | T | `test_bar.lua:306`, `test_bar_look.lua:254`-`:328` | — | |
| B10 | **Worn highlight under each `bar.worn.style`** (both, mark, border, none) | K | K | `test_bar.lua:580` | — | `Bar.SetButton` paints worn as `not rec.placeholder and …` (`Bar_Buttons.lua:314`), so Test Outfit 1's `worn = true` never draws on the bar; the data file says "the bar ignores them" (`PreviewOutfits.lua:9-10`). The row moved to Icons in today's settings rework, where a player is now most likely to try it in test mode |
| B11 | A fileID icon | T | T | `test_preview.lua:135` | M:RT1 | Samples 1, 2 and 4 |
| B12 | A seeded spec outfit's spec icon | T | n/a | `test_preview.lua:135`, `test_outfit_icons.lua:103` | M:RT1 | On Forever, `SPEC_1` has no icon (`docs/forever-quirks.md:296-307`), so sample 3 draws the default exactly as a real spec outfit does. The Forever kit's mock answers a Retail-shaped spec icon, so the suite pins a shape Forever never answers (`01_INVENTORY.md` 1.4) |
| B13 | The default icon and `outfits.defaultIcon` | T | T | `test_preview.lua:135`, `test_outfit_icons.lua:75` | M:SM-IC-OR-2 | Sample 5; `NS.DefaultOutfitIcon` reads the setting |
| B14 | **A glyph icon in its color** | K | K | `test_outfit_icons.lua`, `test_glyphs.lua` | — | No sample carries a glyph; the bar crops every icon (`Bar_Buttons.lua:281`), so a glyph's bar look is unseen before a player picks one |
| B15 | The sample tooltip on hover | T | T | `test_bar.lua:905` | M:TP5, SD7 | |
| B16 | A real outfit's tooltip (items, missing items; Forever's quality colors) | K | K | `test_bar.lua:727`, `test_tooltips.lua` | — | Not positionable; its placement is M:TP5 |
| B17 | Locked and unlocked; dragged in test mode | T | T | `test_preview.lua:304`, `test_preview_place.lua:174` | M:R3T3 | |
| B18 | Dismissed for a test session (X, `bar hide`/`toggle`, the key) | T | T | `test_preview.lua:827`-`:902` | M:RT6 | |
| B19 | The test place left of the alone window | T | T | `test_preview_place.lua:152` | M:R3T1 | |
| B20 | Master `visibility` In combat or Never | — | — | — | — | `Bar.ShouldShow` applies the visibility rule before test mode (`modules/Bar.lua:181-185`), so under either value test mode cannot show the bar, and test mode cannot run in combat. Side finding SF-1 and a standard gap, not a data fix |
| B21 | Combat alpha | n/a | n/a | `test_bar.lua:758` | — | Test mode ends at combat start (preview-mode) |
| B22 | Hidden in a pet battle | K | K | `test_bar.lua:819` | — | |
| B23 | Stood down | K | K | `test_preview.lua:264`, `test_bar.lua:881` | — | |
| B24 | Every skin | T, P | T, P | `test_skinsetup.lua:354`-`:434` | M:S1.5a, WCF2 | |

## The outfit window (S-WIN)

| # | Row | Retail | Forever | Suites | Smoke | Note |
|---|---|---|---|---|---|---|
| W1 | Amber test strip under the title; the list pushed down | T | T | `test_preview.lua:669`, `:706` | M:WCF1, WCF3 | |
| W2 | No library: the title reads *Outfitter Reborn (test mode)* | K | K | `test_preview.lua:730` | — | As B2 |
| W3 | Alone in the screen center, sheet closed | T | T | `test_preview.lua:519`, `test_preview_place.lua:61` | M:RT1, R3T1 | Deviation D2's test clause |
| W4 | Docked beside the sheet | T | T | `test_preview.lua:539`, `:556` | M:RT3 | |
| W5 | Forever's side-tab inset | n/a | T | `test_rows_secure.lua:631` | M:WCF3 | Retail has no side strip |
| W6 | Dragged alone, nothing saved | T | T | `test_preview_place.lua:71` | M:R3T2 | |
| W7 | X and Escape dismiss it for the session | T | T | `test_preview.lua:570` | M:RT4 | |
| W8 | Category headers; a collapsed category | T | T | `test_preview.lua:427` | M:RT1 | |
| W9 | The worn box | T | T | `test_preview.lua:467` | M:RT1, RT2 | Sample 1 |
| W10 | The Equipment Manager mark, full and dimmed | T | T | `test_preview.lua:467` | M:R3M5 | Sample 4 full, the rest dimmed |
| W11 | The automation lightning, lit | T | T | `test_preview.lua:427` | M:RT1 | Sample 2 |
| W12 | **The automation lightning, dimmed** (automatic changes off, or the trigger disabled) | K | K | `test_rows_secure.lua:454`-`:477` | — | `outfitMarks` answers `dim = false` for every sample (`Window_Rows.lua:283`) |
| W13 | The name in the `missing` color | T | T | `test_preview.lua:427` | M:RT1 | Sample 5 |
| W14 | **The name in the `disabled` color, with *(Disabled)*** | K | K | `test_rows_secure.lua:454` | — | No sample carries `status = "disabled"` |
| W15 | **The name in the `banked` color** | K | K | `test_outfits.lua:543`, `test_skinsetup.lua:28` | — | No sample carries `status = "banked"` |
| W16 | `window.marks.em` and `window.marks.trigger` | T | T | `test_window_settings.lua:336` | — | `drawMarks` reads both for a sample |
| W17 | Row icons: fileID, spec, default | T | T | `test_preview.lua:427` | M:RT1 | On Forever the spec sample draws the default, as B12 |
| W18 | **A glyph icon, drawn whole and borderless** | K | K | `test_outfit_icons.lua`, `test_rows_secure.lua` | — | `Window_Rows.lua:309-313` |
| W19 | **Overflow: more entries than the 14 rows, the scroll bar** | — | — | — | — | Seven entries in test mode (two headers, five samples) |
| W20 | Empty: the two headers with no outfit under them | — | — | — | — | |
| W21 | **The item sections** (Odds 'n ends, Warbound until equipped, Unopened) and the three `window.sections.*` rows | — | — | — | — | Left out by design: an item row arms its secure child with a real bag slot (`Window_ListModel.lua:19-20`). Warbound is Retail-only |
| W22 | A long name, truncated | — | — | — | — | The samples are 13 characters |
| W23 | A selected row, *Slots: All None* and the slot boxes | n/a | n/a | `test_preview.lua:758` | M:RT2 | A selection drives slot writes; no sample can be selected (`Dock.lua:731`, `SlotEnables.lua:327`) |
| W24 | *New outfit...* disabled | T | T | `test_preview.lua:744` | M:RT2 | |
| W25 | The combat hide and test mode's combat end | K | K | `test_preview.lua:599`, `:628` | M:RT5, R3T4 | Test mode ends at combat start |
| W26 | `window.dockGap` | T | T | — | — | Docked only; never the alone window (`docs/settings-panel.md`) |
| W27 | A sample's browse-only menu | T | T | `test_outfit_menu.lua:605`-`:752` | M:R3T5, R3M5 | |
| W28 | Every skin | T, P | T, P | `test_skinsetup.lua:354`-`:434` | M:S1.5a | |

## The other surfaces and the mode itself

| # | Row | Retail | Forever | Suites | Smoke | Note |
|---|---|---|---|---|---|---|
| O1 | The slot boxes (S-SLOTS) | n/a | n/a | `test_preview.lua:758` | M:RT2 | As W23 |
| O2 | The sheet button, flyouts, ammo picker, item tooltips, broker, dialogs (S-SHEETBTN, S-FLYOUT, S-ITIP, S-BROKER, S-DLG) | n/a | n/a | their own suites | their own rows | Live surfaces over real items and real state, none positionable, none drawing placeholder data |
| O3 | The launcher's *Test mode* entry (library-drawn) | T | T | `test_launcher.lua:87` | M:K2 | |
| O4 | The Master-controls *Test mode* row | T | T | `test_preview.lua:280`, `:348` | M:B2 | |
| O5 | Refused in combat; ended by combat with one line | K | K | `test_preview.lua:213`, `:231` | M:RT5 | |
| O6 | Ended by *Reset all* and by the stand-down | K | K | `test_preview.lua:264`, `:280` | M:S1.5e | |

## Totals

There are 58 rows: B1 to B24, W1 to W28 and O1 to O6.

| Client | `T`/`P` | `K` only | `—` | `n/a` |
|---|---|---|---|---|
| Retail | 33 | 14 | 6 | 5 |
| Forever | 33 | 14 | 6 | 5 |

The two columns hold the same counts but differ in two rows. B12 is `T` on Retail and `n/a` on
Forever, and W5 is `n/a` on Retail and `T` on Forever. The `K`-only rows are B2, B10, B14, B16, B22,
B23, W2, W12, W14, W15, W18, W25, O5 and O6. Of these, B10, B14, W12, W14, W15 and W18 are cheap `T`s,
because the sample data has room for each. B2, B16, B22, B23, W2, W25, O5 and O6 are states test mode
cannot be in, or is not for. The `—` rows are B4, B20, W19, W20, W21 and W22.

## Event-driven features with no scenario step

The addon ships no simulator: it is a MAY, and the owner left it out (H18; `docs/scope.md` "No
simulator"; `docs/ARCHITECTURE.md`, *Not deviations*). So no event-driven feature has a step, and
none can until a simulator is in scope. Each feature is covered headless:

| Feature | Why no step | Headless cover |
|---|---|---|
| A trigger wears or removes an outfit | No simulator (H18) | `test_triggers*.lua`, `test_trigger_binder.lua` |
| The stack puts back what was worn | No simulator (H18) | `test_stack.lua` |
| An Equipment Manager change mirrors into an outfit | No simulator (H18) | `test_em_sync.lua` |
| A key-binding wear is announced | No simulator (H18) | `test_keybinds.lua` |
| A bank deposit or withdrawal | No simulator (H18) | `test_bank.lua` |
| The window hides for combat and returns | No simulator (H18); test mode ends at combat | `test_dock.lua`, `test_preview.lua:599` |
| The bar hides in a pet battle | No simulator (H18) | `test_bar.lua:819` |

## The standards check

The standard is v2.128.0, fetched 2026-12-09. Each rule is cited, not restated.

### preview-mode: the test mode

| Rule | Verdict | Evidence |
|---|---|---|
| A positionable display ships a test mode, session-only, on until turned off, ended by combat and refused in it | Compliant | `modules/Preview.lua:40-101`, `core/State.lua:7-8` |
| The Master-controls *Test mode* checkbox (options-ui-§15) | Compliant | `settings/General.lua:34`, `:41`, `:70-72`: composed through `testModePath`, onto the handler |
| Cleared by its own switch, combat start or *Reset all*, and not by re-locking | Compliant | `tests/test_preview.lua:231`, `:280`, `:304` |
| The launcher drives the same switch (launcher-§2) | Compliant | `core/LauncherSetup.lua:163-164` |
| The skin picker enters it and restores it on close (skinning-§10) | Compliant | `core/SkinSetup.lua:293-297`; `tests/test_skinsetup.lua:354-434` |
| The same render path as live data | Compliant, with one gap | Both surfaces draw the samples through the live renderers: `Bar.Render` and `LM.Build`/`RENDER.outfit`. The bar's worn paint skips a sample's own field (B10, TS-1) |
| The marker: text, localized, readable without hovering, in every layout that shows placeholder data | Compliant | Bar: `L["Test mode: sample outfits. Nothing is equipped or saved"]` (`Bar_Chrome.lua:238`). Window: `L["Test mode: sample outfits, nothing equipped"]` (`Window.lua:141`). Neither surface has a header-hidden, compact or minimized layout, and the degraded title words cover a load with no library (B2, W2) |
| *Where the strip sits*: the library's `TestStrip` under the title bar in a window, placed by its docking (from `LibKa0s v1.103.0`; vendored v1.129.0) | Compliant | Both use `dock = "title"` with `titleBar` (`Bar_Chrome.lua:238-239`, `Window.lua:141-142`), never anchored by hand. The bar is drawn as a window (title band, header), so the window placement applies; anti-pattern #118 is not met |
| One marker per mode: no header word while the strip shows | Compliant | `Bar.SetTitle(preview and strip == nil)` (`modules/Bar.lua:393`); `Window.lua:204` |
| Anti-pattern #97 (a test mode that does not say so) | Not met | As the marker rows |

### preview-mode: the in-game simulator

Not applicable: no simulator ships (a MAY; H18). With no simulator, anti-patterns #47 (for a Sim
seam), #112 and #126 cannot be met. The Sim document's host contract (H1 to H10) does not bind.

### preview-mode: sample characters

| Rule | Verdict | Evidence |
|---|---|---|
| Rules 1 to 5 | Not applicable | No sample identity is drawn. The samples are outfits (`L["Test Outfit n"]`), not people |
| Rule 6 and anti-pattern #128 (binds from the re-vendor of `LibKa0s v1.113.0`; vendored v1.129.0) | Compliant | No sample-name list. The suites' people come from `Sim.Sample` (`tests/test_triggers.lua:16`) |
| The SHOULD that the suite asserts no `Sample…`/`Mock…` person literal outside `tests/` | Compliant | `tests/test_packaging.lua:441-487` |

### preview-mode: *Kept current at every release*

- **Coverage.** Every display element the preview can draw is in 1.3 above. The gaps are TS-1 to TS-3
  and TS-6 to TS-7 in `03_FIX_LIST.md`, and TS-4, TS-5 and TS-8 are proposed as deferred.
  Event-driven features have no step because there is no simulator, and the scenario list's "why not"
  is H18, stated above.
- **Currency.** Every sample icon exists on both clients at the seed bundles' builds (`01_INVENTORY.md`
  1.4). 132724 is read in game by SM-IC-OR-1. The data names no season content. The TOC names
  `120105, 16001`; the seed bundles are 2026-11-15's, and `/dev-copilot:validate-seeds` owns their
  currency.
- **Fidelity.** Every field a sample sets has a reader: `worn` (the window's worn box, though not the
  bar: TS-1), `triggered`, `em`, `status`, `builtin`, `icon`, `placeholder`, `id`. Every option a
  renderer reads in test mode is still in the schema. No step drives a control, because there are no
  steps.
- **The release record.** No release has been recorded since the rule commenced: the newest bundle,
  `20261105-004501`, is not a release run. The next `/dev-copilot:bump-version` writes the first
  `## Preview and simulation data` answer, and this bundle is its evidence.

### Neighbors

| Rule | Verdict | Evidence |
|---|---|---|
| slash-commands-§7: the `test` verb refused while stood down | Compliant | `feature(...)` (`settings/Slash.lua:87`); `Preview.Start` is silent while stood down (`Preview.lua:56`) |
| events-frames-taint-§11: chat sent as the player under test mode | Not applicable | Test mode equips nothing and sends nothing. Its two lines are `NS.Print` to the player's own frame |
| savedvariables: the test-mode stores are session-only | Compliant | `NS.State.testMode`, `st.testDismissed`, `st.testPlace`, `Dock.testDismissed`. `tests/test_preview.lua:184` asserts that a whole session writes nothing. A drag of the test bar saves `bar.position`, the player's own write by design (R3T3; `modules/Bar.lua:497-503`) |
| localization: new labels through `L`, names never | Compliant | The sample names and both strip texts are `L` keys (`locales/enUS_Window.lua:143-149`). They are outfit names, not people |
| testing-§5: the case inventory and the badge | Compliant at baseline | 1714 cases on both profiles |
| testing-§12: a test that cannot fail | Finding (P3) | The spec-icon assertion's guard (`tests/test_preview.lua:152-153`) passes on the Forever profile only because the mock answers a Retail spec shape (TS-6) |
| automated-tests-§5 and documentation-§3: where the re-look is recorded | Owed in Phase 2 | `docs/test-sim/` is not yet in `docs/ARCHITECTURE.md`'s `## Documentation map` |

### Ratified deviations consulted

`standalone-windows` D2's test clause allows the alone, draggable, unsaved test window. W3, W6 and W7
are graded under it. No other row touches a preview surface.
