# 05 Summary

- **Tag:** LibKa0s v1.129.0 -> v1.130.0 (tag commit b59690cd), base from the CLAUDE.md provenance
  line and confirmed by the v1.129.0 payload match (3a). Kit revision 72 -> 73. Eleven files moved a
  minor (Options 41, OptionsWidgets 48, OptionsFlow 4, OptionsHeader 2, OptionsCompose 22,
  OptionsComposeMaster 2, Sim 8, SimPanel 13, SimPanelRender 6, Callout 8, WaypointArrow 4); none new,
  none removed, no cross-major skew (`01_DELTA.md` 3c).
- **Span bundle:** none owed (3h). **Base correction:** none (Step 0, every roster row ok).
- **Copy:** both diffs of both payloads empty after the copy and before the prune.
- **Icons:** `LibKa0s icons: all (icon browser).` kept; no provenance split. The prune removed 362
  sound files (no `LibKa0s sounds:` line, as at v1.129.0) and no icon. README credits unchanged; no
  README provenance line; no dead stub mirror (`__releaseChrome` absent).
- **Blocker (3g), fixed in the re-vendor commit 655f476:** Options minor 41 publishes
  `O.RefuseInCombat`, which `tests/test_surface_parity.lua` holds against the library-absent stub; the
  stub now answers false. OptionsFlow 4's stray-row report finds no row here (73 rows, 0 strays).
  The same commit rolls `docs/testing.md` to kit 73, and `docs/test-cases.md` and the badge to 1719
  (kit 73's prose self-test).
- **Delivered free (class A):** the composed Test mode row's `default = false`; the skin tooltips
  naming *the General page > Skin*; the prose gate skipping `docs/seed-research/`, `docs/test-sim/`
  and `docs/settings-rework/`; `Kit.expose` carrying the secret simulator.
- **Adopted, one commit each:**
  - `placement` (G-12, TS-SF-1): 5c8c88d, with this bundle's 02 to 04.
  - `refuse-in-combat` (LG-07): e2155a3.
  - `reset-test-default` (G-11): 8c1dd0c.
  - `act-comment` (G-10): 41e6d71.
  - `doc-map-stores` (G-23): 5bdee29.
  - `kit-expose` (G-22): aeb98af.
  - `needs-labels` (LG-04): d133bb4.
- **Declined:** none as a choice. Not applicable: `O.PageHeader{ layout }` (no band bridge),
  `O.Section{ parent }` (no bespoke editor heading), `Kit.installSecretType` (no `type` shadow).
  Settled class C: Sim, Callout, WaypointArrow. No GitHub issue (the run makes no GitHub writes) and
  no side-findings row: none is worth tracking.
- **Skipped or unreached:** none.
- **Gates:** after the re-vendor, luacheck 0/0 in 210 files, `lua tests/run.lua` 1668 passed / 0
  failed / 52 skipped of 1720, forever 1666 / 0 / 54, pytest 17 passed. After the last adoption,
  luacheck 0/0, 1673 / 0 / 52 of 1725, forever 1671 / 0 / 54, pytest 17 passed;
  `docs/test-cases.md` and the badge read 1724. In-game smoke owed: SM-RV130-OR-1 to -3 in
  `docs/smoke-tests.md` section 33 (Results left blank), and every settings page opened once for
  OptionsFlow 4's report.
