# Candidates: LibKa0s v1.135.0 -> v1.137.0

Sources: the tag's `CHANGELOG.md` blocks v1.136.0 and v1.137.0, and `docs/api/` for each moved major.

## A. Delivered on the re-vendor alone

- Options minor 42: hidden pages are flagged dirty and rendered once at their next show (documented
  contract; no code change).
- VerdictScore 3 / VerdictGear 4: the scorer is kept for `Gear.SCORER_TTL`; fewer Pawn reads.
- ForeverDBCreatures 2, ForeverDB 8: stepped index builds (this addon reads no ForeverDB).
- OptionsSkinPicker 15, OptionsScroll 14, OptionsMedia 6, IconBrowser 6: lazier rows, warmed picker,
  the icon browser's search on the library `SearchBox` (debounced, with its clear mark).

## B. Host change required (adopt: PL-R-OutfitterReborn)

- `Stepper` (new major): stepped work at <= 5 ms a step, `WhenIdle` for login work no player asked for.
  Audit section 5 rows 4 and 5 (GA resume, Simple Rebuild scores).
- `WidgetsVirtualList`: a pooled list for the outfit window's rows (audit rows 1-3).
- `WidgetsLoading` (`LoadingState`) for a view that waits.
- `DebugLogTiming`: `D:OpenTimer`, `D:WatchLongFrames(true)`, the `timing` diagnostics section.
- `stepReports = true` and `D:CancelReport()` (DebugLog 26).
- Options `keep = true`, `O.ViewSwitch`, `O.ForgetTabs` (OptionsTabbed 4); `fontPreload = "idle"`,
  `skinPickerWarm = "idle"` (X-7, X-8).
- `testkit/perf_budget.lua`: a budget scenario per window in `tests/perf.lua`.
- `W.SearchBox` debounce and clear mark: only where the addon has its own search box.

## C. Whole-module adoption

- ForeverDB scheduler (`ScheduleLoad`/`RequestLoad`): not a candidate. This addon reads no ForeverDB
  (ISF-OR-01; `tests/test_missing_items.lua` pins it). Settled.
