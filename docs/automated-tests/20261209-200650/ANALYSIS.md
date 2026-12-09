# Analysis — 20261209-200650

- **Addon:** OutfitterReborn 1.1.0
- **Verdict:** green
- **Commit:** 5435fd0 (feat/2026-12-09-addon-polish), clean
- **Previous run:** 20261106-010454

## Headline

All four suites pass on a clean tree at `5435fd0`, LibKa0s v1.130.0 (kit revision 73). The
headless suite was also run under the Forever kit profile, where it passed too: 1671 passed,
54 skipped, 0 failed, 1725 total. The previous recorded run was 178 commits ago, so most figures
moved. The suite grew from 1537 to 1725 cases, and the code grew by 5151 NLOC and 703 functions
with every average flat. Since `20261106-010454` the equipPlan and triggerFanout bytes/iter figures
fell by close to half. Nothing to act on. This is not a release run, so this analysis has no
`## Preview and simulation data` section; automated-tests-§5 limits that section to release runs.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261106-010454 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 210 files | [`lint.txt`](lint.txt) | 201 → 210 files, still 0/0 |
| tests (Retail) | pass | 1673 passed, 52 skipped, 0 failed, 1725 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 1537 → 1725 total (+188); skipped 1 → 52; still 0 failed |
| tests (Forever) | pass | 1671 passed, 54 skipped, 0 failed, 1725 total | none: a `--no-bundle` run, figures from its console summary | no earlier Forever figure in this record |
| perf | pass | 13 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | equipPlan and triggerFanout bytes/iter down; the rest flat |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | totals up; averages flat apart from avg tokens 63.3 → 63.8 |

| Metric | Value |
|---|---|
| Total NLOC | 51797 |
| Functions | 6488 |
| Avg NLOC / function | 7.1 |
| Avg CCN | 2.3 |
| Max CCN | 15 |
| Avg tokens / function | 63.8 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 0 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

All values come from `suites.complexity` in [`manifest.json`](manifest.json). The run is sighted,
with 0 blind files and 0 crashed files.

**tests (Retail).** The suite passes with 0 failed. Of the 52 skips, 51 are cases that pin WoW
Forever behavior and run only under the Forever kit profile: the Forever sheet button, the outward
drawer and ammo arrow, the trade-skill absences, and the Forever missing-item
descriptions. Each one says so in its reason in [`tests.txt`](tests.txt). The 52nd is the standing
diagnostics-contract case for an addon that opts out of logging. It does not apply here because
this addon keeps the default ([`tests.txt`](tests.txt), line 1696). Each skip is recorded with its
reason and none is counted as a pass. The rise from 1 skip to 52 comes from Forever-gated cases
added since the previous run. No case broke.

**tests (Forever).** The second run (`KA0S_KIT_CLIENT=forever tests/_kit/run-automated-tests.sh
--suite tests --no-bundle`) wrote no bundle, so its only evidence is the console summary: 1671 passed,
54 skipped, 0 failed, 1725 total. That summary does not list the skipped cases. The 54 are read as
the Retail-only mirror of the 51 above plus the diagnostics case, but that reading is unverified.
Both profiles have 0 failed, so the record is not red on either one (clients-§6).

**perf.** The suite passes ([`perf.txt`](perf.txt)). equipPlan now allocates 132279.9 bytes/iter in
both halves, down from 235856.1. triggerFanout allocates 61715.2 in both halves, down from 107671.7
(off) and 107674.6 (on). Commit `f8a17d8` ("ORB-3: re-pin equipPlan and triggerFanout down on kit
72's M.__fire") recorded the drop when the kit's mock event dispatch changed at revision 72. The
other scenarios hold within a fraction of a byte. The ms/iter figures are for orientation only and
are not compared across runs.

## What moved

- **lint:** 201 → 210 files, still 0 warnings / 0 errors. The `.luacheckrc` exclusions are unchanged
  (`libs/`, `tests/_kit/`, `docs/audits/`, `docs/reviews/`, `docs/revendor/`, `_dev/`), per the
  RESULTS.md Lint section.
- **tests:** 1537 → 1725 total (+188), 1536 → 1673 passed, 1 → 52 skipped, still 0 failed. The
  generated inventory ([`test-cases.md`](test-cases.md)) matches `docs/test-cases.md` at HEAD
  byte for byte, so it is the authority on case names.
- **perf:** equipPlan 235856.1 → 132279.9 bytes/iter (both halves). triggerFanout 107671.7 /
  107674.6 → 61715.2 / 61715.2. zoneFlips 118022.7 / 117934.4 → 118017.0 / 118025.6. tooltips
  138494.1 → 138493.6, gaGeneration 468126.8 → 468126.7, tooltipsAbsent 138494.1 → 138493.6.
  dockIdle is unchanged at 192.3.
- **complexity:** NLOC 46646 → 51797 (+5151) and functions 5785 → 6488 (+703). Avg NLOC 7.1, avg
  CCN 2.3 and max CCN 15 are unchanged. Avg tokens went 63.3 → 63.8. The addon grew without getting
  denser. There are 0 warnings, and both file bands are still empty.

## Complexity watch list

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

| Band | File | LOC | Disposition |
|---|---|---|---|

None.

## Actions

None.
