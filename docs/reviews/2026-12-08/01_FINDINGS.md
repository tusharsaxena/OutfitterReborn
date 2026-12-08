# Ka0s Outfitter Reborn — review findings (2026-12-08)

**Verdict: minor issues.** Nothing here is Critical or High. The gate is green on both clients. The
most important open defect is new with IC-OR: the Default outfit icon chooser offers a Glyphs tab, and
a glyph picked there is silently thrown away. The rest are stand-up repaint gaps, test-evidence nits
and citation drift.

**Scope:** the whole repository at `7d55205` (`feat/2026-12-08-collection-sweep`, clean tree), from the
`all` directive. That covers the TOC load list, `tests/`, `tools/` and the docs the findings cite.
`libs/` and `tests/_kit/` are vendored: vendor sync checked them, and a defect found in them is
reported as `[upstream]`. The frozen stores (`docs/audits/`, `docs/reviews/`, `docs/revendor/`,
`docs/automated-tests/<stamp>/`, `docs/perf-analysis/<stamp>/`) were read as evidence and not
reviewed. The code changed since the last review (`f36e745..7d55205`, 22 commits: AR-0..AR-8, RV124,
RV124A, IC-OR, SD124, RV1241, CS-00) got the closest reading.

**Profile:** `profile=wow kind=addon`, detected by `dev-copilot-profile`. Clients: `retail+forever`
(`roster_clients.py OutfitterReborn`).

**Standard:** v2.127.0, read from the sibling `../WowAddonStandards` checkout at `969d90b`. That
checkout was clean and its HEAD equals `git ls-remote origin refs/heads/master`, so all three of the
overlay's sibling checks passed. Every fix direction below was checked against it.

## Measurement run

Every Lua run used `~/.claude/dev-copilot/bin/ka0s-bounded` (`B` below) from the repo root. Output went
to a private `mktemp -d` scratch directory, and nothing was written into the repo (`git status --short`
is empty after the run).

**A measurement note.** The first battery wrote to fixed file names in a scratchpad that sibling review
agents running in parallel also used. Two of its outputs belonged to other repos: the `luacheck`
output was PartyFrameEnhanced's (94 files, `core/PartyFrameEnhanced.lua` among them), and the
complexity header read `PanelMaster 1.3.0`. Both were thrown away. The whole battery was re-run into
a private `mktemp -d` directory, and only that run is cited below. This was a harness collision. It
is not a defect in this repo, and it is the shared-path failure that `commands/wow-automated-tests.md`
warns about.

