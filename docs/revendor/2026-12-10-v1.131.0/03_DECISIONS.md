# Decisions: LibKa0s v1.130.1 -> v1.131.0

Decision-maker: the run's brief (Ka0sAddonsCommonTasks `docs/2026-12-10-PERF_FINDINGS_REMEDIATION/`, item PF-RV-OR), on the owner's behalf: adopt only what the run needs (PF-LK-01/02/04, all three class A here, delivered on the copy) and decline every other candidate in this bundle. This run makes no GitHub writes, so a decline is recorded here and listed as a would-be issue in the run's report rather than filed.

| Candidate | Class | Decision | Would-be issue |
|---|---|---|---|
| TooltipBlock 3 `perfParent` (and TooltipBlock itself) | C | **not now**: this addon does not consume TooltipBlock; nothing in the run needs it | `state:triaged`, `severity:low`, "Consider adopting LibKa0s TooltipBlock (perfParent since v1.131.0)" |

Nothing adopted in code, nothing left unreached.
