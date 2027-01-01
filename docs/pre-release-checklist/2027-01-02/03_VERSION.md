# OutfitterReborn: version, 2027-01-02

- Base: 2.2.0
- Released as: **2.3.0** (minor), in 562588dd. The owner confirmed it on 2027-01-02.
- Set by:
  - 9645432 RV-OR: re-vendor LibKa0s v1.148.0 and add Tool window scale
  - aef0021 SIM-OR: test mode can hold a full list or an empty one
  - 7968bb9 Add a scale and an opacity for the outfit window
  - f8de3b4 Seeds (forever): add Hyjal Summit's ids to the 20 player raids (1.60.1.71619)

The whole proposal is in the ready record: `git show 562588dd^:docs/pre-release-checklist/2027-01-02/03_VERSION.md`.

## Release notes, as they stand in the README

- Added Outfit window scale (0.5 to 2) and Outfit window opacity (20% to 100%) under Outfit Window → Character sheet; the window looks as it did until you move one
- Added Tool window scale under General → Window, which sizes the debug console and the copy, performance, icon and skin picker windows without touching the outfit bar
- On WoW Forever, the Instance Difficulty trigger's *Equip in 20 player raids* now covers Hyjal Summit
- Long outfit and item names in the outfit window now end in an ellipsis instead of wrapping over the rows around them
- The debug console now says why an outfit went on, waited or stayed off, and `/or diagnostics` shows your real settings, where it used to list every one as empty
