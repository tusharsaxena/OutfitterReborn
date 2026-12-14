Delta: LibKa0s v1.132.0 -> v1.133.0

Recorded before the copy. Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.133.0 LibKa0s testkit tools` (tag commit 07813e50). The tag is LOCAL (`git -C ../LibKa0s ls-remote --tags origin v1.133.0` prints nothing): it was cut on the library's run branch `feat/2026-12-13-issue-batch` and is pushed only at the run's finalize. Run on `feat/2026-12-13-issue-batch` as item RV133-OR of Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md`. No owner interview: the run's brief decides adoption. This run makes no GitHub writes.

## Step 0 pre-flight

Run for this addon only. Newest single-tag bundle `2026-12-13-v1.132.0` states base v1.131.1 on line 1; the provenance line before its re-vendor commit `efe4a6b` named v1.131.1 (`git show efe4a6b^:CLAUDE.md`). `ok`: no base correction is owed.

## 3a Base

- `grep -n '[Bb]undles' CLAUDE.md` printed `47:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.132.0 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` = `efe4a6b` (RV-OR: re-vendor LibKa0s v1.132.0), whose CLAUDE.md names v1.132.0.
- `diff -rq --strip-trailing-cr <v1.132.0 extract>/LibKa0s libs/LibKa0s` printed only `Only in <extract>/LibKa0s/media/sounds: callout` (the sound prune), and `diff -rq <extract>/testkit tests/_kit` printed nothing: the payload is v1.132.0. The base is v1.132.0.
- `git -C ../LibKa0s log --oneline v1.132.0..v1.133.0` lists 4 commits, all LK-139: 183b1cdf (characterization), cd765532 (the console fold, DebugLogWindow minor 6), 39231f1e (v1.133.0), 07813e50 (release record).

## 3b/3c Per-file minors

The provenance line and the minors agree (3b). The loop over the tag's `LibKa0s/LibKa0s.xml` prints one difference:

| File | Old | New |
|---|---|---|
| `DebugLogWindow.lua` | `WINDOW_MINOR = 5` | 6 |

Every other file keeps its v1.132.0 minor. No file new or removed, none behind: no cross-major skew. No `NEEDS_*` floor rises (tag `CHANGELOG.md`, v1.133.0 block).

## 3d Diffs

Before the copy, `diff -rq --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s` printed `DebugLogWindow.lua differ` and the `media/sounds/callout` line; `diff -rq --strip-trailing-cr <extract>/testkit tests/_kit` printed nothing. After the copy and before the prune, `diff -r --strip-trailing-cr` and `diff -rq` of both payloads printed nothing.

## 3e Consumption

DebugLog is looked up here (`core/DebugLogSetup.lua`, `NS.DebugLog`): the console is this addon's. Unchanged since v1.132.0.

## 3f Kit

`Kit.VERSION` 75 on both sides (`tests/_kit/framework.lua:20`). The kit does not move; the pairing rule holds by construction.

## 3g Contract delta

Majors read (moved a minor AND looked up here): DebugLog (DebugLogWindow 5 -> 6, `docs/api/DebugLog/version-24.17.2.6-docs.md`). The console's title bar gains the stock minimize mark inward of settings (Copy, Clear, minimize, settings, close) and one session-only `W.Fold`. No host-supplied member and no `__Attach*` site (`grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing).

### Blockers

None.

### Re-pins (the tag's *What a consumer owes*)

- `grep -rnE 'DebugLogWindow|WINDOW_MINOR|titleBarOffsets|-54|-78' tests --include='*.lua' --exclude-dir=_kit` finds `tests/run.lua`'s floor list (file name only) and `tests/test_packaging.lua:191-198`, which counts the console's `{ key = ..., icon = ... }` extras rows (copy, clear). The minimize mark is `spec.minimize`, not an extras row, so the count stays 2 and its art is covered by `all`. No suite pins the console's offsets, title-bar order, minimum width or `MODULES.DebugLogWindow`. Nothing to re-pin.

## 3h Span

The v1.132.0 bundle recorded the newest vendored tag; nothing unrecorded.

## 3i Icons

`LibKa0s icons: all (icon browser).` kept under the provenance line. The prune keeps every icon and removes `media/sounds/callout` (362 files; no `LibKa0s sounds:` line). README credits unchanged.

## 3j Tests over the icon folder

Same lines as at v1.132.0 (`tests/test_credits.lua`, `tests/test_packaging.lua`, `tests/test_skeleton.lua`), all holding under `all`. No blocker.

## Dead stub mirrors

`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing. No README provenance line.
