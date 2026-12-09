# Notes: gap-triage consumer items and the standards refresh (2026-12-09)

Written 2026-12-09 by the LG consumer pass of the 2026-12-09 addon polish (Ka0sAddonsCommonTasks
`docs/2026-12-09-ADDON_POLISH/GAPS.md`), on `feat/2026-12-09-addon-polish`, after standard v2.129.0
and LibKa0s v1.130.0. Nothing pushed, no GitHub write. This run's own `docs/test-sim/2026-12-09/`
(ledger closed in `32f44c1`) and `docs/settings-rework/2026-12-09/` (every ledger step `done`, Finish
included, in `2ab083e`) bundles have ended, so they are frozen (documentation-§3 from v2.129.0), and
this pass records its outcomes here instead.

## Per-item outcome

Every GAPS cluster whose consumer list or member rows name OutfitterReborn, plus the *Late rows*
table. Each of the five named items was already closed by this re-vendor's adoptions
(`05_SUMMARY.md`); this pass re-read each against its consumer note and found nothing further owed.

| Gap | Consumer note for this addon | Outcome |
|---|---|---|
| G-10 | Check `settings/General.lua:136-147`: *Delete all outfits…* is a tab-wide act with a whole-object label, so it complies; optionally reword the comment that says it "follows the Outfit changes subsection" | Done by the re-vendor: `act-comment`, `41e6d71`. The act already sits after every subsection through `afterGroup` with a whole-object label (options-ui-§7, v2.129.0); both comments now say it is Behavior's whole-tab act. Comments only. |
| G-11 | Pick up the fix on re-vendor; check the bound test-mode set is value-based (set(false) while off does nothing and prints nothing); add a *Reset all settings ends test mode* test | Done by the re-vendor: `reset-test-default`, `8c1dd0c`. The composed Test mode row now carries `default = false` (OptionsComposeMaster minor 2), so the host's stamp narrows to the debug console. The bound set takes a value (`NS.Preview.Stop` on false is a silent no-op while off). `tests/test_settings.lua` pins the composed default; `tests/test_reset.lua`'s Reset all case already proved the reset ends test mode and now names the composer. |
| G-12 | `Bar.ShouldShow` (`modules/Bar.lua:181-185`) must check `Preview.IsActive()` before `visibilityAllows()` out of combat (test-sim SF-1) | Done by the re-vendor: `placement`, `5c8c88d`. Out of combat test mode sets the General visibility rule aside (preview-mode, *Placement outranks a visibility rule out of combat*); in combat the stored rule governs again and the stored value never changes. Test first in `tests/test_bar.lua` (Never and In combat, red under the old order); smoke SM-RV130-OR-1 is owed (`docs/smoke-tests.md` section 33, Result blank). This closes test-sim SF-1, which that frozen fix list left to a standard ruling. |
| G-22 | Optional cleanup: drop the hand-threaded Kit/secret members that `Kit.expose` now carries | Done by the re-vendor: `kit-expose`, `aeb98af`. `tests/run.lua` drops its four hand-threaded lines; `tests/test_secrets.lua` asserts the members reach suites. `Kit.installSecretType` is not applicable: no suite shadows `type`. |
| G-23 | Pick up kit 73; name both stores in the Documentation map's out-of-scope sentence | Done. Kit 73 arrived with the re-vendor (`655f476`), and `doc-map-stores`, `5bdee29`, names `docs/settings-rework/` beside `docs/test-sim/` (`docs/ARCHITECTURE.md:241-247`). There was no local skipDirs waiver to retire (`tests/` carries none for either store). |
| G-48 (late row) | AbsorbTracker's standard row: the simulator refusal under the unlock-is-preview Exception | Nothing owed. The addon hosts no in-game simulator (no LibKa0s-Sim host) and does not take `lockIsPreview`; its test mode is a separate switch. |

