# Summary: LibKa0s v1.124.0 -> v1.124.1 (RV1241-OR)

Re-vendored under Ka0sAddonsCommonTasks `docs/2026-12-02-LIBKA0S_V1_124_1_HOTFIX/`. Base v1.124.0, from the provenance line (see `01_DELTA.md`, 3a).

## The copy
- Both payloads copied whole from `git -C ../LibKa0s archive v1.124.1 LibKa0s testkit tools`. After the copy and before the prune, `diff -rq --strip-trailing-cr` and `diff -rq` of both payloads against the extract printed nothing.
- Minors moved: WidgetsDragPlace 1 -> 2, Feed 3 -> 4, FeedModel 5 -> 6, FeedRow 4 -> 5, FeedRowFit 1 -> 2, FeedInput 2 -> 3, FeedPreview 1 -> 2, Callout 6 -> 7. No file added or removed; kit revision stays 68.
- `prune-icons.lua`: icons kept whole (`all (icon browser).`); `media/sounds/` removed, 362 files, as before.
- Provenance rolled to v1.124.1 in `CLAUDE.md`; the icon declaration kept under it. README credits unchanged.

## What reached the addon for free (class A)
The secret-safe number readers: each private `finite` asks `issecretvalue` before it compares, so a placement or a feed/callout number read on a secret value no longer raises. Only WidgetsDragPlace sits under a major this addon consumes (Widgets); Feed and Callout ship in the payload unconsumed.

## Blockers, candidates, declines
No contract blocker. No candidates: the release adds no surface. Nothing adopted, nothing declined, no span bundle, no base correction, no test or doc re-pin beyond the provenance line.

## Gate
- `ka0s-bounded luacheck .`: 0 warnings / 0 errors in 209 files.
- `ka0s-bounded lua tests/run.lua`: 1655 passed, 0 failed, 51 skipped, 1706 total.
- `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua`: 1652 passed, 0 failed, 54 skipped, 1706 total.
- `python3 -m pytest -q tools/seeds`: 17 passed.
- 1500-line cap: largest authored Lua file is `tests/test_dock.lua` at 996 lines.
- Totals unchanged, so `docs/test-cases.md` and the README badge stand.
