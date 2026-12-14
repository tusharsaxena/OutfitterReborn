# Candidates: LibKa0s v1.131.1 -> v1.132.0

Sources: `git -C ../LibKa0s log --oneline v1.131.1..v1.132.0`, the tag's `CHANGELOG.md` v1.132.0 block, and the new `docs/api/` documents for Options, Widgets, Skin, Sim, Perf and testkit revision 75.

## A. Delivered on the copy

- **Perf minor 19 (LK-136):** every capture records `client`, the report leads with `client:`, and on WoW Forever `who:` names the whole regional player. Nothing to adopt.
- **OptionsComposeMaster minor 3 (LK-135):** the `lockIsPreview` sentence; this addon does not pass the flag, so nothing on screen moves.
- **SkinEUI minor 5 (LK-EUI):** no `S.Checkbox(..., { borderInset })` caller here; nothing moves.
- **Kit revision 75 (LK-138):** `T.guardRealName` / `T.assertNoRealName` reach the suite through `Kit.expose`.

## B. Host change possible

| Candidate | Evidence | Would touch | Recommendation | Blast radius |
|---|---|---|---|---|
| LK-138 real-name check over test mode | CHANGELOG v1.132.0, "The sample you"; `tests/_kit/real_name.lua` header | `tests/test_preview.lua` | **adopt** as a guard case. Test mode draws only `defaults/PreviewOutfits.lua`'s samples, so no `SampleYouAs` swap is needed | additive (test only) |
| `Sim.SampleYou` / `SampleYouAs` | `docs/api/Sim/version-9.3.13.7-docs.md` | none: nothing in test or sim draws the player | **never needed here** (no drawing site) | n/a |
| `W.Fold` / `spec.minimize` on the outfit window or bar | `docs/api/Widgets/version-32.4.7.19.3.8.8.8.5.2.3.1-docs.md` | `modules/Window.lua`, `modules/Bar.lua`, `core/WidgetsSetup.lua` | **not now**: the HUD rollout of the minimize mark is a separate follow-up issue of this batch (LibKa0s#137 standard rule) | additive, but new UI |
| `W.FramePick` | same document | none | **not now**: no frame-anchoring feature here | n/a |
| OptionsTabs `muted` | `docs/api/Options/version-41.5.48.4.7.2.9.19.3.2.4.22.3.13.7.5.8.8.13.3.1.2.5.2-docs.md` | settings pages | **not now**: no tab here stands for a switched-off section with its own enable | additive |

## C. Whole-module adoption

None: every major in the payload that this addon could use is already looked up (3e), and no major is new.
