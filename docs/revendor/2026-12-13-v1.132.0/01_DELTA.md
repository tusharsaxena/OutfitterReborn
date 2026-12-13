Delta: LibKa0s v1.131.1 -> v1.132.0

Recorded before the copy. Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.132.0 LibKa0s testkit tools` (tag commit 0c70eaf4, which contains the LK-REV fixes af5e44a2). The tag is LOCAL: it was cut on the library's run branch `feat/2026-12-13-issue-batch` and is pushed only at the run's finalize. Run on `feat/2026-12-13-issue-batch` as item RV-OR of Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`. No owner is present: the run decides adoption (its brief: re-vendor, re-pin, adopt LibKa0s#138 where test or sim draws the player, fix this repo's open LibKa0s#135 rows). This run makes no GitHub writes: a decline is recorded here, not filed.

## Step 0 pre-flight

Run for this addon only. Newest single-tag bundle `2026-12-10-v1.131.0` states base v1.130.1 on line 1; the provenance line before its re-vendor commit named v1.130.1. `ok`: no base correction is owed.

## 3a Base

- `grep -n '[Bb]undles' CLAUDE.md` printed `47:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.131.1 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` = `93b28f5` (RV-1311: re-vendor LibKa0s v1.131.1), whose CLAUDE.md names v1.131.1.
- `diff -rq <v1.131.1 extract>/LibKa0s libs/LibKa0s` printed only `Only in <extract>/LibKa0s/media/sounds: callout` (the sound prune: no `LibKa0s sounds:` line means none), and `diff -rq <extract>/testkit tests/_kit` printed nothing, so the payload is v1.131.1. The base is v1.131.1.
- `git -C ../LibKa0s log --oneline v1.131.1..v1.132.0` lists 10 commits: 173ca1e1 LK-138, a5e713a3 LK-137, b517dfd6 LK-136, 3f6c5604 LK-135, 8a432870 LK-FP, 534096c5 LK-TABS, 05ef2fc2 LK-EUI, af5e44a2 LK-REV, 9371f3da v1.132.0, 0c70eaf4 release record. `git -C ../LibKa0s diff --stat v1.131.1 v1.132.0`: 63 files changed. No tag lies between the two.

## 3b/3c Per-file minors

The provenance line and the minors agree (3b). The loop over the tag's `LibKa0s/LibKa0s.xml` prints a difference for seven files:

| File | Old | New |
|---|---|---|
| `SkinEUI.lua` | `EUI_MINOR = 4` | 5 |
| `WidgetsHeader.lua` | `HEADER_MINOR = 4` | 5 |
| `WidgetsFramePick.lua` | (new file) | `FRAMEPICK_MINOR = 1` |
| `OptionsTabs.lua` | `TABS_MINOR = 18` | 19 |
| `OptionsComposeMaster.lua` | `MASTER_MINOR = 2` | 3 |
| `Perf.lua` | `LibKa0s-Perf-1.0`, 18 | 19 |
| `Sim.lua` | `LibKa0s-Sim-1.0`, 8 | 9 |

Every other file keeps its v1.131.1 minor. One file is new (`WidgetsFramePick.lua`, loaded after `WidgetsDragPlace.lua`), none removed, none behind: no cross-major skew. No `NEEDS_*` floor rises (tag `CHANGELOG.md`, v1.132.0 block).

## 3d Diffs

Before the copy, `diff -rq --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s` printed the six changed files, `LibKa0s.xml`, `Only in <extract>/LibKa0s: WidgetsFramePick.lua` and the `media/sounds/callout` line; nothing was `Only in` the addon. `diff -rq <extract>/testkit tests/_kit` printed `README.md`, `framework.lua` and `Only in <extract>/testkit: real_name.lua`.

After the copy and before the prune, `diff -r --strip-trailing-cr` and `diff -rq` of both payloads printed nothing.

## 3e Consumption

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua'` outside `libs/` and `tests/`, unique majors: Bus, Callout, Charts, Compat, Core, DebugLog, Env, Export, Feed, ForeverDB, IconBrowser, Item, Launcher, Lifecycle, Media, Options, Perf, Pool, Recipes, Role, Schema, Sim, Skin, Slash, Tooltip, Verdict, WaypointArrow, Widgets. Unchanged since v1.131.0. All five moved majors (Options, Widgets, Skin, Sim, Perf) are looked up here.

## 3f Kit

`Kit.VERSION` 74 -> 75 (`tests/_kit/framework.lua:20`; the extract's `testkit/framework.lua:20`). Revision 75 adds `real_name.lua` (`Kit.guardRealName`, `Kit.assertNoRealName`, `Kit.REAL_NAME`, published by `Kit.expose`). Both payloads move together in one commit, so the pairing rule holds by construction.

## 3g Contract delta

Majors read (moved a minor AND looked up here): Options, Widgets, Skin, Sim, Perf.

- **OptionsComposeMaster 2 -> 3.** The `lockIsPreview` Lock frame tooltip sentence changes. This addon does not pass `lockIsPreview` (its unlocked bar shows real outfits; test mode is a standalone row), and no suite or smoke row quotes the sentence (`grep -rn 'lockIsPreview\|placeholder content' . --include='*.lua' --include='*.md'` outside `libs/`, `tests/_kit/` and frozen bundles finds only a frozen superpowers checklist). Nothing to re-pin.
- **OptionsTabs 18 -> 19.** `muted` is a new, optional tab field; nothing moves for a host that does not pass it.
- **WidgetsHeader 4 -> 5, WidgetsFramePick 1.** `spec.minimize` and `W.Fold` are opt-in; the frame picker is new. No suite here stubs the Widgets table by name.
- **SkinEUI 4 -> 5.** Under the `eui` source `S.Checkbox` now forwards `borderInset` and `hover`. `grep -rn 'borderInset' --include='*.lua' modules core settings` finds no caller here, so no paint moves.
- **Sim 8 -> 9.** Three lib-level members added; no session, panel or strip path changes. No suite here stubs the Sim table by name.
- **Perf 18 -> 19.** The report and start ack gain a `client:` context line; on Forever `who:` reads `CharacterKey()`/`RealmKey()`. No suite here counts context lines or matches a `who:` line (`tests/test_perf_harness.lua:416` and `tests/test_surface_parity.lua:141` read the library-absent stub's first line only).

No host-supplied `__Attach*` member exists here (`grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing).

### Blockers

None.

### Re-pins (m1-adoption-notes "Every addon")

- `tests/run.lua`'s floor list of library files names `WidgetsFramePick.lua` after `WidgetsDragPlace.lua`.
- No suite pins `MODULES.OptionsTabs`, `OptionsComposeMaster`, `WidgetsHeader`, `SkinEUI`, `Sim`, `Perf` or `KIT_VERSION` (`grep -rnE 'OptionsTabs|OptionsComposeMaster|WidgetsHeader|SkinEUI|KIT_VERSION|MODULES' tests --include='*.lua' --exclude-dir=_kit` finds the floor list in `tests/run.lua`, two comments, and the addon's own `NS.LIFECYCLE_MODULES`, none a library pin): nothing else to re-pin.

## 3h Span

`grep -vxF -f recorded.txt vendored.txt` over the store since its horizon 2026-11-03 prints `v1.131.1`: vendored by `93b28f5` with no bundle. The span bundle `../2026-12-13-v1.131.1-v1.131.1/` records it.

## 3i Icons

`LibKa0s icons: all (icon browser).` is kept as the next line under the provenance line (the player picks among the whole catalog in the icon browser). No provenance split is needed. The prune keeps every icon and removes `media/sounds/callout` (no `LibKa0s sounds:` line). README credits unchanged: all three icon sets still ship. Under `all` there is no hand list to drift; the owner's in-client smoke stays the backstop.

## 3j Tests over the icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua'` outside `_kit/` finds the same lines as at v1.131.0 (`tests/test_credits.lua`, `tests/test_packaging.lua`, `tests/test_skeleton.lua`). All hold under `all`. No blocker.

## Dead stub mirrors

`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing. No README provenance line.
