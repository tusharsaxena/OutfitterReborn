# 04 Execution plan

The re-vendor is RV124-OR (M1, `05_SUMMARY.md`). Milestone M2 is one sequential chain in this repo, on
`feat/2026-12-01-revendor-libka0s-v1-124`, each item its own commit with the subject `<ID>: <what>`, tests
first (a characterization case that pins what is drawn or stored, then a case for the new behavior), the
gate green (`ka0s-bounded luacheck .` 0/0, `lua tests/run.lua` under the Retail and Forever kit profiles,
`pytest tools/seeds`, the 1500-line cap, `tests/perf.lua`), `docs/test-cases.md` regenerated with the
README badge, and its smoke rows in `docs/smoke-tests.md`.

| Order | Item | What | Depends on | Smoke |
|---|---|---|---|---|
| 1 | RV124A-OR | Clear wins: `placeor` (`core/CoreSetup.lua`: `NS.PlaceBodyTip` and `NS.ShowTitleTip` place by `Tip.PlaceOr`, `NS.HideTitleTip` hides by `Tip.HideFor`) and `iconbrowser-lease` (`modules/IconBrowserSetup.lua`: the browser held by `IB.Lease`, no db, `settingsFrame = false`; `NS.IconBrowser.Lease()`). This item also writes 02 to 04 and extends 05 | RV124-OR | section 31.1, SM-RV124A-OR-1 to -3 |
| 2 | IC-OR | A profile `outfit.defaultIcon` (default `C.DEFAULT_OUTFIT_ICON`), read by `NS.OutfitIcon`, the broker and the sheet button in place of the constant, drawn with Options 39's `O.IconChooser` on `NS.IconBrowser.Lease()` | RV124A-OR | owed by IC-OR |

Then M3, SD124-OR: the comprehensive sync-docs (no version bump, no vendored payload edited).
