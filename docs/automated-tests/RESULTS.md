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

**1730 cases** — 1678 passed, 0 failed, 52 skipped. The generated inventory
[`20261210-233427/test-cases.md`](20261210-233427/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Moved **1725 → 1730** since the previous run.

**52 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 210 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 6 path(s) from it — `libs/`, `tests/_kit/`, `docs/audits/`, `docs/reviews/`, `docs/revendor/`, `_dev/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**13 scenarios** from `tests/perf.lua`; the measurements are in
[`20261210-233427/perf.json`](20261210-233427/perf.json).

| `scenario` | `iters` | `ms/iter` | `notes/iter` | `bytes/iter` |
|---|---|---|---|---|
| `equipPlanCaptureOff` | 500 | 1.18256 | 0.00 | 132279.9 |
| `equipPlanCaptureOn` | 500 | 1.35703 | 3.00 | 132279.9 |
| `zoneFlipsCaptureOff` | 50 | 2.56876 | 0.00 | 118017.0 |
| `zoneFlipsCaptureOn` | 50 | 1.99586 | 100.00 | 118025.6 |
| `triggerFanoutCaptureOff` | 100 | 1.09904 | 0.00 | 61715.2 |
| `triggerFanoutCaptureOn` | 100 | 1.08451 | 40.00 | 61715.2 |
| `tooltipsCaptureOff` | 50 | 1.11756 | 0.00 | 138493.6 |
| `tooltipsCaptureOn` | 50 | 1.14424 | 100.00 | 138493.6 |
| `gaGenerationCaptureOff` | 200 | 7.26139 | 0.00 | 468126.7 |
| `gaGenerationCaptureOn` | 200 | 7.27804 | 3.00 | 468126.7 |
| `dockIdleCaptureOff` | 2000 | 0.00686 | 0.00 | 192.3 |
| `dockIdleCaptureOn` | 2000 | 0.01100 | 2.00 | 192.3 |
| `tooltipsAbsent` | 50 | 0.90788 | 0.00 | 138493.6 |

`perf` never fails a run and never blocks a commit — it is recorded, read and compared, not
thresholded (`performance-§9`). It does gate the **tag** (`automated-tests-§3`).

## Complexity watch list

Current as of [`20261210-233427`](20261210-233427/) — **this run's measurement, not its diff.** Max CCN **15** across 6507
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

