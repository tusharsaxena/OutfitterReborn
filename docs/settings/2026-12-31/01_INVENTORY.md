# 01 - Inventory (2026-12-31)

- **Addon:** Ka0s Outfitter Reborn 2.2.0, at commit `c910994`
- **Vendored library:** LibKa0s v1.151.0
- **Standard:** v2.153.1
- **Clients:** Retail and WoW Forever
- **Follows:** `docs/settings/2026-12-30/` (closed; all seven of its decisions were ruled in and built)
- **Asked for by players:** nothing new.

This inventory starts from `docs/settings/2026-12-30/01_INVENTORY.md` (commit `ab7dd79`). It reads again only what the code
changed since then can affect. Everything not listed here stands as that file records it. The standard is the same version,
so its rules read the same.

## What changed since, and what the review reads in it

| Change | Commits | Reaches |
|---|---|---|
| LibKa0s v1.151.0 | `8bedca1` | Text rows only: a text box gains a Save button and keeps unsaved text. This addon draws no text row, so no row changes. A profile change drops unsaved text (`core/Database.lua`) |
| Test mode can hold a full or an empty list | `aef0021` | `/or test full` and `/or test empty`, for the session only |
| The diagnostics report fills in over a few frames | `31efb4d` | The library's pace, 50 lines a frame |
| A long name stays on one line in the outfit window | `abc1254` | The window's rows |
| Five unused names removed | `2e03d51` to `d580306` | nothing a player sees |
| The settings review of 2026-12-30 | `7968bb9` to `a4bb4fd` | the rows below |

The renderer's rules are as read on 2026-12-30: `OptionsSaveBox.lua` adds none.

## Settings rows that are new or changed

*Label chars* counts characters. Every row of the addon's own on the three pages now also says its default.

| Page | Tab | Section | Path | Label | Label chars | Default | Range | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|
| General | Master controls | (none) | `scale` | Master scale (its note is new) | 12 | 1 | 0.5/2/0.05 | `modules/Bar.lua` | outfit bar |
| General | Behavior | Tooltips | `tooltip.compare` | Compare items with your outfits (tooltip) | 31 | true | | `modules/Tooltips_Compare.lua` | item tooltips |
| General | Behavior | Outfit changes | `equip.muteSounds` | Mute sounds while changing outfits | 34 | true | | `modules/Equip.lua` | sound |
| General | Behavior | Outfit changes | `equip.announceKeys` | Announce outfits worn by key binding | 36 | true | | `core/LauncherSetup.lua` | on-screen notice |
| Outfit Bar | General | (none) | `bar.shown`, `bar.combatAlpha` | the tab's name is new | | as before | | `modules/Bar.lua` | outfit bar |
| Outfit Bar | Layout | (none) | `bar.layout.perLine` | Maximum icons per line (0 = no limit) | 37 | 0 | 0/20/1 | `modules/Bar.lua` | outfit bar |
| Outfit Bar | Layout | (none) | `bar.layout.growH` | Horizontal growth direction | 27 | auto | three choices | `modules/Bar.lua` | outfit bar |
| Outfit Bar | Layout | (none) | `bar.layout.growV` | Vertical growth direction | 25 | auto | three choices | `modules/Bar.lua` | outfit bar |
| Outfit Window | Character sheet | Outfit window | `window.dockGap` | Window spacing (px) | 19 | 0 | 0/40/1 | `modules/Dock.lua` | outfit window |
| Outfit Window | Character sheet | Outfit window | `window.scale` (new) | Outfit window scale | 19 | 1.25 | 0.5/2/0.05 | `modules/Window.lua`, `modules/Dock.lua` | outfit window |
| Outfit Window | Character sheet | Outfit window | `window.opacity` (new) | Outfit window opacity | 21 | 1 | 0.2/1/0.05 | `modules/Window.lua`, `modules/Dock.lua` | outfit window |
| Outfit Window | Character sheet | Item flyouts | `quickSlots.enabled` | Sort the flyout, leave out worn items | 37 | true | | `modules/QuickSlots.lua` | item flyout |
| Outfit Window | Character sheet | Item flyouts | `window.drawer` | Show flyout arrows and open outward | 35 | true | | `modules/QuickSlots.lua` | item flyout |

Neither new row is read on a hot path. The scale is read when the window is shown or the row changes; so is the opacity,
and each fade-in ends at it. Test mode's window, standing alone, uses the scale it already wears.

## Density

| Page > tab | Sections | Rows per section |
|---|---|---|
| General > Master controls | 1 | 8 |
| General > Behavior | 2 | 2, 4 |
| General > Window | 1 | 4 |
| Outfit Bar > General | 1 | 2 |
| Outfit Bar > Layout | 1 | 7 |
| Outfit Bar > Icons | 2 | 2, 7 |
| Outfit Bar > Labels | 2 | 1, 9 |
| Outfit Bar > Frame | 2 | 3, 7 |
| Outfit Window > Character sheet | 2 | 5, 2 |
| Outfit Window > List | 2 | 3, 3 |

Nothing is over.

## Elements and knobs that are new or changed

`F` is a row under *Fixed by design* in `docs/settings-panel.md`.

| Element or knob | Where | Today | Kind | Reached by | Clients |
|---|---|---|---|---|---|
| Outfit window scale | `modules/Window.lua` (`Win.Scale`) | 1.25 | size | `R:window.scale` | both |
| Outfit window opacity | `modules/Window.lua` (`Win.Opacity`) | 100% | size | `R:window.opacity` | both |
| Long names in the window's rows | `modules/Window_Rows.lua` | one line, with an ellipsis | geometry | `F`, the outfit window width | both |
| The sample list test mode holds | `modules/Preview.lua` (`Preview.Hold`) | the usual set, full or empty | what shows | `n/a`: a check for one test session, kept nowhere. The setting is `R:state.testMode` | both |
| Pace of a long diagnostics report | `core/DebugLogSetup.lua` (`stepReports`) | on, at the library's pace | interval | `n/a`: the library owns the pace | both |
| The 37 elements marked `SC-2` or OR-23 on 2026-12-30 | `docs/settings-panel.md` | as recorded | | `F` | as recorded |

## Baseline

`luacheck` 0 warnings, 0 errors in 217 files. Suite: Retail 1815 passed, 0 failed, 83 skipped; WoW Forever 1842 passed, 0
failed, 56 skipped. `tests/perf.lua`: 27 budget checks, 0 over, on both clients. `/or list` prints two more lines, one for each new
setting, so its ceiling was raised to match (`c910994`). Seed tool: 17 passed.
