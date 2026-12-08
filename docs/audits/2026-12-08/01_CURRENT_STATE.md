# 01 — Current state: Ka0s Outfitter Reborn 1.1.0 (unreleased)

Run date **2026-12-08**, at HEAD **`7d55205`** (`feat/2026-12-08-collection-sweep`, clean tree). The
previous audit is `docs/audits/2026-11-29/`, taken at `f36e745` and measured against v2.122.0. HEAD is
22 commits past it (`git rev-list --count f36e745..HEAD`). Those 22 commits carry the 2026-11-29
remediation (AR-0 to AR-8), the re-vendors to LibKa0s v1.124.0 and v1.124.1, the Tooltip, IconBrowser
lease and `O.IconChooser` adoptions, and two quirks-block restamps (v2.124.0, then v2.127.0).

## How this run was resolved

| Item | Value |
|---|---|
| **Standard** | **Ka0s WoW Addon Standard v2.127.0 (2026-12-07)**, from the header of `standards/STANDARDS.md` |
| **Source** | The **sibling checkout** `../WowAddonStandards` at **`969d90b`**. All three currency checks passed: `git status --porcelain` printed nothing, `git rev-parse HEAD` equals `git ls-remote origin refs/heads/master` (`969d90b85ff0…`), and no network copy was fetched, so there was nothing to `diff -rq` against. Read from it: `AUDIT.md`, `standards/STANDARDS.md`, the section files its Sections list links (32 files under `standards/standards/`), `standards/ADDONS.md`, and `standards/CHANGELOG.md` for the v2.123.0 to v2.126.0 entries. The sibling was on branch `feat/2026-12-08-collection-sweep` at the same SHA as `master`. |
| **Kind** | **Addon**. The detector reported `profile=wow kind=addon` (reason `toc:## Interface`). The repo has a root `OutfitterReborn.toc`, and `ADDONS.md` row 30 lists it. Every section of the standard applies. |
| **Roster row** | `Ka0s Outfitter Reborn \| ../../OutfitterReborn/ \| … \| Retail · Forever \| Enabled · Locked (the outfit bar) · Test mode · Show window (the outfit window) \| test \| none` (`ADDONS.md:30`) |
| **Prefix** | `OR`, kept from 2026-11-04 and 2026-11-29. New IDs start at OR-15. |
| **Vendored LibKa0s** | **v1.124.1** (`CLAUDE.md:47`). The next line is `LibKa0s icons: all (icon browser).` (`CLAUDE.md:48`). There is no `LibKa0s sounds:` line, which means `none`. |
| **Test kit** | revision **68** (`tests/_kit/framework.lua:20`, `Kit.VERSION = 68`) |
| **Blizzard UI source** | `Gethe/wow-ui-source` branch `forever` @ `e52e9b1` (1.60.1, build 71309). It was sparse-cloned into the session scratchpad (`Interface/AddOns/Blizzard_FrameXML/Camelot` only), to check the one Forever-only write this run looked at. |

## What changed in the standard since the last audit (v2.122.0 → v2.127.0)

These are the changes this run measured, with each result:

- **v2.123.0.** T4 of the strata ladder gets two keys. The addon has one window kind, so its single
  `WINDOW` key stays compliant.
- **v2.124.0.** Adds events-frames-taint-§10 and anti-pattern #131 (no addon call into a Blizzard
  handler that writes Blizzard state). It names this addon's case and asks it to re-cite
  `DEV-TAINT-QS-CLICK`. The row still cites `skinning-§7` (OR-18). The same release lets the per-client
  table spill with *Module Map* (see OR-16) and stops a tool cache that ignores itself from owing a
  `.pkgmeta` line.
- **v2.125.0.** Adds the toc-file-§5 path gate. `test_toc_paths` is declared (`tests/run.lua:236`) and
  green. The unlock-anchor place spec is not applicable: there is no `DragHandle`. Tooltip minor 2 is
  adopted (RV124A-OR). `TooltipBlock` is owed at adoption (see 02, *Owed at adoption*).
