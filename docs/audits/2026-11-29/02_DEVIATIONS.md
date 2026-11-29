# 02 — Deviations: Ka0s Outfitter Reborn 1.1.0

Audited against **Ka0s WoW Addon Standard v2.122.0 (2026-11-28)**, at HEAD `f36e745`. The prefix is
`OR`. IDs that recur from `docs/audits/2026-11-04/` keep their numbers, and new findings start at
OR-10. Grades follow AUDIT step 5: **impact, not rule strength**. Every entry names the rule it
fails, even where the grade is Low or Info.

## Tally

| Basis | High | Medium | Low | Info | Total | of which fail a MUST |
|---|---|---|---|---|---|---|
| **Headline: roots only** | 0 | 2 | 3 | 1 | **6** | **4** |
| **Total, dependents included** | 0 | 2 | 5 | 2 | **9** | **7** |

Three entries are dependents (`derived from OR-10`). They are excluded from the headline and from
the headline MUST count. None graduates: none outgrades its root (each is Low or Info under a Medium),
and none is reachable by a player apart from the overlay registration OR-10 names. The **13**
accepted register rows at the bottom of this file are recorded deviations. They count in neither
line.

MUST basis: **roots** OR-13 (skinning-§10), OR-10 (slash-commands-§7), OR-12 (documentation-§5) and
OR-08 (packaging). **Dependents** OR-10a (events-frames-taint-§1), OR-10b (slash-commands-§7's
conformance test) and OR-10c (slash-commands-§7, OnUpdate). OR-11 and OR-14 fail SHOULDs only.

**Verdict: minor deviations.** Nothing is High. The two Mediums are reachable, but they degrade the
addon rather than break it. In OR-13, the skin picker does not put the addon into test mode while a
skin is being chosen, and it leaves test mode on after the eye was used. In OR-10, one secure overlay
keeps a combat-entry registration after `/or disable`. Everything else is doc or config hygiene.

## Open deviations

