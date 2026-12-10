Delta: LibKa0s v1.130.0 -> v1.130.1

Recorded before the copy. Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.130.1 LibKa0s testkit tools` (tag commit 0fb3ee3e; pushed, `git -C ../LibKa0s ls-remote --tags origin v1.130.1` prints the tag object 871239e8). Run on `feat/2026-12-10-side-findings` as the consumer half of the library's SF-LIB item (KickCD side finding KC-AT-1). No owner is present: the run lead decides the adoption interview on the owner's behalf. This run makes no GitHub writes: a decline would be recorded in this bundle, not filed.

## Step 0 pre-flight

Run for this addon only (this run re-vendors one repo). Newest single-tag bundle `2026-12-09-v1.130.0` states base v1.129.0 on line 1; the provenance line before its re-vendor commit 655f476 named v1.129.0 (`tag_at` over `git log --format=%H -- libs/LibKa0s tests/_kit CLAUDE.md`). `ok`: no base correction is owed.

## 3a Base

- `grep -n '[Bb]undles' CLAUDE.md` printed `47:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.130.0 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` = 655f476, whose CLAUDE.md names v1.130.0. `git log --format='%h %s' 655f476..HEAD -- CLAUDE.md` prints nothing: no roll since.
- `diff -rq` of the v1.130.0 extract against the payload printed only `Only in <extract>/LibKa0s/media/sounds: callout` (the sound prune: no `LibKa0s sounds:` line means none), and `diff -rq <extract>/testkit tests/_kit` printed nothing, so the payload is v1.130.0. The base is v1.130.0.
- `git -C ../LibKa0s log --oneline v1.130.0..v1.130.1` lists 3 commits past the v1.130.0 merge (67f4cb8f kit revision 74, 8fbfb952 v1.130.1, 0fb3ee3e release record). `git -C ../LibKa0s diff --stat v1.130.0 v1.130.1` touches 22 files, none under `LibKa0s/` (`git -C ../LibKa0s diff --name-only v1.130.0 v1.130.1 -- LibKa0s | wc -l` = 0). No tag lies between the two.

## 3b/3c Per-file minors

The tag's `LibKa0s/LibKa0s.xml` lists 113 Lua files. No file under `LibKa0s/` changed between the two tags (the diff above prints nothing), so every file keeps its v1.130.0 minor, old = new for all 113. The provenance line and the minors agree (3b). No file is new, none removed, none behind: no cross-major skew. No `NEEDS_*` floor rises (tag `CHANGELOG.md`, v1.130.1 block: "every file at its v1.130.0 minor ... No payload file changes, no major is new, and no `NEEDS_*` floor rises").

## 3d Diffs

Before the copy:

- `diff -r --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s` and `diff -r` (bytes) both print only `Only in <extract>/LibKa0s/media/sounds: callout` (the sound prune). No content fork, no line-ending drift.
- `diff -rq --strip-trailing-cr <extract>/testkit tests/_kit` and the byte diff both list `README.md`, `framework.lua`, `run-automated-tests.sh` (revision 73 -> 74). Nothing is `Only in` the addon.

After the copy and before the prune, both diffs of both payloads must print nothing but the sound line's absence; the result is in `05_SUMMARY.md`.

## 3e Consumption

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua'` outside `libs/` and `tests/`, unique majors: Bus, Callout, Charts, Compat, Core, DebugLog, Env, Export, Feed, ForeverDB, IconBrowser, Item, Launcher, Lifecycle, Media, Options, Perf, Pool, Recipes, Role, Schema, Sim, Skin, Slash, Tooltip, Verdict, WaypointArrow, Widgets. No major moved a minor in this range, so the intersection 3g reads is empty.

## 3f Kit

`Kit.VERSION` 73 -> 74 (`tests/_kit/framework.lua:20` against the extract's `testkit/framework.lua:20`). Revision 74 widens `run-automated-tests.sh`'s perf row reader: a row counts with five fields and an integer count, as before, or with more than five when every field from the third on is a number, and the `RESULTS.md` Perf table is as wide as its widest row (LibKa0s `docs/api/testkit/version-74-docs.md`; tag `CHANGELOG.md` v1.130.1 block). Both payloads move together in one commit, so the pairing rule (kit revision 11 or newer with LibKa0s v1.9.0 or newer) holds by construction. No suite here pins `KIT_VERSION` (`grep -rn "KIT_VERSION\|Kit.VERSION" tests --include='*.lua' --exclude-dir=_kit` prints nothing).

## 3g Contract delta

No LibStub minor moved, so no `docs/api/<Major>/` document changed for any consumed major; the only API document in the range is the kit's (`docs/api/testkit/version-73-docs.md` gains its `Superseded by` row; `version-74-docs.md` is new). The kit change is a reader, not a host contract: this addon's `tests/perf.lua:334` prints the five-column header `scenario iters ms/iter notes/iter bytes/iter`, which the kit's own note says "renders byte for byte as before". No host-supplied `__Attach*` member exists here (`grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit` prints nothing).

### Blockers

None.

## 3h Span

`grep -vxF -f recorded.txt vendored.txt` over the store since its horizon 2026-11-03 prints nothing (22 vendored tags, all recorded). No span bundle is owed.

## 3i Icons

`LibKa0s icons: all (icon browser).` is kept as the next line under the provenance line (the player picks among the whole catalog in the icon browser). No provenance split is needed. The prune keeps every icon and removes `media/sounds/callout` (no `LibKa0s sounds:` line, as at v1.130.0). README credits unchanged: all three icon sets still ship. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); under `all` there is no list to drift, and the owner's in-client smoke stays the backstop.

## 3j Tests over the icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua'` outside `_kit/` finds `tests/test_credits.lua:153`, `tests/test_packaging.lua:153`, `:229-231`, `:240` and `tests/test_skeleton.lua:105`, as at v1.130.0. All hold under `all`. No blocker.

## Dead stub mirrors

`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing. No README provenance line (`grep -n -i 'Bundles' README.md` prints nothing).
