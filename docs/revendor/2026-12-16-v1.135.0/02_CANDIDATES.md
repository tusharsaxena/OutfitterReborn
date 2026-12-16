# Candidates: LibKa0s v1.134.0 -> v1.135.0

Sources: `git -C ../LibKa0s log --oneline v1.134.0..v1.135.0`, the tag's `CHANGELOG.md` v1.135.0 block, and the run's grip brief (Ka0sAddonsCommonTasks `docs/2026-12-15-OWNER_FEEDBACK_ROUND8/plan-data/grip-brief.md`).

## A. Delivered on the copy

- The library's own windows with a grip (debug console, perf panel, sim step panel) are unchanged: they have no lock.
- WidgetsHeader 7's corrected `markerString` doc comment (no code change).

## B. Host change possible

1. **`MakeResizable`'s `opts.isLocked` and `Core.SyncResizeGrips` (Core 22, WidgetsHeader 7, Widgets 33):** a locked window hides its grip. Applies only to a host window with a resize grip and a lock.

## C. Whole-module adoption

None.
