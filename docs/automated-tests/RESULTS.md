# Automated test results

<!-- Regenerated whole by tests/_kit/run-automated-tests.sh on every run. -->
<!-- This file is OVERWRITTEN IN PLACE — the git history of this one path is the trend line. -->
<!-- Everything here is generated EXCEPT the watch list's Disposition column. -->

One row per run. The frozen evidence for each is in the dated folder beside this file;
the analysis of a given run is its `ANALYSIS.md`.

**`lint` and `tests` gate the run and gate the commit** (`testing-§4`).
**`perf` and `complexity` never fail a run and never block a commit** — they are recorded,
read and compared, not thresholded (`performance-§9`, `performance-§10`).

**The tag is gated on all four suites at `pass`, plus zero functions above CCN 15**
(`automated-tests-§3`, *The release gate*), evaluated by `/dev-copilot:bump-version` from the
`manifest.json` the release run writes — not by this script, whose exit code is unchanged.

A `skip` is a suite that did not run at all. It is never a pass, and at the release gate it is
**NOT EVALUATED** rather than passed: install the tool and re-run. A `—` is a suite that was
not selected, which is a different fact again.

The **Tests** cell reads `passed/skipped/total`.

**Commit** is the short sha the run measured and **Tree** is whether that tree was clean at the
time. Both are read from git by the runner; neither is ever typed. A **dirty** row measured bytes
that no sha can bring back, so it is kept as an experiment honestly labeled rather than dropped —
and a release record is refused outright on a dirty tree, so no release row can be one.

A row reading `unknown` in both cells was recorded before the runner emitted them. That is what
the record holds about those runs — it is not `clean`, and it is not reconstructed from git
archaeology, for the same reason a skip is never a pass (`automated-tests-§4`).

