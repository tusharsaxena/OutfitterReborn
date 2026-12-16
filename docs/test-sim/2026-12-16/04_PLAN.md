# Test and sim mode re-look, 2026-12-16: the plan and ledger

Phase 2b of `/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.31.2), on branch
`feat/2026-12-16-pre-release` (the pre-release run's branch, which takes precedence over a new
`feat/<date>-test-sim`). Files 01 to 03 are frozen from approval on (`2b18838`); only the ledger below moves.

## Approved rows

From `03_FIX_LIST.md`, *Owner approval* (the owner's request relayed by the pre-release run):

| Row | Priority | Closes | What |
|---|---|---|---|
| TS-1 | P3 | GT1, GT2, GT3 | A case in `tests/test_fade.lua`, in the library's live fade mode: test mode on a hidden bar fades in with its strip; when test mode ends the bar fades out still showing the samples and the strip; a restart during the fade-out reverses it under the strip. Smoke row TSM-OR-10 |
| TS-2 | P3 | GT4 | A case in `tests/test_fade.lua`: the bar dismissed during test mode (`Bar.SetTestShown(false)`, what `/or bar hide` reaches) fades out under its strip with test mode still on; shown again it fades in with the strip, and `bar.shown` is never written. Smoke row TSM-OR-11 |
| TS-3 | P3 | GT6, GT7 | A case in `tests/test_fade.lua`: test mode's alone window fades in with its strip and hides at once when test mode ends, its fader being secure. Smoke row TSM-OR-12 |

## The owner's answers

"update test/sim mode data (we'll be releasing changes soon) for all addons that support it". The open
decisions were left to Claude and are recorded in `03_FIX_LIST.md`, *Calls made*.

## Claude's calls during execution

- **The test-mode cases build their own scene** (`testModeBar` in `tests/test_fade.lua`): `bar_scene.lua`'s
  `scene` fakes `NS.Preview`, and the rows ask for the real `NS.Preview.Start`/`Stop` and the seven real
  samples. The scene is test_preview's (the geared scenario, the engine and the bar resumed, the paint
  recorder) plus the library's `FadeMode("live")`; each case loads a fresh instance, so the suite stands
  alone under `--jobs auto`. TS-3 uses `tests/dock_scene.lua` as the fix list names, with UIParent laid out
  so the alone spot has a screen top.
- **TS-1's last assertion is the bar down, not the strip's own flag.** The fix list's sketch ended on "the
  strip's flag dropped". It does not drop: `hideFrames` (`modules/Bar.lua:393-401`) runs while the bar is
  still fading, and nothing runs it again once the fade-out ends, so the strip keeps its own shown flag under
  a hidden parent until the next `Refresh`, which sets it before every show either way. Nothing draws: the
  strip is the bar's child. The case asserts what the player sees, the bar hidden and logically hidden.
  The comment at `modules/Bar.lua:398-399` ("its own flag drops once the bar is down") overstates it:
  side finding SF-4 below, left alone.
- **Red first, in a scratch copy.** All three cases are additive pins, green before any code change, as the
  fix list expected. Each was seen red in a scratch copy of the tree (never the repo), run through a
  scratch runner holding `test_fade` alone:
  - TS-1 and TS-2 under `hideFrames`' pre-FF-2 `if bar.strip then bar.strip:Hide() end` ("the samples
    fade out unmarked", "the dismissed samples fade out unmarked"), and under a plain `bar:Hide()` in
    place of `NS.FadeHide(bar)` (no fade-out).
  - TS-3 under `NS.Fader(win, {})` in `Dock.build` ("the alone window waited on a fade-out (got out)"),
    beside the existing docked-window case.

## Left for later

| Row | Why |
|---|---|
| TS-4 (P3) | DEFERRED in `03_FIX_LIST.md`: a code change of the marker's form, reversing the fade/fold run's call B2, and it would re-open signed-off smoke rows |
| TS-5 (P2) | DEFERRED, carried from 2026-12-14: an in-game simulator reverses owner ruling H18 |
| CO-1 to CO-5 | DEFERRED carry-overs from `docs/test-sim/2026-12-09/`, older features, for the owner |

## Side findings, reported and left alone

SF-1 to SF-3 are `03_FIX_LIST.md`'s. One more from execution:

| ID | Finding | Evidence | Severity |
|---|---|---|---|
| SF-4 | `hideFrames`' comment says the strip's own flag "drops once the bar is down"; it drops only when `hideFrames` runs on an already hidden bar. After a fade-out the flag stays set under the hidden bar until the next `Refresh`. Nothing draws, and `Refresh` sets the flag before every show | `modules/Bar.lua:398-400`; TS-1's case | Nit (a comment) |

## Ledger

Mode `commit`: one commit per fix, each updating this ledger. A row's Commit is filled by the commit after it
(a commit cannot name its own hash); `git log --grep '^TS2-<n>: '` is the record.

| Row | Commit subject | Status | Commit | Gate (Retail / Forever / luacheck) | Smoke rows |
|---|---|---|---|---|---|
| TS-1 | TS2-1 | Done (additive pin, seen red in a scratch copy) | 157c19c | 1719 passed, 0 failed, 78 skipped / 1741 passed, 0 failed, 56 skipped / 0 warnings, 0 errors | TSM-OR-10 |
| TS-2 | TS2-2 | Done (additive pin, seen red in a scratch copy) | cdc629b | 1720 passed, 0 failed, 78 skipped / 1742 passed, 0 failed, 56 skipped / 0 warnings, 0 errors | TSM-OR-11 |
| TS-3 | TS2-3 | Done (additive pin, seen red in a scratch copy) | `git log --grep '^TS2-3: '` | 1721 passed, 0 failed, 78 skipped / 1743 passed, 0 failed, 56 skipped / 0 warnings, 0 errors | TSM-OR-12 |

## Result

The GT rows of `02_COVERAGE.md` (*The fade under test mode*), the same on Retail and WoW Forever:

| | Before | After |
|---|---|---|
| Covered (`T` with a case or a signed-off smoke row) | 4 (GT5, GT8, GT10, GT11) | 4, unchanged |
| `T` and smoke only, unpinned headless | 3 (GT1, GT2, GT6) | 0: `K:test_fade` (TS-1, TS-3) |
| `—` gap on case and smoke | 3 (GT3, GT4, GT7) | 0: `K:test_fade` plus smoke rows owed (TS-1, TS-2, TS-3) |
| `K` only | 1 (GT9) | 1 |
| `n/a` | 1 (GT12) | 1 |

`tests/test_fade.lua` 16 -> 19 cases; `docs/test-cases.md` Total 1795 -> 1798 and the README badge with it.
Smoke rows owed, Results blank: TSM-OR-10 to TSM-OR-12 in `docs/smoke-tests.md` section 45, both clients.
No data, scenario, locale or code change; `docs/scope.md`, `docs/slash-dispatch.md` and `docs/window-chrome.md`
needed none (the fix list's *Docs owed*), and `docs/ARCHITECTURE.md`'s Documentation map already registers
`docs/test-sim/`. SF-1 to SF-4 were left alone; no upstream items. The next `/dev-copilot:bump-version` asks
Step 1b's question, and this bundle and its `TS2-<n>:` commits are the evidence for a *Refreshed* answer.
