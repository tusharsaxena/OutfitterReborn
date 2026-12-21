Delta: LibKa0s v1.135.0 -> v1.137.0

Run: Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/` item `PL-RV-OutfitterReborn`
(`M4_REVENDOR_STEP.md`), on `feat/2026-12-19-perf-loads-windows`, non-interactive.

## Base (3a, 3b)

- `grep -n '[Bb]undles' CLAUDE.md` -> `CLAUDE.md:48: Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.135.0 (MIT).`
- Last payload commit: `git log -1 --format=%h -- libs/LibKa0s tests/_kit` -> `b9889bb` (R8B-RV1), whose
  provenance line names v1.135.0; its parent's names v1.134.0. The two agree.
- `git -C ../LibKa0s archive v1.135.0 LibKa0s testkit` against the tree: content-identical apart from
  `Only in <v1.135.0>/LibKa0s/media/sounds: callout` (the sound prune: no `LibKa0s sounds:` line means none).
- Step 0 pre-flight for this addon: newest single-tag bundle `2026-12-16-v1.135.0` states base v1.134.0;
  the provenance before `b9889bb` was v1.134.0. `ok`.
- Range: `git -C ../LibKa0s log --oneline v1.135.0..v1.137.0` (41 commits);
  `git -C ../LibKa0s diff --stat v1.135.0 v1.137.0 -- LibKa0s testkit` (33 files, +5520 -417).

## Per-file minors (3c)

Loop over the tag's `LibKa0s/LibKa0s.xml`, each file's `local (MAJOR, )?[A-Z_]*MINOR` constant; files
that moved (an empty old column is new in this range):

| File | old | new |
|---|---|---|
| Stepper.lua (new major `LibKa0s-Stepper-1.0`) | | 1 |
| ForeverDB.lua | 6 | 8 |
| ForeverDBCreatures.lua | | 2 |
| ForeverDBLoad.lua | | 1 |
| VerdictScore.lua | 1 | 3 |
| VerdictGear.lua | 2 | 4 |
| FeedPreview.lua | 3 | 4 |
| Skin.lua | 19 | 20 |
| Widgets.lua | 33 | 34 |
| WidgetsSearchBox.lua | | 1 |
| WidgetsLoading.lua | | 1 |
| WidgetsVirtualList.lua | | 1 |
| DebugLog.lua | 25 | 26 |
| DebugLogDiagnostics.lua | 17 | 18 |
| DebugLogTiming.lua | | 1 |
| Options.lua | 41 | 42 |
| OptionsTabbed.lua | 3 | 4 |
| OptionsScroll.lua | 13 | 14 |
| OptionsSkinPicker.lua | 14 | 15 |
| OptionsSkinPickerQueue.lua | 3 | 4 |
| OptionsMedia.lua | 5 | 6 |
| IconBrowserSources.lua | 1 | 2 |
| IconBrowser.lua | 5 | 6 |

No cross-major skew: every file the addon held matched v1.135.0 before the copy.

## Diffs (3d)

After the copy, before the prune: `diff -rq --strip-trailing-cr <tag>/LibKa0s libs/LibKa0s` and
`diff -rq --strip-trailing-cr <tag>/testkit tests/_kit` both empty. After the prune, the only difference
is the removed `media/sounds/callout` packs. No file removed upstream survives here. `media/` (icons,
sounds, textures) is unchanged in this range (`git diff --stat v1.135.0 v1.137.0 -- LibKa0s/media` empty).

## Consumption (3e)

`grep -rhoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)'` outside `libs/`: Bus, Callout, Charts, Compat,
Core, DebugLog, Env, Export, Feed, ForeverDB (one site, a test fake check), IconBrowser, Item, Launcher,
Lifecycle, Media, Options, Perf, Pool, Recipes, Role, Schema, Sim, Skin, Slash, Tooltip, Verdict,
WaypointArrow, Widgets. Stepper (new) has no lookup: an unadopted module (adoption is this run's
`PL-R-OutfitterReborn`).

## Kit revision (3f)

`grep -n 'Kit.VERSION' testkit/framework.lua tests/_kit/framework.lua` -> 78 (tag) vs 76 (addon).
Both payloads move together in one commit (the pairing rule).

## Contract changes under unchanged signatures (3g) — Blockers

Majors that moved and that this addon consumes: Options (Tabbed 4), Skin 20, Widgets 34, DebugLog 26,
IconBrowser 6, Verdict, Feed, ForeverDB. From the tag's `CHANGELOG.md` *What a consumer owes* lines:

1. **Kit inventory, `test_foreverdb_loads`** (kit revision 78, CHANGELOG v1.137.0 line 50 of the block):
   `tests/run.lua` must declare `{ name = "test_foreverdb_loads", dir = "tests/_kit/" }`. Fixed in the
   re-vendor commit, with its `docs/testing.md` row, its design §9.3 mirror
   (`docs/superpowers/specs/2026-11-03-design.md`, the kit row, as the v1.124.0 re-vendor did for
   `test_toc_paths`), the regenerated `docs/test-cases.md` and the README badge (1845 -> 1848).
2. **Options stub parity** (OptionsTabbed minor 4, CHANGELOG v1.137.0: "a degraded Options stub checked
   with `Kit.assertSurfaceParity` adds `ViewSwitch` and `ForgetTabs`"). `settings/OptionsSetup.lua`'s
   library-absent stub gains `ForgetTabs` (a no-op) and `ViewSwitch(ctx, fn)` (runs `fn(ctx)`).
3. **The library's shared PLAYER_ENTERING_WORLD frames** (ForeverDBLoad minor 1 `__loadFrame`, made at
   file load; Stepper minor 1 `__idleFrame`, made on the first `WhenIdle` job). The stand-down suites
   (`test_disabled`, `test_states`, `test_itemlink`) counted the scheduler's registration as this
   addon's. `tests/run.lua` now delivers PLAYER_ENTERING_WORLD to those two frames alone after
   OnEnable (`settleLibraryWorld`, Combat Trail's runner precedent), exposed as `T.settleLibraryWorld`
   for `tests/unit_load.lua`'s login. The major is spelled in pieces because
   `tests/test_missing_items.lua` scans test code for the base's name.
4. **`W.SearchBox` debounce** (WidgetsSearchBox minor 1): no host search box uses `W.SearchBox`
   (`grep -rn 'SearchBox' modules core settings` finds none), and the icon browser's own suites are
   the library's. Nothing to fix.
5. **`Skin:Repaint` paints only shown frames** (Skin minor 20): no host measures painted text in an
   `OnLooksChanged` pass (`grep -n 'GetStringWidth\|GetStringHeight' modules/*.lua` finds none). Nothing
   to fix; the skin-switch suite stays green.
6. **Verdict TTL, ForeverDB `limited`, FeedPreview**: no suite pins those minors or reads `vendorInfo`.

## Span back-fill (3h)

`grep -vxF -f recorded.txt vendored.txt` over the store from horizon 2026-11-03: empty. No span bundle.

## Icons (3i, 3j)

- `CLAUDE.md:49: LibKa0s icons: all (icon browser).` kept (the outfit icon browser is a chooser over the
  catalog). The prune (`lua <tag>/tools/prune-icons.lua .`) kept every icon and removed the 362 sound
  files (`sounds none (no LibKa0s sounds: line); kept 0 file(s), removed 362`).
- Tests that read the icon folder (`tests/test_credits.lua:153`, `tests/test_skeleton.lua:105`,
  `tests/test_packaging.lua:229-231`) hold under `all`; no change.
- No `__releaseChrome` mirror. README credits unchanged (all three sets still ship; `media/icons` did
  not move in this range).
