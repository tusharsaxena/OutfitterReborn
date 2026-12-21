Delta: LibKa0s v1.137.0 -> v1.138.0

Run: Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/` item `IR-RV-OutfitterReborn`, on
`feat/2026-12-21-is-redesign-lk140`, non-interactive. Payload taken from the local tag v1.138.0
(`git -C ../LibKa0s archive v1.138.0 LibKa0s testkit tools`).

## Base (3a, 3b, Step 0)

- `grep -n '[Bb]undles' CLAUDE.md` -> `CLAUDE.md:48: Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.137.0 (MIT).`
- Last payload commit: `git log -1 -- libs/LibKa0s tests/_kit` -> `215a2e0` (PL-RV-OutfitterReborn),
  whose provenance line names v1.137.0. The two agree.
- `git -C ../LibKa0s archive v1.137.0 LibKa0s testkit` against the tree: content-identical apart from
  `Only in <v1.137.0>/LibKa0s/media/sounds: callout` (no `LibKa0s sounds:` line means none).
- Step 0: newest single-tag bundle `2026-12-20-v1.137.0` states base v1.135.0; the provenance before
  `215a2e0` was v1.135.0. `ok`.
- Range: `git -C ../LibKa0s log --oneline v1.137.0..v1.138.0` (22 commits);
  `git -C ../LibKa0s diff --stat v1.137.0 v1.138.0 -- LibKa0s testkit` (42 files, +4992 -1255).

## Per-file minors (3c)

Loop over the tag's `LibKa0s.xml` and `LibKa0sForever.xml`; files that moved (empty old = new):

| File | old | new |
|---|---|---|
| CoreIcon.lua | | 1 |
| TooltipBlock.lua | 3 | 4 |
| TooltipBlockRoles.lua | | 1 |
| FeedModel.lua / FeedRow.lua | 8 / 8 | 9 / 9 |
| WaypointArrowProvider.lua | | 1 |
| SkinPaintExtras.lua | 19 | 20 |
| SkinPaintTitle.lua | | 1 |
| SkinPaintControls.lua | 21 | 22 |
| SkinEUI.lua | 5 | 6 |
| Widgets.lua | 34 | 35 |
| WidgetsReorder.lua | 7 | 8 |
| WidgetsAutocomplete.lua | 8 | 9 |
| WidgetsHeader.lua | 7 | 8 |
| WidgetsReorderPool.lua | | 1 |
| WidgetsVirtualBand.lua | | 1 |
| Export.lua / ExportWindow.lua | 1 / 2 | 2 / 3 |
| DebugLog.lua / DebugLogDiagnostics.lua | 26 / 18 | 27 / 19 |
| Options.lua | 42 | 43 |
| OptionsFlow / IdSuggest / IdList / Tabbed / Scroll / Nav / IconChooser | 4 / 2 / 9 / 4 / 14 / 7 / 2 | 5 / 3 / 10 / 5 / 15 / 8 / 3 |
| IconBrowserWindow.lua | 3 | 4 |
| ForeverDB / ForeverDBCreatures / ForeverDBLoad (pruned, see below) | 8 / 2 / 1 | 10 / 3 / 2 |
| Recipes / RecipesForever (pruned) | 2 / 1 | 3 / 2 |

No cross-major skew: every file the addon held matched v1.137.0 before the copy.

## Diffs (3d)

After the copy, before the prune: `diff -rq --strip-trailing-cr` and `diff -rq` of `<tag>/LibKa0s` vs
`libs/LibKa0s` and `<tag>/testkit` vs `tests/_kit` all empty. No file removed upstream survives here.

## Consumption (3e)

`grep -rhoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' --exclude-dir=libs --exclude-dir=_kit`: Bus,
Compat, Core, DebugLog, Env, IconBrowser, Item, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema,
Skin, Slash, Tooltip, Widgets (addon code), plus the test-side lookups recorded in the v1.137.0 bundle.
No lookup of ForeverDB or Recipes in addon code (ISF-OR-01).

## Kit revision (3f)

`grep -n 'Kit.VERSION' testkit/framework.lua tests/_kit/framework.lua` -> 81 (tag) vs 78 (addon). Both
payloads move together in one commit (the pairing rule).

## Contract changes under unchanged signatures (3g) — Blockers

Consumed majors that moved: Core (CoreIcon), Skin, Widgets, Options, DebugLog, IconBrowser. From the
tag's `CHANGELOG.md` v1.138.0 *What a consumer owes* lines:

1. **Options stub parity** (OptionsTabbed minor 5 adds `O.KeepProbe`, `LibKa0s/OptionsTabbed.lua:345`;
   "a host stub of the instance answering `Kit.assertSurfaceParity` adds `KeepProbe`").
   `settings/OptionsSetup.lua`'s library-absent stub gains `KeepProbe` as a no-op (nothing is kept
   without the library).
2. **The icon crop moved to 0.08** (CoreIcon minor 1, SkinPaintControls minor 22, Widgets minor 35:
   "re-pin a suite pinning ... a 0.07 crop or `W.IconText`'s `64:64:5:59:5:59`"). Two suites re-pinned:
   `tests/test_rows_secure.lua` (the outfit art's default `S.IconBorder` crop, 0.07 -> 0.08) and
   `tests/test_broker.lua` (`NS.IconText` markup, `:64:64:5:59:5:59|t` -> `:100:100:8:92:8:92|t`).
   The two hand-written 0.07 crop tables (`modules/Broker.lua:69`, `modules/Dock.lua:306`) are not
   blockers (still green); they move to `Core.CropIcon` in `IR-R-OutfitterReborn` (R18).
3. **Options first-visit stepping, Export job, DebugLog stepped report**: no suite failed under them
   (this addon's settings suites stay green; it uses no ExportWindow).

## Span back-fill (3h)

Vendored tags since the store's horizon are all recorded (v1.137.0 by `2026-12-20-v1.137.0`). No span
bundle.

## Declarations (3i, 3j, #153)

- `CLAUDE.md:49: LibKa0s icons: all (icon browser).` kept (the outfit icon browser is a chooser).
- New line `CLAUDE.md:50: LibKa0s forever: no.` (decided by the run's plan: `no` everywhere except Item
  Search and TradeCraft; this addon reads no ForeverDB or Recipes).
- Prune (`lua <tag>/tools/prune-icons.lua .`): icons kept all; `sounds none ... kept 0 file(s), removed
  362`; `forever no; kept 0 file(s), removed 7` (ForeverDB.lua, ForeverDBCreatures.lua,
  ForeverDBLoad.lua, GatherNodes.lua, Recipes.lua, RecipesForever.lua, LibKa0sForever.xml). The tag's
  `LibKa0s.xml` no longer lists them, and `OutfitterReborn.toc` lists only `libs\LibKa0s\LibKa0s.xml`.
- Tests that read the icon folder hold under `all`. No `__releaseChrome` mirror. README credits unchanged.
