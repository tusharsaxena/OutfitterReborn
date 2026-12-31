# 02 — Deviations: Ka0s Outfitter Reborn 2.2.0

Measured against **Ka0s WoW Addon Standard v2.153.1 (2026-12-30)** at HEAD `341f081`. Prefix `OR`. Grades
follow impact, not rule strength; every entry still names the MUST it fails.

## Tally

| Basis | High | Medium | Low | Info | Total | of which fail a MUST |
|---|---|---|---|---|---|---|
| **Headline: roots only** | 0 | 0 | 2 | 0 | **2** | **2** |
| **Total, dependents included** | 0 | 0 | 2 | 0 | **2** | **2** |

There are no dependents. The 12 register rows below are recorded deviations and count in neither line.

**Verdict: minor deviations.** Nothing here gives a player an error, a wrong value or lost data today, and
nothing blocks a release under `releasing-§2.B17`.

## Open deviations

| ID | Section | Grade | Rule | Description | Fix direction |
|---|---|---|---|---|---|
| **OR-21** | `performance-§13` (anti-patterns #137, #47) | Low | MUST | Carried over. The complex outfit search drives its coroutine with its own zero-delay AceTimer (`modules/Optimize_Genetic.lua:341`) instead of `LibKa0s-Stepper-1.0`, so it does not pause in combat. With *High speed* on it may work 12 ms a frame (`:45`), where one step may take 5 ms. No register row records that. | Drive the search with the library's stepper, and record *High speed* as a deviation. **The owner ruled it out of this release (`leave`).** |
| **OR-24** | `performance-§13` (anti-pattern #137) | Low | MUST | Three surfaces a player can open have no frame-budget check in `tests/perf.lua`: test mode's held states (`/or test full`, `/or test empty`, and a swap between them), the search progress dialog, and WoW Forever's ammo picker. `docs/performance.md` names none of them with a reason. The first two measured 0.8 to 2.3 ms offline, so no slowness is known; the picker was not measured. | Add the checks, or name in `docs/performance.md` why one cannot be driven. |

OR-21's evidence has not changed since the owner's answer: the only edit to that file is the wording of one
debug line. It is reported, not asked again.

## Notes (not graded)

- **Stale comments.** Four comments still say 14 key bindings where there are 15
  (`core/LifecycleSetup.lua:141`, `tests/test_disabled.lua:35`, `:568`, `tests/test_api.lua:350`). No rule
  covers a count in a code comment.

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

## Closed since 2026-12-30

| ID | Closed by |
|---|---|
| OR-19 | `cbd1f6c`: a load-order note above every dependent module, pinned by a test |
| OR-20 | `31efb4d`: long reports are written in steps, and the stand-down cancels one |
| OR-22 | `2adbd4f`: the frozen-store paragraph names the stores that exist |
| OR-23 | `6c90d44`: `## Fixed by design` added; `4477771` added the settings review's rows |
