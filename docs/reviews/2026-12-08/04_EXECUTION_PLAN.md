# Ka0s Outfitter Reborn — execution plan (2026-12-08 review)

The findings (F-001..F-010, U-001, U-002) and changes (C-001..C-010) are those of `01_FINDINGS.md`
and `02_PROPOSED_CHANGES.md`. Work lands on `master` by default (versioning-git). If the owner wants
it isolated, use `fix/2026-12-08-review`. Nothing is committed, pushed or version-bumped without the
owner's instruction.

## M1: host fixes (this repo)

**Done when** C-001a and C-002..C-010 are in, both suite profiles and luacheck are green, and
`docs/test-cases.md` and the README badge equal the fresh `--list` (expected 1709).

| Task | Role | Implements | Files |
|---|---|---|---|
| T1 | lua-fixer | C-001a, C-003, C-006, C-010 (F-001, F-003, F-006, F-010) | `modules/IconBrowserSetup.lua`, `settings/OutfitWindow.lua`, `modules/Outfits.lua`, `locales/*.lua`, `tests/test_window_settings.lua` |
| T2 | lua-fixer | C-002, C-004 (F-002, F-004) | `modules/Dock.lua`, `tests/test_dock.lua` (or `tests/test_window_settings.lua`, see the map below) |
| T3 | lua-fixer | C-005 (F-005) | `modules/Bank.lua`, `tests/test_bank.lua` |
| T4 | test-author | C-007 (F-007) | `tests/run.lua` |
| T5 | docs | C-008, C-009 (F-008, F-009) | `settings/Slash.lua`, `.luacheckrc`, `core/Compat.lua`, `docs/performance.md` |
| T6 | release-clerk | Regenerate `docs/test-cases.md` with `lua tests/run.lua --list`, and move the README `[tests]` badge | `docs/test-cases.md`, `README.md` |

### Concurrency map

- **T1 and T2** both may touch `tests/test_window_settings.lua`, if C-002's case is put there. Put
  C-002's case in `tests/test_dock.lua` to keep them **parallelizable**.
- **T1, T2 and T3** all add cases, so **T6 runs last**, after every case-adding task, and
  serializes behind them.
- **T4 and T5** touch disjoint files from each other and from T1..T3: **parallelizable**.
- **T5's** `core/Compat.lua` edit is comment-only, and no other task touches that file.

### Checkpoints

- **CP1, after T1:** the owner runs C-001a in the client (Glyphs pick → one line, no write) before
  the wrapper is relied on.
- **CP2, after T6:** green on both profiles, and luacheck 0/0. Owner go-ahead before commit.

### Commits (one per task; the house prefix form)

- `RV1208-1: the default icon chooser says why a glyph is refused; window close leaves it alone; one FileDataID test (F-001, F-003, F-006, F-010)`
- `RV1208-2: the sheet button repaints its default icon at the stand-up; replacePending reset at the stand-down (F-002, F-004)`
- `RV1208-3: bank moves answer the bracket's result (F-005)`
- `RV1208-4: the runner's library floor names Tooltip (F-007)`
- `RV1208-5: citations by heading; today's equipPlan figure (F-008, F-009)`
- `RV1208-6: test inventory and badge 1705 -> 1709`, or folded into each case-adding commit if the
  owner prefers the count to move with every case (testing-§5 allows either, provided it moves in
  the change)

## M2: upstream (LibKa0s), a cross-repo handoff

**Done when** each upstream fix is released in LibKa0s **and** this addon has a re-vendor commit
taking it. **This milestone never edits `libs/` or `tests/_kit/` by hand.**

| Task | Role | Implements | Repo / files |
|---|---|---|---|
| U1 | library-maintainer | U-001 | LibKa0s `testkit/mock_record.lua`, `Kit.VERSION` bump |
| U2 | library-maintainer | U-002 | LibKa0s `LibKa0s/IconBrowser.lua` (+ `OptionsIconChooser.lua` pass-through), file minor bumps |
| U3 | revendor (this repo) | re-vendor the LibKa0s tag carrying U1+U2 | whole `libs/LibKa0s/` and `tests/_kit/` copy (`/dev-copilot:wow-revendor-libka0s`) |
| U4 | lua-fixer (this repo) | C-001b: `DefaultOpener` passes `fileIdOnly = true`, delete the C-001a wrapper; re-pin the perf ceilings down after U-001 and record them in `docs/performance.md` | `modules/IconBrowserSetup.lua`, `tests/test_window_settings.lua`, `tests/perf.lua`, `docs/performance.md` |

- **Order:** U1 ∥ U2 → U3 → U4.
- **Exit:** the U3 re-vendor commit, plus U4. **CP3:** after U3, both profiles must be green before
  U4.
- **Commits:**
  - `RV<tag>-OR: Re-vendor LibKa0s <tag>`
  - `RV<tag>A-OR: the default icon chooser opens FileDataID-only; perf ceilings re-pinned (F-001, U-001, U-002)`