Delivered with the same re-vendor though OutfitterReborn is not named in their clusters: G-37's
settings-page StaticPopup sweep (`refuse-in-combat`, `e2155a3`), G-29's dependent-row tail
(`needs-labels`, `d133bb4`), G-47's skin tooltips (class A) and G-39's stray-row report (no stray row
here). The joined G-02 late row is a LibKa0s-Sim document fix and does not reach this addon.

No new side-findings row: none of the above leaves anything open.

## Standards refresh (`/dev-copilot:wow-revendor-standards`, this repo only)

- Standard resolved: **v2.129.0, 2026-12-09**, from the run branch
  (`https://raw.githubusercontent.com/tusharsaxena/WowAddonStandards/feat/2026-12-09-addon-polish`;
  v2.129.0 is not on `master` yet). `STANDARDS.md` plus the 32 section files its Sections list links
  were fetched with `curl -fsSL`.
- 3a, the three-place reference: the TOC `## X-Standard:` URL (`OutfitterReborn.toc:12`), the bare
  README badge (`README.md:6`) and the `CLAUDE.md` *Standards compliance (read first)* block (with
  stop-and-flag and the two-way classification) all match documentation-§6. No edit. None of them
  carries a version, and none should.
- 3b sweep: `grep -rEn '§[0-9]+\.[0-9]' . --exclude-dir=.git --exclude-dir=libs --exclude-dir=_kit
  --exclude-dir=audits --exclude-dir=reviews --exclude-dir=automated-tests` gives 959 hits, unchanged
  in kind from earlier refreshes (371 in `docs/superpowers/specs/`, 228 in `tests/`, 193 in
  `modules/`, the rest in `core/`, `docs/`, `settings/`, `defaults/`, `locales/`, `tools/` and
  `.luacheckrc`). They cite this addon's own design spec, inventory and blueprint (`design §4.4`,
  `INV §3.11`, `BP §6.9`, a bare `§2.3` meaning the design) and `docs/smoke-tests.md` sections
  (`§30.1`), not the standard; none is a retired standard citation, so none is rewritten. A range check of every `filename-§N` in the tracked tree outside `libs/`,
  `tests/_kit/` and the three frozen stores against the fetched heading counts found no out-of-range
  citation. The only unparsed forms were the `filename-§N` and `<file>-§N` placeholders
  (`CLAUDE.md:19`, line 6 of both quirks blocks, and the checklist, blueprint and design specs under
  `docs/superpowers/specs/`), which are notation, not citations. No code or config edit.
- 3c: the root set is `README.md`, `CLAUDE.md`, `DEPENDENCIES.md` and `LICENSE`. The `docs/` canonical
  trio, the five verification-and-record docs (`test-cases.md`, `performance.md`,
  `perf-analysis/README.md`, `automated-tests/README.md`, `automated-tests/RESULTS.md`) and the six
  Tier 1 docs are all present. There is no `complexity.md`, `file-index.md`, `conventions.md` or
  `agent-context.md`.
- 3d: Clients is `retail+forever` (from `roster_clients.py`), so the addon carries both
  `docs/midnight-quirks.md` and `docs/forever-quirks.md`. Each vendored block was already
  byte-identical (CR stripped) to v2.129.0's `client-quirks` and `forever-quirks`, so the refresh
  moves only the stamps, v2.127.0 -> v2.129.0. Nothing new was promoted, so nothing was pruned, and no
  own-section entry is misfiled.
- 3e: there is no `docs/agent-context.md`.
- 3f: the gate statements in `docs/testing.md` and `docs/automated-tests/README.md` (*What gates, and
  what only records*) already name the commit and release checkpoints. No edit. The
  `docs/automated-tests/RESULTS.md` lead-in is written by the runner, so this sweep does not touch it.
- 3g: `.gitattributes` carries the client pin, both shebang carve-outs and the binary markings.
  Worktree stragglers: 0, from the line-endings-§7 check command. No renormalization was run.
