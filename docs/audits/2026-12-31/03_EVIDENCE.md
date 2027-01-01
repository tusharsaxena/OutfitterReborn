# 03 — Evidence: Ka0s Outfitter Reborn 2.2.0

Every citation is against HEAD `341f081`. Commands run from the repo root. "Authored Lua" means
`git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'` (218 files): it covers `tests/` and leaves out the
vendored library and kit. "Load list" means the 103 authored `.lua` files the TOC names.

## Checks that were run

| Check | Command | Result |
|---|---|---|
| Lint | `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 218 files, exit 0 |
| Suite, Retail profile | `ka0s-bounded lua tests/run.lua --jobs 4` | 1848 passed, 0 failed, 83 skipped, 1931 total, exit 0 |
| Suite, Forever profile | the same with `KA0S_KIT_CLIENT=forever` | 1875 passed, 0 failed, 56 skipped, 1931 total, exit 0 |
| Case inventory | `ka0s-bounded lua tests/run.lua --list`, compared with `docs/test-cases.md` | Identical. Total 1930, plus one suite listed as skipped, which is the 1931 above. The README badge reads 1930/1930 |
| Performance | `ka0s-bounded lua tests/perf.lua` | 27 budget checks, 0 over (factor 2), exit 0 |
| Complexity | `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | 0 warnings, 7066 functions, max CCN 15. Newest bundle (`20261226-134104`): 6927 functions, max 15, 0 warned, 0 blind, 0 crashed. No function crossed a threshold, no file entered the 1000 to 1500 band, the watch list is empty |
| Seed tools | `python3 -m pytest -q tools/seeds -p no:cacheprovider` | 17 passed |
| Line endings | the byte-count loop of AUDIT's line-ending step, over all 7006 tracked files, vendored ones included | 0 disagree with the pin. `* text=auto eol=crlf` and both shebang lines are present |
| Library payload | `diff -rq <LibKa0s v1.152.0>/LibKa0s libs/LibKa0s` | Only the 10 undeclared Forever files and `media/sounds/callout` are absent. No file differs |
| Test kit | `diff -rq <LibKa0s v1.152.0>/testkit tests/_kit` | Empty |
| File cap | authored Lua, `wc -l`, sorted | Largest 998 lines (`tests/test_dock.lua`), then 995, 993. None over 1500 |
| Re-vendor record | tags in `CLAUDE.md` at each vendoring commit, against `docs/revendor/` | Every tag has its bundle, v1.151.0 and v1.152.0 included |
| Quirks blocks | vendored blocks against the two catalogs, CR and heading level ignored | Both identical, stamped v2.153.1 |
| Docs map | every tracked `docs/*.md` outside the frozen stores, against `docs/ARCHITECTURE.md` | No orphan, no dangling row. The hub is 355 lines |
| Issues | `gh issue list --state all` | #1 to #5, all closed `state:done` |

The LibKa0s copy came from `git -C ../LibKa0s archive v1.152.0` (commit `91c9a84`), without touching that
checkout.

## OR-21

- `modules/Optimize_Genetic.lua:341`:
  `ctx.ticker = timerTarget():ScheduleRepeatingTimer(function() step(ctx) end, 0)`
- `:45`: `local HIGH_SPEED_FRAME_MS = 12   -- high speed: resumes a frame while one more still fits in this`
- `modules/Dialog_Progress.lua:51-53`: the *High speed* checkbox sets `job.highSpeed`.
- `tests/perf.lua:692`: `B:stepped("optimizeResume", ...)` judges the normal step only: 8.0 of 10 ms this run,
  on a busy machine.
- `docs/ARCHITECTURE.md`, `## Documented deviations`: no row names the search.
- `git diff 6cebfc2..HEAD -- modules/Optimize_Genetic.lua`: one line, the wording of a debug message.
- The stand-down ends a running search correctly.

## OR-24

- The rule: `performance-§13`, *Measured offline (MUST)*: "one scenario for each window's first open, one for a
  full repaint, one for each transition (a test or sim mode start included)"; and "A window the headless
  harness cannot drive is named in `docs/performance.md` with the reason".
- **Held test states.** `modules/Preview.lua:83`: `function Preview.Hold(state)`.
  `defaults/PreviewOutfits.lua:96`: `fullRows = fullRows or buildFull()`, 18 samples against the default 7.
  `tests/perf.lua:615`: `B:transition("testModeStart", function() NSb.Preview.Start(); tick() end, {`, the
  default set only.
