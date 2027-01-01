# 01 — Current state: Ka0s Outfitter Reborn 2.2.0

Run date **2026-12-31**, second run of the day, at HEAD **`3f8bbfc`** (`feat/2026-12-30-pre-release`, clean
tree). The first run is `docs/audits/2026-12-31/`, at `341f081`, against v2.153.1. This run is needed because
the standard moved to v2.154.0. HEAD is 14 commits past the first run.

## How this run was resolved

| Item | Value |
|---|---|
| **Standard** | **Ka0s WoW Addon Standard v2.154.0 (2026-12-31)** |
| **Source** | The sibling checkout `../WowAddonStandards` at `e0d5927`: its tree was clean and its HEAD equaled the remote `master`. No network copy was fetched, so there was none to compare. |
| **Kind** | **Addon** (detector: `profile=wow kind=addon`), row `ADDONS.md:30`. Every section applies. |
| **Clients** | `Retail · Forever` |
| **Prefix** | `OR`. No new ID was needed; the next is OR-25. |
| **Vendored LibKa0s** | **v1.152.0** (commit `dab58d1`), with `LibKa0s icons: all (icon browser).` and `LibKa0s forever: no.` (`CLAUDE.md:49-51`). The tag is on GitHub now. |

**How it was measured.** The whole playbook was read, and the full text of what changed between v2.153.1 and
v2.154.0: the save box part of `standalone-windows`, `options-ui-§36` and anti-pattern #151. Every command in 03
was run again on this HEAD, on both client profiles, and the code changed since `341f081` was read line by line.
The sections that did not change were checked with the playbook's commands and greps. Their prose was not
read again; the first run of today read it.

## What changed since the first run

- **The standard.** One new rule, the save box. It binds here, because the addon vendors v1.152.0. The addon has
  no text box it covers (03, *Save boxes*).
- **The code.** Six unused published names are gone, test mode moves the outfit bar when *Outfit window scale*
  changes, and four comments now say 15 key bindings. `modules/Optimize_Genetic.lua`, `tests/perf.lua` and
  `docs/performance.md` did not change, so OR-21 and OR-24 stand as they were.

## Section by section

- **Layout and TOC.** 103 authored `.lua` files load. `## Interface: 120107, 16001`. Largest authored file
  998 lines, under the 1500 cap; the census heading says nothing is over it. The logo is a 128 px,
  uncompressed, 32-bit TGA.
- **Library stack.** Console, options, slash, perf, lifecycle, bus, schema, skin, widgets, launcher, media and
  test kit all come from LibKa0s through a descriptor and a stub. The payload matches the published tag. The one
  host-made piece is the outfit search's own timer (OR-21).
- **Slash and the disabled state.** A real teardown behind one latch with the holds `disabled` and `perf`,
  measured again (03). Reserved verbs answer in either state.
- **Options.** Four pages and the client's own Profiles page. No settings page builds a text box, so
  `options-ui-§36` holds. `docs/settings-panel.md` ends in `## Fixed by design`.
- **Debug and performance.** 27 frame-budget checks on each client, none over. Three surfaces have none (OR-24).
- **Skinning, windows, launcher, localization.** No private copy of library art: `media/` holds the logo and the
  screenshots. No word, glyph or Blizzard atlas where the catalog has a mark. The departures that exist
  are ratified rows.
- **Docs.** The map has no orphan. Both quirks blocks carry the v2.154.0 stamp and match their catalogs. The
  README's title, badges, links, credits and Usage (1397 words) meet `documentation-§1`.
- **Release record.** Tags `1.0.0-release` to `2.2.0-release`, equal locally and on GitHub. The newest test
  bundle, `20261226-134104`, is 79 commits behind HEAD, which the release step refreshes.
- **Issues.** #1 to #5, all closed as `state:done`. None is `state:will-not-do`.
