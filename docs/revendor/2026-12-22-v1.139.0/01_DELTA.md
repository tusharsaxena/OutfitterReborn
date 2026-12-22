Delta: LibKa0s v1.138.0 -> v1.139.0

Run: Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/` item `FU-RV-OutfitterReborn`, on
`feat/2026-12-22-ir-followups`, non-interactive. Payload taken from the local tag v1.139.0
(`git -C ../LibKa0s archive v1.139.0 LibKa0s testkit tools`, tag commit `d4f23162`, not yet pushed).

## Base (3a, 3b, Step 0)

- `grep -n '[Bb]undles' CLAUDE.md` -> `CLAUDE.md:48: Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.138.0 (MIT).`
- Last payload commit (`git log -1 -- libs/LibKa0s tests/_kit`) is the IR-RV-OutfitterReborn re-vendor,
  whose provenance line names v1.138.0. The two agree.
- `git -C ../LibKa0s archive v1.138.0 LibKa0s testkit` against the tree before the copy: content-identical
  apart from the seven Forever files (`forever: no`) and `media/sounds` (no sounds line), both pruned by
  declaration. No cross-major skew.
- Step 0: newest single-tag bundle `2026-12-22-v1.138.0` states base v1.137.0; the provenance before
  its re-vendor commit was v1.137.0. `ok`.
- Range: `git -C ../LibKa0s log --oneline v1.138.0..v1.139.0` (10 commits: FU-LK-VB, FU-LK-POOL,
  FU-LK-KEEP, FU-LK-163, FU-LK-TIPFONT, FU-LK-REV, FU-LK-REL);
  `git -C ../LibKa0s diff --stat v1.138.0 v1.139.0 -- LibKa0s testkit` (9 files, +2153 -186).

## Per-file minors (3c)

Loop over the tag's `LibKa0s.xml` and `LibKa0sForever.xml`; files that moved (empty old = new):

| File | old | new |
|---|---|---|
| TooltipBlock.lua | 4 | 5 |
| TooltipBlockRoles.lua | 1 | 2 |
| WidgetsReorder.lua | 8 | 9 |
| WidgetsReorderPool.lua | 1 | 2 |
| WidgetsVirtualBand.lua | 1 | 2 |
| ExportWindow.lua | 3 | 4 |
| ExportChat.lua | | 1 |
| OptionsTabbed.lua | 5 | 6 |

Every other file at its v1.138.0 minor. `LibKa0s.xml` gains `ExportChat.lua` after `ExportWindow.lua`.

## Diffs (3d)

After the copy, before the prune: `diff -rq --strip-trailing-cr` and `diff -rq` of `<tag>/LibKa0s` vs
`libs/LibKa0s` and `<tag>/testkit` vs `tests/_kit` all empty. No file removed upstream survives here.

## Consumption (3e)

Unchanged from the v1.138.0 bundle: Bus, Compat, Core, DebugLog, Env, IconBrowser, Item, Launcher,
Lifecycle, Media, Options, Perf, Pool, Schema, Skin, Slash, Tooltip, Widgets. Of the moved majors the
addon consumes Options (OptionsTabbed) and Widgets; it looks up neither Export nor TooltipBlock, and
draws no `ReorderPool` or `VirtualBand`.

## Kit revision (3f)

`grep -n 'Kit.VERSION' testkit/framework.lua tests/_kit/framework.lua` -> 81 and 81. The kit did not
move; both payloads still travel in one commit (the pairing rule).

## Contract changes under unchanged signatures (3g) — Blockers

From the tag's `CHANGELOG.md` v1.139.0 *What a consumer owes* lines:

1. **Options stub parity** (OptionsTabbed minor 6 adds `O.KeepOwn` and `O.KeepDefer`,
   `LibKa0s/OptionsTabbed.lua:793` and `:842`; "a degraded stub checked by `Kit.assertSurfaceParity`
   adds `KeepOwn` and `KeepDefer`"). Red before the fix: `parity: the Options stub carries every public
   member of the live Helpers surface` (`KeepDefer is missing; KeepOwn is missing`). Fixed in
   `settings/OptionsSetup.lua`'s library-absent stub with the library's own no-body answers:
   `KeepOwn` answers false, `KeepDefer` answers a `part` that runs the fill, a no-op `done` and false.
2. **Minor pins** (TooltipBlock 5 / Roles 2, WidgetsReorder 9 / Pool 2, VirtualBand 2, Export
   `MODULES`): no suite in this addon pins them. `tests/run.lua`'s `EXPECTED` list is a subset check
   that names no Export file, so it needs no `ExportChat.lua` entry.
3. ExportWindow, the band fix and the tooltip font guard: behaviour-only, nothing in this addon's code.

## Span back-fill (3h)

Vendored tags since the store's horizon are all recorded (v1.138.0 by `2026-12-22-v1.138.0`). No span
bundle.

## Declarations (3i, 3j)

- `CLAUDE.md:49: LibKa0s icons: all (icon browser).` kept (the outfit icon browser is a chooser).
- `CLAUDE.md:50: LibKa0s forever: no.` kept; `OutfitterReborn.toc` lists only `libs\LibKa0s\LibKa0s.xml`.
- Prune (`lua <tag>/tools/prune-icons.lua .`): icons all kept; sounds none (the 362 sound files the copy
  brought back removed again); `forever no; kept 0 file(s), removed 7` (ForeverDB.lua,
  ForeverDBCreatures.lua, ForeverDBLoad.lua, GatherNodes.lua, Recipes.lua, RecipesForever.lua,
  LibKa0sForever.xml).
- Tests that read the icon folder hold under `all`. No `__releaseChrome` mirror. README credits unchanged.
