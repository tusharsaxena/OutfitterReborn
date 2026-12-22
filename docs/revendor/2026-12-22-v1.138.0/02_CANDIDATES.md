# Candidates: LibKa0s v1.137.0 -> v1.138.0

Sources: the tag's `CHANGELOG.md` block v1.138.0 and `docs/api/` for each moved major.

## A. Delivered on the re-vendor alone

- `S.IconBorder` default zoom and `W.IconText` now crop 0.08 (R10); Feed icons floored at 0.08.
- Options kept bodies survive rail, section, profile, skin and unit switches; first visits step (#160).
- Header titles bound with an ellipsis when they do not fit (#140, SkinPaintTitle).
- DebugLog stepped reports where a host opts in (#154; this addon's opt-in state unchanged).

## B. Host change required

- `Core.CropIcon` / `Core.SetIcon` for the hand-written crops (`modules/Broker.lua:69`,
  `modules/Dock.lua:306`) and the zoom floor: **adopt: this run** (`IR-R-OutfitterReborn`, §1.4).
- `W.ReorderPool` (#161), `W.VirtualBand` (#162), TooltipBlock roles (#142), shared waypoint provider
  (#141), Export job (#159): not in this addon's row of the adoption matrix ("Re-vendor and icons
  only"); deferred, out of scope.

## C. Whole-module adoption

- ForeverDB / Recipes (`LibKa0s forever:`): settled `no` (ISF-OR-01, no ForeverDB read).
