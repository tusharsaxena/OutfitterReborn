Delta: LibKa0s v1.114.0 -> v1.124.0

Recorded before the copy. Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.124.0 LibKa0s testkit tools` (tag commit d77d4858, pushed). Run under Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`, item RV124-OR. That run decided the candidates and adoptions upfront (its `00_PLAN.md`, *Owner rulings*), so Steps 5 to 7 are milestone M2 and there is no interview here.

## Step 0 pre-flight (this addon)
Newest single-tag bundle `2026-11-25-v1.114.0` states base v1.113.0. The provenance line before its re-vendor commit d66d144 named v1.113.0, so the check is ok.

## 3a Base
- `grep -n 'Bundles' CLAUDE.md` before the roll printed `47:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.114.0 (MIT).`
- `git log -1 --format=%h -- libs/LibKa0s tests/_kit` = d66d144, whose CLAUDE.md names v1.114.0. The one CLAUDE.md commit since (b54566c, AR-8) does not move the line.
- `diff -rq` of the v1.114.0 extract against the payload printed only `Only in <extract>/LibKa0s/media/sounds: callout` (the sound prune), and the kit matched, so the payload is v1.114.0.
- Library range: `git -C ../LibKa0s log --oneline v1.114.0..v1.124.0` lists 85 commits.

## 3b/3c Per-file minors that moved (old = this addon at v1.114.0, new = v1.124.0)
From the loop over the tag's `LibKa0s.xml`; an empty `old` is a file new in this range.
```
CorePixel.lua            old: 1   new: 2
Tooltip.lua              old: 1   new: 2
TooltipBlock.lua         old: -   new: 1  (new major LibKa0s-TooltipBlock-1.0)
ForeverDB.lua            old: 1   new: 4
Verdict.lua              old: -   new: 3  (new major LibKa0s-Verdict-1.0, with VerdictConstants 1,
                                          VerdictClassData 1, VerdictTierTokens 1, VerdictEvaluate 1,
                                          VerdictReads 1, VerdictCollect 1, VerdictFacts 1,
                                          VerdictScore 1, VerdictGear 2, VerdictSettings 2)
Feed.lua                 old: -   new: 3  (new major LibKa0s-Feed-1.0, with FeedModel 5, FeedRow 4,
                                          FeedRowFit 1, FeedInput 2, FeedPreview 1)
Media.lua                old: 13  new: 14
Widgets.lua              old: 30  new: 31
WidgetsDragHandle.lua    old: 17  new: 18
WidgetsHeader.lua        old: 2   new: 3
WidgetsDragPlace.lua     old: -   new: 1
DebugLogDiagnostics.lua  old: 12  new: 15
Options.lua              old: 38  new: 39
OptionsTabs.lua          old: 17  new: 18
OptionsSwitch.lua        old: 1   new: 2
OptionsIconChooser.lua   old: -   new: 1
IconBrowser.lua          old: 2   new: 3
Sim.lua                  old: 5   new: 6
```
No file is behind (no cross-major skew) and no file is removed upstream.

## 3d Diffs
Before the copy the content diff against the v1.124.0 extract lists the moved and new files above. After the copy and before the prune, `diff -rq --strip-trailing-cr` and `diff -rq` of both payloads against the extract must print nothing; the result is recorded in `05_SUMMARY.md`.

## 3e Consumption
Lookups outside `libs/` and `tests/` (grep of `LibStub("LibKa0s-...-1.0", true)`): Item, Media, Compat, Tooltip (core/CoreSetup.lua x3), Core, DebugLog, Launcher, Lifecycle, Slash, Bus, Env, Pool, Perf, Widgets, Skin, IconBrowser (modules/IconBrowserSetup.lua), Options (settings/OptionsSetup.lua), Schema. ForeverDB, Verdict, Feed and TooltipBlock have no lookup; the run's rulings decline the TooltipBlock hook swap for this addon, and adopt one icon setting (IC-OR) in M2.

