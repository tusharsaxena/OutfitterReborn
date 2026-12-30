Delta: LibKa0s v1.149.0 -> v1.150.0

Step `libka0s` of the pre-release chain, 2026-12-30. The payload comes from the tag through `git archive`.

## Base

`grep -n '[Bb]undles' CLAUDE.md` names v1.149.0 (line 49). So did the line at the last commit that touched either payload,
`2108bc5` (`git log -1 -- libs/LibKa0s tests/_kit`, then `git show 2108bc5:CLAUDE.md`).

The newest bundle, `2026-12-29-v1.149.0`, states base v1.148.0, and `2108bc5^:CLAUDE.md` agrees, so no correction is owed.
Every tag this addon vendored has a bundle (42 vendored, 42 recorded), so no span bundle is owed.

`git -C ../LibKa0s diff --stat v1.149.0 v1.150.0 -- LibKa0s testkit` moves three files:
`LibKa0s/ForeverDBCreatures.lua`, `testkit/degradation.lua` and `testkit/framework.lua`.

## Payload before the copy

`diff -rq`, with and without `--strip-trailing-cr`, against `libs/LibKa0s/` and `tests/_kit/`:

- Against v1.149.0: only the undeclared `media/sounds/callout` and the ten Forever files (`LibKa0sForever.xml` and the
  nine it lists) are missing here. Nothing had forked, and the line endings agree.
- Against v1.150.0: the same, plus `degradation.lua` and `framework.lua` of the kit.

## Per-file minors

Read by the constant grep over every file `LibKa0s.xml` and `LibKa0sForever.xml` list (138 files).

| File | Old | New | Here |
|---|---|---|---|
| `ForeverDBCreatures.lua` | 5 | 6 | Pruned under `forever: no` |

Every other file is at the same minor in both tags, and every file that ships here matches it. There is no skew.

## Test kit

Revision 83 to 84 (`Kit.VERSION`, `framework.lua:20`). `assertDegradation` now holds a ForeverDB stub's `RecipeTaught` to
nil. This addon has no ForeverDB stub. Both payloads move in one commit, as the pairing rule asks.

## Majors this addon looks up

Bus, Compat, Core, DebugLog, Env, IconBrowser, Item, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema, Skin, Slash, Tooltip, Widgets.

## Contract changes under those majors

None. No major in that list moved a minor.

## Blockers

None. No suite pins `KIT_VERSION` or a `ForeverDBCreatures` minor, and no suite assumes an icon the declaration leaves out.

## Declarations

- **Icons:** `all (icon browser).` kept. The player picks from the catalog in the icon browser
  (`modules/IconBrowserSetup.lua`).
- **Sounds:** no line, which means none.
- **Forever:** `no.` kept. The grep for `ForeverDB|Recipes|GatherNodes` outside `libs/` and `tests/_kit/` finds comments and
  test text only; no code reads a member. The TOC names `libs\LibKa0s\LibKa0s.xml` (line 27) and not `LibKa0sForever.xml`.
- **Dead stub mirrors:** none (`__releaseChrome` has no hit).