| Run | Commit | Tree | Version | Lint w/e | Files | Tests | Perf | NLOC | Funcs | Avg NLOC | Avg CCN | Max CCN | CCN warn | Verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [`20270101-034127`](20270101-034127/) | `e968554` | clean | 2.2.0 → 2.3.0 | 0/0 | 218 | 1853/84/1937 | pass (budgets 31/31) | 56684 | 7094 | 7.1 | 2.3 | 15 | 0 | **green** |
| [`20261226-134104`](20261226-134104/) | `6a8c8d7` | clean | 2.1.1 → 2.2.0 | 0/0 | 217 | 1793/83/1876 | pass (budgets 27/27) | 55115 | 6927 | 7.1 | 2.3 | 15 | 0 | **green** |
| [`20261226-113621`](20261226-113621/) | `8b8c24d` | clean | 2.1.0 → 2.1.1 | 0/0 | 217 | 1793/83/1876 | pass (budgets 27/27) | 55115 | 6927 | 7.1 | 2.3 | 15 | 0 | **green** |
| [`20261217-221938`](20261217-221938/) | `1c74761` | clean | 2.0.0 → 2.1.0 | 0/0 | 215 | 1761/81/1842 | pass | 54127 | 6775 | 7.1 | 2.3 | 15 | 0 | **green** |
| [`20261210-233427`](20261210-233427/) | `0841475` | clean | 1.1.0 → 2.0.0 | 0/0 | 210 | 1678/52/1730 | pass | 51957 | 6507 | 7.1 | 2.3 | 15 | 0 | **green** |
| [`20261209-200650`](20261209-200650/) | `5435fd0` | clean | 1.1.0 | 0/0 | 210 | 1673/52/1725 | pass | 51797 | 6488 | 7.1 | 2.3 | 15 | 0 | **green** |
| [`20261106-010454`](20261106-010454/) | `7f512f0` | clean | 1.1.0 | 0/0 | 201 | 1536/1/1537 | pass | 46646 | 5785 | 7.1 | 2.3 | 15 | 0 | **green** |
| [`20261105-160832`](20261105-160832/) | `162b787` | clean | 1.1.0 | 0/0 | 201 | 1538/1/1539 | pass | 46746 | 5809 | 7.1 | 2.3 | 15 | 0 | **green** |
| [`20261105-125130`](20261105-125130/) | `46d0193` | clean | 1.1.0 | 0/0 | 200 | 1519/1/1520 | pass | 46198 | 5737 | 7.1 | 2.3 | 15 | 0 | **green** |
| [`20261105-124114`](20261105-124114/) | `0ae116f` | clean | 1.1.0 | 0/0 | 200 | 1519/1/1520 | fail | 46198 | 5737 | 7.1 | 2.3 | 15 | 0 | **amber** |
| [`20261105-070533`](20261105-070533/) | `9aeba89` | clean | 1.1.0 | 0/0 | 197 | 1470/1/1471 | pass | 44960 | 5598 | 7.0 | 2.3 | 15 | 0 | **green** |
| [`20261105-004501`](20261105-004501/) | `f5420fb` | clean | 1.1.0 | 0/0 | 193 | 1383/1/1384 | pass | 42375 | 5304 | 7.0 | 2.3 | 15 | 0 | **green** |
| [`20261104-233516`](20261104-233516/) | `b71bc61` | clean | 1.1.0 | 0/0 | 193 | 1383/1/1384 | fail | 42369 | 5302 | 7.0 | 2.3 | 18 | 1 | **amber** |
| [`20261104-225824`](20261104-225824/) | `73d6770` | clean | 1.1.0 | 0/0 | 193 | 1383/1/1384 | fail | 42369 | 5302 | 7.0 | 2.3 | 18 | 1 | **amber** |
| [`20261104-134211`](20261104-134211/) | `ff19950` | clean | 1.1.0 | 0/0 | 188 | 1291/1/1292 | pass | 40505 | 5091 | 6.9 | 2.3 | 15 | 0 | **green** |
| [`20261104-044201`](20261104-044201/) | `9a27eb7` | clean | 1.1.0 | 0/0 | 188 | 1277/1/1278 | pass | 40002 | 5040 | 6.9 | 2.3 | 15 | 0 | **green** |
| [`20261104-042841`](20261104-042841/) | `bd45fa5` | clean | 1.1.0 | 0/0 | 188 | 1277/1/1278 | pass | 39999 | 5040 | 6.9 | 2.3 | 15 | 0 | **green** |
| [`20261103-143906`](20261103-143906/) | `9252d3d` | **dirty** | 1.1.0 | 0/0 | 73 | 271/4/275 | — | — | — | — | — | — | — | **green** |

## Test suite

