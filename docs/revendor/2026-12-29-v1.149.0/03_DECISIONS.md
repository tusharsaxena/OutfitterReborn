# Decisions

Decided by Ka0sAddonsCommonTasks `docs/2026-12-29-ISSUE_BATCH_2/` (`03_SPEC.md` section 4), so nothing was asked again and
no decline is filed.

| Candidate | Decision |
|---|---|
| Scale tooltip | Adopted now |
| `debugEnabled` | Not used here: no verdict host |
| Charts `valueW` | Not used here: no chart is drawn |
| ForeverDB reads | Not used here: `LibKa0s forever: no.` |

## The windows Tool window scale names

The library windows that take the scale are the ones that call `W.ApplyToolScale`. Which of them this addon opens:

| Key | Here | Evidence |
|---|---|---|
| `debugConsole` | yes | `core/DebugLogSetup.lua:102` builds it, `settings/Slash.lua:280` toggles it (`/or debug`) |
| `copy` | yes | The console's own Copy button (`libs/LibKa0s/DebugLog.lua`, `EnsureCopyWindow`) |
| `performance` | yes | `core/PerfSetup.lua:32` builds it, `settings/Slash.lua:285` opens it (`/or perf`) |
| `icon` | yes | `modules/IconBrowserSetup.lua:176` takes the library's lease; `modules/OutfitMenu.lua:287` opens it (Change icon...), and so does the default outfit icon's row (`settings/OutfitWindow.lua:123`) |
| `skinPicker` | yes | `core/SkinSetup.lua:434` (`/or skin`), and the first run |
| `export` | no | No `LibKa0s-Export-1.0` in `core`, `modules` or `settings` |
| `simulator` | no | No `LibKa0s-Sim-1.0` in `core`, `modules` or `settings` |

`masterScale = true`: Master controls compose a row labelled "Master scale" (path `scale`), read from the running schema.
