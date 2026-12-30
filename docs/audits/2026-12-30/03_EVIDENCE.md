# 03 — Evidence: Ka0s Outfitter Reborn 2.2.0

Every citation is against HEAD `e6ad2a9` and was read again while writing this file. Commands run from the
repo root. "Authored Lua" means `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'` (217 files).

## Checks that were run

| Check | Command | Result |
|---|---|---|
| Lint | `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 217 files, exit 0 |
| Suite, Retail profile | `ka0s-bounded lua tests/run.lua` | 1798 passed, 0 failed, 83 skipped, 1881 total, exit 0 |
| Suite, Forever profile | `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` | 1825 passed, 0 failed, 56 skipped, 1881 total, exit 0 |
| Case inventory | `ka0s-bounded lua tests/run.lua --list`, compared with `docs/test-cases.md` | Identical. Total 1880, plus one suite listed as skipped, which is the 1881 above. The README badge reads 1880/1880 |
| Performance | `ka0s-bounded lua tests/perf.lua` | 27 budget checks, 0 over (factor 2), exit 0 |
| Complexity | `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | 0 warnings, 6935 functions, max CCN 15, no crashed files. Newest bundle (`20261226-134104`): 6927 functions, max 15, 0 warned. No function crossed a threshold; the watch list is empty |
| Seed tools | `python3 -m pytest -q tools/seeds -p no:cacheprovider` | 17 passed |
| Line endings | the byte-count loop of AUDIT's line-ending step, over all 6930 tracked files | 0 disagree with the pin; `.gitattributes` equals the canonical client-bound body |
| Library payload | `diff -rq <LibKa0s v1.150.0>/LibKa0s libs/LibKa0s` | Only the 10 undeclared Forever files and `media/sounds/callout` are absent. No file differs |
| Test kit | `diff -rq <LibKa0s v1.150.0>/testkit tests/_kit` | Empty |
| File cap | authored Lua, `wc -l`, sorted | Largest 999 (`tests/test_dock.lua`), 995, 993. None over 1500 |
| Quirks blocks | vendored blocks against the two catalogs, CR stripped | Both identical, stamped v2.153.1 |
| Issues | `gh issue list --state all` | #1 to #5, all closed `state:done` |

## OR-19

Scope: every authored `modules/*.lua` on the TOC load list. The sweep listed each file-scope
`local X = NS.Y` or `NS.Y` read where `NS.Y` is published by another `modules/` file.

| TOC line | File-scope read |
|---|---|
| `OutfitterReborn.toc:96` | `modules/Inventory_Lists.lua:21` `local Inv = NS.Inventory` |
| `:99` | `modules/Outfits_Seed.lua:26` `local O = NS.Outfits` |
| `:102` | `modules/OutfitStack_Watch.lua:26` `local St = NS.Stack` |
| `:124` | `modules/States_Zone.lua:23` `local S, Z, L = NS.States, NS.Zones, NS.L` |
| `:138`, `:139`, `:141`, `:142` | `modules/Dialog_Outfit.lua:35`, `Dialog_Trigger.lua:30`, `Dialog_Rebuild.lua:21`, `Dialog_Progress.lua:23`, each `local D = NS.Dialogs` |
| `:144`, `:145`, `:146` | `modules/Bar_Layout.lua:26`, `Bar_Chrome.lua:65`, `Bar_Buttons.lua:45`, each `local Bar = NS.Bar`; `Bar_Buttons.lua:62` also reads `NS.Outfits.PLAIN_ICON, NS.Outfits.NAKED_ICON` |
| `:149`, `:150`, `:151` | `modules/QuickSlots_Sort.lua:24`, `QuickSlots_Ammo.lua:57`, `QuickSlots_Click.lua:60`, each `local QS = NS.QuickSlots` |

- `OutfitterReborn.toc:92`: `# Modules -- each reaches the others at CALL time unless noted`
- `docs/module-map.md:12-14`: "A file that reads another at **file scope** has a `# LOAD-BEARING` comment
  above its TOC line, and `tests/test_loadorder.lua` pins every one of them"
- `tests/test_loadorder.lua`, `NOTES`: three domain lines only.
- Not counted: the trigger condition files. The notes on `Triggers_Params.lua` and `Triggers_Families.lua`
  name them as readers.

## OR-20

- `docs/performance.md:234-235`: "`/or diagnostics` writes 119 console lines in one frame … past the
  library's `REPORT_SYNC_LINES` of 100."
- `tests/perf.lua:439` and `:468`: `reportDiagnostics` ceiling `lines = 121`. This run measured 119 lines,
  3.6 ms offline. The kit's mocks do not charge the client's cost of drawing each line.
- `libs/LibKa0s/DebugLogDiagnostics.lua:653`: `lib.REPORT_SYNC_LINES = 100`; `:752`:
  `if ctx.d.stepReports ~= true then return nil end`.
