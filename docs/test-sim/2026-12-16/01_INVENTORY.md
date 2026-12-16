# Test and sim mode re-look, 2026-12-16: inventory

`/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.31.2), Phase 1, run on branch
`feat/2026-12-16-pre-release` at `a545657` (master's head after owner feedback round 9). Frozen once the
fix list is approved.

**Why now.** The owner asked, ahead of the next release: "update test/sim mode data (we'll be releasing
changes soon) for all addons that support it". The release carries everything on master since the tag
`2.0.0-release`. This re-look lists what that range adds that a player can see, and checks what test mode
shows of it. `docs/test-sim/2026-12-14/` already re-looked the 2026-12-13 issue batch, which is most of
the range. This bundle proposes only what is still missing.

## The release range, `2.0.0-release..HEAD`

| Item | Commits | Player-visible change | Re-looked |
|---|---|---|---|
| OR-1 (#1), OR-REV | `22095be`, `035dd2e` | WoW Forever outfits hold the ammo slot, opt-in per outfit | 2026-12-14 (F1) |
| OR-2 (#2) | `d05cb6f` | The window key opens a closed sheet on WoW Forever | 2026-12-14 (F2), TS-3 landed `b3366ea` |
| OR-3 (#3), OR-3b | `2209d43`, `7f327e3` | Every trigger audited per client, the picker regrouped, a removed trigger's chat line | 2026-12-14 (F3), TS-1 landed `c0f1a5a` |
| OR-4 (#4) | `37cf2d6` | Quick slots: no click-to-open, the arrow only | 2026-12-14 (live-only, Blizzard's flyout) |
| OR-D10 | `02bd9f7`, `4ad4af1` | Every spell rank matches on WoW Forever | 2026-12-14 (F4) |
| MIN-OR | `7a58b9d`, `5f28111` | The outfit bar folds to its band | 2026-12-14 (F5), TS-2 landed `d5fb697` |
| TS-1..TS-4 (2026-12-14) | `c0f1a5a`..`382b737` | Test Outfit 2 and 6 carry real triggers in the sample menu | itself |
| RV-OR, RV133-OR | `efe4a6b`, `30109c3` | Re-vendors v1.132.0, v1.133.0; the real-name guard over test mode | 2026-12-14 |
| **FF-1** | `0897580` | Re-vendor v1.134.0: the library's own windows (debug console, copy window, perf panel, icon browser, skin picker) fade | **new here** (G6) |
| **FF-2, FF-REV** | `5b17818`, `adc1dd9` | **The fade:** the General > Window tab (*Fade windows and displays*, *Fade-in duration*, *Fade-out duration*); the outfit window fades in and hides at once; the outfit bar fades in and out to its resting alpha; the five dialogs fade in and out | **new here** (G1-G5) |
| **R8B-RV1** | `b9889bb` | Re-vendor v1.135.0: a locked window hides its resize grip. This addon builds no grip, so nothing changes on screen | **new here** (n/a) |
| R9-SMOKE | `4137f44` | Smoke results only | n/a |

The v1.134.0 *fold's mode marker* (WidgetsHeader minor 6) was **not adopted** (FF-3 skipped,
`docs/revendor/2026-12-15-v1.134.0/03_DECISIONS.md` B2): the folded bar keeps its docked strip under the
band as its marker. It is checked against the standard in `02_COVERAGE.md`.

**The standard** is the sibling `../WowAddonStandards` checkout, clean and at `4d318fe`, equal to
`git ls-remote origin master`: **v2.134.0 (2026-12-16)**. Sections read by following its Sections list:
`preview-mode` whole (notably the v2.133.0 bullets *A display fades in and out* and *A minimized window keeps
a marker, and from LibKa0s v1.134.0 the marker is the fold's own*), and the neighbors `options-ui`,
`launcher`, `slash-commands`, `skinning`, `standalone-windows` (*Fading in and out*), `frame-layering`,
`compat`, `clients`, `client-quirks`, `forever-quirks`, `events-frames-taint`, `localization`,
`savedvariables`, `library-stack`, `testing`, `automated-tests`, `documentation` and `anti-patterns`
(#97, #118, #134) where the inventory reaches them.

**LibKa0s** is vendored at **v1.135.0** (the `CLAUDE.md` provenance line, line 47). The vendored Sim
major is minor 9 with SimPanel 13, SimPanelRender 8 and SimTimeline 3; its document at that tag is
`docs/api/Sim/version-9.3.13.8-docs.md`. This addon ships no simulator (H18), so only that document's
*Sample characters* applies, and no sample person is drawn.

Inputs read before the matrix:

- **Clients:** `retail+forever` (`scripts/roster_clients.py OutfitterReborn`). Every source has a Retail
  and a Forever column. The fade is the same on both clients.
- **Documented deviations** (`docs/ARCHITECTURE.md`): D2's test-mode clause (the window alone in the
  screen center with the sheet closed), AF-WVR-OR (no lock mark on the window), and *Not deviations*'
  "no simulator ships, a MAY (H18)". None ratifies anything about the fade or the folded marker.
- **Earlier answers.** `docs/test-sim/2026-12-14/` (TS-1 to TS-4 landed; TS-5 and CO-1 to CO-5 DEFERRED),
  `docs/test-sim/2026-12-09/` (its carry-overs, CO-1 to CO-5 here). The newest release answer is
  `docs/automated-tests/20261210-233427/ANALYSIS.md`, *Refreshed*, which predates the whole range.
- **The fade's own record:** `docs/window-chrome.md`, *The fade*; `tests/test_fade.lua` (16 cases);
  `docs/smoke-tests.md` section 44, FF-OR-1 to FF-OR-12 (FF-OR-12 is test mode's row).

## 1.1 What the addon draws (rows new since 2026-12-14)

The whole-addon surface list (S-BAR, S-WIN, S-MENU, S-OTIP, S-SLOTS, S-SHEETBTN, S-FLYOUT, S-ITIP,
S-BROKER, S-DLG, S-CHAT, S-DIAG, S-LAUNCH) is unchanged since `docs/test-sim/2026-12-09/01_INVENTORY.md`
apart from the 2026-12-14 focus rows (A1-A5, K1-K5, P1-P7, R1, B1-B8, in that bundle) and the rows below.
Every state category is kept for each.

### G. The fade (FF-2, FF-REV, FF-1)

| Row | Surface | States |
|---|---|---|
| G1 | General > Window tab (`settings/General.lua`, `H.FadeRows({ base = "general" })`; defaults `general = { fade = true, fadeIn = 0.2, fadeOut = 0.2 }`, `defaults/Profile.lua`) | Switch on, off (sliders grayed); each duration at 0 (instant) and its maximum; per profile; a profile switch read at the next fade |
| G2 | The outfit bar shows (`modules/Bar.lua` `Bar.Refresh` -> `NS.FadeShow(bar)`) | Fades in to `Bar.RestingAlpha` (Master opacity, times the combat opacity, full while hovered); hovered during the fade (ends at 1); hovered out during it (no legacy hover fade, ends at Master alpha) |
| G3 | The outfit bar hides (`hideFrames` -> `NS.FadeHide(bar)`) | Fades out then hides; a show during the fade-out reverses it; its **test strip, a child, stays until the bar is down** (`modules/Bar.lua:396-401`) |
| G4 | The outfit window (`modules/Dock.lua` `Dock.Refresh`, fader `secure = true`) | Fades in; hides **at once** (secure rows, call C4); `Dock.IsShown` the logical state; the combat suspend and the stand-down keep a plain Hide (`:772-775`, `:862-866`) |
| G5 | The dialogs (`modules/UIDialogs.lua` `D.Show`/`D.Hide`/`D.IsOpen`, used by all five) | Fade in and out; reopened during a fade-out reverses; CloseAll fades every one; a closing dialog refuses Done; Escape hides at once |
| G6 | The library's own windows (FF-1, delivered on the copy) | The debug console, copy window, perf panel fade both ways; the icon browser and skin picker fade in only; all read the addon's registered config (`NS.RegisterFade`) |

### G under test mode (the rows this re-look is about)

Test mode is the explicit mode that shows the bar and the window with sample outfits, so every test-mode
show and hide now goes through the fader (preview-mode, *A display fades in and out*: "whether a test or
sim mode … starts it").

| Row | Surface | States |
|---|---|---|
| GT1 | `/or test` on a hidden bar | The strip is shown (`Bar.Refresh:418`) before `NS.FadeShow(bar)` (`:420`), so the bar fades in with the samples and the amber strip together |
| GT2 | Test mode ended (`/or test`, the Master-controls row, the launcher entry, the skin picker's close, *Reset all*) on a bar whose live state is hidden (`bar.shown` false) | The bar fades out **still drawing the seven samples** (the rebuild runs on the 0 s timer, `onPreviewChanged:575-578`, and `hideFrames` re-renders nothing), so the strip must stay shown until the bar is down. It does: `hideFrames` hides the strip only once `bar:IsShown()` is false |
| GT3 | Test mode turned on again during GT2's fade-out | `NS.FadeShow` reverses the fade-out; the strip is shown again before it (`:418`); the samples never show without the strip |
| GT4 | `/or bar hide` (or the *Toggle outfit bar* key) in test mode: the session's dismissal (`st.testDismissed`) | The same `hideFrames` path as GT2: fades out with the strip |
| GT5 | Test mode ended on a bar whose live state is shown | No hide: the bar re-renders the live outfits and drops the strip at once (`:418`). No fade runs (the bar is already shown) |
| GT6 | Test mode started with the sheet closed: the window alone in the screen center | `Window.SetTestMode(true)` before `NS.FadeShow(win)` (`Dock.Refresh:570-573`): it fades in with its strip under the title band |
| GT7 | Test mode ended with the alone window shown | `NS.FadeHide(win)` on a `secure` fader: the window, its samples and its strip go **at once**, never lingering through a fade-out |
| GT8 | Test mode started or ended on the docked window (sheet open) | The window is already shown: no fade; the list swaps between samples and live outfits (unchanged since 2026-12-09) |
| GT9 | Test mode ended by combat start (`PLAYER_REGEN_DISABLED`, `modules/Preview.lua:40-42`) | The bar's hide fade runs in combat (an insecure frame: legal); the window does not refresh in lockdown, and the combat suspend hides it plainly (unchanged) |
| GT10 | The folded bar in test mode (B3/B4 of 2026-12-14) | Folded, the band with the strip under it, no buttons; the fade fades the band and strip as one unit |
| GT11 | The fade off, or 0 s, during test mode | GT1-GT4 happen at once; the same path as live (`test_fade` "with the fade off, or at 0 s") |
| GT12 | Dialogs in test mode | None opens: New outfit is disabled (`modules/Window.lua:306`) and the sample menu is browse-only. n/a |

### Event-driven features in the range

Nothing new: the fade runs on shows and hides the player starts (or test mode, combat or a visibility
rule starts). The event-driven features of the range are the 2026-12-14 list (ammo swap, the trigger
migration's line, the D10 ranks, the window key), all recorded there as live-only.

## 1.2 The inventory of test and sim data

Discovery by name (`git ls-files -- ':!libs' ':!Libs' ':!tests/_kit' ':!docs' | grep -iE
'(preview|test_?mode|test_?data|sample|placeholder|demo|mock|showcase|fixture|sim)'`) and by code
(`git grep -nE 'TestStrip|SetTestMode|…|showcase'`) finds the same set as on 2026-12-14. The range after
that bundle added no data set, no state word and no preview.

### A. Test mode

- **The switch and its one handler:** `NS.Preview.Start/Stop/Toggle` (`modules/Preview.lua:55-93`),
  reached from `/or test`, the Master-controls *Test mode* row (`settings/General.lua`), the launcher's
  entry (`core/LauncherSetup.lua`) and the skin picker's eye. Session-only (`NS.State.testMode`). Ends on
  its own switch, combat, *Reset all* and the stand-down; refused in combat. Re-locking does not end it.
- **The data set:** `defaults/PreviewOutfits.lua`, seven literal samples, deterministic; Test Outfit 2
  `trigger = { id = "QUEST_TURNIN" }`, Test Outfit 6 `trigger = { id = "FISHING", disabled = true }`
  (2026-12-14 TS-1). Unchanged by the fade: the fade reads no sample field.
- **The read paths:** the bar's `NS.Preview.Source`, the window's list model, the browse-only menu.
  **New since 2026-12-14:** every show and hide of the two surfaces test mode puts on screen goes through
  the fade seam (`core/WidgetsSetup.lua` `NS.FadeShow`/`NS.FadeHide`/`NS.FadeShown`), GT1-GT7.
- **State words:** none. `/or test` takes no argument.

### B. The unlock preview

Not the preview here (unlocking only lets the bar drag).

### C. The simulator

None (H18, `docs/scope.md:58`). `LibKa0s-Sim-1.0` is loaded only by three suites as a headless helper.

### D. One-shot previews and showcases

The skin picker's preview (`core/SkinSetup.lua`, `PICKER_PREVIEW`) enters test mode through the one
handler, so its bar and window fade as GT1/GT6. From v1.134.0 the picker itself fades in (library-owned,
G6). The showcase deck is captures.

### E. Sample people

None. Outfits named `L["Test Outfit N"]`; `tests/test_packaging.lua` pins "no named sample person is typed
outside tests/"; the real-name guard runs over test mode in `tests/test_preview.lua`.

### F. Suites (the range's new rows)

| Suite | Cases reaching G or GT | Under test mode? | Red if the data stopped reaching the renderer? |
|---|---|---|---|
| `tests/test_fade.lua` (16) | G1 (4 cases), G2/G3 (6 bar cases), G4 (2 window cases), G5 (4 dialog cases) | **No.** Every bar and window case is on live outfits (`liveBar`, `dockScene`) | n/a: live path only. **Nothing pins GT2's strip held through the fade-out, GT3's reversal, GT4, GT6 or GT7** |
| `tests/test_preview.lua` | Test mode's start, end, combat end, dismissal | Yes, in the kit's **instant** fade mode (`LIBKA0S_FADE_MODE = "instant"`, kit revision 76) | Each asserts end states; a fade's middle is never seen |
| `tests/test_bar_fold.lua:288` | The fold's hover fade count | No | n/a |

### G. Smoke rows

| Rows | Client | Results |
|---|---|---|
| FF-OR-1 to FF-OR-11 (section 44, live fade) | both | pass (owner-marked 2026-12-16) |
| **FF-OR-12** (section 44): `/or test` with the sheet closed, then end test mode: "the bar (with its amber strip) and the stand-alone window fade in; ending test mode fades the bar out with its strip, which never vanishes before the bar does" | both | pass (owner-marked 2026-12-16) |
| TSM-OR-6 to TSM-OR-9 (section 43) | per row | pass (owner-marked 2026-12-16) |

No row turns test mode back on during the bar's fade-out (GT3), dismisses the bar in test mode with the
fade on (GT4), or checks that the alone window goes at once when test mode ends (GT7; FF-OR-12 names
only the bar on the way out).

### H. Docs

`README.md` (test mode's usage line; the fade's usage line), `docs/scope.md:34-39`, `:58-62`,
`docs/window-chrome.md` *The fade* (its table: the bar's "its test strip goes with it"),
`docs/settings-panel.md` (the Window tab), `docs/testing.md:63`, `:203`, `:210`. None is stale for the
range. `docs/testing.md:203`'s `test_fade` row names no test-mode case (none exists).

## 1.4 The client split

- **The fade (G, GT)** is the same on Retail and WoW Forever: the same seam, the same frames, the same
  defaults. Every row has a coverage cell on both clients.
- **GT6/GT7** reach the alone window on both clients (the sheet closed); on Forever the window key's
  secure click (2026-12-14 TS-3) docks it, unchanged by the fade (the window is already shown).
- **Currency.** The range adds no id: the fade names no game content. The sample icons and trigger ids are
  as 2026-12-14 checked them (`docs/validate-seeds.md`, the OR-3 audit).

## 1.5 Secret values and combat

- No value a fade reads is secret: alphas and durations are the addon's own numbers.
- **GT9.** Test mode ends at `PLAYER_REGEN_DISABLED`; the bar's hide fade then runs in combat on an
  insecure frame (legal, frame-layering-§4), and the window, a secure fader, is not refreshed in lockdown
  (`Dock.Refresh` returns) and is hidden by the combat suspend's plain Hide. Covered by
  `tests/test_preview.lua`'s combat-end cases in the instant mode (`K`), and by the fader refusing a secure
  frame in lockdown (library). No plain-number gap: nothing secret is involved.
- No test-mode state of the range is combat-only.

## 1.7 The baseline

Run once at `a545657`, output in the session scratchpad:

| Gate | Result |
|---|---|
| `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | 0 warnings / 0 errors in 213 files |
| `ka0s-bounded lua tests/run.lua` (Retail profile) | 1718 passed, 0 failed, 78 skipped, 1796 total |
| `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` | 1740 passed, 0 failed, 56 skipped, 1796 total |
| `python3 -m pytest -q tools/seeds` | 17 passed |

The baseline is green on both profiles, so Phase 2 can show what it changes.