## 3f Kit
`Kit.VERSION` 62 -> 68 (`tests/_kit/framework.lua:20`). Revision 68 adds `toc_paths.lua` and the kit suite `test_toc_paths` (gate rule toc-file-§5 in `inventory.lua`); `Kit.keybindThroughTab` takes a mock. Both payloads move together, so the pairing rule holds by construction. `docs/testing.md` is rolled to name revision 68.

## 3g Contract delta
Read: the moved majors this addon consumes (Core via CorePixel, Tooltip, Media, Widgets, DebugLog, Options, IconBrowser), in the tag's CHANGELOG v1.115.0 to v1.124.0 blocks and its *Re-vendor notes (REL-01)*. Every block says "Consumers: nothing owed" for a host that does not opt in, except the two below. No host-supplied `__Attach*` member exists here (`grep -rn '__Attach' --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing).

### Blockers (fixed in the re-vendor commit)
1. **Kit 68 inventory.** `tests/_kit/inventory.lua` requires the suite `{ name = "test_toc_paths", dir = "tests/_kit/" }`; the inventory fails until `tests/run.lua` declares it (CHANGELOG v1.123.0, kit revision 68, "Consumers: one suites entry"). Fix: the entry is added to SUITES. Every `core\`, `modules\` and `settings\` path in an `OutfitterReborn.toc` comment resolves (discovery, re-verified), so no TOC edit is owed.
2. **Options 39 instance members.** `Options.lua` minor 39 calls `lib.__AttachIconChooser` (`OptionsIconChooser.lua`), which attaches `IconChooser`, `IconChooserLease`, `IconChooserStandDown`, `IconChooserStandUp` and `IconChooserIsStoodDown` to every instance (docs `docs/api/Options/version-39.5.46.3.7.2.9.17.3.1.4.21.1.13.7.5.8.7.12.1.1.2.4.1-docs.md`, *The icon chooser*). `NS.Helpers` is the live instance (settings/OptionsSetup.lua:180), so `tests/test_surface_parity.lua` (the Options stub against the live Helpers) fails until the degraded stub in settings/OptionsSetup.lua carries them. Fix: the stub gains the five, inert: `IconChooser` and `IconChooserLease` answer nil (no row and no lease without the library), the stand-down pair are no-ops, and `IconChooserIsStoodDown` answers false.
3. **Floor list.** `tests/run.lua`'s EXPECTED floor names files of the majors this addon leases. Two new files belong to leased majors and join it in `LibKa0s.xml` order: `WidgetsDragPlace.lua` (Widgets, xml:66) and `OptionsIconChooser.lua` (Options, xml:97; the five members above come from it). `TooltipBlock.lua` is its own major, not leased here (the hook swap is declined), so it loads with the rest of the .xml like Glow, Toast, Charts, Sim and ForeverDB and is not floored. The floor only checks for missing names, so this is a strengthening, not a red-to-green fix.

No suite here pins a moved minor (`grep -rnE 'MODULES|MINOR' tests --include='*.lua'` outside `_kit/` finds only the Schema parity ignore list and the addon's own lifecycle module list). No host reads `__PixelSize`.

## 3h Span
No unrecorded vendored tag: the audit walk (payload commits since the store's horizon plus CLAUDE.md rolls, against the tags `docs/revendor/` records) printed nothing. No span bundle is owed.

## 3i Icons
`LibKa0s icons: all (icon browser).` is kept as the next line under the provenance line (decided by this run; the addon's icon browser lets the player choose among the whole catalog). Prune: icons kept whole; `media/sounds/` removed as at v1.114.0 (no `LibKa0s sounds:` line). Credits: all three icon sets still ship, so the README credits stand unchanged.

## 3j Tests over the icon folder
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: test_credits.lua:153 (game-icons AUTHORS.txt), test_packaging.lua:153-240 (the three license files), test_skeleton.lua:105 (the catalog names). All hold under `all`, so none is a blocker.
