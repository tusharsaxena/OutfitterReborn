# 02 — Deviations: Ka0s Outfitter Reborn 1.1.0

This run is measured against **Ka0s WoW Addon Standard v2.127.0 (2026-12-07)**, at HEAD `7d55205`. The
prefix is `OR`. Every finding from `docs/audits/2026-11-29/` is closed (see *Closed since 2026-11-29*),
so this run's findings start at OR-15. Grades follow AUDIT step 5, **impact rather than rule
strength**. Every entry names the rule it fails, even where the grade is Low or Info.

## Tally

| Basis | High | Medium | Low | Info | Total | of which fail a MUST |
|---|---|---|---|---|---|---|
| **Headline: roots only** | 0 | 0 | 4 | 0 | **4** | **4** |
| **Total, dependents included** | 0 | 0 | 4 | 1 | **5** | **5** |

- **Dependents.** One entry is a dependent (`OR-17a`, `derived from OR-17`). It is left out of the
  headline and the headline MUST count. It does not graduate: it is Info under a Low root, and it
  cannot be reached in the shipped build.
- **Accepted rows.** The 14 register rows at the bottom of this file are recorded deviations and count
  in neither line.
- **MUST basis.** The roots are OR-15 (documentation-§3), OR-16 (clients-§4), OR-17 (slash-commands-§7)
  and OR-18 (audit-review-history). The dependent is OR-17a (slash-commands-§7).

**Verdict: minor deviations.** Nothing is High or Medium. No player, SavedVariables or session can
reach any of the four roots today:

- three are about docs and the register (OR-15, OR-16, OR-18);
- the fourth is a timer shape that v2.127.0 newly names (OR-17). Its only reachable instance belongs to
  the settings panel, whose write is the player's own.