- **v2.126.0.** ForeverDB_Full and Recipes. The addon reads no `ForeverDB`, so neither applies.
- **v2.127.0.**
  - Chat sent as the player: there is no sender.
  - Callbacks stand down: AceDB's profile callbacks survive by rule. The one-way registrations gate
    themselves.
  - The one-shot `C_Timer.After`: three sites remain (OR-17).
  - The `probe` verb is reserved: the addon has no in-game probe.
  - `.pkgmeta` must ignore `CLAUDE.md` and `DEPENDENCIES.md`: both are ignored.
  - Lint forbids a top-level `ignore`: there is none.
  - **`docs/forever-probes.md` becomes Tier 2.** Its trigger has fired here, and the doc is absent (OR-15).
  - The `docs/superpowers/` shape: the one new pair conforms.
  - Same-day re-run folders: not relevant to this run.

## Layout and TOC

- The root holds `OutfitterReborn.toc`, `Bindings.xml`, `README.md`, `CLAUDE.md`, `DEPENDENCIES.md`
  and `LICENSE`. The folders are `core/`, `defaults/`, `locales/`, `modules/`, `settings/`, `libs/`,
  `media/`, `tests/`, `tools/` and `docs/`. The TOC load list holds **102** authored `.lua` files
  (03 §C1).
- TOC header:
  - `## Interface: 120105, 16001` (`OutfitterReborn.toc:1`). There is no load-gating line, which is
    the `Retail · Forever` shape (toc-file-§3).
  - `## IconTexture` names `media\logos\outfitterreborn.logo.128.tga` (`:6`). The TGA header reads
    type 2, 128×128, 32 bpp (03 §A3).
  - `## X-Curse-Project-ID: 1698220` (`:13`), the fork's real project.
  - `## X-Standard` is present. `## OptionalDeps` lists `EllesmereUI`, and there is no `## Dependencies`.
- The TOC lists `libs\LibKa0s\LibKa0s.xml` once, after Ace3. Every load-bearing line carries a
  `# LOAD-BEARING:` comment that names what resolves. `test_toc_paths` (kit revision 68) is green.
- `Bindings.xml` sits at the root. It is not in the TOC and not in `.pkgmeta`.
- Authored Lua is **209** tracked files (`git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'`).
  The largest is `tests/test_dock.lua` at **996** lines, so no file is in the 1000–1500 band and none is
  over the cap. The hub's `### Files over the 1500-line cap` reads "Nothing is over the cap today."
  (`docs/ARCHITECTURE.md:366`), which is true. `test_layout_cap` is wired from the kit
  (`tests/run.lua:232`).
- Generators sit under `tools/`: `tools/seeds/seeds.py`, `tools/gen-zones.lua`,
  `tools/rekey-locales.lua` and `tools/legacy_capture.lua`. None is in the TOC, `tools` is
  `.pkgmeta`-ignored, and `DEPENDENCIES.md:37` names `python3`.

## Libraries and the shared subsystems

- The two `diff -r` runs against LibKa0s **v1.124.1** (taken with `git archive v1.124.1`) are clean
  outside the declared subsets. The ship folder differs only in
  `Only in …/media/sounds: callout`, an undeclared voice pack, which is correct for `none`. Every icon
  is present, which is correct for `all`. `tests/_kit` is byte-identical to the tag's `testkit/`
  (03 §B1).