| ID | Section | Grade | Description | Fix direction |
|---|---|---|---|---|
| **OR-13** | `skinning-§10` (MUST, from `LibKa0s v1.85.0`), anti-pattern #111 | **Medium** | The picker spec hands the library the one-shot eye of `LibKa0s v1.78.0`: `onPreview = previewSkin` and **no `spec.preview`** (`core/SkinSetup.lua:302-310`). The same spec feeds `O.SkinPicker` (`:361`), `O.SkinNotice` (`:391`) and `O.SkinVerb` (`:429`). The vendored library keeps that path working with no auto-enter and no restore (`libs/LibKa0s/OptionsSkinPicker.lua:799-800`). So the first-run picker and `/or skin` open with the bar and window hidden, and the player picks a skin they cannot see on the addon. Pressing the eye turns test mode on (`previewSkin`, `:289-293`), and Apply, X or Escape leaves it on: the bar keeps showing sample outfits until the player turns test mode off or enters combat. The mode `ADDONS.md` records for this addon is `test`. This was new in v2.98.0, after the last audit. | Replace `onPreview` with `preview = { mode = "test", enter = …, exit = …, isActive = …, isShown = … }`, with enter and exit on the `/or test` handler (`NS.Preview.Start`/`Stop`, the seam the launcher entry and the Master-controls row use), `isActive = NS.Preview.IsActive` and `isShown = NS.Dock.IsShown`. Add a suite case for auto-enter on a fresh show, the eye toggle, and the restore on every close route. Add an owner smoke step. |
| **OR-10** | `slash-commands-§7` (MUST: every registration genuinely unregistered while disabled); anti-pattern #85 | **Medium** | The Outfits broker's secure click overlay `OutfitterRebornBrokerClick` registers `PLAYER_REGEN_DISABLED` raw when it is built (`modules/Broker.lua:285`). It is built on the first hover of the data source while the addon is up (`showOverlay` → `buildOverlay`, `:301-307`). `Broker.Suspend` queues a hide and never unregisters (`:344-347`). Nothing else reaches the frame: AceAddon's `UnregisterAllEvents` and the bus stand-down cover only their own targets. So after `/or disable`, every combat entry still dispatches into the addon. The handler only hides the frame (`:286`), which writes nothing and prints nothing. It is the one survivor in the whole registration census (03 §C1). | In `Broker.Suspend`, `overlay:UnregisterEvent("PLAYER_REGEN_DISABLED")` beside the queued hide. Re-register in `Broker.Resume` when the overlay exists, and in `buildOverlay` only while standing up, through `NS.SafeRegisterEvent` (OR-10a). |
| ↳ OR-10a | `events-frames-taint-§1` (MUST: every registration isolated through the one `pcall`ed helper, and rejected names recorded) | Low | *Derived from OR-10.* The same line is the addon's only raw `RegisterEvent` in authored code. Every other registration goes through `NS.SafeRegisterEvent`/`SafeRegisterUnitEvent` with `NS.rejectedEvents` (`core/CoreSetup.lua:262-264`). `PLAYER_REGEN_DISABLED` is not a retired name, so nothing can raise today. The frame is not the boundary-watcher carve-out either, because the addon embeds AceEvent. | Register it through `NS.SafeRegisterEvent(overlay, "PLAYER_REGEN_DISABLED", …, NS.rejectedEvents)`, in the same change as OR-10. |
| ↳ OR-10b | `slash-commands-§7` (MUST: the conformance test asserts the whole registration set); `testing-§12` | Low | *Derived from OR-10.* `tests/test_disabled.lua`'s scene never hovers the Outfits data source while the addon is up (`scene`, `:100-127`). Its only hover is in the broker case, while disabled (`:553`), when `showOverlay` returns early (`modules/Broker.lua:303`). So the overlay is never in `R_on`, and step 3's empty-set assertion (`:162`) cannot go red on OR-10. A case exists for the overlay (`tests/test_broker.lua:400`), but it runs no stand-down. | Hover the Outfits object in `scene()` (or in a case of its own), so the overlay is built before the disable. Then step 3 covers it, with a `-- red under: Broker.Suspend without the UnregisterEvent` comment. |
| ↳ OR-10c | `slash-commands-§7` (MUST: no `OnUpdate` left armed) | Info | *Derived from OR-10.* `Broker.Suspend` neither closes the hover menu nor calls `stopWatch()` (`:221-224`). If `/or disable` lands while the hover menu is up, the watcher's `OnUpdate` (`:253-257`) keeps ticking until the pointer leaves, then hides itself after `HOVER_GRACE` (0.3 s, `:218`). It is self-limiting, it writes nothing, and the timing is unusual. | Call `stopWatch()` (and `NS.CloseMenuFrom` for a broker-owned menu) from `Broker.Suspend`. |
| **OR-12** | `documentation-§5` (MUST: the doc set stays in sync with the code) | Low | The hub's Conditional row for `forever-quirks.md` still says *"its own section holds none yet"* (`docs/ARCHITECTURE.md:393`). The section now holds two measured entries, *The bank's containers* and *The ammo slot is a reference …* (`docs/forever-quirks.md:198-215`), the second added on 2026-11-28. It is doc-only. | Rewrite the cell as the trigger alone ("Clients `Retail · Forever`: carries the Forever catalog"), with no claim about the own section's size. |
| **OR-11** | `documentation-§6` (SHOULD: an in-repo present-tense citation names a symbol, not a line); `events-frames-taint-§9` (SHOULD: a Blizzard-source citation is commit-pinned) | Low | Three citations in live docs use the forms that rot. (1) and (2): the register row AF-WVR-OR cites `modules/Window.lua:239-244` and `modules/Dock.lua:225-228` (`docs/ARCHITECTURE.md:429`). The first **has drifted**: those lines are a comment, and the `NS.HeaderButtons(f, {` call is at `modules/Window.lua:247`. The second still matches `canDrag`. (3): the forever-quirks own entry cites `Camelot/EquipmentFlyout.lua` 304-307 and `:648` with no pin (`docs/forever-quirks.md:210-211`). Its content is correct at `forever@d9c22e3`. Two in-repo `path:line` citations in 27 live docs (03 §E4). | Cite `modules/Window.lua`, `NS.HeaderButtons` and `modules/Dock.lua`, `canDrag`, with no line numbers. Pin the Forever citation as `wow-ui-source@<sha>:Interface/AddOns/Blizzard_FrameXML/Camelot/EquipmentFlyout.lua:304-307`, as `docs/taint.md` already does for every one of its citations. |
| **OR-14** | `documentation-§3`, *ARCHITECTURE.md is a hub* (SHOULD: the whole file under roughly 400 lines) | Low | `docs/ARCHITECTURE.md` is **458 lines**. Every mandated content section is under ~60 lines or has spilled. The excess is `## Frame layering` (`:218-322`, **104 lines**), a section the hub does not mandate, which carries the docked-surface strata rules and the whole *Window chrome* geometry inline. | Move the body to a topic doc. The Tier 1 `settings-panel.md` does not fit, so use `data-flow.md`, or a Tier 3 `docs/window-chrome.md` registered in the Addon-specific table. Leave a five-line summary and one link. frame-layering-§5 wants the hub to **point at** `NS.Constants.LAYERS`, not restate it. |
| **OR-08** | `packaging` (MUST: every root dot-entry ignored or justified; an ignore line names a path that exists) | Info | Check (b) prints `UNACCOUNTED — .pytest_cache` (plus `.git`, which is exempt). Check (c) prints `FALSE CLAIM — .claude ignored, no such directory`. The `.claude` line is the fix for the 2026-11-04 OR-08, and it has outlived the directory. `.pytest_cache` is git-ignored by its own `.gitignore`, so the packager, which builds from git, ships nothing from it either way. | Add `  - .pytest_cache   # pytest's cache from the seed tool's cases; untracked` to `.pkgmeta`. Comment out the `.claude` line (`#   - .claude`, with a note) or delete it, so it matches the tree. |

