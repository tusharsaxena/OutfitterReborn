# 01 — Current state: Ka0s Outfitter Reborn 2.2.0

Run date **2026-12-30**, at HEAD **`e6ad2a9`** (`feat/2026-12-30-pre-release`, clean tree). The previous
audit is `docs/audits/2026-12-08/`, taken at `7d55205` against v2.127.0. HEAD is 210 commits past it
(`git rev-list --count 7d55205..HEAD`). Releases 2.1.0 (2026-12-17) and 2.2.0 (2026-12-26) are in between.

## How this run was resolved

| Item | Value |
|---|---|
| **Standard** | **Ka0s WoW Addon Standard v2.153.1 (2026-12-30)** |
| **Source** | The **sibling checkout** `../WowAddonStandards` at **`2a41941`**. `git status --porcelain` printed nothing and `git rev-parse HEAD` equals `git ls-remote origin refs/heads/master`. No network copy was fetched, so there was none to compare. |
| **Kind** | **Addon** (detector: `profile=wow kind=addon`), row `ADDONS.md:30`. Every section applies. |
| **Clients** | `Retail · Forever` |
| **Prefix** | `OR`. New IDs start at OR-19. |
| **Vendored LibKa0s** | **v1.150.0**, the newest tag, with `LibKa0s icons: all (icon browser).` and `LibKa0s forever: no.` (`CLAUDE.md`) |
| **Test kit** | revision **84** |

## Section by section

- **Layout and TOC.** 103 authored `.lua` files load, in the order Libraries, Locales, Core, Defaults,
  Modules, Settings. `## Interface: 120107, 16001`. The largest authored file has 999 lines
  (`tests/test_dock.lua`), under the 1500 cap. 14 `modules\` lines lack their load-order note (OR-19).
- **Library stack.** Console, options, slash, perf, lifecycle, skin, widgets, media and test kit all come
  from LibKa0s through a descriptor and a stub. The payload differs from the tag only by the undeclared
  Forever files and callout sounds. `tests/_kit` is identical. The one host-made piece is the search's own
  stepper (OR-21).
- **SavedVariables.** `OutfitterRebornDB` and `OutfitterRebornPerfDB`. No recorded history with a retention
  setting, so savedvariables-§6 has nothing to bind to.
- **Slash and the disabled state.** Reserved verbs answer in either state. The stand-down is a real
  teardown behind one latch with the holds `disabled` and `perf` (03, *Disabled state*).
- **Options.** Four pages, *Window* tab with the fade rows and the new *Tool window scale* row. The
  `## Fixed by design` section is missing (OR-23). Coverage and the panel review have not run.
- **Debug and performance.** 27 frame-budget checks, none over. Diagnostics writes 119 lines in one frame
  (OR-20).
- **Skinning, windows, launcher, localization.** Title bars read `NS.BRAND_SHORT`. No private copy of
  library art, and no word, glyph or Blizzard atlas used where the catalog has a mark. The departures that
  exist are ratified rows.
- **Docs.** Tier 1 is complete, every fired Tier 2 trigger has its doc, both quirks blocks carry the
  v2.153.1 stamp and match their catalogs. The map's frozen-store paragraph is out of date (OR-22).
- **Release record.** Tags `2.1.0-release` and `2.2.0-release`, each with a test bundle. The newest is
  `20261226-134104`, 21 commits behind HEAD, which the release step refreshes.
- **Issues.** #1 to #5 are all closed as `state:done`. None is `state:will-not-do`, so no decline is missing
  a register row.

## What changed in the standard since v2.127.0, where it touched this addon

| Change | Result here |
|---|---|
| v2.128.0: a settings-surface `C_Timer.After` is allowed | Closes OR-17 |
| v2.130.0 / v2.131.0 / v2.151.0: README title, badge rows, badge links | Compliant |
| v2.133.0: show and hide fade | Adopted; the hover fade is a separate effect and allowed |
| v2.135.0: window titles without the brand | Compliant |
| v2.136.0: frame budgets, stepped work, long reports | OR-20, OR-21 |
| v2.138.0: fixed-by-design register, settings coverage | OR-23; coverage has not run |
| v2.140.0: `docs/pre-release-checklist/` store | OR-22 |
| v2.152.0: exported samples say so | No export of sample rows, not applicable |
| v2.153.0: 90-day retention default | No retained history, not applicable |
