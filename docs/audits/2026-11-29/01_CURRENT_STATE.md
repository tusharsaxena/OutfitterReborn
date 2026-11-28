# 01 — Current state: Ka0s Outfitter Reborn 1.1.0 (unreleased)

Run date **2026-11-29**, at HEAD **`f36e745`** (`master`, clean tree). The last audit was
`docs/audits/2026-11-04/`, at `3a56da5`, 280 commits ago (`git rev-list --count 3a56da5..HEAD`). It
was measured against v2.96.0.

## How this run was resolved

| Item | Value |
|---|---|
| **Standard** | **Ka0s WoW Addon Standard v2.122.0 (2026-11-28)**, the header of `standards/STANDARDS.md` |
| **Source** | Network fetch from `raw.githubusercontent.com/tusharsaxena/WowAddonStandards/master`: `AUDIT.md`, `standards/STANDARDS.md`, all 32 section files its Sections list links, `standards/ADDONS.md` and `standards/CHANGELOG.md`. The sibling `../WowAddonStandards` was **not** used. Its tree is clean, but its HEAD `b83f039` (local v2.122.2) is not the `1647801` that `ls-remote origin refs/heads/master` reports, so it is not provably current. |
| **Kind** | **Addon**. The detector said `kind=addon` (reason `toc:## Interface`). The repo has a root `OutfitterReborn.toc`, and `ADDONS.md` row 30 lists it. Every section applies. |
| **Roster row** | `Ka0s Outfitter Reborn \| ../../OutfitterReborn/ \| … \| Retail · Forever \| Enabled · Locked (the outfit bar) · Test mode · Show window (the outfit window) \| test \| none` |
| **Prefix** | `OR`, kept from the 2026-11-04 audit |
| **Vendored LibKa0s** | **v1.114.0** (`CLAUDE.md:47`). Icons: `LibKa0s icons: all (icon browser).` (`CLAUDE.md:48`). There is no `LibKa0s sounds:` line, which means `none`. |
| **Test kit** | revision **62** (`tests/_kit/framework.lua:20`, `Kit.VERSION = 62`) |
| **Blizzard UI source** | `Gethe/wow-ui-source` `live` @ `ab5cb85` (12.1.5.70961) and `forever` @ `d9c22e3` (1.60.1.71139), shallow-cloned into the session scratchpad |

A dev-copilot review pass was running in the same tree at the same time, writing
`docs/reviews/2026-11-29/`. This audit neither read nor counted that folder.

## Layout and TOC

- The root holds `OutfitterReborn.toc`, `Bindings.xml`, `README.md`, `CLAUDE.md`, `DEPENDENCIES.md`
  and `LICENSE`. The folders are `core/`, `defaults/`, `locales/`, `modules/`, `settings/`, `libs/`,
  `media/`, `tests/`, `tools/` and `docs/`. The TOC load list holds 102 authored `.lua` files
  (`loadlist | wc -l`, 03 §C1).
- `## Interface: 120105, 16001`, with no load-gating line, which is the `Retail · Forever` shape
  (toc-file-§3). `## IconTexture` names `media\logos\outfitterreborn.logo.128.tga`. Its TGA header
  reads type 2, 128×128, 32 bpp. `## X-Curse-Project-ID: 1698220` is a real id. `## X-Standard` is
  present. `## OptionalDeps` lists `EllesmereUI`. There is no `## Dependencies`.
- The TOC lists `libs\LibKa0s\LibKa0s.xml` once, after Ace3 (`OutfitterReborn.toc:27`). Every
  load-bearing line carries a `# LOAD-BEARING:` comment that names what resolves.
- `Bindings.xml` sits at the root, is not in the TOC and not in `.pkgmeta`. It has 15 `CLICK`
  bindings with `category="BINDING_HEADER_OUTFITTERREBORN"`, no `header`, and Show window first.
  `tests/test_keybinds.lua:86` calls `T.assertBindingsXml`.
- Authored Lua: **209** tracked files (`git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | wc -l`).
  The largest is `tests/test_dock.lua` at 996 lines, so no file is in the 1000–1500 band and none is
  over the cap. The hub's `### Files over the 1500-line cap` says "Nothing is over the cap today",
  which is true. `test_layout_cap` is wired from the kit (`tests/run.lua:224`).
- The authored generators sit under `tools/` (`tools/seeds/seeds.py`, `tools/gen-zones.lua`, …). None
  is in the TOC, and `tools` is `.pkgmeta`-ignored.

## Libraries and the shared subsystems (descriptors and stubs)

All 14 vendored libraries are under `libs/`. The two `diff -r` runs against LibKa0s **v1.114.0**
(read with `git archive v1.114.0`) are empty outside the declared subsets. The ship folder's only
difference is `Only in …/media/sounds: callout`, an undeclared voice pack, which is correct for
`none`. Every icon is present, which is correct for `all`. `tests/_kit` is byte-identical to the
tag's `testkit/` (03 §B).

