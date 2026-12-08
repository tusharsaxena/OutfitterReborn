# 04 — Technical design: closing the 2026-12-08 deviations

This design is keyed to the IDs in `02_DEVIATIONS.md`. The four roots are small and mostly
independent. Three touch docs only (OR-15, OR-16, OR-18). The fourth (OR-17 and OR-17a) touches code
in three files, and one of its branches waits on an owner choice.

## OR-15: `docs/forever-probes.md` (documentation-§3, Tier 2)

**Shape.** Create `docs/forever-probes.md` in the shape documentation-§3 gives the sheet: one entry per
unanswered probe, in probe-number order, starting with **P14, P17, P18, P25, P27**. Each entry has five
lines:

- **What to run.** There is no `probe` verb (slash-commands-§2 owes one only to an addon that ships an
  in-game probe), so give the steps, taken from the `smoke-tests.md` §14–18 row that checks the value
  today.
- **What to read.** The value or behavior to watch, for example "the bonus keys a Forever item with
  spell damage carries" for P14.
- **The safe default.** What the code assumes until the answer lands, quoting the constant at the
  `-- PROBE Pn` site by symbol, never by line: `STAT_KEYS` in `modules/ItemStats.lua`,
  `DIFFICULTY_GROUPS` in `defaults/TriggerData.lua`, the Classic battleground ids in
  `defaults/Zones.lua`, and `SIDE_TAB_ICON_SIZE` and `MODE_TAB_W/H/GAP` in `modules/Dock.lua` and
  `modules/Sheet.lua`.
- **Where it is used.** The modules that read the value.
- **`Result:`**, left blank. Only the owner fills it, with the date and the client build. An agent
  never writes a result.

**Wiring.**

- Add a row to the hub's `### Conditional` table: `forever-probes.md` | Present | "Clients includes
  Forever, and the probes P14, P17, P18, P25 and P27 are unanswered".
- In `known-limitations.md`, replace the *Open probes* bullet's list with one link to the sheet.
- Point the hub's Overview sentence ("a value an open probe has still to confirm …") at the sheet.
- Make each `smoke-tests.md` row that settles a probe name the sheet as the place the result is
  recorded.
- The own section of `forever-quirks.md` gets one line citing the sheet (forever-quirks-§1). An
  answered probe stays on the sheet as its record, and an answer that contradicts the default becomes an
  entry in that own section.

**Risk.** None to code. The one trap is an agent filling a `Result:` line from a smoke row it marked
itself. The plan step says so explicitly.

## OR-16: the per-client feature table's home (clients-§4)

**Shape.** Move `### Per-client features` and its table, the paragraph above it and the two-line
note below it, from the hub's Overview into `docs/module-map.md`, as its own section after the file
table. Leave Overview its clients statement (the addon serves both clients from one codebase, and the
client is asked in one place). Extend the hub's *Module Map* summary to name the table beside the
link: "… is [`module-map.md`](module-map.md), with the per-client feature table."

**Ripple.** Search the repo for links to `ARCHITECTURE.md#per-client-features`, for example from
`CLAUDE.md`, `scope.md` or `smoke-tests.md`, and repoint each one. The move also drops the hub by about
35 lines.

## OR-17 and OR-17a: the bare `C_Timer.After` (slash-commands-§7, v2.127.0)

**OR-17a first. It is unconditional and mechanical.**

- In `core/SkinSetup.lua` (`NS.MaybeShowSkinNotice`), delete the `elseif … C_Timer.After` branch.
  When `NS.addon` has no `ScheduleTimer`, the retry is not armed, and the next
  `PLAYER_ENTERING_WORLD` or profile event shows the notice anyway.
- In `modules/OutfitMenu.lua` (`setTitle`), delete the `else C_Timer.After` branch. Without AceTimer
  the title is updated at once, through the same gated call.
- If a degraded build must keep the delay, arm `C_Timer.NewTimer` instead, keep the handle in a module
  local, and cancel it in the module's `Suspend`.
- `tests/test_disabled.lua:297` already names the mutation for the skin retry. Add the matching
  `-- red under:` for the title delay if a case covers it.

**OR-17 needs an owner choice. The tension is in the standard.**

