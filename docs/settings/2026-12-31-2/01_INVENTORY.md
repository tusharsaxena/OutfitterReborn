# 01 - Inventory (2026-12-31, second run)

- **Addon:** Ka0s Outfitter Reborn 2.2.0, at commit `de9b346`
- **Vendored library:** LibKa0s v1.152.0
- **Standard:** v2.154.0
- **Clients:** Retail and WoW Forever
- **Follows:** `docs/settings/2026-12-31/` (closed; it had nothing to rule on)
- **Asked for by players:** nothing new. The repo has no open issue, and the CurseForge journal holds no comment on this
  addon.

This inventory starts from `docs/settings/2026-12-31/01_INVENTORY.md` (commit `c910994`), which itself starts from the full
one of 2026-12-30. It reads again only what the code changed since then can affect. Everything not listed here stands as
those two files record it.

## The standard

v2.154.0 adds one part to options-ui and changes no other: a settings page has no save box (options-ui-§36). A text row
there is AceGUI's own box. This addon draws no text row on any page, so the rule holds as it is.

## What changed since, and what the review reads in it

| Change | Commits | Reaches |
|---|---|---|
| LibKa0s v1.152.0 | `d4d5ad5` | Text rows only, back to AceGUI's own box. No row here changes |
| Debug lines and a fuller diagnostics report | `9ad509a`, `9a0960d` | The debug console only. The panel's switch for it is unchanged |
| Hyjal Summit's ids join WoW Forever's 20-player raids | `f8de3b4` | The *Instance difficulty* trigger, which is set per outfit in its own dialog, not on the panel |
| In test mode the bar follows a rescaled window | `9ea478d` | `modules/Bar.lua`, for the test session only |
| Six unused names removed | `c5a915d` to `de9b346` | nothing a player sees |

The renderer's rules are as read on 2026-12-30. `Options.lua` and `OptionsWidgets.lua` differ from that reading only in the
save box, which is out again.

## Settings rows that are new or changed

None. The rows, labels, tooltips, defaults, ranges and pages are untouched, and the addon reads the same set of settings
paths as before. `settings/OptionsSetup.lua` lost three library stand-in names, which draw nothing.

## Density

Unchanged, and nothing is over: at most 9 rows in a section and 2 sections in a tab. The table is in
`docs/settings/2026-12-31/01_INVENTORY.md`.

## Elements and knobs that are new or changed

| Element or knob | Where | Today | Kind | Reached by | Clients |
|---|---|---|---|---|---|
| Where the outfit bar stands in test mode | `modules/Bar.lua` (`testPlace`) | 8 px left of the test window, at any window scale, until the player drags either one | position | `n/a`: held for one test session and never saved. The bar's own place is `R:bar.position` | both |
| Outfits listed in the diagnostics report | `modules/Diagnostics.lua` (`MAX_OUTFITS`) | 40 | count limit | `n/a`: a support report, held to the per-list limit of debug-logging-§14 | both |

Each value under *Fixed by design* in `docs/settings-panel.md` was looked up again. All 32 rows still name code that exists,
at the value recorded, and none of their *Re-open when* events has happened.

## Baseline

`luacheck` 0 warnings, 0 errors in 218 files. Suite: Retail 1850 passed, 0 failed, 83 skipped; WoW Forever 1877 passed, 0
failed, 56 skipped. `tests/perf.lua`: 27 budget checks, 0 over, on both clients. Seed tool: 17 passed.
