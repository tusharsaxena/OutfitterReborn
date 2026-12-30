# 04 — Technical design: closing the 2026-12-30 deviations

Five independent changes. OR-19, OR-22 and OR-23 touch the TOC's comments and docs. OR-20 and OR-21 touch
code. No migration, no saved-data change.

## OR-19: load-order notes

- **Before.** 14 module lines rely on order with no note, under a header that says otherwise.
- **After.**
  - One `# LOAD-BEARING:` comment above the first line of each dependent group, naming what is read, where it
    comes from and every file in the group: Inventory_Lists, Outfits_Seed, OutfitStack_Watch, States_Zone, the
    four dialogs, the three bar files, the three quick-slot files. `Dialog_TriggerFields.lua` sits between two
    dialogs and reads nothing at file scope, so the dialog note names the four that do.
  - The Bar note also names `NS.Outfits`, which `Bar_Buttons.lua` reads.
  - `tests/test_loadorder.lua` pins each note, and that each provider precedes its readers.
  - `docs/module-map.md` gains the matching rows in its load-order table.
- **Risk.** None at runtime: comments, a test and a doc.

## OR-20: diagnostics in steps

- **Before.** `/or diagnostics` writes all 119 lines in the verb's frame.
- **After.** `stepReports = true` in the descriptor in `core/DebugLogSetup.lua`. The header and the chat
  pointer come at once, and the library writes the rest at up to 50 lines a frame. `standDown` in
  `core/LifecycleSetup.lua` calls `NS.DebugLog:CancelReport()`, and the library-absent stub gains
  `CancelReport = function() return 0 end`. `D:Report` takes the same path for any other long report.
- **Tests.** Cases that read the console straight after a run must let the fill finish first
  (`tests/test_diagnostics.lua`, `tests/test_disabled.lua`, the surface-parity list and the
  `reportDiagnostics` check in `tests/perf.lua`, whose line ceiling falls to the first frame's count). Add a
  case that a stand-down during a fill leaves no timer armed.
- **Docs.** Remove the *Watch* bullet in `docs/performance.md`. Add a smoke row with a blank Result.
- **Risk.** Low. *Copy* writes the remaining lines first, so a copied report is still whole.

## OR-21: the search on the library's stepper

- **Before.** A host timer resumes the search every frame, combat included. *High speed* takes up to 12 ms a
  frame with no recorded decision.
- **After.**
  - `GA.Start` builds a `LibKa0s-Stepper-1.0` stepper whose step resumes the coroutine, and `GA.Stop` cancels
    it. The host timer and its AceTimer target go. The search waits during combat and resumes after it, which
    is the library's default.
  - *High speed* keeps up to three resumes a frame, with a `## Documented deviations` row citing
    `performance-§13`: 12 ms, still under the 16 ms frame, only when the player ticks the box. Re-check
    trigger: a report of stutter with *High speed* on.
  - With the library absent, the search ends through its existing error path (`job.fail`).
- **Tests.** The two resume-budget cases and the cancel and stand-down cases in `tests/test_optimize.lua`
  move from the ticker to the stepper. Add a combat pause case and a high-speed check in `tests/perf.lua`.
- **Alternative.** Drop *High speed* to one step a frame and remove the checkbox. No register row is then
  needed, but a complex rebuild takes about three times as long for players who use the box.
- **Risk.** Moderate for its size: the search must still deliver exactly once on finish, cancel, error and
  stand-down. A search also takes longer if a fight starts.

## OR-22: the documentation map

- **Before.** The frozen-store paragraph misses one store and names one that does not exist and a retired
  command.
- **After.** It names only the stores the repo has, `docs/pre-release-checklist/` included (with
  `/dev-copilot:wow-release-checklist` as its writer), and calls `docs/settings-rework/` an older store kept as
  history.

## OR-23: the fixed-by-design register

- **Before.** `docs/settings-panel.md` ends at `## Not settings`.
- **After.** It ends in `## Fixed by design`, one table with the six required columns. A yes to OR-23 is the
  owner's ruling on these rows, and the *Ruled* cell cites it:

| Element | Where | Fixed value | Why | Re-open when |
|---|---|---|---|---|
| Height and count of the outfit window's rows | `modules/Window_Rows.lua` `Rows` | 18 px, 14 rows | The window is docked to the character sheet and sized to it (complex window geometry) | A player asks for denser or larger rows |
| Outfit bar's own scale | `modules/Bar.lua` `Bar.BASE_SCALE` | 1.25 | The owner's figure of 2026-11-09, and the base that *Master scale* multiplies | *Master scale* stops reaching the bar |
| How often mount and swim state is checked | `modules/States.lua` `POLL_PERIOD` | 0.5 seconds | It has no meaning to a player, and faster costs time every frame | The client gains an event for both |
| Wait before the addon starts after login | `modules/Outfits_Seed.lua` `LOAD_DELAY` | 1 second | It keeps the first pass over the outfits out of the login frames, and has no meaning to a player | The pass moves to the library's idle queue |

- Two fixed values are left out because a player might want them changed: the bar's 0.5 second hover fade, and
  the outfit window's own 1.25 scale, which *Master scale* does not reach. They belong to the settings coverage
  run, which may add rows or turn any of these into settings.
