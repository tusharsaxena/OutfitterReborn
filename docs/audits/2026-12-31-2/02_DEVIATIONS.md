# 02 — Deviations: Ka0s Outfitter Reborn 2.2.0

Measured against **Ka0s WoW Addon Standard v2.154.0 (2026-12-31)** at HEAD `3f8bbfc`. Prefix `OR`. Grades
follow impact, not rule strength; every entry still names the MUST it fails.

## Tally

| Basis | High | Medium | Low | Info | Total | of which fail a MUST |
|---|---|---|---|---|---|---|
| **Headline: roots only** | 0 | 0 | 2 | 0 | **2** | **2** |
| **Total, dependents included** | 0 | 0 | 2 | 0 | **2** | **2** |

There are no dependents. The 12 register rows below are recorded deviations and count in neither line.

**Verdict: minor deviations.** Nothing here gives a player an error, a wrong value or lost data today, and
nothing blocks a release under `releasing-§2.B17`. v2.154.0 adds no deviation.

## Open deviations

| ID | Section | Grade | Rule | Description | Fix direction |
|---|---|---|---|---|---|
| **OR-21** | `performance-§13` (anti-patterns #137, #47) | Low | MUST | Carried over. The complex outfit search runs on its own zero-delay AceTimer (`modules/Optimize_Genetic.lua:341`) instead of `LibKa0s-Stepper-1.0`, so it does not pause in combat. With *High speed* on it may work 12 ms a frame (`:45`), where one step may take 5 ms. No register row records that. | Drive the search with the library's stepper, and record *High speed* as a deviation. **The owner ruled it out of this release (`leave`).** |
| **OR-24** | `performance-§13` (anti-pattern #137) | Low | MUST | Carried over. Three surfaces a player can open have no frame-budget check in `tests/perf.lua`: test mode's held states (`/or test full`, `/or test empty`), the search progress dialog, and WoW Forever's ammo picker. `docs/performance.md` names none of them with a reason. | Add the checks, or name in `docs/performance.md` why one cannot be driven. **The owner said yes; the fixes step carries it out.** |

Neither is asked again: each has the owner's answer, and its evidence has not changed.

## Recorded deviations (accepted, not counted)

The rows of `docs/ARCHITECTURE.md` § *Documented deviations*. No rule they cite changed in v2.154.0 in a way that
touches them: `standalone-windows` gained the save box part, which none of them is about. None of their
re-check triggers has fired in the code changed since the first run.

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

## Closed since the first run

The four stale "14 key bindings" comments it noted, ungraded, say 15 now (`c641092`).