The one High-impact behavior in the addon, the quick slots' click-to-open taint, is a **ratified
decline** (`DEV-TAINT-QS-CLICK`, issue #4). It is recorded below and not counted, and OR-18 asks only
that its Rule cell be re-cited.

## Open deviations

| ID | Section | Grade | Description | Fix direction |
|---|---|---|---|---|
| **OR-15** | `documentation-§3` (MUST: Tier 2 `docs/forever-probes.md` is required while Clients includes Forever and an owner-run probe is unanswered, v2.127.0) | **Low** | The trigger has fired and there is no doc and no row. The roster's Clients value is `Retail · Forever` (`ADDONS.md:30`). The addon carries **five** unanswered Forever probes, listed in `docs/known-limitations.md:124-126` ("Open probes (P14 … P17 … P18 … P25 … P27 …)"). Eight code sites in five files are marked `-- PROBE Pn` (P14, P17, P18 and P27; 03 §E5). The hub's Overview points readers to those markers (`docs/ARCHITECTURE.md:54`). `docs/forever-probes.md` does not exist, and the Conditional table (`docs/ARCHITECTURE.md:292-305`) has no row for it. Each probe's result line now lives in `docs/smoke-tests.md` rows, which an agent may mark, where §3 wants a `Result:` line only the owner fills. This is doc-only. | Write `docs/forever-probes.md` with one entry per probe (P14, P17, P18, P25, P27). Each entry gives the steps to run (there is no `probe` verb, so the steps from `smoke-tests.md` §14-18), what to read, the code's safe default (the value at the `-- PROBE Pn` site), and a blank `Result:` line for the owner, with date and build. Add the Conditional row with its trigger. Point `known-limitations.md`, the hub's Overview and the `smoke-tests.md` rows at the sheet. The own section of `forever-quirks.md` cites it (forever-quirks-§1). |
| **OR-16** | `clients-§4` (MUST: the per-client feature table sits in the section that lists the modules, *Module Map*, or in `docs/module-map.md` once that section has spilled, with the hub's summary naming it; v2.124.0) | **Low** | The table is `### Per-client features`, under `## Overview` (`docs/ARCHITECTURE.md:43`, table at `:59-76`). *Module Map* (`:82`) has spilled to `module-map.md`, whose table is the file inventory, and neither names the per-client table. AUDIT's clients check reads "ARCHITECTURE.md carries the table" and would pass it. The section text is more precise, and this is a placement miss in a doc. No player can reach it. | Move `### Per-client features` with its table into `docs/module-map.md`, beside the file table. In the hub's *Module Map* summary, name it next to the one link ("… and the per-client feature table are in `module-map.md`"). Overview keeps its two-sentence clients statement. |
| **OR-17** | `slash-commands-§7` (MUST, v2.127.0: "A callback that can fire after a stand-down MUST be armed on a cancelable timer — `C_Timer.NewTimer`, or AceTimer … and that timer MUST be canceled at stand-down") | **Low** | `settings/OptionsSetup.lua:60` hands the Options library `scheduleTimer = function(fn, delay) C_Timer.After(delay, fn) end`. Its comment (`:57-59`) says it is deliberately not the addon's AceTimer: if `CancelAllTimers` canceled a pending drag-throttle callback, the widget's `armed` flag would stay stuck. If `/or disable` (or the panel's Enable box) lands mid-drag, that callback can fire after the stand-down. AUDIT step 4 calls such a `C_Timer.After` "the finding whatever its body checks". The impact is **Low**: the body is the library's slider throttle, and the write it completes is the player's own drag, not a write from a game event. The panel body is SETUP and survives the stand-down (§7, *What MUST survive*). That is a real tension in the standard (see 04, *Upstream notes*). | Pick one: (a) arm the throttle on a `C_Timer.NewTimer` handle the addon keeps, cancel it at stand-down, and have the library's throttle re-arm cleanly on a canceled handle (an upstream LibKa0s question if its `armed` flag cannot be reset), or (b) file a `## Documented deviations` row naming §7, the panel-body reason already in the comment, and a re-check trigger ("slash-commands-§7 names panel-body timers, or LibKa0s's throttle tolerates a cancel"). Send the tension to the next harvest either way. |
| ↳ OR-17a | `slash-commands-§7` (same MUST) | Info | *Derived from OR-17.* Two fallbacks for a missing AceTimer still arm a bare `C_Timer.After`: the skin notice's combat retry (`core/SkinSetup.lua:413-415`), the measured shape §7 names, and the title delay (`modules/OutfitMenu.lua:125-126`). Each is taken only when `NS.addon` carries no `ScheduleTimer`, which the shipped build never lacks because Ace3 is bundled (`:410` / `:123`). Each callback reads `NS.IsStoodDown()` and shows nothing while down. It is not reachable today. | Delete both `elseif`/`else` branches, or arm them on `C_Timer.NewTimer` and cancel the handle in the module's `Suspend`. This is a two-line change per site, and `tests/test_disabled.lua:297` already names the mutation for the first. |
| **OR-18** | `audit-review-history` (MUST: a register row whose cited rule the standard has since changed is reported, and re-cited or retired) | **Low** | `DEV-TAINT-QS-CLICK` (`docs/ARCHITECTURE.md:345`) still names its Rule as "`skinning-§7` (*No taint*: … applied addon-wide in Taint Notes above)". Since v2.124.0, the behavior it ratifies is exactly **events-frames-taint-§10**'s MUST NOT (anti-pattern #131). §10's text names this addon's `PostClick` → `EquipmentFlyoutPopoutButton_OnClick` / `EquipmentFlyout_Hide` case and `tusharsaxena/OutfitterReborn#4`. The v2.124.0 changelog says "Outfitter Reborn's `DEV-TAINT-QS-CLICK` row can cite §10 in place of skinning-§7". The row's substance, its owner ruling and its re-check trigger all still hold. Only the Rule cell is stale, so a reader searching the register for §10 finds nothing. This is doc-only. | Change the Rule cell to "`events-frames-taint-§10` (anti-pattern #131; `skinning-§7` *No taint*, applied addon-wide)" and leave the rest of the row unchanged. Re-cite the matching sentences in `docs/taint.md` and `docs/known-limitations.md`, and the header comment at `modules/QuickSlots.lua:30`. |

## Owed at adoption, and adoption declines (not graded, no issue filed)

These are listed under library-stack-§7, *What a re-vendor owes and what adoption owes*. None is a
deviation, none is graded, and **no GitHub issue is filed for any of them**. They are collected here
so the owner can review them in one place.

| Item | State in this repo | What adoption would owe |
|---|---|---|
| `LibKa0s-TooltipBlock-1.0` (from `LibKa0s v1.123.0`, standalone-windows, *Tooltip placement*) | Not adopted. The "Used by outfits" line (`modules/Tooltips.lua`, `Tooltips.Decorate`) and the compare titles (`modules/Tooltips_Compare.lua`) add lines to client-anchored tooltips with host code | At adoption, build those lines through `TooltipBlock`. A host line builder beside it afterwards is #47 |
| The unlock anchor's place spec (from `LibKa0s v1.123.0`, standalone-windows, *The unlock anchor*) | Not applicable. The addon builds no `DragHandle` (the bar drags by its header, which `NS.HeaderButtons` draws) | Nothing, unless a display moves onto `DragHandle` |
| `LibKa0s v1.125.0` – `v1.128.0` (the library is ahead of the vendored v1.124.1) | Not re-vendored. That is a scheduling question, not compliance (`diff -r` is measured at the pinned tag) | Kit revisions 69 to 71 bring `mock_foreverdb`, `mock_recipes` and `Kit.run{ afterSuite }`, and bind no addon |
| `LibKa0s-Glow-1.0`, `-Sim-1.0`, `-Callout-1.0`, `-Feed-1.0`, `-Recipes-1.0` | Not adopted. Each is required of none, and the addon has no glow, simulator (H18), voice, feed or recipe surface | Nothing |

## Closed since 2026-11-29

| ID | Then | Now | Evidence |
|---|---|---|---|
| OR-13 | The skin picker took the one-shot `onPreview` and had no `spec.preview` | `PICKER_PREVIEW = { mode = "test", enter, exit, isActive, isShown }` (`core/SkinSetup.lua:293-301`), handed through `NS.SkinPickerSpec` (`:316`). No `onPreview` is left in `core modules settings` | 03 §F |
| OR-10, OR-10a, OR-10b, OR-10c | The broker overlay's raw `PLAYER_REGEN_DISABLED` outlived the stand-down, and so did the hover watcher's `OnUpdate` | `armOverlay` registers through `NS.SafeRegisterEvent` (`modules/Broker.lua:296-298`). `stopWatch` clears the `OnUpdate` (`:223-229`). The suite pins the overlay in `R_on` (`tests/test_disabled.lua:200`, `:210`), and the re-arm on Resume (`:650`) | 03 §F |
| OR-12 | The `forever-quirks.md` Conditional cell claimed an empty own section | The cell now states the trigger alone (`docs/ARCHITECTURE.md:299`) | 03 §F |
| OR-11 | Two live in-repo `path:line` citations (one drifted), and an unpinned Forever citation | 0 in-repo `path:line` citations in live docs (03 §E4). The Forever citation is pinned `wow-ui-source@d9c22e3:…/Camelot/EquipmentFlyout.lua:304-307` (`docs/forever-quirks.md`, own section) | 03 §E4 |
| OR-14 | The hub was 458 lines, with a 104-line `## Frame layering` | The hub is 366 lines. `## Frame layering` is a summary (`:219`) pointing at `docs/window-chrome.md`, which is registered in the Addon-specific table | 03 §E1 |
| OR-08 | `.pytest_cache` unaccounted for; a `.claude` line for an absent folder | `.pytest_cache` line (`.pkgmeta:19`), `.claude` commented out with its reason (`:20`), and checks (a) to (c) print nothing. Since v2.127.0 neither line is owed anyway | 03 §D2 |

## Accepted (recorded) deviations — not counted

| Row (`docs/ARCHITECTURE.md`) | Rule | Decided | Re-check trigger, evaluated today | Status |
|---|---|---|---|---|
| D1 (`:333`) | `versioning-git` | 2026-11-03 | The next MAJOR. Not fired (TOC `## Version: 1.1.0`) | Accepted |
| D2 (`:334`) | `standalone-windows` | 2026-11-03 / 2026-11-05 | A docking API, the list no longer needing secure buttons, or preview-mode gaining a docked-window rule. None has fired | Accepted |
| C35 (`:335`) | `standalone-windows` (window `toggle` SHOULD) | 2026-11-03 | `toggle` retiring as an outfit verb. Not fired (`settings/Slash.lua:62`) | Accepted |
| AF-WVR-OR (`:336`) | `standalone-windows`, *Which marks a window owes* | 2026-11-19 | The window becoming freely movable outside test mode. Not fired. The row now cites by symbol | Accepted |
| D3 (`:337`) | `localization-§4` | 2026-11-03 | No areaID API. Not fired | Accepted |
| D4 (`:338`) | `localization-§4` | 2026-11-03 | The client check is not recorded | Accepted |
| D6 (`:339`) | `documentation-§1` (screenshots) | 2026-11-03 | The first client capture of 1.1.0. Not fired: `media/screenshots/` still holds the five PNGs committed in `7c0ddc8` (2026-11-03) | Accepted |
| D8 (`:340`) | `localization-§4` | 2026-11-03 | The spell-duration route. Not fired | Accepted |
| Outfits broker (`:341`) | `launcher-§1` | 2026-11-04 | launcher-§1 still says exactly one LDB object. Not fired | Accepted |
| DEV-SKIN-SHEET-BUTTON (`:342`) | `skinning-§1` / `skinning-§9` | 2026-11-05 | No host-matched ingress exception yet. Not fired | Accepted |
| DEV-SKIN-FLYOUT-TINT (`:343`) | `skinning-§7` | 2026-11-05 | Not fired | Accepted |
| DEV-SKIN-AMMO-PICKER (`:344`) | `skinning-§1` / `skinning-§9` | 2026-11-28 | Not fired | Accepted |
| **DEV-TAINT-QS-CLICK** (`:345`) | cites `skinning-§7`. **The rule that now governs is `events-frames-taint-§10`** (OR-18) | 2026-11-29 | Smoke T-1 confirms the block, or #4 is picked up. Not fired: §30.1 is unrun (`docs/smoke-tests.md:730`, "Unrun: the builder never marks a step passed"), and #4 is still `state:triaged`. **The impact this row holds is High** (an in-combat weapon swap from a flyout can be blocked and blamed on the addon). It is ratified by owner ruling, so it is accepted and not counted | Accepted. Rule cell stale (OR-18) |
| D10 (`:346`) | `localization-§4` | 2026-11-03 | `TooltipDataProcessor` exposing the node's skill line. Not fired | Accepted |

D7 (localization-§7) is conditional and unwritten. Its trigger is smoke X1 showing a box glyph, and
that has not happened.

Every evidence id the rows cite resolves: the 2026-11-03, -05, -09 and -29 specs and plans under
`docs/superpowers/`, review `docs/reviews/2026-11-29/01_FINDINGS.md`, issue #4, and the
`Ka0sAddonsCommonTasks` inputs, unchanged from 2026-11-29. Apart from DEV-TAINT-QS-CLICK, every cited
rule still says what its row claims at v2.127.0. The v2.123.0 to v2.127.0 edits to skinning, launcher,
standalone-windows and localization leave those rows' claims intact.

## Checked and compliant (no entry)

- **Vendoring is whole.** Both `diff -r` runs at v1.124.1 are clean outside the declared subsets
  (icons `all`, sounds `none`). Kit revision 68 is byte-identical to the tag.
- **Provenance.** The provenance and icons lines are in `CLAUDE.md` and not in `README.md`. The `all`
  declaration has its chooser (`modules/IconBrowserSetup.lua`).
- **Line endings.** `.gitattributes` is canonical, 0 tracked files disagree with the pin, and `test_eol`
  is wired. The packaging checks (a) to (c) print nothing.
- **Lint** is 0/0 over 209 files with `tests/` in scope, with no top-level `ignore`. Both kit profiles
  are green.
- **Complexity:** 0 warnings, max CCN 15, no file in the band or over the cap. No release has been cut
  on the 137-commit-old record. The watch list is empty.
- **Re-vendor store:** 20 of 20 tags recorded.
- **Bus:** no `Ka0s_` literal at any call site, and no wire string in SCREAMING_SNAKE case.
- **Client branching:** no `WOW_PROJECT_*` or `GetBuildInfo` in authored code, and no `ForeverDB` read.
- **The latch:** one latch with two holds, and no second teardown path.
  - Callback registrations are compliant: AceDB's survive by rule, and the post-call and the
    `OnLooksChanged` listeners gate on the latch.
  - The suite is listed and green, with `-- red under:` on steps 3, 6 and 10.
- **Chat:** no chat sender (events-frames-taint-§11 has no instance).
- **`probe`:** no in-game client probe verb, so `probe` is not owed.
- **Close-button wrapper:** one wrapper (`core/CoreSetup.lua:294`) and one caller
  (`core/WidgetsSetup.lua:433`).
- **Frame layering:** no strata literal and no absolute frame level in `core modules settings`. The
  bar and the dialogs are toplevel.
- **Settings and media:** no settings-window close, no host keybinding API, no `LSM30_`, no
  SharedMediaWidgets, no `stockDefault`, no `EllesmereUIDB`, no scroll-arrow reorder, no
  `DevTools_Dump`, and no `Sample*`/`Mock*` person outside `tests/`.
- **Tooltips:** every host tooltip is owned at `ANCHOR_NONE` and placed through `Tip.PlaceOr` or
  `NS.PlaceBodyTip`. The one `ANCHOR_RIGHT` (`modules/Dock.lua:800`) is the sheet button on Blizzard's
  `CharacterFrame`, which is not one of the graded surfaces (`DEV-SKIN-SHEET-BUTTON`).
- **Diagnostics:** exactly one `diagnostics` row (`settings/Slash.lua:53`). `Diag` is a section tag,
  not an alias. `diagnosticsEnablesLogging` is left at its default.
- **`skin` verb:** the row comes directly after `config` (`settings/Slash.lua:39`, `:43`), and
  `HOST_LIVE_VERBS` does not list `skin` (`:119`).
- **Quirks blocks:** both are whole and current at v2.127.0, with each own section under its client.
- **Documentation map:** 25 of 25, four tables. Tier 1 is complete. No retired doc and no `LEDGER.md`.
- **`docs/superpowers/`:** the 2026-11-29 pair has the right shape.
- **The ammo slot's `popoutButton`:** the Forever-only write on `CharacterAmmoSlot` is not read by any
  protected path at `forever@e52e9b1` (01, *Blizzard hooks and handler calls*).
