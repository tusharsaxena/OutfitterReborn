# Decisions: LibKa0s v1.133.0 -> v1.134.0

Decision-maker: the run's plan (Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/00_PLAN.md`, calls C1-C8), with no owner interview.

- B1 the fade: **adopted** as FF-2.
- B2 the fold's marker: **not adopted, nothing to replace** (FF-3 skipped). The outfit bar folds through `W.Fold`, and folded it keeps the docked test strip under its band (`modules/Bar.lua` Render: "the band (and the strip) alone"), so the strip stays the marker. The title's `Outfits (test mode)` word (`modules/Bar_Chrome.lua` `Bar.SetTitle`) is drawn only when no strip can be drawn, the library absent, where there is no `W.Fold` either. The outfit window is docked and has no fold.

Nothing declined, nothing unreached.
