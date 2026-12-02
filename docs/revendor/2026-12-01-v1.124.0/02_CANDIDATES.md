# 02 Candidates, LibKa0s v1.114.0 -> v1.124.0

Source: Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/inputs/discovery.json`, entry
`OutfitterReborn` (one scan, then one skeptic that refuted, corrected and added). Line numbers are the
discovery's, re-verified against the re-vendored tree at RV124A-OR. The library's own adoption hints are
its CHANGELOG under v1.123.0, *Re-vendor notes (REL-01)*.

| Id | Surface | Discovery | Evidence |
|---|---|---|---|
| `placeor` | Tooltip minor 2: `PlaceOr` (body and chrome) and `HideFor` | adopt (both passes) | `core/CoreSetup.lua` `placeBody` ran PlaceBeside, then PlaceAttached, then `SetPoint("BOTTOM", el, "TOP", 0, 2)`: the chain `lib.PlaceOr` runs (`libs/LibKa0s/Tooltip.lua`, PlaceOr and `attachAbove`, TIP_GAP 2). `NS.ShowTitleTip`'s tail (PlaceAttached, else the same relative point) is PlaceOr kind `"chrome"`. `NS.HideTitleTip` did `lib.HideFor`'s job (owner check, then Hide). Docs: `docs/api/Tooltip/version-2-docs.md`; the library CHANGELOG names this file among the copied wrappers |
| `iconbrowser-lease` | IconBrowser 1.3.3 `IB.Lease` | adopt (both passes) | `modules/IconBrowserSetup.lua` `IconBrowser.Browser` built once with `IB:New`; Close, IsOpen, Suspend and Resume reached the browser only once built. `docs/api/IconBrowser/version-1.3.3-docs.md` names this file as the Lease's target; `settingsFrame` defaults to SettingsPanel (false for none) and `db` is optional |
| `iconchooser` | Options minor 39 `O.IconChooser` row for a default outfit icon | owner | `C.DEFAULT_OUTFIT_ICON` is a constant (`core/Constants.lua`), the last rung of `NS.OutfitIcon` (`modules/Outfits.lua`); no settings row picks it. The library CHANGELOG names "Outfitter Reborn its default outfit icon". Spec: `libs/LibKa0s/OptionsIconChooser.lua` |
| `tooltipblock-hook` | TooltipBlock 1 `HookType` / `UnhookType` (and `Writable`) for the "Used by outfits" item post-call | owner (downgraded from adopt by the skeptic) | `modules/Tooltips.lua` Install registers `AddTooltipPostCall(Item, Tooltips.OnItem)` once; OnItem must keep its own stand-down gate either way (the TooltipBlock doc: "the call outlives your stand-down"), and `wanted()` already admits only tooltips that are never forbidden. Cost: a new leased major, a parity row and a stub |
| `followgrowth` | Tooltip minor 2 `FollowGrowth` for item-row tooltips that grow after Show | owner | `modules/Tooltips.lua` OnItem re-places only inside this addon's own post-call (`NS.ReplaceBodyTip`); sites `modules/Window_Rows.lua` and `modules/QuickSlots_Ammo.lua`. Gain only when another addon's post-call grows the tooltip after ours; `Compare.Reside` would have to follow size-driven re-placements |

Considered and not applicable (discovery's `notApplicable`): `Core.PixelSize` (no `__PixelSize` read);
Tooltip `ShowLines` (marginal: the host colors through its own skin facade and records `bodySides`);
`HideFor` at the OnLeave sites (an unconditional Hide on leave is right); the sheet button's
`ANCHOR_RIGHT` tooltip (a Blizzard CharacterFrame button, `DEV-SKIN-SHEET-BUTTON`); WidgetsHeader 3's
`SetArt`, badge and shown state (no mark needs them; the lock's hand texture swap has no bug); TooltipBlock
readers and painters (one line, already idempotent); `IB.Resolve` and `fileIdOnly` (the icon ladder is
richer, and glyph tints follow U-22); the DragHandle place spec (no `W.DragHandle`: the bar drags by its
header strip); `shownWhen {all=}`; Feed, FeedPreview and the PageBanner fourth act (no Feed or Toast);
ForeverDB (removed on purpose, ISF-OR-01); Verdict (a per-item verdict, not the outfit optimizer's
contract); Sim Cover; the media `dash` icon; kit 66 and 67; `Kit.keybindThroughTab` (the tests already
press through the exposed mock).

**Blockers (3g):** fixed in RV124-OR (`05_SUMMARY.md`, *Blockers fixed in the same commit*).