| Suite | Result | Command |
|---|---|---|
| luacheck | **pass**: 0 warnings / 0 errors in 209 files | `B luacheck .` |
| Headless suite, Retail profile | **pass**: 1655 passed, 0 failed, 51 skipped, 1706 total | `B lua5.1 tests/run.lua` |
| Headless suite, Forever profile | **pass**: 1652 passed, 0 failed, 54 skipped, 1706 total | `KA0S_KIT_CLIENT=forever B lua5.1 tests/run.lua` |
| `--list` inventory (both profiles) | **pass**: byte-identical to the committed `docs/test-cases.md` (Total 1705, Skipped 1) | `B lua5.1 tests/run.lua --list` (and with `KA0S_KIT_CLIENT=forever`) → `diff` |
| Seed tool cases | **pass**: 17 passed | `python3 -m pytest -q -p no:cacheprovider tools/seeds` |
| Offline perf (`tests/perf.lua`) | **ran**, both profiles, exit 0. Retail bytes/iter: equipPlan 237647.9, zoneFlips 118017.0 (on 118025.6), triggerFanout 108091.2, tooltips 138493.6, tooltipsAbsent 138493.6, gaGeneration 468126.7, dockIdle 192.3. The capture-off and capture-on arms of each pair are equal, or within 8.6 B. Forever's bytes are identical | `B lua5.1 tests/perf.lua` (and with `KA0S_KIT_CLIENT=forever`) |
| Complexity (sighted, kit rev 68) | **pass**: 0 warnings, max CCN 15, 6441 funcs, 51390 NLOC. No blind-file or crashed-file line | `B bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` |
| `make test` | **not applicable**: no root `Makefile` | — |
| Vendor sync | **pass**: `libs/LibKa0s/` and `tests/_kit/` match `git -C ../LibKa0s archive v1.124.1 LibKa0s testkit` (the tag `CLAUDE.md` names). The one difference is `media/sounds/callout`, which is absent here because `CLAUDE.md` carries no `LibKa0s sounds:` line | `diff -rq <archive>/LibKa0s libs/LibKa0s`; `diff -rq <archive>/testkit tests/_kit` |
| Cross-addon, 4 classes | **measured** over 21 roster addons (sibling `ADDONS.md` @ `969d90b`). Vendored tags: v1.124.1 ×19, v1.127.0 ×1 (TradeCraft), v1.128.0 ×1 (LootHistory), a re-vendor sweep in progress. **Class 1:** 40 roots (`or` and `outfitterreborn` are this addon's), 0 collisions, 0 raw `SLASH_*` in loaded source. **Class 2:** 2 distinct minor lines: the 19 v1.124.1 consumers, this addon among them, agree, and the 2 ahead agree with each other. That is the tag split, not a fault. **Class 3:** against AbsorbTracker, every `diff -rq` line for this addon is `media/icons/*`, the `LibKa0s icons: all` opt-in. No `.lua` differs. **Class 4:** Retail slot 120105 everywhere, Forever slot 16001 everywhere. This addon's `120105, 16001` is right for `retail+forever` | the overlay's four loops, run from `../` |

Committed artifacts that disagree with today's run:

- **`docs/automated-tests/RESULTS.md`**: its newest row is `20261106-010454` at `7f512f0`, which the
  runner reports as 137 commits behind HEAD. It records 5785 funcs / 46646 NLOC / 1537 cases,
  against today's 6441 / 51390 / 1706. It is stale, not non-compliant: it is regenerated at release.
- **`docs/performance.md`**: its newest `equipPlan` figure is 235856 (`docs/performance.md:108`).
  Today's run measures 237647.9. See F-009.
- `docs/test-cases.md` and the README badge `Tests-1705/1705` (`README.md:7`) agree with the fresh
  `--list`.

In-client checks are not in this block. They are in `03_SMOKE_TESTS.md`.

**Census scopes used:**
- **Default authored scope:** `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'` gives 209
  files, the same set luacheck walks. Over-cap check:
  `… | tr '\n' '\0' | xargs -0 wc -l | awk '$2!="total" && $1>1000'` printed nothing. The largest
  file is `tests/test_dock.lua` at 996 lines.
- **Runtime scope** (the 102 TOC-loaded files under `core/`, `modules/`, `settings/`, `defaults/`
  and `locales/`, from `git ls-files`). Each sweep below printed nothing:
  - raw `:RegisterEvent(` / `:RegisterUnitEvent(` outside `SafeRegister*`
  - a bare `print(`
  - `GetBuildInfo` / `WOW_PROJECT_*` outside `core/Compat.lua`
  - a literal `SetFrameStrata("…")` / `SetFrameLevel(<n>)`
  - a deprecated global (`GetSpellInfo`, `GetItemInfo`, `IsAddOnLoaded`, `UnitAura`,
    `GetContainerItemInfo`, …)
  - `NS.Print("<English literal>")`
- **LibKa0s majors this addon calls:** `grep -rhoE '"LibKa0s-[A-Za-z]+-1\.0"' core modules settings | sort -u`
  gives **18** majors: Bus, Compat, Core, DebugLog, Env, IconBrowser, Item, Launcher, Lifecycle,
  Media, Options, Perf, Pool, Schema, Skin, Slash, Tooltip and Widgets (see F-007).

---

## Medium

### F-001 `[ux]` The Default outfit icon chooser offers a Glyphs tab, and a glyph picked there is silently discarded

- **Where:** `settings/OutfitWindow.lua:107-108`
  (`fileIdOnly = true,` / `lease      = NS.IconBrowser.DefaultOpener(),`). The shared lease's spec
  sets only `hide = { markers = true },` (`modules/IconBrowserSetup.lua:155`), so the browser it
  builds is not FileDataID-only. The library reads `fileIdOnly` per browser at build time
  (`libs/LibKa0s/IconBrowser.lua:831`, `b.fileIdOnly = spec.fileIdOnly == true`), and the chooser's
  own `fileIdOnly` therefore only reaches its write guard
  (`libs/LibKa0s/OptionsIconChooser.lua:370`,
  `if fileIdOnly and not (ib and ib.ValidFileId and ib.ValidFileId(picked)) then return end`).
- **Problem:** the chooser opens the outfit menu's browser, which keeps the Glyphs tab. A glyph the
  player selects passes `Browser:Choose` (that browser is not FileDataID-only), the browser closes,
  and the chooser's `onChoose` returns without writing and without a word.
- **Impact:** the player picks an icon, the window closes as if it took the pick, and the setting
  does not change. There is no refusal line. A whole tab of the picker is a dead end.
  `tests/test_window_settings.lua:508-512` pins the "never written" outcome, but nothing tells the
  player.
- **Reachability:** any player on a default install who opens Settings → Outfit Window → List →
  Default outfit icon, switches to the Glyphs tab and chooses a glyph. Retail and Forever alike.
- **Grade:** Medium, not High. The flow works for every FileDataID tab (Recommended, Equipped and
  bags, Game icons), and no data is lost. The cost is a confusing no-op on one tab.
- **Fix direction:** two options, both compliant. One is a host-side refusal line from the chooser's
  `choose` path when the browser hands back a non-FileDataID. The cleaner one is an additive
  per-request `fileIdOnly` in `Browser:Open` (U-002), so the one shared browser can hide Glyphs for
  this opener. A second browser for the chooser is not proposed: IC-OR ruled it out ("one browser,
  never a second", `settings/OutfitWindow.lua` header), and the test at
  `tests/test_window_settings.lua:468-469` pins that ruling.

### F-002 `[correctness]` A Default outfit icon written while the addon is stood down never reaches the Retail sheet button's icon; the comment says it does

- **Where:** `modules/Dock.lua:741`
  (`-- Forever side tab's template Icon. Repainted stood down too, so the stand-up shows the right one.`)
  above `paintDefaultIcon` (`:742`), reached only from the bus receivers `onSettingsChanged` (`:760`)
  and `onWindowSettings`. `Dock.Resume` (`:859`) calls `placeButton()` → `applyLook`, which repaints
  only the Forever `sidetab` template icon (`:492`). It never repaints `button.icon` (the Retail
  sidebar tab) or `button.ccsIcon` (Chonky).
- **Problem:** the bus record unregisters every message receiver at the stand-down
  (`libs/LibKa0s/Bus.lua:263-274`, `rec.raw.message.all(t)`). So a `SETTINGS_CHANGED` for
  `outfits.defaultIcon` sent while stood down reaches no Dock receiver, and the stand-up replays the
  registration, not the missed message. The comment claims the opposite.
- **Impact:** after `/or enable`, the sheet button keeps showing the previous default icon until the
  next write of that row, a profile switch or `/reload`. The bar, the window rows and the broker
  redraw from current state at the stand-up and are correct, so the sheet button disagrees with the
  rest of the UI.
- **Reachability:** a player who turns the addon off, changes Default outfit icon (the settings panel
  and `/or set` both answer while disabled, per slash-commands-§7), then turns it back on, on Retail
  or with ChonkyCharacterSheet. It is cosmetic. Forever's `sidetab` look repaints at placing and is
  unaffected.
- **Coverage:** no case writes the row while stood down (`grep -n 'stood down' tests/test_window_settings.lua`
  hits only the browser-lease refusal at `:516-517`).

### U-001 `[upstream]` `[perf]` `[tests]` The kit's event recorder allocates a row per live registration on every fired event, so the offline perf ceilings track the bus-subscriber count, not the addon's cost

- **Where (vendored, LibKa0s `testkit/mock_record.lua`):** `tests/_kit/mock_record.lua:583`
  (`for _, reg in ipairs(M.__registrations()) do`) inside `M.__fire`.
- **Problem:** each fire builds the full registration list, so every bus registration costs about
  896 bytes per scenario step whether or not its message is ever sent. The addon's own figures
  record this (`docs/performance.md:96-113`).
- **Impact:** every legitimate new subscriber forces a ceiling re-pin, and has done twice already
  (2026-11-05 ×2). Today `equipPlan` sits 2352 B under its 240000 ceiling, about 2 registrations,
  and `triggerFanout` sits 1409 B under 109500, about 1 registration (`tests/perf.lua:73`, `:75`;
  today's run). IC-OR's two Broker receivers took 1792 B of that headroom. A real per-call
  allocation in the addon would have to beat this noise to show.
- **Reachability:** only the offline perf runner, which is outside the gate. Nothing ships. Capped
  at Medium.
- **Remedy:** fix upstream in LibKa0s `testkit/mock_record.lua` (walk the registrations without
  materializing a list, or cache it and invalidate on register/unregister), bump `Kit.VERSION`, then
  re-vendor `tests/_kit/` whole as its own commit. **Not a local edit.**

---

## Low

### F-003 `[ux]` Closing the outfit window cancels an icon browser the Settings chooser opened

- **Where:** `modules/Dock.lua:545` (`NS.IconBrowser.Close("opener")`) in `onWindowHide`. It reaches
  `IconBrowser.Close` → `lease:Cancel()` with no owner. Both openers pass `owner = addonName`, so an
  owner could not tell them apart anyway.
- **Problem:** the window-hide close is meant for the outfit menu's *Change icon...*, but it also
  closes a browser the Outfit Window settings page's chooser opened (`DefaultOpener`,
  `modules/IconBrowserSetup.lua:173-178`).
- **Reachability:** a player with the character sheet and the docked window open who opens the
  Default outfit icon chooser and then closes the sheet, presses Escape over it, or enters combat.
  The combat case is moot (Choose refuses in combat anyway).

### F-004 `[correctness]` A stand-down in the same frame as a strip re-lay strands `replacePending`, and the sheet button stops following strip moves for the session

- **Where:** `modules/Dock.lua:679-686` (`local replacePending = false` … `replacePending = true`)
  and `:847` (`events:CancelAllTimers()` in `Dock.Suspend`). The 0 s timer that clears the flag is
  canceled, and nothing resets it, so `onStripMoved` returns at its first guard from then on.
- **Reachability:** a strip `SetPoint` (Chonky toggling "Skin Character Tabs", CCS re-laying the
  tabs) and a stand-down (`/or disable`, a perf capture's second arm) in the same frame. Very narrow.
  During the walk itself `IsStoodDown()` is already true, so the walk cannot cause it.

### F-005 `[error-handling]` A bank move whose body raised still answers success and announces an edit

- **Where:** `modules/Bank.lua:74` (`NS.Equip.Batch(body, rec)`). Its `ok` is ignored, `run` returns
  `true`, and `NS.Outfits.Changed(id, "bank")` fires either way.
- **Impact:** the Batch already surfaces the raise (one chat line per tag, the debug console, the
  error handler), so the player is told. But `Commands.Bank` (`modules/Commands.lua:95-101`) and any
  menu caller treat the move as done, and `OUTFIT_EDITED` reaches API subscribers for a move that
  did not happen.
- **Reachability:** only after an internal raise during a bank move. No known trigger.

### F-006 `[tests]` The "a glyph is never written" case does not prove its Choose reached the write path

- **Where:** `tests/test_window_settings.lua:511-512` (`b:Choose()` unasserted, then
  `assertEqual(NS.GetSetting("outfits.defaultIcon"), 135349, "a glyph became the default")`).
- **Problem:** this is a negative assertion with no reach proof and no `-- red under:` comment
  (testing-§12). If `Choose` refused (no selection, combat, a closed browser), the case stays green.
  It also cannot tell which of the two guards held: the chooser's `fileIdOnly` and the row's
  `validate` (`settings/OutfitWindow.lua:82-83`) each block the write alone.
- **Reachability:** test inventory only. The shipped code is correct.

### F-007 `[tests]` The runner's library floor names 17 majors; the addon calls 18 (Tooltip is missing)

- **Where:** `tests/run.lua:16` (`-- stops naming a file of one of the seventeen majors this addon leases`)
  and the `EXPECTED` list (`:20-38`), which has no `Tooltip.lua`. Since RV124A (`f944e8a`)
  `core/CoreSetup.lua:58`, `:85`, `:163` and the ReplaceBodyTip path call LibKa0s-Tooltip-1.0's
  `PlaceOr`, `HideFor` and `Replace` (census above: 18 majors).
- **Mitigation already present:** `tests/test_tooltip_place.lua:27` calls
  `M.LibStub("LibKa0s-Tooltip-1.0")` without `silent`, so a dropped `Tooltip.lua` would still fail
  loudly there. The floor and its comment are stale, but the gap is covered.
- **Reachability:** test inventory and comment only.

### F-008 `[naming]` Line-number citations into the standard have rotted

- **Where:** `settings/Slash.lua:30` (`-- Declined SHOULD (standalone-windows :52): …`). At v2.127.0,
  `standalone-windows.md:52` is the *Which marks a window owes* bullet, and the window-verb SHOULD
  is `:84`, under *The Ka0s window edge*. The compat citations `.luacheckrc:46`
  (`(compat.md :7)`), `core/Compat.lua:2` (`(compat.md :7, :11)`) and `core/Compat.lua:31`
  (`(compat.md :11, …)`) still land on *The compat family* and *When to split* today, but they rot
  the same way.
- **Problem:** both sections are unnumbered (one of the eleven bare-filename sections). The house
  rule is to name the heading in words, never a line.
- **Reachability:** comments only.

### F-009 `[docs]` `docs/performance.md`'s newest `equipPlan` figure is stale, and its headroom is undocumented

- **Where:** `docs/performance.md:108` (`` `equipPlan` rose from 232272 to 235856 bytes a step ``).
  Today's run measures 237647.9. The +1791.9 B is IC-OR's two Broker receivers (`PROFILE_CHANGED`,
  `SETTINGS_CHANGED`) at the U-001 recorder cost (about 896 B each), consistent with the doc's own
  model.
- **Impact:** the doc still reads as describing the current scenario. The next re-pin will have to
  rediscover why the margin shrank.
- **Reachability:** documentation only.

### F-010 `[design]` The FileDataID test is written three times

- **Where:** `settings/OutfitWindow.lua:82-83` (`validFileId`), `modules/Outfits.lua:664` (inline in
  `NS.DefaultOutfitIcon`) and the library's `IB.ValidFileId` (which the chooser already uses).
- **Problem:** two of the three copies are host code. A future change to what counts as a FileDataID
  (the library's rule) would have to land in three places.
- **Reachability:** maintainability only.

---

## Upstream findings (do not land in this repo)

| ID | Library | File | Summary |
|---|---|---|---|
| U-001 | LibKa0s (test kit) | `testkit/mock_record.lua` (`M.__fire`) | A row per live registration on every fired event; the perf ceilings measure the subscriber count |
| U-002 | LibKa0s | `LibKa0s/IconBrowser.lua` (`Browser:Open`) | No per-request `fileIdOnly`: one shared browser cannot be FileDataID-only for one opener and full for another (F-001's root). An **additive** request field, never a host fork |

U-002 is a missing feature, not a defect, so it carries no severity of its own. It is the compliant
route for F-001.

## Known and ratified, so not re-raised

- `DEV-TAINT-QS-CLICK` (tracked in #4): the quick-slot click runs Blizzard's flyout handlers from a
  `HookScript` body. It is kept by owner ruling and recorded in `docs/ARCHITECTURE.md` →
  *Documented deviations*. The code comments (`modules/QuickSlots.lua:25-34`) now describe it
  accurately. It is still the largest taint surface this addon carries, and smoke T-1 remains its
  client check.
- The 2026-11-29 review's F-002..F-006 are fixed on `master` (AR-2..AR-5), and the suites pin them
  (`test_disabled`, `test_equip_bracket`, `test_slash`, `test_reset`).

## Adoption declines (collated here, no issue filed)

The owner has asked that an adoption decline be collated in the documentation rather than filed as
an issue. The ones this review saw are already collated in `docs/ARCHITECTURE.md` →
*Documented deviations*, the addon's single home for them:

- `standalone-windows`, the window-verb SHOULD: no window `toggle` verb, because `toggle` is the
  outfit verb (`settings/Slash.lua:30`; its citation is F-008).
- `standalone-windows` (*Which marks a window owes*): the outfit window's header marks.
- `launcher-§1`: the second LDB object, `OutfitterRebornOutfits`.
- The skin deviations `DEV-SKIN-SHEET-BUTTON`, `DEV-SKIN-FLYOUT-TINT` and `DEV-SKIN-AMMO-PICKER`.

If the owner declines any change this bundle proposes, record the decline in that register (or
wherever the owner collates declines), not as an issue.

## Coverage cross-check (testing-§12)

There is no Critical or High finding to check against the inventory. Of the Medium findings:

- **F-001:** the inventory covers the chooser (`test_window_settings`, "the drawn row opens the
  shared browser…"). The case pins the silent discard as correct, so this is a design gap, not a
  sleeping test.
- **F-002:** no case writes the row while stood down. This is a gap, not an asleep case.
