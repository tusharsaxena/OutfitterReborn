Delta: LibKa0s v1.124.1 -> v1.129.0

Recorded before the copy. Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.129.0 LibKa0s testkit tools` (tag commit 1e8cca11, pushed: `git ls-remote --tags origin v1.129.0` prints the tag object a47890cf). Run under Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`, milestone M6, items RV-OutfitterReborn, ORB-3 and ORB-17. That plan pre-decides the mandated adoptions (its `01_SPEC.md` §6 and `plan-data/m3-handoff.md`), so they are recorded as decided in `03_DECISIONS.md`. Declines go to the run's owner-directed register (`DECLINES.md`), not GitHub issues (owner ruling).

## Step 0 pre-flight (this addon)
Newest single-tag bundle `2026-12-02-v1.124.1` states base v1.124.0. The provenance line before its re-vendor commit 40a24da named v1.124.0, so the check is ok. No base correction is owed.

## 3a Base
- `grep -n 'Bundles' CLAUDE.md` before the roll printed `47:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).`
- `git log -1 --format=%h -- libs/LibKa0s tests/_kit` = 40a24da, whose CLAUDE.md names v1.124.1. One CLAUDE.md commit since (3c75581, ORB-4, the doc list) leaves the line alone.
- `diff -rq` of the v1.124.1 extract against the payload printed only `Only in <extract>/LibKa0s/media/sounds: callout` (the sound prune), and the kit matched, so the payload is v1.124.1.
- Library range: `git -C ../LibKa0s log --oneline v1.124.1..v1.129.0` lists 69 commits over v1.125.0, v1.126.0, v1.127.0, v1.128.0 and v1.129.0. None of the four middle tags was vendored here; the range covers them.

## 3b/3c Per-file minors that moved (old = this addon at v1.124.1, new = v1.129.0)
From the loop over the tag's `LibKa0s.xml` (`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+'` on each side). The provenance line and the minors agree (3b): every old value is v1.124.1's.
```
Core.lua 20->21           CorePixel.lua 2->3          TooltipBlock.lua 1->2
Lifecycle.lua 3->4        Bus.lua 2->3                Schema.lua 3->4
ForeverDB.lua 4->6        Recipes.lua new (2)         RecipesForever.lua new (1)
GatherNodes.lua new (1)   Verdict.lua 3->4            VerdictSettings.lua 2->3
Toast.lua 4->5            Feed.lua 4->5               FeedModel.lua 6->8
FeedRow.lua 5->8          FeedRowFit.lua 2->3         FeedPreview.lua 2->3
CalloutSettings.lua 6->7  Charts.lua 3->4             Skin.lua 18->19
SkinAce.lua 9->10         Widgets.lua 31->32          WidgetsDragHandle.lua 18->19
WidgetsCopyWindow.lua 7->8  WidgetsHeader.lua 3->4    WidgetsDragPlace.lua 2->3
Export.lua new (1)        ExportWindow.lua new (1)    DebugLog.lua 23->24
DebugLogDiagnostics.lua 15->17  DebugLogGates.lua 1->2  Slash.lua 23->24
Launcher.lua 11->12       Options.lua 39->40          OptionsWidgets.lua 46->47
OptionsAppearance.lua 7->8  OptionsSkinPickerQueue.lua 1->2  OptionsMedia.lua 4->5
OptionsIconChooser.lua 1->2  IconBrowser.lua 3->4     IconBrowserLease.lua new (1)
Perf.lua 16->17           Sim.lua 6->7                SimPanel.lua 11->12
SimPanelRender.lua 4->5
```
Six files are new in this range (Recipes, RecipesForever, GatherNodes, Export, ExportWindow, IconBrowserLease). No file is behind (no cross-major skew) and none is removed upstream.

## 3d Diffs
Before the copy, `diff -rq --strip-trailing-cr` of the extract against `libs/LibKa0s` lists the files above as differing or new, plus `Only in <extract>/LibKa0s/media/sounds: callout` (the sound prune); the kit differs at revision 68 -> 72. After the copy and before the prune, both diffs of both payloads must print nothing; the result is recorded in `05_SUMMARY.md`.

## 3e Consumption
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' --exclude-dir=libs --exclude-dir=tests` names eighteen majors, one lookup site each except Slash (three) and Tooltip (four): Env (core/EnvSetup.lua:4), Media (core/MediaSetup.lua:4), Compat (core/Compat.lua:44), Item (core/ItemSetup.lua:16), Tooltip (core/CoreSetup.lua:57, :84, :151, :162), Core (core/CoreSetup.lua:194), Launcher (core/LauncherSetup.lua:9), Lifecycle (core/LifecycleSetup.lua:18), Slash (core/LifecycleSetup.lua:148, settings/Slash.lua:123, settings/Schema.lua:144), Bus (core/Bus.lua:61), DebugLog (core/DebugLogSetup.lua:11), Perf (core/PerfSetup.lua:15), Pool (core/PoolSetup.lua:13), Widgets (core/WidgetsSetup.lua:33), Skin (core/SkinSetup.lua:86), IconBrowser (modules/IconBrowserSetup.lua:48), Schema (settings/Schema.lua:140), Options (settings/OptionsSetup.lua:19).

