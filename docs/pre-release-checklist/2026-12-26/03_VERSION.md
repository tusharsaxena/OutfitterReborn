# OutfitterReborn: version proposal, 2026-12-26

- Base: 2.1.0 (TOC `## Version:` at 2.1.0-release)
- Helper's proposal: minor, 2.2.0 (set by 22f52dd9 and bc1a7e93)
- **Proposed: minor, 2.2.0.** The owner ruled 2.2.0 for every addon (Ka0sAddonsCommonTasks
  docs/2026-12-26-RELEASE/00_PLAN.md, *Every addon 2.2.0*, 2026-12-26: "for all of the addons, make them a minor
  version increase - so they should all be on 2.2.0 now"), and the bump wrote it (f532760, TOC 2.1.1 -> 2.2.0).
- `proposal.flags`: none

## The owner's ruling and releasing-§3's own reading

Read from the diffs alone, releasing-§3 gives patch (2.1.1, which this record proposed earlier today and the bump
first wrote in 6a8c8d7): the two commits the helper ranked minor do not add anything a player can use.

- 22f52dd9 "README: Usage in feature sub-sections": the diff moves and tightens README text only. Patch (wording).
- bc1a7e93 "IR-R-OutfitterReborn: README test badge at 1872, the review fix's added case": a badge count. Patch.

The owner then ruled a minor increase for every addon, so the version is 2.2.0. No `X.Y.Z-release` tag had been
cut for 2.1.1, so nothing was deleted; 2.1.0-release stays the base.

## Commits since the tag, by level

- 0cf4897b Forever side tab's outfit icon drawn whole; a58d7d78, 2465dfe9, 9939475a review fixes.
- 246ae9ce, b6f39419, 2c4a045a, 1a8ed9d6, f6c0916d, fa98c911, 2acc1468, a3707894, 35f5f3ab: perf and loads.
- 75dc2542 icon art cropped 0.08 through the library; 63afd3b3 window titles without "Ka0s".
- c792d29e README names `/or config`; 48877ac5 TS3-1 suite pin; 8b8c24d3 `LM.Build` split for the complexity gate
  (behavior unchanged); 6a8c8d77 and f532760a the release commits.
- Re-vendors: LibKa0s v1.137.0 to v1.142.0.
- `.pkgmeta`-ignored commits set no level.

No settings row, slash verb or `NS.API.v1` member was added or removed, so nothing reaches major.
