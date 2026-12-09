Delta: LibKa0s v1.129.0 -> v1.130.0

Recorded before the copy. Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.130.0 LibKa0s testkit tools` (tag commit b59690cd; pushed, `git -C ../LibKa0s ls-remote --tags origin v1.130.0` prints the tag object aef8b29e). Run under Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/` (P4, the per-addon re-vendor). No owner is present: the run lead's rulings decide the adoption interview (adopt every candidate `GAPS.md` names for OutfitterReborn in a consumer list, plus any other whose value clearly beats its cost; decline the rest with a reason). This run makes no GitHub writes: a decline worth tracking goes to the run's side-findings ledger (`plan-data/side-findings/OutfitterReborn.md`), not an issue.

## Step 0 pre-flight

Run over the standards roster (`../WowAddonStandards/standards/ADDONS.md`, *In-scope addons*), 21 addons. Every row reads `ok`; this addon's: newest single-tag bundle `2026-12-08-v1.129.0` states base v1.124.1, and the provenance line before its re-vendor commit 2fa43ce named v1.124.1. No base correction is owed.

## 3a Base

- `grep -n '[Bb]undles' CLAUDE.md` printed `47:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.129.0 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` = 2fa43ce, whose CLAUDE.md names v1.129.0. `git log --format='%h %s' 2fa43ce..HEAD -- CLAUDE.md` prints nothing: no roll since.
- `diff -rq` of the v1.129.0 extract against the payload printed only `Only in <extract>/LibKa0s/media/sounds: callout` (the sound prune: no `LibKa0s sounds:` line means none, `tests/_kit/vendor_sync.lua` *the sound declaration*), and the kit matched, so the payload is v1.129.0. The base is v1.129.0.
- `git -C ../LibKa0s log --oneline v1.129.0..v1.130.0` lists 26 commits; `git -C ../LibKa0s diff --stat v1.129.0 v1.130.0` touches 85 files. No tag lies between the two.

## 3b/3c Per-file minors that moved (old = this addon at v1.129.0, new = v1.130.0)

From the loop over the tag's `LibKa0s/LibKa0s.xml` (113 files; `grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+'` on each side). The provenance line and the minors agree (3b): every old value is v1.129.0's.

```
Options.lua 40->41            OptionsWidgets.lua 47->48     OptionsFlow.lua 3->4
OptionsHeader.lua 1->2        OptionsCompose.lua 21->22     OptionsComposeMaster.lua 1->2
Sim.lua 7->8                  SimPanel.lua 12->13           SimPanelRender.lua 5->6
Callout.lua 7->8              WaypointArrow.lua 3->4
```

The other 102 files keep their v1.129.0 minor. No file is new, none is removed upstream, and no file is behind: no cross-major skew. No `NEEDS_*` floor rises (tag `CHANGELOG.md`, the v1.130.0 version block).

## 3d Diffs

Before the copy, `diff -r --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s` lists the eleven files above plus `Schema.lua` and `SimTimeline.lua` (comment-only edits, no minor) as differing, and `Only in <extract>/LibKa0s/media/sounds: callout` (the sound prune). The byte diff lists the same 14 entries: no line-ending drift. The kit differs in `README.md`, `framework.lua`, `prose_lists.lua`, `prose_selftests.lua` and `secrets.lua` (revision 72 -> 73), content and bytes alike. Nothing is `Only in` the addon. After the copy and before the prune, both diffs of both payloads must print nothing; the result is in `05_SUMMARY.md`.

## 3e Consumption

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua'` outside `libs/` and `tests/` names the same eighteen majors as at v1.129.0: Env, Media, Compat, Item, Tooltip, Core, Launcher, Lifecycle, Slash, Bus, DebugLog, Perf, Pool, Widgets, Skin, IconBrowser, Schema, Options (sites in `2026-12-08-v1.129.0/01_DELTA.md` 3e, unchanged). No new lookup site.

Moved minors under a consumed major: **Options** only (six files). Sim, Callout and WaypointArrow moved and are not consumed; they feed Step 5's class C, where all three are settled.

## 3f Kit

