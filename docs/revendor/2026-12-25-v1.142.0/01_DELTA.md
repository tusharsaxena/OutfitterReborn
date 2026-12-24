Delta: LibKa0s v1.141.0 -> v1.142.0

Item PRR2-LK of Ka0sAddonsCommonTasks' pre-release remediation round 2 (branch
`feat/2026-12-25-pre-release-remediation-2`): a re-vendor of the newest pushed LibKa0s tag, v1.142.0
(commit `5c3c73b7`; `git -C ../LibKa0s ls-remote --tags origin v1.142.0` prints it). Payload only: the
run's brief adopts no new surface.

## 0. Pre-flight (Step 0, this addon)

Newest single-tag bundle `2026-12-24-v1.141.0` states base v1.140.1; the re-vendor commit `a64d9c4`
(`PRR-LK: re-vendor LibKa0s v1.141.0`) has v1.140.1 on its parent's provenance line. ok.

## 3a. Claimed version, and the base

- `grep -n '[Bb]undles' CLAUDE.md` -> line 48, `... v1.141.0 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` -> `a64d9c4`, whose CLAUDE.md names v1.141.0. Agrees.
  Base = **v1.141.0**.

`git -C ../LibKa0s log --oneline v1.141.0..v1.142.0`: 19 commits, all `PIL-COV-LK` / `PIL-BLD-LK`
(the library's settings coverage pass, LibKa0s#164) plus the v1.141.0 merge `6713e5fb`.

`git -C ../LibKa0s diff --stat v1.141.0 v1.142.0 -- LibKa0s testkit`:

    LibKa0s/Callout.lua               | 53 ++++++++++++++++++++++++++++-------
    LibKa0s/CalloutSettings.lua       | 22 ++++++++++++++-
    LibKa0s/Feed.lua                  |  8 +++++-
    LibKa0s/FeedInput.lua             | 12 ++++++--
    LibKa0s/FeedModel.lua             |  7 ++++-
    LibKa0s/Toast.lua                 | 59 +++++++++++++++++++++++++++++++++++----
    LibKa0s/WaypointArrow.lua         | 25 +++++++++++++++--
    LibKa0s/WaypointArrowSettings.lua | 17 +++++++++--
    8 files changed, 177 insertions(+), 26 deletions(-)

No file added or removed; `testkit/` unchanged.

## 3b/3c. Minors (the 3c loop over the tag's `LibKa0s.xml`, differing rows only)

    Toast.lua                  Toast 5 -> 6
    Feed.lua                   Feed 5 -> 6
    FeedModel.lua              MODEL_MINOR 9 -> 10
    FeedInput.lua              INPUT_MINOR 3 -> 4
    Callout.lua                Callout 8 -> 9
    CalloutSettings.lua        SETTINGS_MINOR 7 -> 8
    WaypointArrow.lua          WaypointArrow 5 -> 6
    WaypointArrowSettings.lua  SETTINGS_MINOR 3 -> 4

Before the copy the addon's minors matched v1.141.0 for every file (claim = fact). No cross-major skew.

## 3d. Diffs

After the whole-folder copy, before the prune: `diff -r --strip-trailing-cr` empty and `diff -rq`
(bytes) empty, for both payloads.

## 3e. Consumption

`grep -rnE 'LibKa0s-(Callout|Feed|WaypointArrow|Toast)-1.0' --include='*.lua' --exclude-dir=libs
--exclude-dir=_kit .` prints nothing: none of the four moved majors is looked up by the addon. They load
with the rest of `LibKa0s.xml` and sit unused (the `tests/run.lua` header already names Toast among the
loaded, unleased majors).

## 3f. Kit

`Kit.VERSION = 81` at the tag and in the addon. Both payloads move together in one commit regardless.

## 3g. Contract delta - Blockers

None. No major this addon consumes moved a minor, so no `__Attach*` member it supplies is affected.

## 3h. Span

Every vendored tag since the store's horizon has a bundle (the previous one is v1.141.0). No span bundle.

## 3i. Icons

`LibKa0s icons: all (icon browser).` kept, the next non-blank line under the provenance line. The prune
printed `declares all icons (icon browser); nothing removed`. 3j: no test change needed.

## 3k. Forever

`forever: no` (one line). Re-checked: the `ForeverDB|Recipes|GatherNodes` grep outside libs/_kit finds
comments and tests only, no read; `no` stands (ISF-OR-01). `OutfitterReborn.toc` lists
`libs\LibKa0s\LibKa0s.xml` only; no TOC change.
