# Candidates: LibKa0s v1.133.0 -> v1.134.0

Sources: `git -C ../LibKa0s log --oneline v1.133.0..v1.134.0`, the tag's `CHANGELOG.md` v1.134.0 block, and the run's host brief (Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/plan-data/api-brief.md`).

## A. Delivered on the copy

- The library's own windows fade with the host's registered config (or the defaults): the debug console, the copy window, the perf panel; the icon browser and the skin picker fade in only.

## B. Host change possible

1. **The fade (LibKa0s#98, WidgetsFade minor 1, OptionsAppearance minor 9):** the General > Window tab with `FadeRows`, `W.RegisterFade`, and this addon's own windows and HUD display routed through the fader.
2. **The fold's mode marker (WidgetsHeader minor 6):** replaces a hand-built folded mode word in a title bar.

## C. Whole-module adoption

None.