- `grep -rn 'stepReports\|CancelReport' core modules settings tests/*.lua`: no hit.

## OR-21

- `modules/Optimize_Genetic.lua:341`:
  `ctx.ticker = timerTarget():ScheduleRepeatingTimer(function() step(ctx) end, 0)`
- `:45`: `local HIGH_SPEED_FRAME_MS = 12   -- high speed: resumes a frame while one more still fits in this`
- `:322`: `local most = ctx.job.highSpeed and math.floor(HIGH_SPEED_FRAME_MS / RESUME_MS) or 1`
- `modules/Dialog_Progress.lua:51-53`: the *High speed* checkbox sets `job.highSpeed`.
- `tests/perf.lua:682-692`: the `optimizeResume` check never sets `highSpeed`, so only the normal step is
  judged against the step budget (6.9 of 10 ms this run).
- `docs/ARCHITECTURE.md`, `## Documented deviations`: no row names the search.
- The stand-down is correct: `Opt.Suspend` (`modules/Optimize.lua`) ends the running search.
- `docs/smoke-tests.md:1200` (PL-OR-8) asked the owner whether high speed is fast enough at about 12 ms a
  frame, and is recorded as an owner-reported pass on 2026-12-25. That is a useful input to the ruling, not a
  ratified register row.

## OR-22

- `docs/ARCHITECTURE.md:248-251` lists the stores and ends "`docs/superpowers/` and
  `docs/investigations/` (documentation-§3)"; `docs/pre-release-checklist/` is not in it.
- `docs/ARCHITECTURE.md:257`: "`docs/settings-rework/` the settings rework bundles
  (`/dev-copilot:wow-settings-rework`, one `<date>/`". The settings commands are now one,
  `/dev-copilot:wow-settings`.
- `git ls-files docs/pre-release-checklist`: five files under `2026-12-26/`. `docs/investigations` does not
  exist.

## OR-23

- `docs/settings-panel.md:270`: `## Not settings`, the last heading. No `## Fixed by design` anywhere in it.
- No `docs/settings/`, `docs/settings-coverage/` or `docs/settings-review/` exists.
- Fixed values quoted in 04: `modules/Window.lua:40` `SCALE = 1.25`; `modules/Bar.lua:159`
  `Bar.BASE_SCALE = 1.25`; `modules/Window_Rows.lua:48` `COUNT = 14, ROW_H = 18, ROW_W = 228`;
  `modules/Bar.lua:87` `local BAR_FADE = 0.5`; `modules/States.lua:41` `local POLL_PERIOD = 0.5`;
  `modules/Outfits_Seed.lua:31` `local LOAD_DELAY = 1`.
- `modules/Window.lua:361`: `f:SetScale(Win.SCALE)`. The window does not follow *Master scale*, so its scale is a
  coverage item, not a drafted register row.

## Disabled state (`slash-commands-§7`): compliant

Measured from the code again, not carried over from the last audit.

- **Teardown.** `standDown` (`core/LifecycleSetup.lua:33-55`) unregisters events and messages, cancels
  timers, stands the bus down, clears the secure queue and walks 21 modules, each with a `Suspend`. One latch
  carries both holds, and the library-absent stub keeps the same order.
- **Registrations.** Over the TOC load list, 85 lines match the register pattern and 71 the unregister or
  cancel pattern. Survivors are secure or global hooks whose bodies read the latch first, and the
  end-of-combat write queued by a stand-down in combat.
- **Surfaces.** Reserved verbs, bare `/or`, `config` and the settings verbs answer. Feature verbs, bindings
  and the broker give one refusal line.
- **Suite** `tests/test_disabled.lua`:

| Step | Case |
|---|---|
| 1 | `:192` |
| 2, 3 | `:204`, `:225` (combat) |
| 4 | `:283`, `:304` |
| 5 | `:341` |
| 6 | `:358`, which also asserts each fire reached a handler |
| 7 | `:463`, `:505` (library absent) |
| 8 | `:546` |
| 9 | `:657` |
| 10 | `:682`, `:695` (library absent) |

  Steps 3, 6 and 10 carry `-- red under:` comments.

## Looked at and not filed

- **The outfit bar's hover fade** uses `UIFrameFadeOut` (`modules/Bar.lua:513`). It changes opacity on hover;
  showing and hiding go through the library's fader.
- **The simple search in one frame.** 10.5 ms offline this run, inside the 16 ms budget, timed and
  scenario-checked.
- **The dance emote** (`modules/Triggers_CondQuest.lua:72`) is an emote token, not text sent to chat, so
  `events-frames-taint-§11` does not bind.
- **`docs/superpowers/specs/2026-12-14-trigger-audit-design.md`** has no plan. A spec without a plan is
  allowed.