### Owed at adoption (not graded)

Reported under library-stack-§7, *What a re-vendor owes and what adoption owes*. None of these is a
deviation.

- **LibKa0s#92 (`LibKa0s-Tooltip-1.0`).** Host tooltip owners use `ANCHOR_NONE` and place
  themselves (`core/CoreSetup.lua:45`, `:117`; `modules/Window_Rows.lua:205`; …). The sheet button's
  `ANCHOR_RIGHT` (`modules/Dock.lua:787`) matches Blizzard's own `PaperDollFrame_SidebarTab_OnEnter`
  (`wow-ui-source@ab5cb85:Interface/AddOns/Blizzard_UIPanels_Game/Mainline/PaperDollFrame.lua:2711`).
  It sits on Blizzard's `CharacterFrame` in the host's look (`DEV-SKIN-SHEET-BUTTON`). It is not one
  of the four surfaces *Tooltip placement* grades (window, HUD, open dropdown, minimap button), so it
  is not filed.

## Closed since 2026-11-04

| ID | Then | Now | Evidence |
|---|---|---|---|
| OR-01 (+a, b, c) | The doc set described the P3 scaffold; stale trigger counts | Synced. The trigger cells are dated or rule-shaped (`docs/ARCHITECTURE.md:391`, `:395`). The `settings-panel.md` launcher row names the binding (`:45`). No "lands in P4" comment is left | 03 §F |
| OR-02 (+a, b, c) | The fork's README | Rewritten to documentation-§1. `## Reporting a bug` (`README.md:89`). Both binding places named (`:15`). `users-manual.md` retired | 03 §F |
| OR-03, OR-03a | Uncancellable `C_Timer.After` retries | Both on `NS.addon`'s AceTimer, which falls to `CancelAllTimers` (`core/SkinSetup.lua:402-404`, `modules/OutfitMenu.lua:123-124`) | 03 §F |
| OR-04 | The bar drag wrote `profile.windows.bar` directly | `Bar.SavePosition` writes through `NS.SetByPath("bar.position", …)` (`modules/Bar.lua:501`) | 03 §F |
| OR-05 | `_G.OutfitterReborn` hard-coded, no `NS.API` | `NS.API.v1 = API; rawset(_G, addonName, { API = NS.API })` (`modules/Api.lua:168-170`). The hub has `## Public API` (`docs/ARCHITECTURE.md:161`) | 03 §F |
| OR-06 | `debug diagnostics` not dispatched while disabled | Dispatched, and asserted to reach `RunDiagnostics` (`tests/test_disabled.lua:424-433`) | 03 §C3 |
| OR-07 | D2 did not name the protected frame | D2's What-differs cell opens "The main window is a protected frame" (`docs/ARCHITECTURE.md:427`) | 03 §F |
| OR-09 | D7/D11 prose; empty issue store | D11 is "ruled out by the 2026-11-04 audit". D7 is a smoke item. The §14 client checks map to `smoke-tests.md` §10 (`docs/ARCHITECTURE.md:440-454`). The store holds 3 issues | 03 §G |

## Accepted (recorded) deviations — not counted

