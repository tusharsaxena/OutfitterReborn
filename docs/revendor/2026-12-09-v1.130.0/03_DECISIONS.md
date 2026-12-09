# 03 Decisions

No owner is present. The run lead's rulings decide (Ka0sAddonsCommonTasks
`docs/2026-12-09-ADDON_POLISH/`, P4): adopt every candidate `GAPS.md` names for OutfitterReborn in a
consumer list, plus any other whose value clearly beats its cost; decline the rest with a reason here.
This run makes no GitHub writes, so a decline is recorded here, and in the run's side-findings ledger
(`plan-data/side-findings/OutfitterReborn.md`) only when it is worth tracking. Order: live defects,
then recorded gaps, then new capability, ties by smallest blast radius.

| Candidate | Decision | Why | Recorded |
|---|---|---|---|
| `placement` | adopt | Live defect TS-SF-1; G-12 consumer list; preview-mode MUST from v2.129.0 | Step 7 |
| `refuse-in-combat` | adopt | Live defect: Reset all settings accepted after combat starts runs unrefused; options-ui-§2 MUST from this re-vendor (anti-pattern #132) | Step 7 |
| `reset-test-default` | adopt | G-11 consumer list | Step 7 |
| `act-comment` | adopt | G-10 consumer list | Step 7 |
| `doc-map-stores` | adopt | G-23 consumer list | Step 7 |
| `kit-expose` | adopt | G-22 consumer list | Step 7 |
| `needs-labels` | adopt | Not in a consumer list; options-ui-§21 SHOULD, five tooltips and two strings for a dependency the panel already enforces by dimming | Step 7 |
| `page-header-layout` (LG-06) | not applicable | No band bridge to replace | here only |
| `section-parent` (LG-08) | not applicable | No bespoke editor heading | here only |
| `install-secret-type` (kit 73) | not applicable | No `type` shadow or secret install in any suite | here only |
| Sim, Callout, WaypointArrow (class C) | settled decline | No simulator, call-out or waypoint; premise unchanged since the v1.129.0 bundle | here only |

No decline here is worth a side-findings row: each is a surface with no site in this addon, or a
settled class C decline.
