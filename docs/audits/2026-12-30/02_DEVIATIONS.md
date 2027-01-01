# 02 — Deviations: Ka0s Outfitter Reborn 2.2.0

Measured against **Ka0s WoW Addon Standard v2.153.1 (2026-12-30)** at HEAD `e6ad2a9`. Prefix `OR`. Every
finding of `docs/audits/2026-12-08/` is closed, so this run starts at OR-19. Grades follow impact, not rule
strength; every entry still names the MUST it fails.

## Tally

| Basis | High | Medium | Low | Info | Total | of which fail a MUST |
|---|---|---|---|---|---|---|
| **Headline: roots only** | 0 | 0 | 5 | 0 | **5** | **5** |
| **Total, dependents included** | 0 | 0 | 5 | 0 | **5** | **5** |

There are no dependents. The 12 register rows below are recorded deviations and count in neither line.

**Verdict: minor deviations.** Nothing here gives a player an error, a wrong value or lost data today, and
nothing blocks a release under `releasing-§2.B17`.

## Open deviations

| ID | Section | Grade | Rule | Description | Fix direction |
|---|---|---|---|---|---|
| **OR-19** | `toc-file-§5` | Low | MUST | 14 `modules\` TOC lines depend on an earlier module at file scope and have no `# LOAD-BEARING` comment. The group header says modules reach each other "at CALL time unless noted" (`OutfitterReborn.toc:92`), and `docs/module-map.md:12-14` says every such file has the comment. A reorder that trusts either would break the load. | Add the notes, pin them in the load-order test, and correct the module map. |
| **OR-20** | `performance-§13` (anti-pattern #137) | Low | MUST | `/or diagnostics` writes 119 console lines in the verb's own frame. The section says a long console report is written in steps, and the library's limit for one frame is 100. The console descriptor (`core/DebugLogSetup.lua:102-139`) does not set `stepReports`. Offline the frame is 3.6 ms, so no stutter is measured. | Set `stepReports = true` and cancel a filling report at the stand-down. |
| **OR-21** | `performance-§13` (anti-patterns #137, #47) | Low | MUST | The complex outfit search drives its coroutine with its own zero-delay AceTimer (`modules/Optimize_Genetic.lua:341`) instead of `LibKa0s-Stepper-1.0`, so it does not pause in combat. With *High speed* on it may work 12 ms a frame (`:45`), where one step may take 5 ms. No register row records that. It stays under the 16 ms frame budget, and a player has to tick the box. | Drive the search with the library's stepper, and record *High speed* as a deviation. |
| **OR-22** | `documentation-§3` | Low | MUST | The documentation map's frozen-store paragraph (`docs/ARCHITECTURE.md:248-261`) leaves out `docs/pre-release-checklist/`, which exists. It also names `docs/investigations/`, which does not, and the retired command `/dev-copilot:wow-settings-rework`. | Correct the paragraph. |
| **OR-23** | `options-ui-§27`, `documentation-§3` | Low | MUST | `docs/settings-panel.md` ends at `## Not settings` (`:270`). Since v2.138.0 it must end in a `## Fixed by design` section, the register of what stays fixed and why. | Add the section with the rows drafted in 04. |

## Coverage and adoption items (not graded, no issue filed)

- **Settings coverage has not run** (no `docs/settings/` or older coverage bundle), so elements a player
  cannot change are items for the next `/dev-copilot:wow-settings` run, not findings (`options-ui-§25`,
  *Commencement*). Seen in passing: the outfit window's and bar's own 1.25 scale, 14 visible rows of 18 px,
  the bar's 0.5 s hover fade, the 0.5 s state poll.
- **The settings panel review has not run** either (`options-ui-§35`).
- **`LibKa0s-TooltipBlock-1.0`** is not adopted: the "Used by outfits" line and compare titles are host code.
  Owed at adoption only.
- **Stale comments.** Four comments still say 14 key bindings where there are 15
  (`core/LifecycleSetup.lua:138`, `tests/test_disabled.lua:35`, `:568`, `tests/test_api.lua:350`). No rule
  covers a count in a code comment; worth correcting when those files are next edited.

## Recorded deviations (accepted, not counted)

The rows of `docs/ARCHITECTURE.md` § *Documented deviations*. None of their re-check triggers has fired, and
no cited rule has changed under them.

| Rule | Row |
|---|---|
| `standalone-windows` | The outfit window is docked to the character sheet, so it does not move or save a place |
| `standalone-windows` | No window `toggle` verb; `/or toggle <outfit>` is the outfit verb |
| `standalone-windows` | No lock mark on the outfit window |
| `localization-§4` | Subzone names, the lockpicking line, the active-use line, and the gathering node line (four rows) |
| `launcher-§1` | A second data broker object, the outfit switcher |
| `skinning-§1`, `skinning-§9` | `DEV-SKIN-SHEET-BUTTON`: the sheet button keeps the host sheet's look |
| `skinning-§11` | `DEV-SIDE-TAB-ICON-WHOLE`: the Forever side tab draws the icon whole |
| `skinning-§7` | `DEV-SKIN-FLYOUT-TINT`: the flyout rim is tinted while the outfit window is open |
| `skinning-§1`, `skinning-§9` | `DEV-SKIN-AMMO-PICKER`: the Forever ammo picker looks like Blizzard's flyout |

## Closed since 2026-12-08

| ID | Closed by |
|---|---|
| OR-15 | `3c75581`: `docs/forever-probes.md` written and registered |
| OR-16 | `55e9771`: the per-client table moved to `docs/module-map.md` |
| OR-17 | Standard v2.128.0 allows the settings-surface timer (`settings/OptionsSetup.lua:57-60`) |
| OR-17a | `4a89e07`: the two bare fallback timers are gone |
| OR-18 | `51415a9` re-cited the row; `37cf2d6` retired it when the click-to-open taint was fixed (issue #4) |