`Kit.VERSION` 72 -> 73 (`tests/_kit/framework.lua:20` against the extract's `testkit/framework.lua:20`). Revision 73 carries LG-12 (`Kit.installSecretValue(env)`, new `Kit.installSecretType(env)`, and `Kit.expose` publishing `SECRET_ERROR`, `secret`, `isSecret`, `reveal` and both installers where the runner left the key nil) and LG-13 (the prose gate's `SKIPPED_DIRS` adds `docs/seed-research/`, `docs/test-sim/` and `docs/settings-rework/`). Both payloads move together in one commit, so the pairing rule (kit revision 11 or newer with LibKa0s v1.9.0 or newer) holds by construction. No suite here pins `KIT_VERSION` (`grep -rn "KIT_VERSION" tests --include='*.lua' --exclude-dir=_kit` prints nothing).

## 3g Contract delta

Read: `diff` of `docs/api/Options/version-40.5.47.3.7.2.9.18.3.1.4.21.1.13.7.5.8.8.12.2.1.2.5.2-docs.md` (v1.129.0) against `version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2-docs.md` (v1.130.0), 175 lines, and the tag `CHANGELOG.md` v1.130.0 block's *What a consumer owes* lines (LG-03 to LG-09). No member is removed, no argument or return shape changes. Three changes act on this addon under an unchanged signature:

1. **OptionsFlow minor 4 (LG-09) reports a drawn no-subgroup row after a subsection** through `geterrorhandler` (new doc, *What changed at this version: a row with no subgroup after a subsection is reported*). A page carrying one would raise a Lua error report when opened. No suite here renders a page, so the gate cannot see it; a scan of `NS.Schema` in load order (scratch driver over `tests/run.lua`'s load, tracking the last subgroup per page and group, `skipRender` rows excluded) printed `rows 73 strays 0`. Nothing to fix; the in-game check is the owner's (every page opened once after the re-vendor).
2. **OptionsComposeMaster minor 2 (LG-03): the composed Test mode row declares `default = false`.** The host's own stamp in `settings/General.lua:94-100` (`row.default = false` when nil, for test mode and the debug console) stops firing for test mode and keeps firing for the console. Same value either way: delivered, not a blocker. The bound `set` takes a value (`NS.Preview.Stop()` on false). Picked up as candidate `g11-reset-test` (G-11's consumer list).
3. **Options minor 41 (LG-07) publishes `O.RefuseInCombat` on the instance.** The Options stub in `settings/OptionsSetup.lua` is held key-for-key against the live instance by `tests/test_surface_parity.lua`'s *the Options stub carries every public member of the live Helpers surface*.

No host-supplied `__Attach*` member exists here (`grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit` prints nothing). OptionsCompose minor 22's skin tooltip rewording (LG-05) reaches no test or smoke row (`grep -rn "this addon's Skin tab\|Font outline setting"` outside libs and the frozen stores prints nothing).

### Blockers

A trial of the copy in a scratch clone (the payload, the provenance roll and the prune, then `lua tests/run.lua` under both kit profiles and `luacheck`) read luacheck 0/0 in 210 files, Retail 1665 passed / 1 failed / 54 skipped of 1720, Forever 1663 / 1 / 56. The one failure:

- `tests/test_surface_parity.lua`, Options: `RefuseInCombat is missing (live: function)`. The library-absent stub owes the member: without the library there is no settings window and no combat lock to refuse by, so the stub answers false. Fixed in the re-vendor commit with `Helpers.RefuseInCombat = function() return false end` in the stub (`settings/OptionsSetup.lua`), not an ignore entry, because candidate `refuse-in-combat` calls it.

No other suite pins a moved minor (`grep -rn "MODULES" tests --include='*.lua' --exclude-dir=_kit` finds only `IB.MODULES.IconBrowser` at `modules/IconBrowserSetup.lua:190`, unmoved, and the addon's own lifecycle list).

## 3h Span

`grep -vxF -f recorded.txt vendored.txt` over the store since its horizon 2026-11-03 prints nothing (21 vendored tags, all recorded). No span bundle is owed.

## 3i Icons

`LibKa0s icons: all (icon browser).` is kept as the next line under the provenance line (the player picks among the whole catalog in the icon browser). No provenance split is needed: the provenance sentence ends its line. The prune keeps every icon and removes `media/sounds/` (no `LibKa0s sounds:` line, as at v1.129.0). README credits unchanged: all three icon sets still ship. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); under `all` there is no list to drift, and the owner's in-client smoke stays the backstop.

## 3j Tests over the icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua'` outside `_kit/` finds `tests/test_credits.lua:153`, `tests/test_packaging.lua:153`, `:229-231`, `:240` and `tests/test_skeleton.lua:105`. All hold under `all`. No blocker.

## Dead stub mirrors

`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing. No README provenance line (`grep -n -i 'Bundles' README.md` prints nothing).