- §7's *What MUST survive* keeps the settings panel body live while the addon is disabled.
- The same section's v2.127.0 timer bullet requires every callback that can fire after a stand-down
  to be on a cancelable timer canceled at stand-down.
- The Options library's drag throttle is panel-body machinery. The write it completes is the player's
  drag, which §7 explicitly does not count as a game-event write.
- `settings/OptionsSetup.lua:57-59` already says why it is on `C_Timer.After`: canceling it would
  strand the library's `armed` flag.

There are two compliant shapes:

- **(a) Cancelable and canceled.** Keep a `C_Timer.NewTimer` handle in `OptionsSetup`, and cancel it
  from a host hook the stand-down calls. This is only safe if the library resets its own `armed` flag
  when the scheduled call never comes. Check `LibKa0s-Options-1.0`'s throttle at the vendored tag
  first. If it cannot recover, (a) needs an upstream LibKa0s issue (a `cancel` hook on the throttle,
  or a throttle that tolerates a dropped callback) and waits for that minor.
- **(b) Ratified.** Add a `## Documented deviations` row:
  - Rule: `slash-commands-§7` (the v2.127.0 one-shot timer bullet).
  - What differs: the Options drag throttle's `scheduleTimer` arms `C_Timer.After`, which can fire
    after a stand-down that lands mid-drag.
  - Why: the panel body is SETUP and survives (§7, *What MUST survive*), the callback completes the
    player's own drag, and a cancel would strand the widget's `armed` flag.
  - Decided: the owner's date.
  - Re-check trigger: "slash-commands-§7 names panel-body timers, or the Options throttle tolerates a
    canceled callback".

**Recommendation:** (b) now, plus the upstream note below, because (a) depends on library behavior
this repo does not own. Either way, add no `-- red under:` case asserting the throttle's survival.
The suite's step 4 (`no timer armed`) reads the kit's recorded timers, and the throttle is only armed
during a drag the suite does not perform.

## OR-18: re-cite `DEV-TAINT-QS-CLICK` (audit-review-history)

**Shape.** This is a cell edit, not a new decision. The Rule cell becomes "`events-frames-taint-§10`
(anti-pattern #131; `skinning-§7` *No taint*, applied addon-wide in Taint Notes)". What differs, Why,
Decided and the re-check trigger stay word for word: the owner's 2026-11-29 ruling is what ratifies the
row, and the rule it departs from is now named precisely.

**Ripple.** The same re-citation in:

- `docs/taint.md` (the click-to-open paragraph);
- `docs/known-limitations.md` (the workaround entry);
- the header comment of `modules/QuickSlots.lua` (the F-001 / #4 note at the top of the file and the
  `postClick` comment).

These are comment-only edits in the code, with no behavior change. Also add a one-line comment on
issue #4 noting that the governing rule is now events-frames-taint-§10. That is a comment on an
existing issue, not a new one.

## Ordering and risk

- **No ordering constraints.** OR-15, OR-16 and OR-18 are doc commits. OR-17a is a two-site code
  change covered by the existing suite. OR-17 waits on the owner's (a)/(b) choice.
- **Gates.** Every code commit runs `lua tests/run.lua` (both kit profiles) and `luacheck .`
  (testing-§4). The doc commits are inside the same gate because `test_toc_paths`, `test_eol` and the
  vendor-sync suite read docs and comments.
- **Line endings.** The repo pins CRLF. New docs (`forever-probes.md`) must land CRLF so the next
  `test_eol` run stays at 0.

## Upstream notes (for the next WowAddonStandards harvest, not deviations here)

- **slash-commands-§7: the timer bullet against *What MUST survive*.** The v2.127.0 one-shot timer
  bullet does not say whether a timer that belongs to the settings panel body, which survives by rule
  and serves the player's own writes, must be canceled at stand-down. Outfitter Reborn's
  `scheduleTimer` is the measured instance. A carve-out or a ruling would settle it collection-wide.
- **AUDIT.md, the clients check, and where the per-client table lives.** The check reads "
  `docs/ARCHITECTURE.md` carries the per-client feature table (or `docs/module-map.md` does …)", which
  passes a table placed under Overview. clients-§4's text places it in *Module Map*. Aligning the check
  to the section would make OR-16-shaped placements findable without reading the hub.