| Seam | Setup file | Shape |
|---|---|---|
| Core | `core/CoreSetup.lua` | `SafeRegisterEvent` family from the library (`:262-264`), one-rung `pcall` stubs (`:239-253`); the one close wrapper (`:289`) |
| Media | `core/MediaSetup.lua` | `Media.Icon(addonName, …)`, one `RegisterLSM(addonName)` (`:22`) |
| Skin | `core/SkinSetup.lua` | `Skin:RegisterOwner(addonName, …)` at file load (`:528`); the picker spec `NS.SkinPickerSpec` (`:302-310`) |
| Lifecycle | `core/LifecycleSetup.lua` | `LibKa0s-Lifecycle-1.0`, holds `disabled` and `perf`, one `standDown`/`standUp` (`:34-64`), a library-absent two-hold latch stub (`:78-106`) |
| Perf | `core/PerfSetup.lua` | `NS.Perf`, the suspend arm takes the `perf` hold |
| DebugLog | `core/DebugLogSetup.lua` | `addonName` passed (`:91`), stub with `DebugOnce`/`DebugChanged` (`:62-63`) |
| Launcher | `core/LauncherSetup.lua` | `label = NS.BRAND` (`:149`); `isEnabled`/`setEnabled`, `isLocked`/`toggleLock`, `isTestMode`/`toggleTestMode`, `isWindowShown`/`toggleWindow`, `openSkinPicker`, `debug`, `debugAtEnable` (`:156-179`) |
| Slash | `settings/Slash.lua` | 36 `NS.COMMANDS` rows, with `skin` directly after `config`; `debug` sink (`:215`); `HOST_LIVE_VERBS = { "auto", "zone", "iteminfo" }` (`:119`) |
| Options | `settings/OptionsSetup.lua` | load-completing stub answering `MasterControls`, `AppearanceTab`/`AppearanceRows`, `SkinVerb`, `StrataTooltip`, `KeybindingsTab` (`:126-171`) |

`tests/test_surface_parity.lua` pins every stub against its live surface: Bus, Schema, Slash,
Lifecycle, Launcher, DebugLog, Perf, Core, Media, IconBrowser, Env, Compat/Secrets and Pool
(`:45-301`). No stub mirrors a removed `__` member (`__releaseChrome` and `__PatchLSM30Border` grep
empty).

## Settings, slash, launcher and skin

- The General page is composed by `H.MasterControls` (`settings/General.lua:36-58`) with every
  canonical row (the bar is a movable frame). The minimap row is `global.minimap.shown`
  (`settings/Schema.lua:20`) and is vetoed from Reset all through `skipRestoreAll`
  (`settings/OptionsSetup.lua:35`).
- The reserved verbs answer while disabled. `enable` and `disable` alias the write seam. `lock` and
  `unlock` exist. They are a MAY, so neither their presence nor their absence would be a finding.
- The launcher is one object with the brand label, the four entries `ADDONS.md` lists, and no host
  `OnClick` or `OnTooltipShow`. A second LDB object, the Outfits data source (`modules/Broker.lua`),
  is a ratified register row.
- The skin is adopted (`RegisterOwner`). The picker spec passes `onPreview = previewSkin` and **no
  `spec.preview`** (`core/SkinSetup.lua:308`). See OR-13.

## The disabled state (slash-commands-§7), measured

- **One latch, two holds.** `NS.ApplyEnabled` sets the `disabled` hold, never a direct stand-up
  (`core/LifecycleSetup.lua:118-120`). `standDown` calls `UnregisterAllEvents`, `UnregisterAllMessages`
  and `CancelAllTimers` on the AceAddon object, then `NS.BusStandDown()` and `SecureQueue.Clear()`,
  then walks 21 module `Suspend`s, then `HideSkinPicker` (`:34-53`). No second teardown path exists.
- **Registration census** (TOC load list, 03 §C1). Every `Register*` site has an undo in its
  module's `Suspend`, or is a bus target dropped by `BusStandDown`, with **one exception**:
  `modules/Broker.lua:285`, a raw `o:RegisterEvent("PLAYER_REGEN_DISABLED")` on the secure overlay
  `OutfitterRebornBrokerClick`. `Broker.Suspend` hides the overlay and never unregisters it
  (`:344-347`). See OR-10.
- **Timers.** Every AceTimer is canceled in its module's `Suspend`, or rides `NS.addon` and so falls
  to `CancelAllTimers`. That includes the skin-notice retry and the title delay that were OR-03 and
  OR-03a (`core/SkinSetup.lua:402-404`, `modules/OutfitMenu.lua:123-124`). The `C_Timer.After`
  fallbacks run only with no AceTimer, which never happens in the shipped build.
