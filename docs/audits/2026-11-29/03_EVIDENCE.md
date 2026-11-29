# 03 — Evidence: Ka0s Outfitter Reborn 1.1.0

Every citation below was re-read at HEAD `f36e745` before it was written, and the cited text is
quoted beside it. Every count gives its command, its real output and its scope. Line numbers are
read with `tr -d '\r'`, because the tree is CRLF.

**Default census scope** (layout-§1): `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'` gives
**209** files. It includes `tests/` and `tools/`, and excludes the vendored `libs/` and `tests/_kit/`.
**Runtime scope** (the census rule's TOC-derived load list) gives **102** authored files:

```sh
loadlist() { find . -maxdepth 1 -name '*.toc' -exec cat {} + | tr -d '\r' | grep -v '^#' | grep -iE '\.lua[[:space:]]*$' \
  | sed 's|\\|/|g; s/[[:space:]]*$//' | grep -v '^libs/' | sort -u; }
loadlist | wc -l      # 102
```

## A. Runs

| Command (repo root) | Output (tail) | Covers |
|---|---|---|
| `~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` | `1635 passed, 0 failed, 50 skipped, 1685 total`, exit 0 | The whole declared suite list, Retail kit profile |
| `KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` | `1631 passed, 0 failed, 54 skipped, 1685 total`, exit 0 | The same list, Forever profile. Every skip names the other client (for example `SKIP sheet (Forever): … runs on the forever kit profile`) |
| `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | `Total: 0 warnings / 0 errors in 209 files`, exit 0 | `.luacheckrc:8` `exclude_files = { "libs/", "tests/_kit/", "docs/audits/", "docs/reviews/", "docs/revendor/", "_dev/" }`. `git ls-files 'docs/*.lua' '_dev/*' \| wc -l` gives `0`, so the narrowing hides no tracked Lua. 209 is the default census exactly |
| `~/.claude/dev-copilot/bin/ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | `complexity  pass — 0 warnings (fun rate 0.00), 50860 NLOC / 6359 funcs, avg NLOC 7.1, avg CCN 2.3 (max 15)`; `record: newest bundle 20261106-010454 measured 7f512f0, 115 commit(s) behind HEAD` | The kit's sighted shadow. Kit 62 is at or above 35 and 41, and `test_lizard_sighted` is declared (`tests/run.lua:226`) |

**Complexity drift against `docs/automated-tests/20261106-010454/manifest.json`.** That manifest has
`release: null` and complexity `{"warnings": 0, "maxCcn": 15, "nloc": 46646, "functions": 5785,
"bandFiles": 0, "overCapFiles": 0, "blindFiles": 0, "crashedFiles": 0}`. Since then the tree gained
4214 NLOC and 574 functions. No function crossed a threshold, and no file entered the 1000–1500 band:
`git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | xargs wc -l | sort -rn | head -3` gives
`996 tests/test_dock.lua`, `993 core/Compat.lua` and `983 tests/test_secrets.lua`. The watch list in
`docs/automated-tests/RESULTS.md:103-115` reads "None." under both tables. No release has been cut,
so the 115-commit-old record is not a finding.

## B. Vendored-library drift (library-stack-§7)

The provenance line is at `CLAUDE.md:47`: `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.114.0 (MIT).`
The next line, `:48`, is `LibKa0s icons: all (icon browser).` `grep -n 'Bundles \[LibKa0s\]' README.md`
finds nothing.

```sh
git -C ../LibKa0s rev-parse v1.114.0          # 3bdfcf15603ad9de2d0c2a3005b32416ec8e1970
git -C ../LibKa0s archive v1.114.0 LibKa0s testkit | tar -x -C <scratch>/lk
diff -r <scratch>/lk/LibKa0s libs/LibKa0s     # Only in <scratch>/lk/LibKa0s/media/sounds: callout
diff -r <scratch>/lk/LibKa0s libs/LibKa0s | grep -c '^Only in .*/media/icons'   # 0
diff -r <scratch>/lk/testkit tests/_kit | wc -l                                  # 0
```

`callout` is a voice pack. With no `LibKa0s sounds:` line the declaration is `none`, so its absence
is correct (library-stack-§7, *The sound subset*). Icons `all` means every icon ships, and 0
icon-only lines confirms it. The chooser `all` requires is the icon browser,
`modules/IconBrowserSetup.lua:7`: `--   NS.IconBrowser  the outfit menu's Change icon...: the library's browser, built once with \`IB:New\``.

## C. Code

### C1. Registration census (slash-commands-§7, runtime scope)

`loadlist | xargs grep -nE 'Register(Unit)?Event|RegisterMessage|RegisterBucketEvent'` gives 79 lines, 69 once comment lines are dropped (`grep -vE '^[^:]+:[0-9]+:\s*--'`).
Excluding the helper definitions in `core/CoreSetup.lua` and `core/Bus.lua` (11 lines), every site is
one of these:

- `NS.SafeRegisterEvent` / `NS.SafeRegisterUnitEvent` on a module target or a private unit frame, each
  undone in its module's `Suspend`. The undo census, `loadlist | xargs grep -nE
  'Unregister(All)?Events?|…|SetScript\("OnUpdate", *nil\)'`, gives 56 non-comment lines. Examples:
  `modules/States.lua:466-468` (auraFrame, spiritFrame and diningFrame `UnregisterAllEvents`),
  `modules/Triggers_Binder.lua:255` and `:327-329`, `modules/Dock.lua:834-835`,
  `modules/QuickSlots_Ammo.lua:390`.
- `RegisterMessage` on a bus target from `NS.NewBusTarget()` (`modules/Dialog_Progress.lua:91`,
  `modules/EquipmentManager.lua:530`, …), dropped by `NS.BusStandDown()` (`core/LifecycleSetup.lua:41`).
- `mod:RegisterMessage` / `mod:RegisterEvent` on the AceAddon module, dropped by `UnregisterAllMessages`
  and `UnregisterAllEvents` (`core/LifecycleSetup.lua:37-38`) or by the module's own `Suspend`
  (`modules/Bar.lua:561`).
- **The one exception (OR-10, OR-10a).** `modules/Broker.lua:278-287`:

  ```lua
  local function buildOverlay()
      local o = CreateFrame("Button", "OutfitterRebornBrokerClick", UIParent, "SecureActionButtonTemplate")
      …
      o:RegisterEvent("PLAYER_REGEN_DISABLED")
      o:SetScript("OnEvent", function(self) self:Hide() end)
      return o
  end
  ```

  It is built on hover while the addon is up. `modules/Broker.lua:303` reads `if locked() or
  NS.IsStoodDown() or type(micro) ~= "table" …then return end`, and `:307` reads
  `overlay = overlay or buildOverlay()`. Its stand-down, `modules/Broker.lua:344-347`:

  ```lua
  function Broker.Suspend()
      render(true)
      if overlay then NS.SecureQueue.Run("broker.overlay", function() overlay:Hide() end) end
  end
  ```

  `grep -n 'UnregisterEvent' modules/Broker.lua` finds nothing. The frame is a private `CreateFrame`
  outside AceAddon and outside the bus, so neither `core/LifecycleSetup.lua:37` nor `:41` reaches it.
- The OR-10c watcher is at `modules/Broker.lua:253-257` (`watcher = CreateFrame("Frame", nil, UIParent)`;
  `watcher:SetScript("OnUpdate", watchTick)`; `watcher:Show()`). The stop is `stopWatch`
  (`:221-224`), which `Broker.Suspend` does not call. `HOVER_GRACE = 0.3` is at `:218`.

The comparison for OR-10a is `core/CoreSetup.lua:239-241`:
`NS.SafeRegisterEvent = function(target, event, handler, rejected)` / `local ok = pcall(target.RegisterEvent, target, event, handler)` / `if not ok then reject(rejected, event) end`.
The library path is `:262-264`. `loadlist | xargs grep -nE ':RegisterEvent\('` (non-comment) gives exactly one line, `modules/Broker.lua:285`.

### C2. Timers

`loadlist | xargs grep -nE 'C_Timer\.(After|NewTimer|NewTicker)|ScheduleTimer|ScheduleRepeatingTimer|SetScript\("OnUpdate"'`
gives 34 non-comment lines. Every AceTimer is on a target its module's `Suspend` cancels, or on
`NS.addon`, which `core/LifecycleSetup.lua:39` cancels (`if addon.CancelAllTimers then addon:CancelAllTimers() end`).

- OR-03 is closed: `core/SkinSetup.lua:402-404` reads `if addon and addon.ScheduleTimer then` /
  `noticeWaiting = true` / `addon:ScheduleTimer(retry, NOTICE_RETRY)`.
- OR-03a is closed: `modules/OutfitMenu.lua:123-124` reads `if addon and addon.ScheduleTimer then` /
  `addon:ScheduleTimer(show, TITLE_DELAY)`.
- `settings/OptionsSetup.lua:60` (`scheduleTimer = function(fn, delay) C_Timer.After(delay, fn) end`)
  is the Options descriptor's scheduler, used by the settings panel. That panel is out of the
  stand-down's reach while open-evolutions records it as open, so it is not filed.

### C3. `tests/test_disabled.lua`, the ten steps (slash-commands-§7)

Listed at `tests/run.lua:126` (`"test_disabled",`).

| Step | Evidence |
|---|---|
| 1 baseline | `:142` `assertTrue(#regKeys(inst) > 0, "the baseline registration set is empty; nothing below can fail")`; `:143` timers; `:144-146` displays shown |
| 2 the seam | `:159` `assertTrue(NS.SetByPath("enabled", false))` |
| 3 empty by count and name | `:162` `assertEqual(#after, 0, "still registered: " .. table.concat(after, ", "))`. The keys are `target\|kind\|event\|unit` from the mock registry (`:39-49`). `-- red under:` at `:153` |
| 4 no timer | `:229-234`, including `assertEqual(M.OutfitterRebornDockDriver.__scripts.OnUpdate, nil, …)` |
| 5 frames hidden | `:281`, `:287-288` |
| 6 unconditional fires | Combat entry by name at `:298-299`. Reach per holder at `:313-314`: `local reached = M.__fireUnconditional(h.target, event, h.unit)` / `assertTrue(reached >= 1, …)`. Zero writes, prints and shows at `:318-320`. `-- red under:` at `:292` |
| 7 slash surface | Every `NS.COMMANDS` row through `NS.Slash:OnSlash` (`:349-370`). Bare `/or` at `:413-414`. `debug diagnostics` at `:427-433` (closes OR-06). The perf hold at `:375-394` |
| 8 launcher and bindings | `:489-499` (LeftButton opens; menu with only *Enabled*/*Open settings* live). The 14 binding buttons disabled at `:505-518`, and under the perf hold at `:521-532` |
| 9 re-enable | `:596` equals `R_on`. A setting changed while down at `:603-610` |
| 10 latch | `:617-623` `T.assertLatchHoldOrder{…}`. `-- red under:` at `:614`. Degraded arm at `:626-637` |

**The OR-10b gap.** `scene()` (`:100-127`) builds the bar, the docked window, the selection and the
picker. It never calls the Outfits object's `OnEnter`. `grep -n 'OnEnter' tests/test_disabled.lua`
gives one hit, `:553` `obj.OnEnter(M.UIParent)`, and that call is after `:543`
`assertTrue(NS.SetByPath("enabled", false))`, where `modules/Broker.lua:303` returns before
`buildOverlay`. `grep -rn 'BrokerClick' tests/*.lua` gives only `tests/test_broker.lua:400`.

### C4. The skin picker spec (OR-13)

`core/SkinSetup.lua:302-310`:

```lua
function NS.SkinPickerSpec()
    return {
        owner = addonName, get = NS.SkinChoice, set = NS.WriteSkinChoice,
        …
        page = "general", tab = "Appearance",
        onPreview = previewSkin, onClose = pickerClosed,
    }
end
```

`core/SkinSetup.lua:289-293` (`previewSkin`) reads `if not P or (P.IsActive and P.IsActive()) then return end` /
`if P.Start then P.Start() end`, and it has no exit. The spec is used three times: `:361`
`return O.SkinPicker(NS.SkinPickerSpec())`, `:390-391` `local spec = NS.SkinPickerSpec()` /
`O.SkinNotice(spec, noticeStore)`, and `:429` `… O.SkinVerb(NS.SkinPickerSpec()) …`.
`grep -rn 'onPreview\|preview *=' --include='*.lua' core modules settings` finds only `:308`.

The vendored library's own statement is at `libs/LibKa0s/OptionsSkinPicker.lua:799-800`:
`spec.onPreview alone keeps minor 10's one-shot eye, with no enter at show and` /
`no restore; spec.preview wins when both are given.`

`ADDONS.md:30`'s *Skin picker preview* column for this addon reads `test`.

### C5. Blizzard hooks (events-frames-taint-§9)

`grep -rnE 'hooksecurefunc|HookScript' --include='*.lua' core modules settings locales defaults | grep -vE '^[^:]+:[0-9]+:\s*--' | wc -l`
gives **42**. The global function targets, looked up in the session's clones:

| Hook site | Target | Source |
|---|---|---|
| `modules/QuickSlots.lua:733` | `EquipmentFlyout_UpdateItems` | `wow-ui-source@ab5cb85:Interface/AddOns/Blizzard_FrameXML/EquipmentFlyout.lua:238`; `@d9c22e3` (forever) `Camelot/EquipmentFlyout.lua:327` |
| `modules/QuickSlots.lua:734` | `EquipmentFlyoutPopoutButton_SetReversed` | `@ab5cb85:…/EquipmentFlyout.lua:633` |
| `modules/QuickSlots.lua:735` | `EquipmentFlyoutPopoutButton_HideAll` | `@ab5cb85:…/EquipmentFlyout.lua:598`; `@d9c22e3:…/Camelot/EquipmentFlyout.lua:767` |
| `modules/QuickSlots.lua:736` | `EquipmentFlyoutPopoutButton_RefreshVisualState` | `@d9c22e3:…/Camelot/EquipmentFlyout.lua:731` only. Guarded at `modules/QuickSlots.lua:695` (`if type(_G[name]) ~= "function" then return end`) |
| `core/Compat.lua:677` | `GameTooltip_ShowCompareItem` | `@ab5cb85:Interface/AddOns/Blizzard_GameTooltip/Mainline/GameTooltip.lua:483`, `pcall`ed |
| `core/Compat.lua:669` | `C_PetJournal.SummonPetByGUID` | called at `@ab5cb85:Interface/AddOns/Blizzard_Collections/Shared/Blizzard_PetCollection.lua:909`, behind `member(C_PetJournal, "SummonPetByGUID")` (`:668`) |
| `modules/Dock.lua:809-813` | `PaperDollFrame`, `CharacterFrame` `OnShow`/`OnHide` | `@ab5cb85:Interface/AddOns/Blizzard_UIPanels_Game/Mainline/PaperDollFrame.xml:457`, `…/CharacterFrame.xml:147` |

## D. Config

### D1. Line endings (line-endings)

```text
test -f .gitattributes                                  -> present
grep -n '^\* text=auto eol=\(crlf\|lf\)$' .gitattributes -> 26:* text=auto eol=crlf
grep -nE '^\*\.(sh|py) text eol=lf$' .gitattributes      -> 36:*.sh text eol=lf / 37:*.py text eol=lf
grep -c ' binary$' .gitattributes                       -> 20
tr -d '\r' < .gitattributes | diff - <line-endings.md:164-247, the client-bound body>  -> IDENTICAL
(e) the working-tree check, run verbatim from the agent spec (NUL-separated)  -> 0
```

Scope: (e) is the whole tracked set with no exclusions (`git ls-files -z`). The gate
`tests/_kit/test_eol.lua` is declared at `tests/run.lua:223`.

### D2. Packaging (OR-08)

The playbook's three loops, run from the root under `bash -s`:

```text
(a)  (no output)
(b)  UNACCOUNTED — .git
     UNACCOUNTED — .pytest_cache
(c)  FALSE CLAIM — .claude ignored, no such directory
```

`.git` is exempt by rule. `git status --short --ignored` lists `!! .pytest_cache/`, and the directory
carries its own `.gitignore` (dated 2026-11-15). `.pkgmeta` holds the line `  - .claude          # dev-only agent tooling (worktrees); never packaged`.

### D3. TOC and logo

`OutfitterReborn.toc:1` is `## Interface: 120105, 16001`. `:27` is `libs\LibKa0s\LibKa0s.xml`. The TGA
header, read with `python3 -I`, shows `type 2 w 128 h 128 bpp 32`. `grep -n 'Bindings' OutfitterReborn.toc .pkgmeta`
finds nothing.

## E. Docs

### E1. Documentation map (documentation-§3)

```sh
git ls-files 'docs/*.md' 'docs/**/*.md' \
  | grep -vE '^docs/(audits|reviews|revendor|seed-research|superpowers|investigations)/' \
  | grep -vE '^docs/automated-tests/[^/]+/' | grep -vE '^docs/perf-analysis/[^/]+/' | sed 's|^docs/||' | sort
# 24 files; the map's first-column names (docs/ARCHITECTURE.md:374-420), sorted, diff empty: MAP-EXACT
```

The frozen list is documentation-§3's, v2.122.0, `docs/seed-research/<date>-<flavor>/` included. The
hub's four tables are `### Required` (`:374`), `### Conditional` (`:386`),
`### Verification and record` (`:401`) and `### Addon-specific` (`:412`).

### E2. The quirks blocks (client-quirks-§1, forever-quirks-§1)

```sh
awk '/^<!-- BEGIN VENDORED/{f=1;next} /^<!-- END VENDORED/{f=0} f' docs/midnight-quirks.md   # :10 .. :251
git -C ../WowAddonStandards show v2.117.0:standards/standards/client-quirks.md | diff <block> -   # 0 lines
# docs/forever-quirks.md :12 .. :196 against v2.117.0:…/forever-quirks.md                      # 0 lines
# the fetched v2.122.0 client-quirks.md / forever-quirks.md against v2.117.0                     # 0 / 0 lines
```

The stamps are `<!-- BEGIN VENDORED: quirks catalog v2.117.0 (source: WowAddonStandards) -->` and
`<!-- BEGIN VENDORED: forever quirks catalog v2.117.0 (source: WowAddonStandards) -->`.

**OR-12.** `docs/ARCHITECTURE.md:393` reads `| [\`forever-quirks.md\`](forever-quirks.md) | Present | The addon ships on WoW Forever (Clients \`Retail · Forever\`): it carries the Forever catalog (forever-quirks-§1); its own section holds none yet |`.
Against that, `docs/forever-quirks.md:198` is `## OutfitterReborn-specific quirks`, followed by the
entries *The bank's containers* and *The ammo slot is a reference, and the paper doll's flyout lists
no ammo* (`:202-215`). The second is measured "on 1.60.1, 2026-11-28" (`:215`).

### E3. Re-vendor store (audit-review-history)

The playbook's loop gives `horizon 2026-11-03`. **vendored:** v1.85.0, v1.86.0, v1.87.0, v1.89.0,
v1.90.0, v1.91.0, v1.92.0, v1.93.0, v1.94.0, v1.105.0, v1.106.0, v1.107.0, v1.108.0, v1.109.0,
v1.110.0, v1.112.0, v1.113.0, v1.114.0 (18). **recorded:** the same 18. **unrecorded:** none (the
final `grep -vxF` printed nothing).

### E4. Citation forms (documentation-§6, events-frames-taint-§9; OR-11)

Scope: the 27 live docs, which are `README.md`, `CLAUDE.md`, `DEPENDENCIES.md` and every tracked
`docs/*.md` outside documentation-§3's frozen stores.

```sh
grep -noE '(^|[^@A-Za-z0-9])(core|modules|settings|defaults|locales|tests|tools)/[A-Za-z0-9_./-]+\.(lua|py|xml|toc):[0-9]+' <27 files>
# 2 hits, both docs/ARCHITECTURE.md:429
```

`docs/ARCHITECTURE.md:429` holds `… (\`W.HeaderButtons\` through \`NS.HeaderButtons\`, \`modules/Window.lua:239-244\`) and no lock mark …`
and `… (\`modules/Dock.lua:225-228\`, \`canDrag\`)`. Today `modules/Window.lua:239` is
`NS.ApplySkin(f)`, `:240-246` is the marks comment, and `:247` is `local hb = NS.HeaderButtons(f, {`.
So the cited range is the comment, not the call. `modules/Dock.lua:225` is `local function canDrag()`,
which still matches.

The unpinned Blizzard citation is at `docs/forever-quirks.md:210-211`:
`` (`Camelot/EquipmentFlyout.lua` `` / `` 304-307); Blizzard never opens it there (`EquipmentFlyout_UpdateFlyout` skips `INVSLOT_AMMO`, :648). ``.
At `wow-ui-source@d9c22e3:Interface/AddOns/Blizzard_FrameXML/Camelot/EquipmentFlyout.lua:304-307` the
code is `if ( numPageItems == 0 ) then` / `flyout:Hide();` / `return;`, and `:648` is
`if ( id ~= INVSLOT_AMMO ) then`. The content is correct. Only the pin is missing.
`grep -c 'wow-ui-source@' docs/taint.md` gives 8, which shows the pinned form the repo already uses.

Retired-notation sweep (documentation-§6's command, with this repo's frozen stores excluded): `| xargs
-0 grep -nE '§[0-9]+\.[0-9]'` gives **571** lines (634 matches). These are references to the addon's
own design, inventory and blueprint (`design §5.12`, `INV §3.11`, `BP §6.9`, …).
`grep -ciE '(standard|STANDARDS(\.md)?)[^§]{0,6}§[0-9]+\.[0-9]'` over the matches gives **0**. None
cites the standard in the retired form, so there is no finding.

Hand-count finder over the same 27 docs: 16 hits. Every one is dated ("as measured on 2026-11-06"),
names its members, describes history (`docs/testing.md:230`, "at `7ea3dc3`"), or is a design figure
the suite pins. One example of the last kind: the hub's "(77 in all)" (`docs/ARCHITECTURE.md:18`) is
asserted by `tests/test_triggers_parity.lua:295` `assertEqual(n.ported, 77)`. Re-derived today:
`NS.COMMANDS` has 36 rows and `NS.MSG` has 23 keys, both matching their dated cells. None is filed.

### E5. Hub shape (OR-14)

`wc -l docs/ARCHITECTURE.md` gives `458`. The headings (`grep -n '^## '`) are at 11 Overview,
82 Module Map, 98 Settings Schema, 120 Message Bus, 130 Slash Commands, 161 Public API, 196 Event
Subscriptions, **218 Frame layering**, 323 Taint Notes, 345 Known Limitations, 363 Documentation map
and 422 Documented deviations. Frame layering runs 218 to 322, which is 104 lines. Line 218 is
`## Frame layering`, and the section's own *Window chrome* block begins `**Window chrome**
(standalone-windows' *Window chrome geometry* …`.

## F. Closures of the 2026-11-04 findings

- OR-04: `modules/Bar.lua:501` `NS.SetByPath("bar.position", NS.EncodeBarPosition({ point = vert .. horiz, x = x, y = y }))`.
- OR-05: `modules/Api.lua:168-170` `NS.API = NS.API or {}` / `NS.API.v1 = API` / `rawset(_G, addonName, { API = NS.API })`.
  The hub section is at `docs/ARCHITECTURE.md:161` (`## Public API`).
- OR-02: `README.md:1` `# Ka0s Outfitter Reborn`. `:89` `## Reporting a bug`. `:15` "Set that key,
  or any of the others, in Options → Keybindings → Ka0s Outfitter Reborn or on the Keybindings tab
  of the General page". `ls docs/users-manual.md` reports no such file.
- OR-01: `grep -n 'P3\|until the engine lands\|lands in P4' docs/ARCHITECTURE.md core/LauncherSetup.lua settings/General.lua core/LifecycleSetup.lua`
  finds nothing. `docs/settings-panel.md:45` is the Minimap button row naming **Toggle outfit window**.
  `docs/ARCHITECTURE.md:391` reads "well past the trigger of eight or more".
- OR-07: `docs/ARCHITECTURE.md:427` "The main window is a protected frame: each outfit row carries a
  `SecureActionButtonTemplate` child".

## G. Register and issue store

`gh issue list --state all --limit 200 --json number,title,state,labels,url` gives 3 issues:

- #3 OPEN `enhancement, state:untriaged, severity:medium`: "Audit every trigger and automation on Retail and Forever, then reorganize the picker"
- #2 OPEN `enhancement, state:untriaged`: "Forever: /or show and the window key can't open a closed character sheet"
- #1 OPEN `enhancement, state:untriaged`: "Forever: ammo slot (0) in outfits (ruling D1)"

There is no `state:will-not-do`, no `[status]` title prefix and no `docs/pending/`.

The register is `docs/ARCHITECTURE.md:422-455`, 13 rows. Evidence files resolve:
`docs/superpowers/specs/2026-11-03-design.md`, `…/2026-11-05-smoke-round-2-design.md`,
`…/2026-11-09-forever-smoke-feedback-design.md`, `docs/superpowers/plans/2026-11-05-smoke-round-3.md`,
and `../Ka0sAddonsCommonTasks/docs/2026-11-19-ADOPTION_FEEDBACK/inputs/` (`OWNER_FEEDBACK.md`,
`HUD_HEADER_AUDIT.md`). The cited rules exist at v2.122.0: localization-§4 (`### 4. Match game data
on IDs, not localized strings`), skinning-§1/§7/§9, launcher-§1 (*"exactly one* LibDataBroker-1.1
object"), standalone-windows and versioning-git.

## H. Other compliance greps (authored code, vendored excluded)

| Check | Command (abridged) | Result |
|---|---|---|
| Bus literals | `grep -rnE '(Send\|Register)Message\("Ka0s_'` | 0 |
| Bus names | `grep -rnoE '"Ka0s_[A-Za-z]+_[A-Za-z0-9_]+"'` | 23, all in `core/Bus.lua`, none SCREAMING |
| Client reads | `grep -rnE 'WOW_PROJECT_\|GetBuildInfo'` (tests excluded) | 0 |
| ForeverDB (clients-§11) | the playbook's regex, `--exclude-dir=libs --exclude-dir=tests` | 0 |
| Strata/level literals | `SetFrameStrata("`, `SetFrameLevel\([0-9]`, sibling-relative | 0 / 0 / 0 |
| Close buttons | `grep -rn 'MakeCloseButton('` outside `libs/` and `tests/` | `core/CoreSetup.lua:289` wrapper; `core/WidgetsSetup.lua:433` a call to `NS.MakeCloseButton` |
| Sample people (#128) | `grep -rnE '"(Sample\|Mock)[a-z]+'` over core, modules, settings, defaults and locales | 0 |
| `DevTools_Dump` | | 0 |
| Settings window in combat | `SettingsPanel\|HideUIPanel\|ToggleGameMenu\|OpenToCategory` | 0 non-comment |
| Keybinding API (#98) | `Create\("Keybinding"\)\|SetBinding\(\|SaveBindings\|KeybindListener` | 3 hits, all the addon's own `Outfits.SetBinding` (`modules/Outfits.lua:550`), not the client API |
| Media pickers | `LSM30_`; `ls -d libs/AceGUI-3.0-SharedMediaWidgets` | 0; absent |
| Glyphs (localization-§7) | `grep -rnP '[^\x00-\x7F]'`, decimal escapes | Only `—`, `…` and `›`, all in the safe set |
| Stub `__` members | `__releaseChrome\|__PatchLSM30Border` | 0 |
| Diagnostics aliases | `grep -rniE '"(diag\|dump\|dx)"'` | Only `"Diag"` debug **tags** in `modules/Diagnostics.lua`, not verbs |