- **Progress dialog.** `modules/Dialog_Progress.lua:31`:
  `local f = D.New({ name = "OutfitterRebornOptimizeProgress", ...`. The other three dialogs each have a first
  open and a reopen check.
- **Ammo picker.** `modules/QuickSlots_Ammo.lua:322`:
  `local f = CreateFrame("Frame", "OutfitterRebornAmmoPicker", slot)`, opened by `Ammo.Open` (`:370`).
- `grep -niE 'ammo|progress dialog|OptimizeProgress' docs/performance.md tests/perf.lua`: one hit,
  `docs/performance.md:23`, about bag updates. Neither the picker nor the dialog is named. `grep -nE 'full|empty' docs/performance.md`: no line about the held states.
- **Measured offline**, in a scratch script outside the repo, on a small invented character rather than the
  perf world's 120 outfits:

| Act | Time | Frames made |
|---|---|---|
| Default test start | 2.4 ms | 1 |
| `test full`, first | 1.9 ms | 0 |
| Swap full to empty | 0.8 ms | 0 |
| Swap empty to full | 1.3 ms | 0 |
| Progress dialog, first open | 0.8 ms | 10 |
| Progress dialog, reopened | under 0.1 ms | 0 |

  The full states ran after the default start had built the strip. The ammo picker was not measured. The kit
  understates the client's cost, so these show the order of size, not a pass. The gap predates this release
  for the dialog and the picker; the last audit did not notice it.

## Disabled state (`slash-commands-§7`): compliant

Measured again, in two independent ways.

- **A scratch probe outside the suite** logged in, wore a dungeon outfit, showed the bar and the window, then
  wrote `enabled` through the write seam and read the kit's records:

| State | Registrations | Live timers | Shown frames with OnUpdate | Bar, window, sheet button |
|---|---|---|---|---|
| Enabled | 112 | 3 | 1 | all shown |
| Disabled | 0 | 0 | 0 | all hidden |
| Enabled again, timers run | 112 | 2 | 1 | bar and button back |

  Firing all 39 events while disabled reached 56 handlers and gave 0 SavedVariables writes and 0 printed lines.
- **Teardown.** `standDown` (`core/LifecycleSetup.lua:34-56`) unregisters events and messages, cancels timers,
  cancels a filling report, stands the bus down, clears the secure queue and walks 21 modules. One latch
  carries both holds, and the library-absent stub keeps the same order.
- **Registrations.** Over the load list, every register site has its unregister in the module's `Suspend` or is
  on the bus. What remains is hooks that cannot be undone, whose bodies read the latch first, and the
  end-of-combat write queued by a stand-down in combat.
- **Surfaces.** Reserved verbs, bare `/or`, `config` and the settings verbs answer. Feature verbs, `test full`
  among them, give one refusal line.
- **Suite** `tests/test_disabled.lua`:

| Step | Case |
|---|---|
| 1 | `:192` |
| 2, 3 | `:204`, `:225` (combat), `:260` (bus) |
| 4 | `:283`, `:304` |
| 5 | `:341` |
| 6 | `:358`, which also asserts each fire reached a handler |
| 7 | `:463`, `:505` (library absent) |
| 8 | `:546` |
| 9 | `:657` |
| 10 | `:682`, `:695` (library absent) |

  Steps 3, 6 and 10 carry `-- red under:` comments.

## Shared modules: wired, not missing

No finding says a console, options toolkit, dispatcher, perf harness or test framework is missing. Each is a
LibKa0s module behind a lookup and a stub: `core/DebugLogSetup.lua:11`, `settings/OptionsSetup.lua:19`,
`settings/Slash.lua:125`, `core/PerfSetup.lua:15`, and `tests/_kit/`. The console stub answers every member the
addon calls, the new `CancelReport` included (`core/DebugLogSetup.lua:74`).

## Looked at and not filed

- **The held test states use the ordinary *Test mode* strip.** They are the same mode with other data, so
  `preview-mode` asks for no second strip.
- **`window.scale` and `window.opacity`** each have a label, a tooltip with the default, a range, a default that
  keeps the old look, a schema entry, tests and smoke rows SET-OR-1 and SET-OR-2, whose results are the
  owner's (`options-ui-§28`).
- **The `/or list` ceiling** rose for the two new settings (`c910994`). The reason is recorded and the figure is
  inside its budget.
- **The simple search in one frame.** 9.1 ms offline this run, inside the 16 ms budget, timed and checked.
- **The outfit bar's hover fade** changes opacity on hover; showing and hiding go through the library's fader.