Moved minors under a consumed major: Core, Lifecycle, Bus, Schema, Skin, Widgets, DebugLog, Slash, Launcher, Options, IconBrowser, Perf. Unconsumed majors in the payload (Glow, Toast, Charts, Sim, ForeverDB, Feed, Callout, Verdict, TooltipBlock, WaypointArrow, Role, Recipes, Export) feed Step 5's class C.

## 3f Kit
`Kit.VERSION` 68 -> 72 (`tests/_kit/framework.lua:20` against the extract's `testkit/framework.lua:20`). Revisions 69 and 70 add ForeverDB and Recipes fixture rows, 71 adds `Kit.run{ afterSuite }` and drops each case body after it runs, 72 carries LIB-ORB-3 (a cheaper `M.__fire`: this addon's own review finding U-001, item ORB-3), LIB-DW-18 (`M.__hooks()` / `M.__fireHooks()`) and the lint config gate. Both payloads move together in one commit, so the pairing rule holds by construction.

## 3g Contract delta
Read: the tag's CHANGELOG blocks v1.125.0 to v1.129.0, each block's *What a consumer owes* line, for the twelve consumed majors that moved. Every one reads "nothing unless it adopts" or "a suite pinning MODULES.<x> re-pins". No member, argument or return shape changes under a surface this addon calls; no `NEEDS_*` floor rises. The one semantic change under a consumed surface is IconBrowser minor 4's swatch picker (LIB-QCS-15): the default tracking now wraps `OnClick` and restores it on release instead of `HookScript`, and `spec.trackPicker` keeps its old meaning. This addon passes no `trackPicker` or `releasePicker` (`grep -rn 'trackPicker\|releasePicker' --include='*.lua' --exclude-dir=libs --exclude-dir=_kit .` prints nothing), so it takes the fix as delivered. No host-supplied `__Attach*` member exists here (`grep -rn '__Attach' --include='*.lua' --exclude-dir=libs --exclude-dir=_kit .` prints nothing).

### Blockers
No suite pins a moved minor, a moved version key or kit revision 68 (`grep -rnE '\b(68|1\.3\.3|39\.|31\.4)\b' tests --include='*.lua'` outside `_kit/` finds no pin). The first gate after the copy read 4 failures out of 1710; all four are fixed in the re-vendor commit:

1. **A contract that moved under an unchanged signature (3g).** OptionsIconChooser minor 2 now hands the row's `fileIdOnly = true` to the lease in its Open request (tag `LibKa0s/OptionsIconChooser.lua:385`), and IconBrowser minor 4 makes that request FileDataID-only, so `Choose()` refuses a glyph with `false, "notFileId"` and the browser stays open (tag `LibKa0s/IconBrowser.lua:1002`). At v1.124.1 the glyph was chosen, the browser closed, and this addon's `defaultOpener` wrapper (modules/IconBrowserSetup.lua, ORB-1) printed one gray line. `tests/test_window_settings.lua`'s *the drawn row opens the shared browser* case asserted the old close and the line; it now asserts the refusal, its reason, the open browser, no write and no line. The wrapper is unreachable from that row from this commit on; its removal and `DefaultOpener`'s own `req.fileIdOnly` are ORB-17's commit (C-001b).
2. **New members on surfaces held key-for-key against a host stub.** `tests/test_skinsetup.lua` (Skin facade: `Escape`, Skin minor 19), `tests/test_surface_parity.lua` (Options Helpers: `SkinNoticeArm`, Options minor 40; Slash instance: `PerfHeldLine`, Slash minor 24). Each is listed in that case's ignore with the reason the host does not read it. `SkinNoticeArm` is taken up by the skin-notice adoption, which guards on `type(O.SkinNoticeArm) == "function"`, so the stub still need not carry it.

One runner floor is extended, per the M3 hand-off: `tests/run.lua`'s EXPECTED list gains `IconBrowserLease.lua`, the file `IB.Lease` moved into (ISS-LK128), so the floor still fails loudly if the .xml stops naming a file of a leased major.

## 3h Span
`grep -vxF -f recorded.txt vendored.txt` over the store since its horizon 2026-11-03 prints nothing. No span bundle is owed.

## 3i Icons
`LibKa0s icons: all (icon browser).` is kept as the next line under the provenance line (decided: the player picks among the whole catalog in the icon browser). Prune: icons kept whole; `media/sounds/` removed as before (no `LibKa0s sounds:` line). README credits unchanged: all three sets still ship.

## 3j Tests over the icon folder
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua'` outside `_kit/` finds tests/test_credits.lua:153, tests/test_packaging.lua:153, :229-231, :240 and tests/test_skeleton.lua:105. All hold under `all`. No blocker.
