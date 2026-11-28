# 05 — Execution plan: 2026-11-29 audit remediation

This is the hand-off to a separate remediation engagement. Each step names the deviation IDs it
closes, and the figures match `02_DEVIATIONS.md`: **6 roots, 9 entries in all, 4 MUST roots, 7 MUST
entries.**

Gate after each sprint (root `CLAUDE.md`):
`~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua`,
`KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua`,
`~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` (0/0), and `python3 -m pytest -q tools/seeds`.

Baseline at `f36e745`: 1635/0/50 (Retail) and 1631/0/54 (Forever), lint 0/0 over 209 files.

Never stage, commit or push without the owner's instruction, and do not bump the version.

## Sprint 1 — the two Mediums (code and suite)

- [ ] **S1.1 (OR-10, OR-10a, OR-10c)** `modules/Broker.lua`.
  - Move the overlay's `PLAYER_REGEN_DISABLED` off the raw `o:RegisterEvent` (`:285`) onto
    `NS.SafeRegisterEvent(…, NS.rejectedEvents)`, armed after the build and in `Broker.Resume`.
  - In `Broker.Suspend`, unregister it beside the queued hide, call `stopWatch()`, and close a
    broker-owned hover menu.
- [ ] **S1.2 (OR-10b)** `tests/test_disabled.lua`.
  - Hover the Outfits object once in `scene()` while enabled, so `OutfitterRebornBrokerClick` is in
    `R_on`.
  - Add `-- red under: Broker.Suspend without the overlay's UnregisterEvent` to step 3.
  - Run step 3 once against the unfixed `Broker.Suspend` to prove it goes red, then restore the fix.
  - Commit together with S1.1.
- [ ] **S1.3 (OR-13)** `core/SkinSetup.lua`.
  - Replace `onPreview = previewSkin` (`:308`) with a module-level
    `preview = { mode = "test", enter, exit, isActive, isShown }`, on `NS.Preview.Start`/`Stop`,
    `NS.Preview.IsActive` and `NS.Dock.IsShown`.
  - Delete `previewSkin` and update the header paragraph (`:274-277`).
- [ ] **S1.4 (OR-13)** `tests/test_skinsetup.lua`. Add five cases: auto-enter on a fresh show, the eye
  toggle, the restore on every close route, already-on stays on, and a start refused in combat.
  Mark the first with `-- red under: onPreview in place of spec.preview`.
- [ ] **S1.5 (OR-13)** `docs/smoke-tests.md`. Add one owner step: with the bar and window hidden, run
  `/or skin`. The bar and window fill with samples under the test strip. The eye turns them off and
  on. Apply, X and Escape each put things back as they were.
- [ ] Run the gate on both profiles.

## Sprint 2 — docs (doc-only, Low)

- [ ] **S2.1 (OR-12)** `docs/ARCHITECTURE.md:393`. Restate the `forever-quirks.md` trigger cell
  without "its own section holds none yet".
- [ ] **S2.2 (OR-11)** `docs/ARCHITECTURE.md:429`. Cite `modules/Window.lua`, `NS.HeaderButtons` and
  `modules/Dock.lua`, `canDrag`, with no line numbers.
- [ ] **S2.3 (OR-11)** `docs/forever-quirks.md:210-211`. Pin
  `wow-ui-source@d9c22e3:Interface/AddOns/Blizzard_FrameXML/Camelot/EquipmentFlyout.lua:304-307`
  and `:648`, re-reading both at the pin first.
- [ ] **S2.4 (OR-14)** Move `## Frame layering`'s body (`docs/ARCHITECTURE.md:218-322`) out of the
  hub:
  - the docked-surface layering goes to `docs/data-flow.md`;
  - *Window chrome* goes to a Tier 3 `docs/window-chrome.md`, registered under
    `### Addon-specific`;
  - the hub keeps a summary pointing at `NS.Constants.LAYERS` and one link per moved block.
  - Target: the hub under about 400 lines (`wc -l`).
- [ ] **S2.5** Run `/dev-copilot:sync-docs` over the Sprint 1 changes (module map, settings panel,
  known limitations), then re-run the Documentation map reconciliation in `03_EVIDENCE.md` §E1. It
  should give 25 of 25 if S2.4 adds `window-chrome.md`.

## Sprint 3 — config (Info)

- [ ] **S3.1 (OR-08)** `.pkgmeta`: add `.pytest_cache` with a comment, and comment out the `.claude`
  line. Update `tests/test_packaging.lua` if it pins the list. Re-run the three packaging loops from
  `03_EVIDENCE.md` §D2. (b) should print only `.git`, and (c) should print nothing.

## Not in this plan

- The 13 register rows are accepted, and none has a fired trigger.
- LibKa0s#92 (the Tooltip-1.0 adoption) is owed at adoption, not graded.
- The 115-commit-old complexity record is refreshed by the **release** run that cuts 1.1.0, not by
  this plan (automated-tests: the checkpoint is release). That run's `ANALYSIS.md` also owes
  `## Preview and simulation data` (preview-mode, *Kept current at every release*), because the
  addon has a test mode.
