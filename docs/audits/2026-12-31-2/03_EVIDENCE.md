# 03 — Evidence: Ka0s Outfitter Reborn 2.2.0

Every citation is against HEAD `3f8bbfc` and was read again for this file. Commands run from the repo root.
"Authored Lua" means `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'` (218 files): it covers `tests/`
and leaves out the vendored library and kit. "Load list" means the 103 authored `.lua` files the TOC names.

## Checks that were run

| Check | Command | Result |
|---|---|---|
| Lint | `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 218 files, exit 0 |
| Suite, Retail profile | `ka0s-bounded lua tests/run.lua --jobs 4` | 1850 passed, 0 failed, 83 skipped, 1933 total, exit 0 |
| Suite, Forever profile | the same with `KA0S_KIT_CLIENT=forever` | 1877 passed, 0 failed, 56 skipped, 1933 total, exit 0 |
| Case inventory | `ka0s-bounded lua tests/run.lua --list`, compared with `docs/test-cases.md` | Identical. Total 1932, plus one suite listed as skipped, which is the 1933 above. The README badge reads 1932/1932, which is right |
| Performance, both profiles | `ka0s-bounded lua tests/perf.lua` | 27 budget checks, 0 over (factor 2), exit 0, on each |
| Complexity | `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | 0 warnings, 7071 functions, max CCN 15. Newest bundle (`20261226-134104`): 6927 functions, max 15, 0 warned. No function crossed a threshold, no file entered the 1000 to 1500 band |
| Seed tools | `python3 -m pytest -q tools/seeds -p no:cacheprovider` | 17 passed |
| Line endings | the byte-count loop of AUDIT's line-ending step, over all 7022 tracked files, vendored ones included | 0 disagree with the pin. `* text=auto eol=crlf` (`.gitattributes:26`) and both shebang lines (`:36-37`) are present |
| Library payload | `diff -rq <LibKa0s v1.152.0>/LibKa0s libs/LibKa0s` | Only the 10 undeclared Forever files and `media/sounds/callout` are absent. No file differs |
| Test kit | `diff -rq <LibKa0s v1.152.0>/testkit tests/_kit` | Empty |
| File cap | authored Lua, `wc -l`, sorted | Largest 998 lines (`tests/test_dock.lua`), then 995, 993. None over 1500 |
| Package ignore list | AUDIT's packaging loops (a) and (b) | Nothing printed |
| Re-vendor record | tags in `CLAUDE.md` at each vendoring commit, against `docs/revendor/` | 44 vendored, none unrecorded |
| Quirks blocks | every catalog line looked up in the vendored blocks, CR and heading level ignored | None missing in either, both stamped v2.154.0 |
| Docs map | every tracked `docs/**/*.md` outside the frozen stores, against `docs/ARCHITECTURE.md` | No orphan. The hub is 355 lines |
| Issues | `gh issue list --state all` | #1 to #5, all closed `state:done` |

The LibKa0s copy came from `git -C ../LibKa0s archive v1.152.0` (commit `dab58d1`), without touching that
checkout.

## Save boxes (`standalone-windows`, `options-ui-§36`, anti-pattern #151): nothing owed

`grep -nE 'EditBox|InputBoxTemplate|OnEditFocusLost|OnEnterPressed|SaveBox'` over the load list, then every caller
of the one maker, `D.Edit` (`modules/UIDialogs.lua:80`). There are three boxes. Each sits in a dialog whose own button
commits everything, which the rule sets aside as a form or a draft editor:

| Box | Where | Its save button |
|---|---|---|
| Outfit name, new and rename | `modules/Dialog_Outfit.lua:203` | *Done*, `:255`; Enter runs the same function, `:209` |
| Stat value in Rebuild | `modules/Dialog_Rebuild.lua:60` | *Rebuild*, `:172-174` |
| A trigger setting's text or number | `modules/Dialog_TriggerFields.lua:82` | *Done*, `modules/Dialog_Trigger.lua:236-238` |

No handler stores on losing focus. `settings/` has no hit, so no settings page builds a save box.

## OR-21

- `modules/Optimize_Genetic.lua:341`:
  `ctx.ticker = timerTarget():ScheduleRepeatingTimer(function() step(ctx) end, 0)`