**1937 cases** — 1853 passed, 0 failed, 84 skipped. The generated inventory
[`20270101-034127/test-cases.md`](20270101-034127/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Moved **1876 → 1937** since the previous run.

**84 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 218 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 6 path(s) from it — `libs/`, `tests/_kit/`, `docs/audits/`, `docs/reviews/`, `docs/revendor/`, `_dev/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**13 scenarios** from `tests/perf.lua`; the measurements are in
[`20270101-034127/perf.json`](20270101-034127/perf.json).

| `scenario` | `iters` | `ms/iter` | `notes/iter` | `bytes/iter` |
|---|---|---|---|---|
| `equipPlanCaptureOff` | 500 | 0.78239 | 0.00 | 132279.9 |
| `equipPlanCaptureOn` | 500 | 0.80281 | 3.00 | 132279.9 |
| `zoneFlipsCaptureOff` | 50 | 1.21436 | 0.00 | 117934.4 |
| `zoneFlipsCaptureOn` | 50 | 1.21750 | 100.00 | 117934.4 |
| `triggerFanoutCaptureOff` | 100 | 0.77724 | 0.00 | 61715.2 |
| `triggerFanoutCaptureOn` | 100 | 0.80501 | 40.00 | 61715.2 |
| `tooltipsCaptureOff` | 50 | 0.69616 | 0.00 | 138493.6 |
| `tooltipsCaptureOn` | 50 | 0.72332 | 100.00 | 138493.6 |
| `gaGenerationCaptureOff` | 200 | 4.28382 | 0.00 | 468132.3 |
| `gaGenerationCaptureOn` | 200 | 4.38265 | 3.00 | 468132.3 |
| `dockIdleCaptureOff` | 2000 | 0.00555 | 0.00 | 192.3 |
| `dockIdleCaptureOn` | 2000 | 0.00601 | 2.00 | 192.3 |
| `tooltipsAbsent` | 50 | 0.67940 | 0.00 | 138493.6 |

**Frame budgets: 31 of 31 checks within budget** (`performance-§13`; the kit's
`perf_budget.lua`: ms against the budget times the machine factor, the other figures against
their ceilings).

| Check | Kind | Result | Figures |
|---|---|---|---|
| `windowFirstOpen` | open | ok | `ms=11.354/100 bytes=2856643/2902900 api=1353/1373 rows=14/14 bagReads=80/81 builds=1/1 frames=125/127` |
| `windowScroll` | transition | ok | `ms=0.570/32 bytes=37400/38200 api=140/142 rows=14/14 bagReads=0/0 builds=0/0 frames=0/0` |
| `windowSelect` | transition | ok | `ms=2.771/32 bytes=860231/875400 api=405/413 rows=14/14 bagReads=0/0 builds=0/0 frames=37/37` |
| `windowFold` | transition | ok | `ms=0.555/32 bytes=67457/68900 api=137/139 rows=14/14 bagReads=0/0 builds=1/1 frames=0/0` |
| `windowDirtyInventory` | repaint | ok | `ms=5.333/32 bytes=117721/120100 api=233/237 rows=14/14 bagReads=0/0 builds=1/1 frames=0/0` |
| `windowReopen` | frame | ok | `ms=0.581/32 bytes=68862/70300 api=145/147 rows=14/14 bagReads=0/0 builds=1/1 frames=0/0` |
| `barFirstShow` | open | ok | `ms=11.914/100 bytes=7852911/8083100 api=1618/1650 rows=0/0 bagReads=0/0 builds=0/0 frames=639/651` |
| `barRender` | frame | ok | `ms=1.222/32 bytes=115381/117700 api=68/69 rows=0/0 bagReads=0/0 builds=0/0 frames=0/0` |
| `testModeStart` | transition | ok | `ms=0.492/32 bytes=40940/41800 api=118/120 rows=14/14 bagReads=0/0 builds=1/1 frames=1/1` |
| `testModeStop` | transition | ok | `ms=1.470/32 bytes=135863/138600 api=279/284 rows=28/28 bagReads=0/0 builds=2/2 frames=0/0` |
| `outfitMenuFirstOpen` | open | ok | `ms=1.114/100 bytes=637209/648500 api=136/138 rows=0/0 bagReads=0/0 builds=0/0 frames=20/20` |
| `outfitMenuOpen` | frame | ok | `ms=0.728/32 bytes=260701/265600 api=103/105 rows=0/0 bagReads=0/0 builds=0/0 frames=0/0` |
| `brokerHover` | frame | ok | `ms=2.920/32 bytes=410088/414800 api=614/623 rows=0/0 bagReads=0/0 builds=0/0 frames=0/0 statuses=0/0` |
| `newOutfitDialogFirstOpen` | open | ok | `ms=1.432/100 bytes=440509/448300 api=127/129 rows=0/0 bagReads=0/0 builds=0/0 frames=18/18` |
| `newOutfitDialogReopen` | frame | ok | `ms=0.110/32 bytes=9248/9500 api=2/2 rows=0/0 bagReads=0/0 builds=0/0 frames=0/0` |
| `triggerDialogFirstOpen` | open | ok | `ms=0.896/100 bytes=292401/297400 api=97/98 rows=0/0 bagReads=0/0 builds=0/0 frames=16/16` |
| `triggerDialogReopen` | frame | ok | `ms=0.053/32 bytes=8000/8200 api=2/2 rows=0/0 bagReads=0/0 builds=0/0 frames=0/0` |
| `rebuildDialogFirstOpen` | open | ok | `ms=0.933/100 bytes=312427/317800 api=85/86 rows=0/0 bagReads=0/0 builds=0/0 frames=17/17` |
| `rebuildDialogReopen` | frame | ok | `ms=0.044/32 bytes=4064/4200 api=0/0 rows=0/0 bagReads=0/0 builds=0/0 frames=0/0` |
| `progressDialogFirstOpen` | open | ok | `ms=0.541/100 bytes=165420/168800 api=53/54 rows=0/0 bagReads=0/0 builds=0/0 frames=10/10` |
| `progressDialogReopen` | frame | ok | `ms=0.046/32 bytes=976/1000 api=0/0 rows=0/0 bagReads=0/0 builds=0/0 frames=0/0` |
| `iconBrowserFirstOpen` | open | ok | `ms=2.488/100 bytes=1458188/1580400 api=392/399 rows=0/0 bagReads=0/0 builds=0/0 frames=106/108` |
| `iconBrowserReopen` | frame | ok | `ms=0.450/32 bytes=73624/75000 api=54/55 rows=0/0 bagReads=0/0 builds=0/0 frames=0/0` |
| `optimizeResume` | step | ok | `ms=4.505/10 bytes=45836084/46752900 api=28894/29471 rows=0/0 steps=284/289 bagReads=0/0 builds=0/0 children=28625/29197 frames=0/0` |
| `statBuild` | frame | ok | `ms=3.697/32 bytes=99770/99900 api=407/412 rows=0/0 bagReads=0/0 builds=0/0 frames=0/0 scores=93/94` |
| `testModeFull` | transition | ok | `ms=1.097/32 bytes=61653/62900 api=268/273 rows=28/28 bagReads=0/0 builds=2/2 frames=0/0` |
| `testModeSwap` | transition | ok | `ms=0.847/32 bytes=51268/52300 api=267/272 rows=28/28 bagReads=0/0 builds=2/2 frames=0/0` |
| `reportDiagnostics` | frame | ok | `ms=3.145/32 bytes=443751/448400 api=182/182 rows=0/0 bagReads=0/0 builds=0/0 chat=2/2 frames=17/17 lines=97/97` |
| `reportList` | frame | ok | `ms=0.388/32 bytes=50458/51500 api=0/0 rows=0/0 bagReads=0/0 builds=0/0 chat=91/91 frames=0/0 lines=0/0` |
| `reportZone` | frame | ok | `ms=0.085/32 bytes=5983/6300 api=9/9 rows=0/0 bagReads=0/0 builds=0/0 chat=1/1 frames=0/0 lines=7/7` |
| `reportMissing` | frame | ok | `ms=5.406/32 bytes=382156/389700 api=14/14 rows=0/0 bagReads=0/0 builds=0/0 chat=1/1 frames=0/0 lines=14/14` |

`perf` never fails a run and never blocks a commit — it is recorded, read and compared, not
thresholded (`performance-§9`). It does gate the **tag** (`automated-tests-§3`).

## Complexity watch list

Current as of [`20270101-034127`](20270101-034127/) — **this run's measurement, not its diff.** Max CCN **15** across 7094
functions, **0** of them warned on; 0 file(s) in the 1000–1500 band and 0 over the 1500 cap
(`layout-§1`).

Every row below is generated from this run's own `lizard` output. **The `Disposition` column is
the one authored cell in this file** (`automated-tests-§4`, *the one boundary*): it is carried
forward verbatim while its entry is unchanged, and left **blank** when the entry is new — a blank
cell is this file saying something crossed and nobody has ruled on it yet.

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|

None.

`lizard` counts every `and`/`or` short-circuit as a decision, so in Lua a run of
`t.k = rec.k or D.k` defaulting lines scores high with no visible branching at all: a large CCN
here usually means *this function defaults or guards a lot of fields* rather than *this function
is tangled*, and the two want different fixes (`performance-§10`).

