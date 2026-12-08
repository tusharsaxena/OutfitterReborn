# 05 — Execution plan: the 2026-12-08 audit remediation

This plan is keyed to `02_DEVIATIONS.md` and is the hand-off to a separate remediation engagement. It
covers **4 roots and 1 dependent: 4 Low, 1 Info, and 5 MUST failures counting the dependent.**

- **One sprint.** Every step is small.
- **Each step lists its own gate.** `ka0s-bounded lua tests/run.lua` under both kit profiles plus
  `ka0s-bounded luacheck .` gates every commit (testing-§4).
- **Line endings.** New and edited files stay CRLF (the repo's pin, line-endings-§2).

## Sprint 1

| # | Step | IDs | Done when |
|---|---|---|---|
| 1.1 | Write `docs/forever-probes.md` with one entry each for P14, P17, P18, P25 and P27. Each entry has: what to run (steps, from `smoke-tests.md` §14–18), what to read, the safe default (cited by symbol at the `-- PROBE Pn` site), where it is used, and a **blank** `Result:` line. The builder never fills a result. | OR-15 | The file exists, has five entries and five empty `Result:` lines, and is CRLF (`tr -dc '\r' < docs/forever-probes.md \| wc -c` equals the LF count) |
| 1.2 | Register it: add the `forever-probes.md` row to `docs/ARCHITECTURE.md` → `### Conditional` with its trigger. Repoint `known-limitations.md`'s *Open probes* bullet, the hub Overview's probe sentence, the probe rows in `smoke-tests.md`, and one line in `forever-quirks.md`'s own section (outside the vendored markers) at the sheet. | OR-15 | The Documentation map covers 26 of 26 live `.md` files (re-run 03 §E1). The vendored blocks are still identical to v2.127.0 (re-run 03 §E2) |
| 1.3 | Move `### Per-client features`, its paragraph, table and trailing note, from the hub's Overview into `docs/module-map.md`. Name the table in the hub's *Module Map* summary beside the link. Repoint any `#per-client-features` anchor. | OR-16 | `grep -n 'Per-client features' docs/ARCHITECTURE.md` hits only the summary sentence, and `docs/module-map.md` carries the table |
| 1.4 | Delete the AceTimer-less `C_Timer.After` fallbacks in `core/SkinSetup.lua` (`NS.MaybeShowSkinNotice`) and `modules/OutfitMenu.lua` (`setTitle`), or move them onto a `C_Timer.NewTimer` handle canceled in `Suspend`. | OR-17a | `loadlist \| xargs grep -n 'C_Timer\.After('` hits `settings/OptionsSetup.lua` alone. Both suites and lint are green |
| 1.5 | **Owner decision first.** Either (a) arm the Options drag throttle on a cancelable handle canceled at stand-down, after confirming that the vendored `LibKa0s-Options-1.0` throttle recovers its `armed` flag (otherwise file a LibKa0s issue and park the step), or (b) add the `## Documented deviations` row from 04 (Rule `slash-commands-§7`, the panel-body reason, the owner's Decided date, the re-check trigger). Do **not** open an addon issue for an adoption decline. Record any decline in the register or in the owner's review list. | OR-17 | (a): no bare `C_Timer.After` is left in the load list, and the suites are green. (b): the row is in the register, and the comment at `settings/OptionsSetup.lua:57-59` cites it |
| 1.6 | Re-cite `DEV-TAINT-QS-CLICK`: change the Rule cell to `events-frames-taint-§10` (anti-pattern #131; `skinning-§7` *No taint*), and leave every other cell word for word. Make the same re-citation in `docs/taint.md`, `docs/known-limitations.md` and the header and `postClick` comments of `modules/QuickSlots.lua` (comments only). | OR-18 | `grep -n 'events-frames-taint-§10' docs/ARCHITECTURE.md` hits the row. Lint and suites are green (`test_toc_paths` and vendor-sync unaffected) |
| 1.7 | Re-run the mechanical checks this bundle recorded, all through `ka0s-bounded`: lint, both suites, the complexity suite, the line-ending (e) loop, the packaging block, both `diff -r` runs, and the Documentation map count. | all | Each matches 03 or improves on it. The tally for the next audit is 0 open roots |

## Not in this plan (deliberately)

- **Issue #4 and `DEV-TAINT-QS-CLICK`'s substance.** The click-to-open taint is a ratified owner
  decline with a High-impact consequence. This plan only re-cites its rule (1.6). Picking up #4, the
  review's F-001 fix (dropping the forced open and close), or running smoke T-1 is the owner's call,
  and either one trips the row's re-check trigger.
- **The re-vendor to `LibKa0s v1.128.0`.** That is a scheduling question. The vendored v1.124.1 is
  whole and undrifted (03 §B1).
- **The `TooltipBlock` adoption.** It is owed at adoption, ungraded, and collected in 02's
  *Owed at adoption* table for the owner's review. No issue is filed.
- **The stale automated-test bundle (137 commits behind).** That record is refreshed at release
  (automated-tests-§6), and no release has been cut.
