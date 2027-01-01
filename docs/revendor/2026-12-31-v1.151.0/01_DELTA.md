Delta: LibKa0s v1.150.0 -> v1.151.0

Step `libka0s` of the pre-release chain, 2026-12-31. The payload comes from the tag through `git archive`. The tag is
local to `../LibKa0s` and not pushed yet: `git -C ../LibKa0s rev-parse v1.151.0^{commit}` answers
`ac03634a01ec197c50ef0867b25bd862698e7ca4`.

## Base

`grep -n '[Bb]undles' CLAUDE.md` names v1.150.0 (line 49). So did the line at the last commit that touched either payload,
`e6ad2a9` (`git log -1 -- libs/LibKa0s tests/_kit`, then `git show e6ad2a9:CLAUDE.md`).

The newest bundle, `2026-12-30-v1.150.0`, states base v1.149.0, and `e6ad2a9^:CLAUDE.md` agrees, so no correction is owed.
Every tag this addon vendored has a bundle (43 vendored, 43 recorded), so no span bundle is owed.

## Payload before the copy

`diff -rq` against `libs/LibKa0s/` and `tests/_kit/`:

- Against v1.150.0: only the undeclared `media/sounds/callout` and the ten Forever files are missing here. Nothing had
  forked, and the line endings agree.
- Against v1.151.0 (`--strip-trailing-cr`): the same, plus `LibKa0s.xml`, `Options.lua` and `OptionsWidgets.lua` differing
  and `OptionsSaveBox.lua` and `WidgetsSaveBox.lua` new. The kit is identical.

## Per-file minors

Read by the constant grep over every file `LibKa0s.xml` and `LibKa0sForever.xml` list (140 files).

| File | Old | New |
|---|---|---|
| `Options.lua` | 43 | 44 |
| `OptionsWidgets.lua` | 49 | 50 |
| `OptionsSaveBox.lua` | none | 1 |
| `WidgetsSaveBox.lua` | none | 1 |

Every other file that ships here is at the tag's minor. There is no skew.

## Test kit

Revision 84 in both tags (`Kit.VERSION`, `framework.lua:20`).

## Majors this addon looks up

Bus, Compat, Core, DebugLog, Env, IconBrowser, Item, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema, Skin, Slash,
Tooltip, Widgets. Two of them moved: Options and Widgets.

## Contract changes under those majors

From the library's `docs/api/Options/version-44.5.50.5.7.3.10.19.6.2.4.23.5.15.8.5.8.10.16.4.1.2.6.3.1.2.1-docs.md`,
diffed against the 43.5.49 document, and the `CHANGELOG.md` block v1.151.0:

- Every `dialogControl = "EditBox"` row is a save box. This addon has none
  (`grep -rn dialogControl core modules settings` finds nothing), and no settings page makes a text box of its own.
- `O.RestoreDefaults` and `O.RestoreAllDefaults` forget the unsaved text of the rows they reset. Nothing to do here.
- The host passes no `__Attach*` member.

## Blockers

What the release says a consumer owes, fixed in the same commit as the copy:

- `O.DropSaveDrafts()` when the profile is changed, copied or reset: `NS.OnProfileChanged` (`core/Database.lua`) handles all
  three and did not call it.
- The library-absent Options stub (`settings/OptionsSetup.lua`) is held to the live surface by
  `tests/test_surface_parity.lua`: it gains `SaveBox`, `SaveBoxState` and `DropSaveDrafts`.

A smoke row for the addon's text rows is not owed, because there are none. No suite pins Options 43 or OptionsWidgets 49.
The runner reads its load list from `LibKa0s.xml`; its floor (`tests/run.lua`) names the two new files.

## Declarations

- **Icons:** `all (icon browser).` kept. The player picks from the catalog in the icon browser
  (`modules/IconBrowserSetup.lua`).
- **Sounds:** no line, which means none.
- **Forever:** `no.` kept. The grep for `ForeverDB|Recipes|GatherNodes` in the addon's code finds comments only. The TOC names
  `libs\LibKa0s\LibKa0s.xml` (line 27) and not `LibKa0sForever.xml`.
- **Dead stub mirrors:** none (`__releaseChrome` has no hit).
