# 03 Decisions

Rulings from Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/00_PLAN.md`, *Owner rulings
(asked upfront, 2026-12-01)* and the lead's detail rulings under it; declines are rows in that bundle's
`plan-data/declined.tsv`. This re-vendor skips the interview. No GitHub issue is filed (owner rulings of
2026-11-06 and 2026-12-01).

| Candidate | Decision | Item | Ruling and reason |
|---|---|---|---|
| `placeor` | adopt | RV124A-OR | Clear win (both discovery passes rated it adopt; the lead adopts those). The exact wrapper Tooltip minor 2 was published to replace, and one real gain: PlaceOr is remembered as one call, so `NS.ReplaceBodyTip` runs PlaceBeside again for a tooltip that fell back, where the host's PlaceAttached had overwritten the remembered PlaceBeside |
| `iconbrowser-lease` | adopt | RV124A-OR | Clear win. The lease is the library's form of this file's build-once seam. Handed no `db` (outfits are per character: a profile switch must not close the browser) and `settingsFrame = false` (it opens from the outfit menu, so the settings window hiding must not close it) |
| `iconchooser` | adopt | IC-OR | Owner ruling *New icon settings*: adopt. Lead's detail: a profile `outfit.defaultIcon`, read where `C.DEFAULT_OUTFIT_ICON` is read today, drawn with `O.IconChooser` on the lease above |
| `tooltipblock-hook` | decline | none | Owner ruling *TooltipBlock*: full port in ItemSearch and LootHistory only; "the OutfitterReborn hook swap" is declined. Its value is near zero here (the stand-down gate stays either way) and it costs a leased major |
| `followgrowth` | decline | none | Not chosen (owner-rated in discovery, not among the clear wins or the asked rulings). Today's growth handling passed smoke TP7, and keeping `Compare.Reside` in step makes it more than a drop-in |

## How RV124A-OR landed, against the discovery

- **No pre-minor fallback chain is kept.** Discovery proposed keeping the hand-built PlaceBeside, then
  PlaceAttached chain (and IB:New) behind the feature-detect. The vendored copies are Tooltip minor 2 and
  IconBrowser 1.3.3, and LibStub keeps the newest minor, so whenever either major is loaded it has
  `PlaceOr` / `HideFor` / `Lease`; the older branches could never run. What stays is the library-absent arm
  only: a title or body tooltip attached above its element by a relative point, a hide only for its owner,
  and no browser (`Browser()` and `Lease()` nil), which `tests/test_surface_parity.lua` covers.
- **The fallback answers "attached"**, as PlaceOr's does, where the host answered "above". Its only reader,
  `Compare.Placement` (`modules/Tooltips_Compare.lua`), tests only right and left.
- **`NS.IconBrowser.Lease()`** is new: it hands the lease to the chooser row IC-OR adds, so the browser stays
  one. The degraded stub answers nil (parity case).

## How IC-OR landed, against the ruling

- **The path is `outfits.defaultIcon`, plural.** The lead's detail named `outfit.defaultIcon`, but an
  `outfit.<field>` path is an outfit's own row on `NS.OutfitSchema` (design §3.5, O12), and two suites
  hold the settings instance to that (`test_schema`: no settings row starts `outfit.`; `test_slash`:
  `list` never names one). The setting is the same profile setting the ruling asked for, one letter away
  from the instance namespace.
- **Where it is drawn.** Settings > Outfit Window > List, closing the tab under *Outfit rows*, as the
  library's `O.IconChooser` (the row is `skipRender`: the flow engine would draw a number as a slider).
  Read by `NS.DefaultOutfitIcon()` (`modules/Outfits.lua`) at each of the three sites that read
  `C.DEFAULT_OUTFIT_ICON`: `NS.OutfitIcon`'s last rung, the broker's idle icon and the sheet button's
  three looks. The constant stays as the schema default and the fallback for a stored value that is not a
  FileDataID.
- **FileDataID-only.** The sheet button and the broker crop and draw the icon untinted as item art, so a
  glyph (which needs a color and no crop) would draw wrong there; the row passes `fileIdOnly`, so a glyph
  chosen in the shared browser is not written.
- **The lease is the shared one, opened for no outfit.** The row's `spec.lease` is
  `NS.IconBrowser.DefaultOpener()`, the RV124A-OR lease behind an `Open(req)` that clears the outfit the
  host tabs list, so Recommended lists the default and the triggers' icons rather than the last outfit's
  wildcard and items. One browser, never a second.
