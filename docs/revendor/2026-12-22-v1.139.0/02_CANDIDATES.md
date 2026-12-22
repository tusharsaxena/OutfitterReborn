# Candidates: LibKa0s v1.138.0 -> v1.139.0

Sources: the tag's `CHANGELOG.md` block v1.139.0 and `docs/api/` for each moved major.

## A. Delivered on the re-vendor alone

- The band is never redrawn inside its own pass (WidgetsVirtualBand 2); this addon draws no band.
- Tooltip role fonts survive another addon's `OnShow` re-font (TooltipBlock 5, Roles 2); this addon
  draws no TooltipBlock.

## B. Host change required

- `W.ReorderPool` kinds, heights, headings, host widgets and stepped build (WidgetsReorderPool 2),
  `W.RowBox`: deferred, out of scope.
- `O.KeepOwn` / `O.KeepDefer` for kept tab bodies (OptionsTabbed 6): deferred, out of scope.
- Export window chat, rows and memory (ExportWindow 4, ExportChat 1): deferred, out of scope.

`03_SPEC.md` section 2.6 names only FU-OR-TAB (owner call C2) for this addon, which is not a re-vendor
candidate.

## C. Whole-module adoption

- ForeverDB / Recipes (`LibKa0s forever:`): settled `no` (ISF-OR-01, no ForeverDB read).
- Export, TooltipBlock: not consumed; no new premise; deferred, out of scope.
