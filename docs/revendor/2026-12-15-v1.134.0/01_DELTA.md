Delta: LibKa0s v1.133.0 -> v1.134.0

Recorded before the copy. Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.134.0 LibKa0s testkit tools` (tag commit a7d4b3a8). The tag is LOCAL: it was cut on the library's run branch `feat/2026-12-15-fade-fold-marker` and is pushed only at the run's finalize. Run on `feat/2026-12-15-fade-fold-marker` as item FF-1 of Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/00_PLAN.md` (calls C1-C8). No owner interview: the run's plan decides adoption. This run makes no GitHub writes.

## Step 0 pre-flight

Run for this addon only. Newest single-tag bundle `2026-12-14-v1.133.0` states base v1.132.0 on line 1, which the provenance line named before its re-vendor. `ok`: no base correction is owed.

## 3a Base

- `grep -n '[Bb]undles' CLAUDE.md` printed `47:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.133.0 (MIT).`
- `git log --oneline v1.133.0..v1.134.0` in the library lists: dad7f028 (LK-FOLD), 0605e005 (LK-FADE), c3d7a6a8 (LK-REV), fda63234 (v1.134.0), c80e28ef (release gate), a7d4b3a8 (release record), after the merge of the 2026-12-13 batch.
- `diff -rq --strip-trailing-cr <v1.134.0 extract>/LibKa0s libs/LibKa0s` before the copy printed only the files listed in 3d and `media/sounds/callout` (the sound prune): the payload was v1.133.0. The base is v1.133.0.

## 3b/3c Per-file minors

| File | Old | New |
|---|---|---|
| `WidgetsFade.lua` | (new) | `FADE_MINOR = 1` |
| `WidgetsHeader.lua` | 5 | 6 |
| `WidgetsCopyWindow.lua` | 8 | 9 |
| `OptionsAppearance.lua` | 8 | 9 |
| `OptionsSkinPicker.lua` | 13 | 14 |
| `DebugLog.lua` | 24 | 25 |
| `ExportWindow.lua` | 1 | 2 |
| `PerfPanel.lua` | 14 | 15 |
| `SimPanelRender.lua` | 7 | 8 |
| `IconBrowser.lua` | 4 | 5 |
| `WaypointArrow.lua` | 4 | 5 |

`LibKa0s.xml` gains `WidgetsFade.lua`. No file removed, none behind: no cross-major skew.

## 3d Diffs

Before the copy the two diffs printed the eleven files above, `LibKa0s.xml`, `Only in <extract>: WidgetsFade.lua`, the `media/sounds/callout` line, and kit `README.md`, `framework.lua`, `mock_base.lua`. After the copy and before the prune, `diff -rq --strip-trailing-cr` and `diff -rq` of both payloads printed nothing.

## 3e Consumption

Moved majors looked up here: Widgets (`core/WidgetsSetup.lua`), Options (`settings/OptionsSetup.lua`), DebugLog (`core/DebugLogSetup.lua`), Perf (`core/PerfSetup.lua`, the perf panel), IconBrowser (`modules/IconBrowserSetup.lua`). Not consumed: Sim, ExportWindow, WaypointArrow.

## 3f Kit

`Kit.VERSION` 75 -> 76 (`tests/_kit/framework.lua:20`); `mock_base` sets `LIBKA0S_FADE_MODE = "instant"`. Both payloads move in one commit; the pairing rule holds by construction. No suite here pins `KIT_VERSION`.

## 3g Contract delta

- The library's windows (debug console, copy window, perf panel, icon browser and skin picker) fade, and their `IsShown` answers are logical. Host reads: `core/PerfSetup.lua:62` (`not NS.DebugLog:IsShown()` then `Show`): a show during a fade-out reverses it, which is right. No other host site reads a library window's shown state right after a hide.

### Blockers

- **`LibKa0s-Options-1.0` gained `FadeRows`** (OptionsAppearance minor 9). `tests/test_surface_parity.lua`'s Options stub parity went red: `FadeRows is missing (live: function)`. Fixed in the re-vendor commit: `settings/OptionsSetup.lua`'s library-absent stub gains `Helpers.FadeRows = function() return {} end`, a hollow composer like the others.

### Re-pins

None: no suite here pins a moved minor, `MODULES` entry or the kit revision.

## 3h Span

The v1.133.0 bundle recorded the newest vendored tag; nothing unrecorded.

## 3i Icons

`LibKa0s icons: all (icon browser).` kept under the provenance line. The prune keeps every icon and removes `media/sounds/callout` (362 files; no `LibKa0s sounds:` line). README credits unchanged.

## 3j Tests over the icon folder

Unchanged since v1.133.0, all holding under `all`. No blocker.

## Dead stub mirrors

`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing. No README provenance line.
