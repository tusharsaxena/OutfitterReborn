Delta: LibKa0s v1.140.1 -> v1.141.0

Item PRR-LK of Ka0sAddonsCommonTasks' pre-release remediation run (branch
`feat/2026-12-24-pre-release-remediation`): a re-vendor of the newest pushed LibKa0s tag, v1.141.0
(commit `10822a12`, `git -C ../LibKa0s ls-remote --tags origin v1.141.0` prints it).

## 0. Pre-flight (Step 0, this addon)

Newest single-tag bundle `2026-12-23-v1.140.1` states base v1.140.0; the re-vendor commit `cc2c2d1`
(`LN-RV2-OutfitterReborn: re-vendor LibKa0s v1.140.1`) has v1.140.0 on its parent's provenance line. ok.

## 3a. Claimed version, and the base

- `grep -n '[Bb]undles' CLAUDE.md` -> line 48, `... v1.140.1 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` -> `cc2c2d1`, whose CLAUDE.md names v1.140.1. Agrees.
- `git -C ../LibKa0s archive v1.140.1 LibKa0s testkit` against the addon: `tests/_kit` identical; `libs/LibKa0s`
  differs only by the declared prunes (undeclared sounds, the Forever files). Base = **v1.140.1**.

`git -C ../LibKa0s log --oneline v1.140.1..v1.141.0`:

    93ce128f LK-TOY-REC: v1.141.0's release record
    e26471e9 LK-TOY-REL: v1.141.0
    efb3c099 LK-TOY-1: ForeverDB.IsToy (ForeverDB 11), with the world-to-map peel its band trigger named (ForeverDBSpots 1, key 11.4.3.1)
    df4c0da9 Merge branch 'feat/2026-12-23-load-notices'

`git -C ../LibKa0s diff --stat v1.140.1 v1.141.0 -- LibKa0s testkit`:

    LibKa0s/ForeverDB.lua      | 313 +++-----
    LibKa0s/ForeverDBSpots.lua | 324 +++++++ (new)
    LibKa0s/LibKa0sForever.xml |   1 +

## 3b/3c. Minors

Every file the tag's `LibKa0s.xml` loads carries the same `MINOR` constant in the addon and at the tag
(the 3c loop printed no differing row). The only moved minors are Forever-only: ForeverDB 10 -> 11 and
the new ForeverDBSpots 1, both listed in `LibKa0sForever.xml` and pruned here. No cross-major skew.

## 3d. Diffs

After the whole-folder copy, before the prune: `diff -r --strip-trailing-cr` empty for both payloads, and
`diff -rq` (bytes) empty for both.

## 3e. Consumption

Unchanged from v1.140.1; no new major in the shipped set.

## 3f. Kit

`Kit.VERSION = 81` at the tag and in the addon. Both payloads move together in one commit regardless.

## 3g. Contract delta - Blockers

None. No major this addon consumes moved a minor; the `__Attach*` members it supplies are untouched.

## 3h. Span

`vendored.txt` minus `recorded.txt` (horizon 2026-11-03): empty. No span bundle.

## 3i. Icons

`LibKa0s icons: all (icon browser).` kept (next non-blank line under the provenance line). 3j: no change.

## 3k. Forever

`forever: no` (one line). `grep -rnE 'ForeverDB|Recipes|GatherNodes' --include='*.lua' --exclude-dir=libs
--exclude-dir=_kit` finds comments only (`core/Database.lua:15-16`, `modules/OutfitTooltip.lua:21`, tests),
no read: `no` stands (ISF-OR-01). `OutfitterReborn.toc:27` lists `libs\LibKa0s\LibKa0s.xml` only; no TOC change.