- The seams are unchanged in shape from 2026-11-29 (that bundle's table still describes them). The
  changes since then:
  - The Options stub gains the `O.IconChooser` family (`settings/OptionsSetup.lua:173-180`).
  - `NS.ShowTitleTip` places through `Tip.PlaceOr` and keeps a last-rung attach for a library-absent
    load (`core/CoreSetup.lua:57-60`).
  - The IconBrowser lease is held by `modules/IconBrowserSetup.lua:164` and stood down at `:232`.
- `tests/test_surface_parity.lua` pins every stub against its live surface, and the suite is green
  under both kit profiles.

## The disabled state (slash-commands-§7)

- **One latch, two holds.** `standDown` (`core/LifecycleSetup.lua:34-53`) unregisters the AceAddon
  object's events and messages, cancels its timers, runs `NS.BusStandDown()` and
  `SecureQueue.Clear()`, walks every module's `Suspend`, and finally calls `HideSkinPicker`. There is no
  second teardown path.
- **Registration census** (TOC load list, 03 §C1). There are 69 `Register*` lines in authored, loaded
  code. The one survivor the last audit found (the Outfits broker overlay, OR-10) is fixed:
  `armOverlay` registers through `NS.SafeRegisterEvent` (`modules/Broker.lua:296-298`), and the suite
  asserts the overlay is in `R_on` (`tests/test_disabled.lua:210`).
- **Callback registrations (v2.127.0).**
  - AceDB's `OnProfileChanged`/`Copied`/`Reset` (`core/Database.lua:47-50`) are on §7's *What MUST
    survive* list.
  - `TooltipDataProcessor.AddTooltipPostCall` (`modules/Tooltips.lua:208-209`) cannot be undone. Its
    body gates on `NS.IsStoodDown()` (`:169`, `:192`), and the suite fires it while the addon is
    disabled (`tests/test_disabled.lua:790`).
  - `NS.Skin.OnLooksChanged` (no unregister in `libs/LibKa0s/Skin.lua:711-717`) feeds five listeners,
    each gated or inert: `Bar` `schedule` (`modules/Bar.lua:420-423`), `Broker.Refresh`,
    `Tooltips.Refresh`, `QS.TintSync` and `Win.MarkDirty`.
- **Timers.** Every AceTimer is canceled in its module's `Suspend`, or falls to `CancelAllTimers`.
  Three `C_Timer.After` call sites remain: the Options drag throttle (`settings/OptionsSetup.lua:60`)
  and two fallbacks used only when there is no AceTimer (`core/SkinSetup.lua:415`,
  `modules/OutfitMenu.lua:126`). See OR-17.
- **Conformance suite.** `tests/test_disabled.lua` (955 lines) is listed at `tests/run.lua:134`. It
  carries 26 lines with a `-- red under:` comment, including those on steps 3, 6 and 10. Step 6 fires the one-way
  post-call and compare hooks while down.

## Tests, lint, complexity

| Check | Result |
|---|---|
| `ka0s-bounded lua tests/run.lua` | **1655 passed, 0 failed, 51 skipped**, 1706 total, exit 0 |
| `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` | **1652 passed, 0 failed, 54 skipped**, 1706 total, exit 0 |
| `ka0s-bounded luacheck .` | **0 warnings / 0 errors in 209 files**. `exclude_files` holds `libs/`, `tests/_kit/`, the three frozen stores and `_dev/` (`.luacheckrc:8`). There is no top-level `ignore` (`:10`). The test tree's globals are in `files["tests/"]` (`:36`). |
| `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | **pass**: 0 warnings, 51390 NLOC / 6441 functions, max CCN 15. The newest bundle, `20261106-010454`, measured `7f512f0`, **137 commits behind HEAD**. `blindFiles` 0, `crashedFiles` 0. |

Every bundle's `release` is `null`, and the README's 1.1.0 row reads *Unreleased*. No release has been
cut on the stale record, so it is not a finding (the checkpoint is release, not commit). The watch
list in `RESULTS.md` is empty, with nothing accepted.

## Line endings and packaging

- `.gitattributes` is 84 lines and **byte-identical** to line-endings-§5's client-bound body:
  - the pin `* text=auto eol=crlf` is at `:26`;
  - `*.sh` and `*.py text eol=lf` are at `:36-37`;
  - there are 20 `binary` lines.

  Over 6642 tracked files, **0** disagree with the pin (03 §D1). `test_eol` is wired (`tests/run.lua:231`).
- `.pkgmeta` passes all three checks with no output (03 §D2). `CLAUDE.md` and `DEPENDENCIES.md` are
  ignored (`.pkgmeta:13-14`), `.pytest_cache` carries its line (`:19`), and the `.claude` line is
  commented out with its reason (`:20`).

## Root doc set and `docs/`

- **README**:
  - The H1 is `# Ka0s Outfitter Reborn`, and the badge is a bare `![Standard](…)` (`README.md:6`).
  - There is no logo image, no library inventory, no numbered list and no font text.
  - `## Usage` names `/or skin` (`:31`).
  - `## Reporting a bug` sits between Troubleshooting and Issues (`:89-95`).
  - `## Credits` names all three icon sets with their licenses, and Game-icons with its authors and
    its modified-marks statement.
- **`CLAUDE.md`** carries the provenance line and the icons line (`:47-48`). The provenance line is not
  in `README.md`.
- **`docs/`**:
  - Tier 1 is complete.
  - Tier 2: all ten docs the Conditional table lists are present, both quirks files as `Retail · Forever`
    requires. **`forever-probes.md` is missing**, with its trigger fired (OR-15).
  - The Documentation map has four tables and covers **25 of 25** live `.md` files (24 registered
    rows plus the hub's own row, a MAY) with no dangling row (03 §E1).
  - There is no retired doc and no `docs/pending/`.
- **Both quirks blocks** are stamped **v2.127.0**. Each is identical to its v2.127.0 section file once
  CR is stripped (03 §E2).
- **The hub** is **366 lines**, under the ~400 ceiling. Frame layering has spilled to
  `docs/window-chrome.md` (the last audit's OR-14 is closed). The per-client feature table sits under
  `## Overview`, not under *Module Map* or in `module-map.md` (OR-16).
- **Live-doc citations.** There are 0 present-tense in-repo `path:line` citations in live docs (03 §E4).
- **Re-vendor store.** 20 tags vendored since the horizon, 20 recorded, 0 unrecorded (03 §E3).
- **`docs/superpowers/`.** The only new pair since 2026-11-29 is
  `specs/2026-11-29-audit-review-design.md` with `plans/2026-11-29-audit-review.md`. It conforms.

## Register and issue store

- `## Documented deviations` holds **14 rows** (`docs/ARCHITECTURE.md:333-346`). One row, D7, is
  conditional and not written.
  - Every row's re-check trigger was evaluated, and none has fired.
  - `DEV-TAINT-QS-CLICK`'s trigger is the unrun smoke step T-1 (`docs/smoke-tests.md:744-755`) or
    issue #4 being picked up. Neither has happened.
  - `DEV-TAINT-QS-CLICK` cites `skinning-§7`, a rule the standard has since overtaken with
    events-frames-taint-§10 (OR-18).
- Issue store, read with `gh issue list --state all --limit 200 --json …`:
  - **4 open issues.** #4 is `state:triaged`, `severity:critical` (the click-to-open taint, recorded by
    `DEV-TAINT-QS-CLICK`). #1, #2 and #3 are `state:untriaged`.
  - None is `state:will-not-do`, so no missing row is owed. No title carries a `[status]` prefix.

## Blizzard hooks and handler calls (events-frames-taint-§9, §10)

- There are 42 non-comment `hooksecurefunc`/`HookScript` lines in `core modules settings`. None was
  added since `f36e745`, so the last audit's resolution of every global target still stands.
- Calls to Blizzard handlers (§10):
  - `EquipmentFlyoutPopoutButton_OnClick` and `EquipmentFlyout_Hide` from the quick slots' `postClick`
    (`modules/QuickSlots.lua:228-249`) and from `showArrows` (`:536`). These are exactly the breach
    `DEV-TAINT-QS-CLICK` ratifies.
  - `StaticPopup_Show` for the addon's own named popups.
- **One Forever-only write on a Blizzard frame**, checked and not filed. The ammo arrow is
  `rawset(CharacterAmmoSlot, "popoutButton", pop)` (`modules/QuickSlots.lua:724-729`), with
  `pop.flyoutLocked` written on the addon's own button (`modules/QuickSlots_Ammo.lua:186-192`).
  - At `forever@e52e9b1`, Blizzard reads `button.popoutButton` only for the flyout's current button.
    `EquipmentFlyout_UpdateFlyout` skips `INVSLOT_AMMO` (`EquipmentFlyout.lua:648`), so no protected
    path reads the ammo slot's field.
  - `docs/taint.md` names this as the addon's one write on a Blizzard frame (03 §C5).

## Chat sent as the player (events-frames-taint-§11)

No `SendChatMessage`, `C_ChatInfo.SendChatMessage` or `macrotext` appears in the load list (03 §C4).
The section has no instance here.