- **Conformance suite.** `tests/test_disabled.lua` (829 lines) is listed in `tests/run.lua:126` and
  walks all ten steps, with `-- red under:` on 3, 6 and 10 (03 §C3).

## Tests, lint, complexity

| Check | Result |
|---|---|
| `ka0s-bounded lua tests/run.lua` | **1635 passed, 0 failed, 50 skipped**, 1685 total, exit 0 |
| `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` | **1631 passed, 0 failed, 54 skipped**, 1685 total, exit 0. The skips are the other client's cases |
| `ka0s-bounded luacheck .` | **0 warnings / 0 errors in 209 files**. `exclude_files` is `libs/`, `tests/_kit/`, three frozen stores and `_dev/`; the last four hold no tracked Lua |
| `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | pass: 0 warnings, 50860 NLOC / 6359 functions, max CCN 15. The newest bundle `20261106-010454` measured `7f512f0`, **115 commits behind HEAD** |
| `python3 -m pytest -q tools/seeds` | not run (not part of the playbook's checks) |

The newest bundle's `release` is `null` and the README's 1.1.0 row reads *Unreleased*. No release has
been cut on a stale record, so that staleness is not a finding (the checkpoint is release, not
commit). The watch list in `RESULTS.md` is empty, with nothing accepted.

## Line endings and packaging

- `.gitattributes` (84 lines) is **byte-identical** to line-endings-§5's client-bound body, with the
  `* text=auto eol=crlf` pin at `:26`, `*.sh`/`*.py text eol=lf` at `:36-37`, and 20 `binary` lines.
  The working tree has **0** files that disagree with the pin (03 §D1). The kit's `test_eol` gate is
  wired (`tests/run.lua:223`).
- `.pkgmeta` ignores every named dev-only entry. Check (b) prints `.pytest_cache` (and `.git`, which
  is exempt). Check (c) prints `.claude`, which is ignored but no longer exists. See OR-08.

## Root doc set and `docs/`

- README: `# Ka0s Outfitter Reborn`. The badge is a bare `![Standard](…)` (`README.md:6`). There is no
  logo image, no library inventory and no numbered list. The badges and line 9 name both clients.
  `## Usage` names `/or skin` (`:31`), the Show window binding and both places to set it (`:15`).
  `## Reporting a bug` sits between Troubleshooting and Issues (`:89-95`). `## Credits` names all
  three icon sets with their authors and licenses, Game-icons with its modified-marks statement
  (`:137-151`). There is no font credit.
- `CLAUDE.md` carries `## Standards compliance (read first)`, the provenance line and the icons line.
  The provenance line is not in `README.md`.
- `docs/`: Tier 1 is complete. All ten Tier 2 docs are present, with both quirks files as Retail ·
  Forever requires. The Documentation map has four tables and covers **24 of 24** live `.md` files
  with no dangling row (03 §E1). There is no retired doc and no `docs/pending/`.
- Both quirks blocks are stamped **v2.117.0** and are **identical** to the v2.117.0 section text.
  Neither catalog has changed since, so both are current (03 §E2).
- The hub is **458 lines**. Its non-mandated `## Frame layering` runs 104 lines (`:218-322`). See OR-14.
- Re-vendor store: 18 tags vendored since the horizon, 18 recorded, 0 unrecorded (03 §E3).

## Register and issue store

- `## Documented deviations` holds **13 rows** (`docs/ARCHITECTURE.md:422-455`). Every cited rule
  still exists and says what its row claims. No re-check trigger has fired. Every cited evidence
  file resolves (the 2026-11-03/05/09 design specs, the round 3 plan, and
  `Ka0sAddonsCommonTasks/docs/2026-11-19-ADOPTION_FEEDBACK/inputs/{OWNER_FEEDBACK,HUD_HEADER_AUDIT}.md`).
- Issue store: `gh issue list --state all` returns **3** open issues (#1, #2 and #3), all
  `state:untriaged`. None is `state:will-not-do`, so no missing row is owed.

## Blizzard hooks (events-frames-taint-§9)

The 42 non-comment `hooksecurefunc`/`HookScript` lines in authored code are of two kinds. Most are script hooks
on frames the addon owns, or on `PaperDollFrame`, `CharacterFrame` and `GameTooltip`. Six name a
global function. Every global target resolves: `EquipmentFlyout_UpdateItems`,
`EquipmentFlyoutPopoutButton_SetReversed`, `_HideAll`, `GameTooltip_ShowCompareItem` and
`C_PetJournal.SummonPetByGUID` on `live`, and `EquipmentFlyoutPopoutButton_RefreshVisualState` on
`forever` only. The `forever`-only hook is reached through `hookGlobal`'s type guard
(`modules/QuickSlots.lua:694-697`), so it cannot raise on Retail (03 §C5).
