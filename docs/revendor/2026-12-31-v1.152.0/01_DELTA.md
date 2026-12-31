# Delta: LibKa0s v1.151.0 -> v1.152.0

The payload comes from the tag `v1.152.0` (commit `91c9a84e`), read as git objects, never from a working tree. The tag is
local on this day.

## Base

`CLAUDE.md` named v1.151.0. Before the copy every file under `libs/LibKa0s/` matched that tag apart from line endings,
so nothing had forked.

## Per-file minors

| File | Old | New |
|---|---|---|
| `Options.lua` | 44 | 46 |
| `OptionsWidgets.lua` | 50 | 52 |
| `OptionsSaveBox.lua` | 1 | gone |
| `WidgetsSaveBox.lua` | 1 | 3 |

`LibKa0s.xml` drops the line for the file that left. No other file changed, and no icon or sound moved.

## Kit pairing

The test kit stays at revision 84, byte for byte.

## Contract changes

- **The save box is off the settings pages.** `O.SaveBox`, `O.SaveBoxState`, `O.DropSaveDrafts`, `row.saveBox` and
  `row.draftKey` are gone, and a text row is AceGUI's own box again.
- **`W.SaveBox`**, for an addon's own windows, stays. Its bottom line now shows at every UI scale.

## Blockers, fixed with this re-vendor

- The profile handler (`core/Database.lua`) no longer calls `O.DropSaveDrafts`, and the library-absent stub loses its three
  members. No settings page here makes a text box of its own, so there was no save box to undo.

## Declarations

`LibKa0s icons: all (icon browser).` and `LibKa0s forever: no.` kept. No tag was vendored between the two: v1.151.1 was
skipped here, and its save box fixes are in this release.
