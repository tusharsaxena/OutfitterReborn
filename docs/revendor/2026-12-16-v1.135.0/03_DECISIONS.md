# Decisions: LibKa0s v1.134.0 -> v1.135.0

Decision-maker: the run's grip brief (Ka0sAddonsCommonTasks `docs/2026-12-15-OWNER_FEEDBACK_ROUND8/plan-data/grip-brief.md`, row "all others: no grip of their own, re-vendor only"), with no owner interview.

- B1 the locked grip: **nothing to adopt** (R8B-GRIP skipped). This addon builds no resize grip: no addon file calls `NS.MakeResizable` (re-exported at `core/CoreSetup.lua:280`, unused), `Core.MakeResizable`, `StartSizing` or `SetResizable`; the outfit window's footer (`modules/Window.lua:292`) is built without `opts.resize`; the outfit bar's fold is `resize = false` (`modules/Bar_Chrome.lua:139-140`, "it has no resize grip"); the dialogs (`modules/UIDialogs.lua`) size themselves in code. Grep: `grep -rn -E 'MakeResizable|resizeGrip|StartSizing|opts\.resize|SetResizable|gripShown|SetGrip' core modules settings defaults locales`.

Nothing declined, nothing unreached.