- `:45`: `local HIGH_SPEED_FRAME_MS = 12   -- high speed: resumes a frame while one more still fits in this`
- `tests/perf.lua:692`: `B:stepped("optimizeResume", function()` judges the normal step only: 6.1 of 10 ms.
- `docs/ARCHITECTURE.md`, `## Documented deviations`: no row names the search.
- `git diff --stat 341f081 HEAD -- modules/Optimize_Genetic.lua`: empty.

## OR-24

- `modules/Preview.lua:83`: `function Preview.Hold(state)`. `tests/perf.lua:615` checks the default start only:
  `B:transition("testModeStart", function() NSb.Preview.Start(); tick() end, {`
- `modules/Dialog_Progress.lua:31`:
  `local f = D.New({ name = "OutfitterRebornOptimizeProgress", key = "progress", ...`
- `modules/QuickSlots_Ammo.lua:322`: `local f = CreateFrame("Frame", "OutfitterRebornAmmoPicker", slot)`, opened by
  `Ammo.Open` (`:370`).
- `grep -niE 'ammo|progress dialog|OptimizeProgress' docs/performance.md tests/perf.lua`: one hit,
  `docs/performance.md:23`, about bag updates.
- `git diff --stat 341f081 HEAD -- tests/perf.lua docs/performance.md`: empty.

## Disabled state (`slash-commands-§7`): compliant

Measured again on this HEAD, not carried over.

- **A scratch probe outside the suite** logged in, wore a dungeon outfit, showed the bar and the window, then
  wrote `enabled` through the write seam and read the kit's records. Both client profiles gave the same counts:

| State | Registrations | Live timers | Shown frames with OnUpdate | Bar, window, sheet button |
|---|---|---|---|---|
| Enabled | 112 | 3 | 1 | all shown |
| Disabled | 0 | 0 | 0 | all hidden |
| Enabled again, timers run | 112 | 2 | 1 | bar and button back |
| Disabled taken during a capture, capture released | 0 | 0 | 0 | all hidden |
| Enabled during a capture | 0 | 0 | 0 | all hidden |
| Both holds released | 112 | 9 | 0 | button back; the bar draws on its timer |

  Firing all 39 events while disabled reached 56 handlers and gave 0 SavedVariables writes, 0 printed lines and
  0 newly shown frames. The stored settings read the same before and after.
- **Teardown.** `standDown` (`core/LifecycleSetup.lua:34-56`) unregisters events and messages, cancels timers and
  a filling report, stands the bus down, clears the secure queue and walks 21 modules. The library-absent latch
  keeps the same order.
- **Registrations.** Over the load list, every event site has its unregister in the module's `Suspend`, and
  messages go through the bus. What remains is hooks that cannot be undone.
- **Suite** `tests/test_disabled.lua`, both profiles green:

| Step | Case |
|---|---|
| 1 | `:192` |
| 2, 3 | `:204`, `:225` (combat), `:260` (bus) |
| 4 | `:283`, `:304` |
| 5 | `:341` |
| 6 | `:358` |
| 7 | `:463`, `:505` (library absent). Every verb goes through the real dispatcher; bare `/or`, `config` and both report forms answer |
| 8 | `:546` |
| 9 | `:657` |
| 10 | `:682`, `:695` (library absent) |

  Its cases carry `-- red under:` comments.

## Shared modules: wired, not missing

No finding says a console, options toolkit, dispatcher, perf harness or test framework is missing. Each is a
LibKa0s module behind a lookup and a stub: `core/DebugLogSetup.lua:11`, `settings/OptionsSetup.lua:19`,
`settings/Slash.lua:125`, `core/PerfSetup.lua:15`, and `tests/_kit/`.

## Looked at and not filed

- **The sheet button's tooltip** opens at `ANCHOR_RIGHT` (`modules/Dock.lua:855`), as Blizzard's own tabs beside
  it do. The button wears the host sheet's look under `DEV-SKIN-SHEET-BUTTON`, and `docs/window-chrome.md:111`
  records it. Earlier audits accepted it.
- **Literal colors in `modules/Dock.lua`** (`:411`, `:466-470`) draw that same button.
- **`C_Timer.After` in `settings/OptionsSetup.lua:60`** is the settings panel's own drawing timer.
- **The outfit bar's hover fade** (`modules/Bar.lua:262`) changes opacity on hover; showing and hiding go through
  the library's fader.
