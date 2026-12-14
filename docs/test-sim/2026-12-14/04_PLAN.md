# Test and sim mode re-look, 2026-12-14: the plan and ledger

Phase 2b of `/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.30.0), on branch
`feat/2026-12-14-test-sim`. Files 01 to 03 are frozen from approval on; only the ledger below moves.

## Approved rows

From `03_FIX_LIST.md`, *Owner approval* (the owner's instruction of 2026-12-14, relayed by the run lead):

| Row | Priority | Focus | What |
|---|---|---|---|
| TS-1 | P2 | F3 | Test Outfit 2 carries `trigger = { id = "QUEST_TURNIN" }` and Test Outfit 6 `trigger = { id = "FISHING", disabled = true }`, replacing the `triggered` and `dimmed` display flags. In test mode the outfit menu's record reader answers the sample for a `preview:<n>` id, and `outfitMarks` reads a sample's lightning through the live rule |
| TS-2 | P3 | F5 | A characterization case in `tests/test_bar_fold.lua`: test mode started on an already-folded bar through the real `NS.Preview` and the seven real samples |
| TS-3 | P3 | F2 | A Forever-only case in `tests/test_dock_forever.lua`: the window key from test mode's alone window |
| TS-4 | P3 | F1-F4 | One sentence in `docs/scope.md`'s *No simulator* bullet: what test mode cannot show of the batch, and why |

## The owner's answers

The instruction: "add test mode/sim mode data for all the new features you added". The open decisions were
left to Claude and are recorded in `03_FIX_LIST.md`, *Calls made*.

## Claude's calls during execution

- **TS-1's menu case lives in `tests/test_preview_samples.lua`**, as the fix list names, and drives the menu
  through `tests/dialog_scene.lua`'s recorder (the harness `tests/test_outfit_menu.lua` uses), so the
  sample's menu is the real `NS.OpenMenu` path.
- **`sampleOf` moved above `recOf`** in `modules/OutfitMenu.lua`, and `recOf` falls back to it: a real outfit
  still wins (`NS.Outfits.Get` first), and outside test mode a preview id still answers `NO_RECORD`.
- **`docs/test-cases.md` regenerated** with TS-1. The regeneration also brought in OR-3b's
  `test_database.lua` case (7f327e3), which had not been listed: the Total moved 1774 -> 1777, three cases,
  two of them TS-1's. The README badge follows it.
- **`docs/module-map.md`'s `defaults/PreviewOutfits.lua` row** still said five samples with a `triggered`
  state; it now names the seven and the two real trigger records.
- **The ARCHITECTURE Documentation map** already registers `docs/test-sim/` as a directory; nothing to add.

## Left for later

| Row | Why |
|---|---|
| TS-5 (P2) | DEFERRED in `03_FIX_LIST.md`: an in-game simulator is a new feature that reverses owner ruling H18, not one of the approved fix kinds |
| CO-1 to CO-5 | DEFERRED carry-overs from `docs/test-sim/2026-12-09/`, older features, for the owner to choose |

## Ledger

Mode `commit`: one commit per fix, each updating this ledger. A row's Commit is filled by the commit after it
(a commit cannot name its own hash); `git log --grep '^TS-<n>: '` is the record.

| Row | Status | Commit | Gate (Retail / Forever / luacheck) | Smoke rows |
|---|---|---|---|---|
| TS-1 | Done (red first: both new cases failed before the code change) | c0f1a5a | 1701 passed, 0 failed, 77 skipped / 1722 passed, 0 failed, 56 skipped / 0 warnings, 0 errors | TSM-OR-6, TSM-OR-7 |
| TS-2 | Done (additive pin: green before any code change, as the fix list expected; seen red in a scratch copy under a PREVIEW_CHANGED handler that unfolds the bar) | d5fb697 | 1702 passed, 0 failed, 77 skipped / 1723 passed, 0 failed, 56 skipped / 0 warnings, 0 errors | TSM-OR-8 |
| TS-3 | Done (additive pin: green before any code change; seen red in a scratch copy under a PostClick that skips the open-on-sheet branch in test mode, so the toggle handler closes the press) | b3366ea | 1702 passed, 0 failed, 78 skipped / 1724 passed, 0 failed, 56 skipped / 0 warnings, 0 errors | TSM-OR-9 |
| TS-4 | Done (a doc line; no case) | `git log --grep '^TS-4: '` | 1702 passed, 0 failed, 78 skipped / 1724 passed, 0 failed, 56 skipped / 0 warnings, 0 errors | none |

## Result

Matrix totals over the 26 focus rows per client (`02_COVERAGE.md`, *Totals*), before and after:

| | Retail before | Retail after | Forever before | Forever after |
|---|---|---|---|---|
| `T`, pinned by a case or smoke row | 9 | 11 (+P2, B4) | 10 | 13 (+P2, B4, K5) |
| `T` reachable but unpinned | 1 (B4) | 0 | 2 (B4, K5) | 0 |
| `—` gap | 1 (P2) | 0 | 1 (P2) | 0 |
| `n/a` for test mode | 15 | 15, each now named in `docs/scope.md` (TS-4) | 13 | 13, as Retail |

P7 (the lightning) now reads the live rule rather than display flags. Smoke rows owed, Results blank:
TSM-OR-6 to TSM-OR-9 in `docs/smoke-tests.md` section 43. Side findings SF-1 and SF-2 were left alone;
no upstream items. The next `/dev-copilot:bump-version` asks Step 1b's question, and this bundle and its
`TS-<n>:` commits are the evidence for a *Refreshed* answer.
