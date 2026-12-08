# 02 Candidates, LibKa0s v1.124.1 -> v1.129.0

Sources, in the command's order: `git -C ../LibKa0s log --oneline v1.124.1..v1.129.0` (69 commits);
the tag's `CHANGELOG.md` blocks v1.125.0 to v1.129.0, each section's *What a consumer owes* line;
the `Since` markers of the moved majors' `docs/api/` documents. The run's pre-decisions are
Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/01_SPEC.md` §6 (mandated) and
`plan-data/m3-handoff.md` (the per-addon snippets). The 3g blocker (OptionsIconChooser 2's
`fileIdOnly` in the Open request) is not a candidate: it was fixed in the re-vendor commit.

## Class A: reached the addon on the re-vendor alone (delivered, not offered)

- Test kit revision 72's `M.__fire` (LIB-ORB-3): an unrelated registration no longer costs a fired
  event anything. `equipPlan` and `triggerFanout` fell by 105 KB and 46 KB a step; ORB-3 re-pins
  their ceilings down (f8a17d8).
- IconBrowser minor 4's pool-safe swatch picker (LIB-QCS-15): the host passes no `trackPicker`, so
  the browser's own tracking now wraps and restores the glyph swatch's `OnClick` instead of a
  `HookScript` on a pooled AceGUI frame (outfit menu's *Change icon...*).
- OptionsIconChooser minor 2: the default icon row's Open request carries its `fileIdOnly`.
- The secret-first number readers (Core 21, WidgetsDragHandle 19) and the hygiene minors (Lifecycle,
  Bus, Schema, Launcher, Perf, DebugLog, Widgets, Skin): no member, argument or floor moved.

## Class B: host change required

| Id | Surface | Evidence | Files it would touch | Blast radius | Recommendation |
|---|---|---|---|---|---|
| `skinnoticearm` | Options minor 40: `O.SkinNoticeArm(spec, store, opts)` (LIB-PCS-25) | Tag `CHANGELOG.md`, *The skin notice's combat retry, owned by the library*; `LibKa0s/OptionsSkinPickerQueue.lua` `lib.__AttachSkinNoticeArm` | `core/SkinSetup.lua` (`NOTICE_RETRY`, `noticeWaiting`, `NS.MaybeShowSkinNotice`, `NS.HideSkinPicker`) | Replaces host code | Adopt (mandated, §6) |
| `fileidonly` | IconBrowser minor 4: `req.fileIdOnly` on `Browser:Open` / `Lease:Open` (LIB-ORB-17) | Tag `CHANGELOG.md`, *The icon browser: a FileDataID-only request*; `docs/api/IconBrowser/version-1.3.4.1-docs.md` | `modules/IconBrowserSetup.lua` (`defaultOpener` and its glyph-refusing wrapper), `locales/enUS.lua` | Replaces host code | Adopt (mandated: ORB-17, C-001b) |
| `perfheld` | Slash minor 24: descriptor `isPerfHeld`, `PERF_HELD_LINE`, `Sl:PerfHeldLine()` | Tag `LibKa0s/Slash.lua:489`, `:883` | `settings/Slash.lua` (`feature`) | Would replace host code | Decline: `NS.RunVerb` (`settings/Slash.lua:102`) runs handlers without the dispatcher, so `feature()` stays |
| `skin-escape` | Skin minor 19: `Escape(token, text, owner)` / `S.Escape` | Tag `LibKa0s/Skin.lua:909`, `:1118` | `core/SkinSetup.lua:162` and its four call sites | Replaces host code, different shape | Decline: prefix-only and nil-for-no-token versus wrapped text |
| `pixelstop` | CorePixel 3: `Core.PixelStop`, `RefreshPixels`; Widgets 32: `Footer` `pixelStopAt` | Tag `CHANGELOG.md`, *The pixel watch stops where the host says* | `core/WidgetsSetup.lua:319` | Additive | Decline: the footer's window is a UIParent child (`modules/Window.lua:333`) |
| `place-width` | WidgetsDragPlace 3: `place.width` | Tag `docs/api/Widgets/version-32.4.7.19.3.8.8.8.4.2.3-docs.md` | none | n/a | Decline: no `spec.place` host (`modules/Bar_Chrome.lua:119`) |
| `gapbelow` | OptionsWidgets 47: `TextRow` `gapBelow`, `Section` `gapAbove` | Tag `CHANGELOG.md`, *A note's gap below it*; `inputs/issue-LK-127.md:241` (clean) | none | n/a | Decline: no site |
| `fn-tooltip` | OptionsWidgets 47: `tooltip` / `desc` as `fun(): string?` | Tag `CHANGELOG.md`, *Function tooltips* | none | Additive | Decline: no state-dependent tooltip |
| `unchanged-suffix` | DebugLogGates 2: `unchangedSuffix` | Tag `CHANGELOG.md`, *The change gate counts what it held back* | `core/DebugLogSetup.lua` | Additive | Decline: no held-pass counting to retire |
| `kit-hooks` | Kit 72: `M.__hooks()`, `M.__fireHooks()` | Tag `testkit/mock_record.lua` (`M.__fireHooks`) | `tests/test_disabled.lua` | Tests only | Decline: hooks already fire through the modeled entry points; `tests/mock_world.lua:361` shadows `M.__hooks` (recorded) |

## Class C: whole-module adoption

New in this range: **Export** (v1.129.0) and **Recipes** (v1.127.0). Both declined: no export path
and no recipe data to replace (rows in the run's DECLINES register). Settled from earlier bundles and
unchanged in premise: Callout, Charts, Feed, ForeverDB (removed on purpose, ISF-OR-01), Glow, Role,
Sim, Toast, TooltipBlock (2026-12-01-v1.124.0's `tooltipblock-hook`, owner), Verdict, WaypointArrow.

## Considered and not applicable

`O.CreateMediaPicker` (OptionsMedia 5; the addon reads no `__createLazyMedia`); IconBrowser
`onPickerOpen` / `onPickerClose` (no `trackPicker` to move off); WidgetsHeader 4 `SetTint` (no mark
wears a badge for its rest color); Feed `d.strata`, the glow keys and FeedModel's icon zoom (no Feed);
Sim `onShown` and `close = false` (no Sim); ForeverDB's combat refusal (no ForeverDB); kit 71
`afterSuite` (no suite fakes a per-suite hook); kit 69 and 70 fixture rows (no ForeverDB or Recipes).