| Row | Rule | Decided | Re-check trigger, evaluated today | Status |
|---|---|---|---|---|
| D1 | `versioning-git` | 2026-11-03 | The next MAJOR: not fired | Accepted |
| D2 | `standalone-windows` | 2026-11-03 / 2026-11-05 | Docking API, the list stops needing secure buttons, or preview-mode gains a docked-window rule: none fired | Accepted |
| C35 | `standalone-windows` (window `toggle` SHOULD) | 2026-11-03 | `toggle` not retired as an outfit verb (`settings/Slash.lua:62`) | Accepted |
| AF-WVR-OR | `standalone-windows`, *Which marks a window owes* | 2026-11-19 | The window is not freely movable outside test mode (`canDrag`): not fired. Evidence resolves in `Ka0sAddonsCommonTasks`. Citation form, see OR-11 | Accepted |
| D3 | `localization-§4` | 2026-11-03 | No areaID API: not fired | Accepted |
| D4 | `localization-§4` | 2026-11-03 | Client check: not recorded | Accepted |
| D6 | `documentation-§1` (screenshots) | 2026-11-03 | `media/screenshots/` holds no file: no capture yet | Accepted |
| D8 | `localization-§4` | 2026-11-03 | Spell-duration route: not fired | Accepted |
| — (Outfits broker) | `launcher-§1` | 2026-11-04 | launcher-§1 still says "exactly one" LDB object: not fired | Accepted |
| DEV-SKIN-SHEET-BUTTON | `skinning-§1`/`skinning-§9` | 2026-11-05 | No host-matched ingress exception in the standard: not fired | Accepted |
| DEV-SKIN-FLYOUT-TINT | `skinning-§7` | 2026-11-05 | Not fired | Accepted |
| DEV-SKIN-AMMO-PICKER | `skinning-§1`/`skinning-§9` | 2026-11-28 | Not fired | Accepted |
| D10 | `localization-§4` | 2026-11-03 | `TooltipDataProcessor` has no skill line: not fired | Accepted |

Every cited rule still says what its row claims at v2.122.0, so there is no stale row. The
v2.116.0–v2.122.0 changes to skinning-§9, standalone-windows and launcher-§1 leave the rows' claims
intact.

## Checked and compliant (no entry)

- Vendoring is whole. Both `diff -r` runs are empty outside the declared subsets (icons `all`, sounds
  `none`). Kit revision 62 is byte-identical to the tag.
- The provenance and icons lines are in `CLAUDE.md` and not in `README.md`. The `all` icon
  declaration has its chooser (`modules/IconBrowserSetup.lua`).
- `.gitattributes` is canonical, with 0 stragglers, and `test_eol` is wired.
- Lint is 0/0 over 209 files with `tests/` in scope. Both kit profiles are green.
- Complexity: 0 warnings, max CCN 15, no band or over-cap file. No release has been cut on the
  115-commit-old record.
- The re-vendor store records all 18 vendored tags.
- Bus: 23 PascalCase constants in `core/Bus.lua`, and no `Ka0s_` literal at any call site.
- `SafeRegister*` everywhere except OR-10a. Rejected events are recorded.
- No `WOW_PROJECT_*` and no `GetBuildInfo` in authored code. No `ForeverDB` read (clients-§11).
- The latch is one, with two holds, and there is no second teardown path. All ten conformance steps
  are present, with `-- red under:` on 3, 6 and 10. The step 6 reach is asserted per holder.
- `slash-commands-§2` surface: `config`, bare `/or`, the schema CLI, `debug`, `diagnostics` (both
  forms), `perf` and `version` answer while disabled. `skin` is refused.
- Launcher: one object, the brand label, the four `ADDONS.md` entries, and no host `OnClick` or
  tooltip. The minimap row is `global.minimap.shown` and vetoed from Reset all.
- Bindings.xml shape, `Kit.assertBindingsXml`, and README's two binding places.
- Master controls composed. Skin tab, Keybindings tab and the `skin` verb present. No `stockDefault`.
  No `EllesmereUIDB`. No `LSM30_` and no SharedMediaWidgets.
- No strata or level literal outside `NS.Constants.LAYERS`. The bar and dialogs are toplevel. The
  docked window is the D2 row.
- The close-button wrapper is the only host factory (`core/CoreSetup.lua:289`). Its one caller is
  `core/WidgetsSetup.lua:433`.
- Glyphs are in localization-§7's safe set, and `tests/test_glyphs.lua` exists.
- No settings-window close in combat. No host keybinding API. No scroll-arrow reorder.
- No `Sample*`/`Mock*` person outside `tests/`. No `DevTools_Dump`. The report seam is adopted
  (`modules/Commands.lua:33`).
- Every Blizzard global hook resolves on its client's branch.
- Both quirks blocks are whole and current at v2.117.0.
- Documentation map: 24 of 24, four tables. Tier 1 and Tier 2 complete. No retired doc. No
  `LEDGER.md`.
- `slash-commands-§8` lock and unlock are a MAY. They exist and write `locked` through the seam
  (`settings/Slash.lua:93-94`). This is not a finding either way, and no row is owed.
