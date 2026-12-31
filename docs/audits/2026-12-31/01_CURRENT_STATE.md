# 01 — Current state: Ka0s Outfitter Reborn 2.2.0

Run date **2026-12-31**, at HEAD **`341f081`** (`feat/2026-12-30-pre-release`, clean tree). The previous
audit is `docs/audits/2026-12-30/`, committed as `6cebfc2`, against the same standard version. HEAD is 43
commits past it (`git log --oneline 6cebfc2..HEAD`). This run is needed because `d4d5ad5` changed code outside
a pre-release step after that audit.

## How this run was resolved

| Item | Value |
|---|---|
| **Standard** | **Ka0s WoW Addon Standard v2.153.1 (2026-12-30)** |
| **Source** | Network fetch from `master`: the playbook, the index and every section file it links. The sibling `../WowAddonStandards` was clean at `2a41941`, equal to the remote `master`, and its files were identical to the fetched ones. |
| **Kind** | **Addon** (detector: `profile=wow kind=addon`), row `ADDONS.md:30`. Every section applies. |
| **Clients** | `Retail · Forever` |
| **Prefix** | `OR`. New IDs start at OR-24. |
| **Vendored LibKa0s** | **v1.152.0**, with `LibKa0s icons: all (icon browser).` and `LibKa0s forever: no.` (`CLAUDE.md:49-51`). The tag is local in `../LibKa0s` and not on GitHub yet. |
| **Test kit** | revision **84** |

## Section by section

- **Layout and TOC.** 103 authored `.lua` files load, in the order Libraries, Locales, Core, Defaults,
  Modules, Settings. `## Interface: 120107, 16001`. The largest authored file is `tests/test_dock.lua`, under
  the 1500 cap. The load-order notes OR-19 asked for are in, and `tests/test_loadorder.lua` pins them.
- **Library stack.** Console, options, slash, perf, lifecycle, bus, schema, skin, widgets, launcher, media and
  test kit all come from LibKa0s through a descriptor and a stub. The payload differs from the tag only by the
  undeclared Forever files and callout sounds. `tests/_kit` is identical. The one host-made piece is the
  outfit search's own stepper (OR-21).
- **SavedVariables.** `OutfitterRebornDB` and `OutfitterRebornPerfDB`. Two new profile keys, `window.scale` and
  `window.opacity`, whose defaults are the look the window had, so no migration step.
- **Slash and the disabled state.** 36 verbs. Reserved verbs answer in either state. The stand-down is a real
  teardown behind one latch with the holds `disabled` and `perf` (03, *Disabled state*).
- **Options.** Four pages. The settings review of 2026-12-30 was ruled on and built, and the one of 2026-12-31
  found nothing. `docs/settings-panel.md` ends in `## Fixed by design`. No settings page has a save box, as the
  owner ruled on 2026-12-31.
- **Test mode.** `/or test full` and `/or test empty` are new. They are the same test mode with other sample
  data, under the same strip.
- **Debug and performance.** 27 frame-budget checks, none over. A long diagnostics report is written in steps,
  and a stand-down stops one that is still filling. Three surfaces have no check (OR-24).
- **Skinning, windows, launcher, localization.** No private copy of library art, and no word, glyph or
  Blizzard atlas used where the catalog has a mark. The departures that exist are ratified rows.
- **Docs.** Tier 1 is complete, every fired Tier 2 trigger has its doc, the map has no orphan and no dangling
  row, and both quirks blocks carry the v2.153.1 stamp and match their catalogs.
- **Release record.** Tags `2.1.0-release` and `2.2.0-release`. 2.2.0 has its test bundle and a pre-release
  record reading *ready*. The newest test bundle, `20261226-134104`, is 65 commits behind HEAD, which the
  release step refreshes.
- **Issues.** #1 to #5 are all closed as `state:done`. None is `state:will-not-do`, so no decline is missing
  a register row.
