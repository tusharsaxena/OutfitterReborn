Delta: LibKa0s v1.130.1 -> v1.131.0

Recorded before the copy. Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.131.0 LibKa0s testkit tools` (tag commit 503b26c7). The tag is LOCAL: it was cut on the library's run branch and `git -C ../LibKa0s ls-remote --tags origin v1.131.0` prints nothing; it is pushed only at the run's finalize (PF-FIN-02). Run on `feat/2026-12-10-perf-findings` as item PF-RV-OR of Ka0sAddonsCommonTasks `docs/2026-12-10-PERF_FINDINGS_REMEDIATION/`. No owner is present: the run's brief pre-decides the adoption (take what the run needs, PF-LK-01/02/04, and decline every other candidate in this bundle). This run makes no GitHub writes: a decline would be recorded here, not filed.

## Step 0 pre-flight

Run for this addon only (the run re-vendors one repo per agent). Newest single-tag bundle `2026-12-10-v1.130.1` states base v1.130.0 on line 1; the provenance line before its re-vendor commit fadede8 named v1.130.0 (`tag_at` over `git log --format=%H -- libs/LibKa0s tests/_kit CLAUDE.md`). `ok`: no base correction is owed.

## 3a Base

- `grep -n '[Bb]undles' CLAUDE.md` printed `47:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.130.1 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` = fadede8 (`SF-RV: Re-vendor LibKa0s v1.130.1 (kit revision 74)`), whose CLAUDE.md names v1.130.1; its parent's names v1.130.0.
- `diff -rq` of the v1.130.1 extract against the payload printed only `Only in <extract>/LibKa0s/media/sounds: callout` (the sound prune: no `LibKa0s sounds:` line means none), and `diff -rq <extract>/testkit tests/_kit` printed nothing, so the payload is v1.130.1. The base is v1.130.1.
- `git -C ../LibKa0s log --oneline v1.130.1..v1.131.0` lists 7 commits past the v1.130.1 merge: 247cee3e PF-LK-01, 075790de PF-LK-02, 75db4188 PF-LK-04, 889da520 PF-LK-04 review fix, 7b1687f1 PF-LK-02 review fix, 034cfdcb v1.131.0, 1eb4f011 release record. `git -C ../LibKa0s diff --stat v1.130.1 v1.131.0` touches 32 files. No tag lies between the two.

## 3b/3c Per-file minors

The provenance line and the minors agree (3b). The loop over the tag's `LibKa0s/LibKa0s.xml` (3c's grep, old = `libs/LibKa0s/<f>`, new = the extract) prints a difference for four files only:

| File | Old | New |
|---|---|---|
| `TooltipBlock.lua` | `LibKa0s-TooltipBlock-1.0`, 2 | 3 |
| `OptionsSkinPicker.lua` | `PICKER_MINOR = 12` | 13 |
| `OptionsSkinPickerQueue.lua` | `QUEUE_MINOR = 2` | 3 |
| `Perf.lua` | `LibKa0s-Perf-1.0`, 17 | 18 |

Every other file keeps its v1.130.1 minor. No file is new, none removed, none behind: no cross-major skew. No `NEEDS_*` floor rises (tag `CHANGELOG.md`, v1.131.0 block: "No payload file is added, no major is new, and no `NEEDS_*` floor rises").

## 3d Diffs

Before the copy:

- `diff -r --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s` prints the four files' hunks and `Only in <extract>/LibKa0s/media/sounds: callout` (the sound prune). Nothing is `Only in` the addon.
- `diff -rq <extract>/testkit tests/_kit` prints nothing: the kit is unchanged between the two tags (revision 74 both sides; `diff -r` of the two tags' `testkit/` prints nothing).

After the copy and before the prune, both diffs of both payloads must print nothing but the sound line's absence; the result is in `05_SUMMARY.md`.

## 3e Consumption

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua'` outside `libs/` and `tests/`, unique majors: Bus, Callout, Charts, Compat, Core, DebugLog, Env, Export, Feed, ForeverDB, IconBrowser, Item, Launcher, Lifecycle, Media, Options, Perf, Pool, Recipes, Role, Schema, Sim, Skin, Slash, Tooltip, Verdict, WaypointArrow, Widgets. Unchanged since v1.130.1. Of the three majors that moved, this addon looks up Options (the skin picker, `core/SkinSetup.lua` `NS.MaybeShowSkinPicker` -> `O.SkinPicker`) and Perf; it does not look up TooltipBlock (`grep -rn TooltipBlock . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing).

## 3f Kit

`Kit.VERSION` 74 both sides (`tests/_kit/framework.lua:20`, the extract's `testkit/framework.lua:20`). Both payloads still move together in one commit, so the pairing rule (kit revision 11 or newer with LibKa0s v1.9.0 or newer) holds by construction.

## 3g Contract delta

Majors read (moved a minor AND looked up here): Options and Perf.

- **Perf 17.1.1.14 -> 18.1.1.14.** `docs/api/Perf/version-17.1.1.14-docs.md` gains "Moving to version 18.1.1.14: Take it; nothing to change. `FormatReport` prints one more line, `(no bucket fired)` ... for a record whose `buckets` table is empty". No member, argument or record field moves. No suite here pins `Perf` 17 or an empty report's line count (`grep -rn 'Perf.*17\|no bucket' tests --include='*.lua' --exclude-dir=_kit` prints nothing).
- **Options ...12.2... -> 41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.13.3.1.2.5.2** (OptionsSkinPicker 13, Queue 3). Every close the player makes now settles a store whose `spec.get` answers no skin on `Skin:DefaultSkin()`; `O.HideSkinPicker` (the host's own close) settles nothing. No member, argument or callback timing moves. This addon's `get` is `NS.SkinChoice` (`core/SkinSetup.lua:219-222`), which answers the stored skin or `NS.DEFAULT_SKIN` (= `Skin:DefaultSkin()`, `core/SkinSetup.lua:95`), never no skin, so the settle never writes here; `NS.HideSkinPicker` keeps its own `quietClose` latch (`core/SkinSetup.lua:288`, `:334-345`), which the library's new `P.quiet` duplicates harmlessly.
- **TooltipBlock 2 -> 3** is not consumed here: nothing to bind.

No host-supplied `__Attach*` member exists here (`grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit` prints nothing).

### Blockers

None.

## 3h Span

`grep -vxF -f recorded.txt vendored.txt` over the store since its horizon 2026-11-03 prints nothing (23 vendored tags, all recorded). No span bundle is owed.

## 3i Icons

`LibKa0s icons: all (icon browser).` is kept as the next line under the provenance line (the player picks among the whole catalog in the icon browser). No provenance split is needed. The prune keeps every icon and removes `media/sounds/callout` (no `LibKa0s sounds:` line, as at v1.130.1). README credits unchanged: all three icon sets still ship. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); under `all` there is no list to drift, and the owner's in-client smoke stays the backstop.

## 3j Tests over the icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua'` outside `_kit/` finds 7 lines (`tests/test_credits.lua`, `tests/test_packaging.lua`, `tests/test_skeleton.lua`), as at v1.130.1. All hold under `all`. No blocker.

## Dead stub mirrors

`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing. No README provenance line (`grep -n -i 'Bundles' README.md` prints nothing).
