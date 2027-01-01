# OutfitterReborn: release checklist, 2027-01-02

HEAD 0466483d on master. Moment: after-bump. Standard v2.154.0. Carried rows speak of the commit they were read at, and their lists are in the ready record: `git show 562588dd^:docs/pre-release-checklist/2027-01-02/01_CHECKLIST.md`.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; on master; HEAD and origin/master are both 0466483d after `git fetch` |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | carried from the ready record of 2027-01-02: CLAUDE.md:49 v1.152.0 = newest remote tag v1.152.0; byte identity passed in the commit gate (B4) |
| releasing-§2.B3 | Standard reference current | pass | carried from the ready record of 2027-01-02: TOC X-Standard, README badge and CLAUDE.md section present; both quirks stamps v2.154.0 = current |
| releasing-§2.B4 | Four-suite battery | pass | The gate on this tree, in a clone (562588dd, the same tree as HEAD): Total: 0 warnings / 0 errors in 218 files; 1853 passed, 0 failed, 84 skipped, 1937 total (4 shards); 1881 passed, 0 failed, 56 skipped, 1937 total (4 shards). The battery docs/automated-tests/20270101-034127 for 2.3.0 still covers it (`holds --step tests` prints `holds`) |
| releasing-§2.B5 | Interface numbers current | pass | carried from the ready record of 2027-01-02: OutfitterReborn.toc:1 `120107, 16001`, shape matches Clients Retail · Forever; Retail 120107 = `retail=120107`, worked out by the chain, not confirmed by the owner; Forever 16001 = clients-§1 and `forever=16001`; badges match |
| releasing-§2.B6 | Quirks catalogs current | pass | carried from the ready record of 2027-01-02: docs/midnight-quirks.md and docs/forever-quirks.md present, both stamped v2.154.0 |
| releasing-§2.B7 | Loads clean on each client | pass | carried from the ready record of 2027-01-02: REL-LOAD-1, docs/smoke-tests.md:1308: "Retail: owner reported pass (2027-01-01); Forever: owner reported pass (2027-01-01)", both after 2.2.0-release (2026-12-26) |
| releasing-§2.B8 | No smoke debt since the last release | pass | carried from the ready record of 2027-01-02: `smoke.blocking` is empty. All 25 checks that blocked at cef3ca4 now read "pass (the owner's word, 2027-01-01)" (below) |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/OutfitterReborn --state open --label bug` with `severity:critical`, then `severity:high`: both list nothing |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | carried from the ready record of 2027-01-02: NS.SCHEMA_VERSION is 3 at the tag and at HEAD (core/Database.lua:6). The diff of core/Database.lua only adds debug lines and a profile-deleted callback; no migration step was added |
| releasing-§2.B11 | Changed hot paths have a fresh capture | block (waived by the owner 2027-01-01: "skip perf", no further reason given) | carried from the ready record of 2027-01-02: The player `UNIT_AURA` scan changed after the newest capture (docs/perf-analysis/20261210-121303, 2026-12-10): `readAuras` modules/States.lua:240 and `S.Set` :147, and the trigger dispatch behind it, modules/Triggers_Binder.lua:167 (below). The waiver is in the attempt file |
| releasing-§2.B12 | Version named everywhere | pass | `OutfitterReborn.toc` and the README Version History top row (2027-01-02) say 2.3.0, and so does `core/Namespace.lua:23` |
| releasing-§2.B13 | No doc drift outside the README | pass | Only the files changed since the ready record were looked at, 12 of them: each change is the version number (and its release date), the README row. None misstates the code |
| releasing-§2.B14 | CurseForge page matches the repo | pass | The live project, read on authors.curseforge.com after the last save, against master at 0466483d: all 19 fields `same` (`preview` false) |
| releasing-§2.B15 | Test and sim data re-looked at | pass | carried from the ready record of 2027-01-02: The battery's ANALYSIS.md, *Preview and simulation data*: Deferred, two P2 rows the owner ruled `leave`. No P1 open (docs/test-sim/2026-12-31-3/03_FIX_LIST.md) |
| releasing-§2.B16 | README passes the README check | pass | carried from the ready record of 2027-01-02: No finding. Its changed lines were read against the code. 198 lines, Usage 1415 words (cap 1500), no sub-section over 300 |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | carried from the ready record of 2027-01-02: docs/audits/2026-12-31-2 (standard v2.154.0): 2 MUST rows, both Low |
| releasing-§2.B18 | The log explains a bug, no unsafe debug line | pass | carried from the ready record of 2027-01-02: docs/debug-coverage/2026-12-31-3: "Nothing to fix"; `holds --step debug` prints `holds`. Its one library row, L-1, is under W7 |
| releasing-§2.W1 | Older smoke debt | warn | carried from the ready record of 2027-01-02: 39 older checks not cleared by the helper's count, and more it cannot read (below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | pass | carried from the ready record of 2027-01-02: No open issue of any kind on GitHub |
| releasing-§2.W3 | Screenshots older than the look | warn | carried from the ready record of 2027-01-02: Newest media/screenshots commit 2026-12-27. Later commits changed the look (below). Showcase: captured at 1f475e6 (2026-12-12), 63 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | carried from the ready record of 2027-01-02: `nothing_for_players` false: core/, modules/, settings/, defaults/, locales/ and libs/ changed |
| releasing-§2.W5 | Seed lists checked against the current build | pass | carried from the ready record of 2027-01-02: `seeds.py status`: retail CURRENT 12.1.7.71586, forever CURRENT 1.60.1.71619 |
| releasing-§2.W6 | Open MUST deviations graded Low | warn | carried from the ready record of 2027-01-02: 1: OR-21, the outfit search runs on its own timer instead of the library stepper (modules/Optimize_Genetic.lua:341); the owner ruled `leave` on 2026-12-31 |
| releasing-§2.W7 | Noisy debug output and small gaps | warn | carried from the ready record of 2027-01-02: 2 small gaps and 1 library row, below. Lines: 171 in a normal session, 1 in a steady state of 100 passes, 55 in the report |

## B13: the files changed since the ready record

- `OutfitterReborn.toc`
- `README.md`
- `core/Namespace.lua`
- `docs/ARCHITECTURE.md`
- `docs/slash-dispatch.md`
- `docs/smoke-tests.md`
- `tests/test_launcher.lua`
- `tests/test_skeleton.lua`
- `tests/test_slash.lua`
- `tests/test_surface_parity.lua`
- `tests/test_toc.lua`
- `tests/wow_mock.lua`
