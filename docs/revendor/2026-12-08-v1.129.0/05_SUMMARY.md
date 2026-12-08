# 05 Summary

- **Tag:** LibKa0s v1.124.1 -> v1.129.0 (tag commit 1e8cca11), base from the CLAUDE.md provenance
  line and confirmed by the v1.124.1 payload match (3a). Kit revision 68 -> 72. Per-file minors in
  `01_DELTA.md` 3c; six files new, none removed, no cross-major skew.
- **Span bundle:** none owed (3h). **Base correction:** none (Step 0 ok).
- **Copy:** both diffs of both payloads empty after the copy and before the prune.
- **Icons:** `LibKa0s icons: all (icon browser).` kept. The prune removed 362 sound files (no
  `LibKa0s sounds:` line, as at v1.124.1) and no icon. README credits unchanged; no provenance split;
  no dead stub mirror (`__releaseChrome` absent).
- **Blockers (3g), fixed in the re-vendor commit 2fa43ce:** OptionsIconChooser 2 hands the row's
  `fileIdOnly` to the lease (tag `LibKa0s/OptionsIconChooser.lua:385`), so a glyph pick is refused at
  `Choose()` (tag `LibKa0s/IconBrowser.lua:1002`) where it used to close the browser; the default
  icon case now asserts the refusal. Three new members on surfaces held against host stubs (Skin
  `Escape`, Options `SkinNoticeArm`, Slash `PerfHeldLine`) join their parity ignores. The runner's
  floor names `IconBrowserLease.lua`.
- **Delivered free (class A):** kit 72's cheaper `M.__fire`; the pool-safe swatch picker tracking;
  the chooser row's `fileIdOnly` in the request; the secret-first readers.
- **Adopted:** ORB-17 `fileidonly` (cc6cd01), `O.SkinNoticeArm` (b6dae2c). Also ORB-3, the perf
  ceilings re-pinned down (f8a17d8).
- **Declined** (rows in Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/` DECLINES register,
  no GitHub issue by owner ruling): `perfheld`, `skin-escape`, `pixelstop`, `place-width`,
  `gapbelow`, `fn-tooltip`, `unchanged-suffix`, `kit-hooks`, Export, Recipes.
- **Noted for a later adopter:** `tests/mock_world.lua:361` assigns its own `M.__hooks` list, which
  shadows kit 72's `M.__hooks()`; `M.__fireHooks` would raise in a suite built on it.
- **Skipped or unreached:** none.
- **Gates:** after the re-vendor, luacheck 0/0 in 209 files, `lua tests/run.lua` 1658 passed / 0
  failed / 52 skipped of 1710, forever 1656 / 0 / 54, pytest 17 passed. After the last adoption,
  luacheck 0/0, 1660 / 0 / 52 of 1712, forever 1658 / 0 / 54, pytest 17 passed; `lua tests/perf.lua`
  green at the new ceilings. In-game smoke owed: SM-IC-OR-4 (its Result left blank).
