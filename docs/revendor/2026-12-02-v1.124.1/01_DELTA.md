Delta: LibKa0s v1.124.0 -> v1.124.1

Recorded before the copy. Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.124.1 LibKa0s testkit tools` (tag commit 2189d2e0, pushed: `git ls-remote --tags origin v1.124.1` prints it). Run under Ka0sAddonsCommonTasks `docs/2026-12-02-LIBKA0S_V1_124_1_HOTFIX/`, item RV1241-OR. That plan rules there is nothing to adopt, so Steps 5 to 7 do not run.

## Step 0 pre-flight (this addon)
Newest single-tag bundle `2026-12-01-v1.124.0` states base v1.114.0. The provenance line before its re-vendor commit de2c1dd named v1.114.0, so the check is ok.

## 3a Base
- `grep -n 'Bundles' CLAUDE.md` before the roll printed `47:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.0 (MIT).`
- `git log -1 --format=%h -- libs/LibKa0s tests/_kit` = de2c1dd, whose CLAUDE.md names v1.124.0. No CLAUDE.md commit since moves the line.
- `diff -rq` of the v1.124.0 extract against the payload printed only `Only in <extract>/LibKa0s/media/sounds: callout` (the sound prune), and the kit matched, so the payload is v1.124.0.
- Library range: `git -C ../LibKa0s log --oneline v1.124.0..v1.124.1` lists 6 commits (SD124-LK sync docs, WidgetsDragPlace 2, the payload-wide secret-first readers, review findings, two merges).

## 3b/3c Per-file minors that moved (old = this addon at v1.124.0, new = v1.124.1)
From the loop over the tag's `LibKa0s.xml`:
```
Feed.lua              old: 3  new: 4
FeedModel.lua         old: 5  new: 6
FeedRow.lua           old: 4  new: 5
FeedRowFit.lua        old: 1  new: 2
FeedInput.lua         old: 2  new: 3
FeedPreview.lua       old: 1  new: 2
Callout.lua           old: 6  new: 7
WidgetsDragPlace.lua  old: 1  new: 2
```
Version keys: Widgets 31.4.7.18.3.8.8.7.3.2.2, Feed 4.6.5.2.3.2, Callout 7.1.1.6. No file is behind (no cross-major skew), no file is added and none is removed upstream.

## 3d Diffs
Before the copy, `diff -rq --strip-trailing-cr` of the v1.124.1 extract against `libs/LibKa0s` lists exactly the eight files above as differing, plus `Only in <extract>/LibKa0s/media/sounds: callout` (the sound prune). The kit diff is empty. After the copy and before the prune, both diffs of both payloads must print nothing; the result is recorded in `05_SUMMARY.md`.

## 3e Consumption
The addon looks up Widgets (core/WidgetsSetup.lua:33) and does not look up Feed or Callout outside `libs/` and `tests/`. Only WidgetsDragPlace among the moved files sits under a consumed major.

## 3f Kit
`Kit.VERSION` 68 -> 68 (`tests/_kit/framework.lua:20`); the kit payload is byte-identical. Both payloads still move together, so the pairing rule holds by construction.

## 3g Contract delta
The tag's CHANGELOG v1.124.1 block: each private `finite` number reader asks `issecretvalue` before it compares, so a secret number no longer raises. No member, no argument and no return shape changes; no `NEEDS_*` floor rises. No host-supplied `__Attach*` member exists here (`grep -rn '__Attach' --include='*.lua' --exclude-dir=libs --exclude-dir=_kit .` prints nothing).

### Blockers
None. No suite here pins a moved minor or version key (`grep -rnE '31\.4\.7\.18|4\.6\.5\.2|6\.1\.1\.6|DragPlace|Callout|Feed' tests --include='*.lua'` outside `_kit/` finds only the file name `WidgetsDragPlace.lua` in `tests/run.lua`'s EXPECTED floor, which still holds).

## 3h Span
No unrecorded vendored tag: the only payload commit since the store's newest bundle is de2c1dd (v1.124.0), which `2026-12-01-v1.124.0` records. No span bundle is owed.

## 3i Icons
`LibKa0s icons: all (icon browser).` is kept as the next line under the provenance line. Prune: icons kept whole; `media/sounds/` removed as at v1.124.0 (no `LibKa0s sounds:` line). README credits unchanged.

## 3j Tests over the icon folder
Unchanged from v1.124.0: test_credits.lua, test_packaging.lua and test_skeleton.lua all hold under `all`. No blocker.
