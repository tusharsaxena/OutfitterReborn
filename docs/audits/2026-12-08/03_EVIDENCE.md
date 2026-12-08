# 03 — Evidence: Ka0s Outfitter Reborn, audited 2026-12-08 against v2.127.0

Every command below was run from the repo root, `/mnt/d/Profile/Users/Tushar/Documents/GIT/OutfitterReborn`,
at HEAD `7d55205`. The output shown is the real output, trimmed only where marked. Each `file:line`
was re-read before it was written here, and the cited text sits beside it. Scope rule, per AUDIT and
the census rule:

- **Default census** = `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'` (209 files; `tests/`
  is in it).
- **Runtime census** = the TOC-derived load list (102 files; `libs/` and `tests/` are out).
- **Line endings** = every tracked file (6642).
- **Docs register** = every tracked `.md` under `docs/`, minus the frozen stores documentation-§3
  names (`docs/audits/`, `docs/reviews/`, `docs/revendor/`, `docs/seed-research/`, `docs/superpowers/`,
  `docs/investigations/`, `docs/automated-tests/<run>/`, `docs/perf-analysis/<run>/`).

## A. Resolution

### A1. The standard

```
$ git -C ../WowAddonStandards status --porcelain          # (empty)
$ git -C ../WowAddonStandards rev-parse HEAD
969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f
$ git -C ../WowAddonStandards ls-remote origin refs/heads/master
969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f	refs/heads/master
$ head -1 ../WowAddonStandards/standards/STANDARDS.md
# Ka0s WoW Addon Standard (v2.127.0, 2026-12-07)
$ ls ../WowAddonStandards/standards/standards | wc -l
32
```

### A2. Kind and roster

```
$ dev-copilot-profile
profile=wow  kind=addon  name=OutfitterReborn  reason=toc:## Interface
$ grep -n 'Outfitter' ../WowAddonStandards/standards/ADDONS.md
30:| Ka0s Outfitter Reborn | `../../OutfitterReborn/` | https://github.com/tusharsaxena/OutfitterReborn | Retail · Forever | Enabled · Locked (the outfit bar) · Test mode · Show window (the outfit window) | test | none |
```

### A3. TOC and logo

- `OutfitterReborn.toc:1`: `## Interface: 120105, 16001`
- `OutfitterReborn.toc:6`: `## IconTexture: Interface\AddOns\OutfitterReborn\media\logos\outfitterreborn.logo.128.tga`
- `OutfitterReborn.toc:13`: `## X-Curse-Project-ID: 1698220`

```
$ od -An -tu1 -N18 media/logos/outfitterreborn.logo.128.tga
   0   0   2   0   0   0   0   0   0   0   0   0 128   0 128   0
  32   8
```

That reads as image type **2** (uncompressed), 128 × 128, **32** bpp.

## B. Vendoring

### B1. `diff -r` at the pinned tag

The pinned tag is `CLAUDE.md:47`, `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).`
The next line is `CLAUDE.md:48`, `LibKa0s icons: all (icon browser).` There is no `LibKa0s sounds:` line.

```
$ git -C ../LibKa0s archive v1.124.1 LibKa0s testkit | tar -x -C $S
$ diff -r $S/LibKa0s libs/LibKa0s
Only in $S/LibKa0s/media/sounds: callout
$ diff -r $S/testkit tests/_kit
(no output)
```

The single line is an undeclared voice pack. That is correct for sounds `none` (library-stack-§7,
*The sound subset*). There is no `differ` line and no `Only in libs/…` line. Every icon is present,
which is correct for `all`. `tests/_kit/framework.lua:20` reads `Kit.VERSION = 68`.

### B2. Provenance placement

```
$ grep -n 'Bundles \[LibKa0s\]' CLAUDE.md README.md
CLAUDE.md:47:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).
$ grep -n 'WoW_Addon_Standard' README.md
6:![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)
$ grep -nE '^[[:space:]]*[0-9]+[.)][[:space:]]' README.md ; grep -inE 'font|OFL' README.md
(no output)
```

## C. Runtime census (TOC load list)

### C1. Load list and registrations

```
loadlist() { find . -maxdepth 1 -name '*.toc' -exec cat {} + | tr -d '\r' | grep -v '^#' \
  | grep -iE '\.lua[[:space:]]*$' | sed 's|\\|/|g; s/[[:space:]]*$//' | grep -v '^libs/' | sort -u; }
$ loadlist | wc -l
102
$ loadlist | xargs grep -nE 'Register(Unit)?Event|RegisterMessage|RegisterBucketEvent' | grep -vE '^\S+:[0-9]+:\s*--' | grep -v Unregister | wc -l
69
$ git diff f36e745..HEAD -U0 -- $(loadlist) | grep -E '^\+.*(Register(Unit)?Event|RegisterMessage|SafeRegister|RegisterCallback|SetScript\("OnUpdate"|ScheduleTimer|ScheduleRepeating|NewTicker|NewTimer|C_Timer)' | grep -vE '^\+\s*--'
+        watcher:SetScript("OnUpdate", nil)
+    watcher:SetScript("OnUpdate", watchTick)
+    if overlay then NS.SafeRegisterEvent(overlay, "PLAYER_REGEN_DISABLED", nil, NS.rejectedEvents) end
+            bus:RegisterMessage(NS.MSG.SETTINGS_CHANGED, onSettings)
```

The four new lines are the OR-10 fix. The broker's `bus` target is dropped by `NS.BusStandDown()`.
The stand-down itself, from `core/LifecycleSetup.lua`:

- `:34`: `local function standDown()`
- `:37`: `if addon.UnregisterAllEvents then addon:UnregisterAllEvents() end`

### C2. Callbacks and one-shot timers (v2.127.0, slash-commands-§7)

```
$ loadlist | xargs grep -nE 'RegisterCallback|EventRegistry|AddTooltipPostCall|TooltipDataProcessor|RegisterSkin'
core/Database.lua:47:    if db.RegisterCallback then
core/Database.lua:48:        db.RegisterCallback(NS, "OnProfileChanged", function(event, d, key) NS.OnProfileChanged(event, d, key) end)
core/Database.lua:49:        db.RegisterCallback(NS, "OnProfileCopied", function(event, d, key) NS.OnProfileChanged(event, d, key) end)
core/Database.lua:50:        db.RegisterCallback(NS, "OnProfileReset", function(event, d) NS.OnProfileChanged(event, d) end)
modules/Tooltips.lua:206:    local proc = TooltipDataProcessor
modules/Tooltips.lua:208:    if proc and proc.AddTooltipPostCall and kinds and kinds.Item then
modules/Tooltips.lua:209:        proc.AddTooltipPostCall(kinds.Item, Tooltips.OnItem)
(+ the comment at modules/Tooltips.lua:4)
```

- **AceDB's three callbacks** are on §7's *What MUST survive* list ("AceDB's `OnProfileChanged` /
  `OnProfileCopied` / `OnProfileReset` callbacks … it cannot drop them"). Compliant.
- **The post-call has no remove**, so it falls under the one-way exception. It gates on the latch:
  - `modules/Tooltips.lua:169`: `if NS.IsStoodDown() or NS.GetSetting("tooltip.usedBy") == false then return false end`
  - `modules/Tooltips.lua:192`: `if NS.IsStoodDown() or tooltip ~= GameTooltip then return end`

  The suite fires it while disabled: `tests/test_disabled.lua:790`,
  `M.__world:tooltipPostCall(M.Enum.TooltipDataType.Item, tip, nil)`. Compliant.
- **`NS.Skin.OnLooksChanged`** sits on `libs/LibKa0s/Skin.lua:711`, `function lib:OnLooksChanged(owner, fn)`,
  and the major has no matching remove. Its listeners are gated or inert. For example,
  `modules/Bar.lua:421`: `if not st.active or st.timer or not mod then return end`. A skin change while
  disabled is the player's act on the panel. Compliant.

```
$ loadlist | xargs grep -nE 'C_Timer\.After|C_Timer\.NewTimer|C_Timer\.NewTicker'
core/SkinSetup.lua:406:        -- timer outlives /or disable). C_Timer.After only when NS.addon carries no AceTimer (never in
core/SkinSetup.lua:413:        elseif type(_G.C_Timer) == "table" and _G.C_Timer.After then
core/SkinSetup.lua:415:            _G.C_Timer.After(NOTICE_RETRY, retry)
modules/OutfitMenu.lua:115:-- CancelAllTimers takes it (slash-commands-§7); C_Timer.After only without AceTimer, where the
modules/OutfitMenu.lua:126:        C_Timer.After(TITLE_DELAY, show)
settings/OptionsSetup.lua:57:    -- C_Timer.After, NOT the addon's AceTimer: stand-down's CancelAllTimers would cancel a pending
settings/OptionsSetup.lua:60:    scheduleTimer = function(fn, delay) C_Timer.After(delay, fn) end,
```

That is three call sites (OR-17 and OR-17a). The primary branch at each fallback site is AceTimer:

- `core/SkinSetup.lua:412`: `addon:ScheduleTimer(retry, NOTICE_RETRY)`
- `modules/OutfitMenu.lua:124`: `addon:ScheduleTimer(show, TITLE_DELAY)`

The text of `settings/OptionsSetup.lua:57-59`:
"C_Timer.After, NOT the addon's AceTimer: stand-down's CancelAllTimers would cancel a pending
drag-throttle callback, leaving the widget's own `armed` flag stuck true until /reload. The panel stays
live while disabled; the library keeps its own flag and ignores the return."

The rule text, `slash-commands-§7` (*What MUST stand down*, timer bullet): "A callback that can fire
after a stand-down **MUST** be armed on a cancelable timer — `C_Timer.NewTimer`, or AceTimer, which
`CancelAllTimers` takes — and that timer **MUST** be canceled at stand-down."

### C3. The conformance suite

```
$ grep -n '"test_disabled"' tests/run.lua
134:    "test_disabled",
$ grep -c 'red under' tests/test_disabled.lua
26
$ wc -l tests/test_disabled.lua
955 tests/test_disabled.lua
```

- `tests/test_disabled.lua:200`: `-- red under: Broker.Suspend without the overlay's UnregisterEvent …`
- `tests/test_disabled.lua:210`: `assertTrue(armed, "the broker overlay's registration is not in R_on; step 3 cannot cover it")`
- `tests/test_disabled.lua:297`: `-- red under: arm the retry in NS.MaybeShowSkinNotice (core/SkinSetup.lua) with the bare …`

### C4. Chat sent as the player (events-frames-taint-§11)

```
$ loadlist | xargs grep -nE 'SendChatMessage|macrotext' | grep -v '^\s*--'
(no output)
```

### C5. Blizzard handler calls and the Forever ammo write (events-frames-taint-§9, §10)

```
$ grep -rnE 'hooksecurefunc|HookScript' --include='*.lua' core modules settings | grep -vE ':\s*--' | wc -l
42
$ git diff f36e745..HEAD -U0 -- core modules settings | grep -E '^\+.*(hooksecurefunc|HookScript)' | grep -v -- '^+[[:space:]]*--'
(no output; rc=1)
$ grep -rnoE '\b[A-Z][A-Za-z]+_(OnClick|Hide|Show|Update[A-Za-z]*|OnEnter|OnLeave|Toggle|SetReversed|Refresh[A-Za-z]*)\(' --include='*.lua' core modules settings | grep -v 'NS\.'
modules/Popups.lua:101,109,117,129,136 / settings/OptionsSetup.lua:89   StaticPopup_Show(   (the addon's own named popups)
modules/QuickSlots.lua:234:EquipmentFlyoutPopoutButton_OnClick(
modules/QuickSlots.lua:236:EquipmentFlyout_Hide(
modules/QuickSlots.lua:247:EquipmentFlyoutPopoutButton_OnClick(
modules/QuickSlots.lua:248:EquipmentFlyoutPopoutButton_OnClick(
modules/QuickSlots.lua:536:EquipmentFlyout_Hide(
```

- `modules/QuickSlots.lua:234`: `EquipmentFlyoutPopoutButton_OnClick(popout)`, inside `postClick`
  (`:228`). These five call sites are exactly what `DEV-TAINT-QS-CLICK` ratifies (`docs/ARCHITECTURE.md:345`).
- `modules/QuickSlots.lua:536`: `if popout.flyoutLocked and type(EquipmentFlyout_Hide) == "function" then EquipmentFlyout_Hide() end`
  (`showArrows`, named in the same row).
- `modules/QuickSlots.lua:728`: `rawset(ammo, "popoutButton", pop)`, the Forever ammo arrow on `CharacterAmmoSlot`.
- `modules/QuickSlots_Ammo.lua:191`: `pop.flyoutLocked = open`, written on the addon's own button.

Blizzard source, `Gethe/wow-ui-source` `forever` @ `e52e9b10ac9a` ("1.60.1 (71309)"), sparse-cloned:

```
$ grep -n 'popoutButton' Interface/AddOns/Blizzard_FrameXML/Camelot/EquipmentFlyout.lua
151:		if ( button and button.popoutButton and button.popoutButton.flyoutLocked ) then
177:	if ( self.button and self.button.popoutButton ) then
244:		local popoutButton = flyout.button.popoutButton;
423:	local relativeAnchor = itemButton.popoutButton or itemButton;
641:	if ( (flyoutSettings.alwaysHideOnClick) or (EquipmentFlyoutFrame.button.popoutButton and …
650:		local hasLock = button.popoutButton and button.popoutButton.flyoutLocked;
769:	if ( flyout.button and flyout.button.popoutButton and flyout.button.popoutButton.flyoutLocked ) then
```

- `wow-ui-source@e52e9b1:Interface/AddOns/Blizzard_FrameXML/Camelot/EquipmentFlyout.lua:648`:
  `if ( id ~= INVSLOT_AMMO ) then`

Every read is of the flyout's current `button` or of a button in the flyout grid. The ammo slot never
becomes that button, so the field the addon writes is never read on a protected path. This is not
filed.

## D. Line endings and packaging

### D1. `.gitattributes` (line-endings)

```
$ tr -d '\r' < .gitattributes | grep -n '^\* text=auto eol=\(crlf\|lf\)$'
26:* text=auto eol=crlf
$ tr -d '\r' < .gitattributes | grep -nE '^\*\.(sh|py) text eol=lf$'
36:*.sh text eol=lf
37:*.py text eol=lf
$ tr -d '\r' < .gitattributes | grep -c ' binary$'
20
$ sed -n 164,247p standards/standards/line-endings.md > canon   # the client-bound body, 84 lines
$ tr -d '\r' < .gitattributes | head -84 | diff - canon && echo BODY-IDENTICAL
BODY-IDENTICAL
$ tr -d '\r' < .gitattributes | tail -n +85 | wc -l
0
$ git ls-files | wc -l
6642
$ git ls-files -z | xargs -0 sh -c '<the playbook (e) loop, verbatim>' sh 2>/dev/null | tr -cd "\0" | wc -c
0
```

**0 tracked files disagree with the declared pin.** `test_eol` is wired: `tests/run.lua:231`,
`{ name = "test_eol", dir = "tests/_kit/" },`.

### D2. `.pkgmeta` (packaging)

```
$ <AUDIT step 4 packaging block (a), (b), (c), verbatim>
== (a)
== (b)
== (c)
```

All three print nothing. The relevant lines:

- `.pkgmeta:13`: `  - CLAUDE.md        # contributor brief`
- `.pkgmeta:14`: `  - DEPENDENCIES.md  # contributor toolchain`
- `.pkgmeta:19`: `  - .pytest_cache   # pytest's cache from the seed tool's cases (tools/seeds); untracked, never packaged`
- `.pkgmeta:20`: `  # - .claude         # agent tooling (worktrees): restore this line only while a .claude/ folder exists`

## E. Documentation

### E1. The Documentation map (documentation-§3)

```
$ git ls-files 'docs/*.md' | grep -vE '^docs/(audits|reviews|revendor|seed-research|superpowers|investigations)/|^docs/automated-tests/[0-9]|^docs/perf-analysis/[0-9]'
docs/ARCHITECTURE.md  docs/automated-tests/README.md  docs/automated-tests/RESULTS.md  docs/common-tasks.md
docs/compat-layer.md  docs/data-flow.md  docs/debug.md  docs/forever-quirks.md  docs/known-limitations.md
docs/message-bus.md  docs/midnight-quirks.md  docs/module-map.md  docs/perf-analysis/README.md
docs/performance.md  docs/profiles.md  docs/schema.md  docs/scope.md  docs/settings-panel.md
docs/slash-dispatch.md  docs/smoke-tests.md  docs/taint.md  docs/test-cases.md  docs/testing.md
docs/validate-seeds.md  docs/window-chrome.md                                    (25 files)
$ wc -l docs/ARCHITECTURE.md
366 docs/ARCHITECTURE.md
```

The map's four tables:

| Table | Line | Rows | Members |
|---|---|---|---|
| Required | `:280` | 7 | the hub (a MAY) plus Tier 1's six |
| Conditional | `:292` | 10 | `perf-analysis/README.md`, `slash-dispatch.md`, `midnight-quirks.md`, `forever-quirks.md`, `compat-layer.md`, `message-bus.md`, `profiles.md`, `known-limitations.md`, `taint.md`, `debug.md` |
| Verification and record | `:307` | 6 | the six |
| Addon-specific | `:318` | 2 | `window-chrome.md`, `validate-seeds.md` |

That is 25 rows for 25 files, each file once, with no dangling row. **There is no row for
`forever-probes.md` and no file** (OR-15).

### E2. The quirks blocks

```
$ sed -n '13,319p' docs/forever-quirks.md | tr -d '\r' | diff - standards/standards/forever-quirks.md && echo FQ-IDENTICAL
FQ-IDENTICAL
$ sed -n '11,329p' docs/midnight-quirks.md | tr -d '\r' | diff - standards/standards/client-quirks.md && echo MQ-IDENTICAL
MQ-IDENTICAL
```

- `docs/forever-quirks.md:12`: `<!-- BEGIN VENDORED: forever quirks catalog v2.127.0 (source: WowAddonStandards) -->`
- `docs/midnight-quirks.md:10`: `<!-- BEGIN VENDORED: quirks catalog v2.127.0 (source: WowAddonStandards) -->`

The blocks are closed at `docs/forever-quirks.md:320` and `docs/midnight-quirks.md:330`. Each own
section follows: `## OutfitterReborn-specific quirks`, at `:322` and `:332` respectively.

### E3. The re-vendor store (audit-review-history)

```
$ <AUDIT step 4 re-vendor block, verbatim; horizon = 2026-11-03>
vendored: 20 recorded: 20
== unrecorded:
(no output)
```

### E4. Present-tense in-repo citations in live docs (documentation-§6)

The scope is the 25 live docs of E1. Frozen stores and code comments are out.

```
$ xargs /usr/bin/grep -oE '\b(core|modules|settings|defaults|locales|tests|tools)/[A-Za-z_./]+\.(lua|py):[0-9]+' < docs.txt | wc -l
0
```

### E5. The open Forever probes (OR-15)

- `docs/known-limitations.md:124`: `- **Open probes** (P14 vanilla stat keys, P17 dungeon and battleground IDs, P18 raid IDs, P25 the`
- `docs/known-limitations.md:126`: `marked \`-- PROBE Pn\` at its site, and checked by a row in \`smoke-tests.md\` sections 14 to 18.`
- `docs/ARCHITECTURE.md:54`: `a value an open probe has still to confirm is marked \`-- PROBE Pn\` at its site and has a smoke row in`

The command is scoped to the code trees `core modules defaults settings`, with `tests/`, `libs/`,
`tools/` and `docs/` out:

```
$ grep -rn 'PROBE P' --include='*.lua' core modules defaults settings
modules/Dock.lua:318:local SIDE_TAB_ICON_SIZE = 32 -- PROBE P27: the strip's icon size is unread
modules/ItemStats.lua:58:    -- PROBE P14: the six keys below, on a Forever item that carries each bonus
modules/Sheet.lua:115:local MODE_TAB_W, MODE_TAB_H = 55, 55 -- PROBE P27: the height is a guess; …
modules/Sheet.lua:116:local MODE_TAB_GAP = 4                -- PROBE P27: used only when two shown tabs give no spacing
defaults/TriggerData.lua:118:    dungeonNormal = { 1 },          -- PROBE P17: a Forever dungeon answering 1
defaults/TriggerData.lua:119:    raid20        = { 148 },        -- PROBE P18: the Classic 20 Player row …
defaults/TriggerData.lua:120:    raid40        = { 9 },          -- PROBE P18: 40 Player (Molten Core)
defaults/Zones.lua:37:    -- On WoW Forever the three below are matched by their Classic ids (30, 529, 489). PROBE P17
```

That is eight sites in five files, naming P14, P17, P18 and P27. P25 (the flyouts) is named in
`known-limitations.md` and `smoke-tests.md` only.

The rule, `documentation-§3`, Tier 2 table: "`docs/forever-probes.md` | the roster's **Clients** value
includes **Forever** **and** the addon carries at least one **unanswered** WoW Forever probe … (v2.127.0)."

### E6. The per-client table's home (OR-16)

- `docs/ARCHITECTURE.md:43`: `### Per-client features`, a sub-heading of `## Overview` (`:11`)
- `docs/ARCHITECTURE.md:59`: `| Feature | Retail | WoW Forever | Picked in |`, the table header (the rows end at `:76`)
- `docs/ARCHITECTURE.md:82`: `## Module Map`. Its body links `module-map.md` and does not name the table.
- `grep -n -i 'per-client' docs/module-map.md` hits only `:63`, the `core/ClientSetup.lua` row of the
  file table.

The rule, `clients-§4`: "carry a **per-client feature table** in `docs/ARCHITECTURE.md`, in the section
that lists the addon's modules (*Module Map*), or, once that section spills … in `docs/module-map.md`,
where the table moves with the section's body and the hub's summary names it beside the one link
(v2.124.0)."

### E7. The register row with a changed rule (OR-18)

- `docs/ARCHITECTURE.md:345`: `| \`skinning-§7\` (*No taint*: "nothing written into a Blizzard frame's table"; applied addon-wide in Taint Not…`
  ending in `| 2026-11-29 | Smoke T-1 … confirms the block in the client, or #4 is picked up |`
- `events-frames-taint-§10` (v2.124.0): "**MUST NOT** call, from insecure addon code (a `HookScript` or
  `hooksecurefunc` body, …), a Blizzard handler or function that writes a Blizzard frame's fields … The
  measured case is a `PostClick` hook that called `EquipmentFlyoutPopoutButton_OnClick` and
  `EquipmentFlyout_Hide` … (Ka0s Outfitter Reborn review 2026-11-29, F-001,
  tusharsaxena/OutfitterReborn#4)."
- v2.124.0 changelog (`standards/CHANGELOG.md`): "Outfitter Reborn's `DEV-TAINT-QS-CLICK` row can cite
  §10 in place of skinning-§7."
- `modules/QuickSlots.lua:30`: `` -- `flyoutLocked`, `flyout.button`, `button.id` and `button.location` tainted ``,
  the header comment to re-cite with the row.
- Trigger state: `docs/smoke-tests.md:730`, "before the merge go-ahead. Unrun: the builder never marks a
  step passed."

```
$ gh issue list --state all --limit 200 --json number,title,state,labels,url
#4 OPEN  [bug, state:triaged, severity:critical]  Quick-slot click-to-open runs Blizzard's flyout handlers under addon taint (in-combat weapon swaps can be blocked)
#3 OPEN  [enhancement, state:untriaged, severity:medium]  Audit every trigger and automation on Retail and Forever, then reorganize the picker
#2 OPEN  [enhancement, state:untriaged]  Forever: /or show and the window key can't open a closed character sheet
#1 OPEN  [enhancement, state:untriaged]  Forever: ammo slot (0) in outfits (ruling D1)
```

### E8. `docs/superpowers/` since the last audit

```
$ git log --since='2026-11-29 00:00' --name-status --format='--%h %ad' --date=short -- docs/superpowers
A docs/superpowers/plans/2026-11-29-audit-review.md
A docs/superpowers/specs/2026-11-29-audit-review-design.md
(+ edits to that pair, and to specs/2026-11-03-design.md on 2026-12-01; no renames)
```

## F. Closures

- **OR-13.**
  - `core/SkinSetup.lua:294`: `mode     = "test",`
  - `core/SkinSetup.lua:316`: `preview = PICKER_PREVIEW, onClose = pickerClosed,`
  - `grep -rn 'onPreview' --include='*.lua' core modules settings` hits only `onPreviewChanged`, a bus
    handler, at `modules/Bar.lua:536` and `modules/Dock.lua:726`.
- **OR-10 family.**
  - `modules/Broker.lua:297`: `if overlay then NS.SafeRegisterEvent(overlay, "PLAYER_REGEN_DISABLED", nil, NS.rejectedEvents) end`
  - `modules/Broker.lua:226`: `watcher:SetScript("OnUpdate", nil)`, inside `stopWatch` (`:223`)
  - `tests/test_disabled.lua:650`: `-- red under: Broker.Resume without armOverlay() …`
- **OR-12.** `docs/ARCHITECTURE.md:299`: `| [\`forever-quirks.md\`](forever-quirks.md) | Present | The addon ships on WoW Forever (Clients \`Retail · Forever\`): it carries the Forever catalog (forever-quirks-§1) |`
- **OR-11.** See E4 (0 in-repo citations). The Forever citation is pinned in the own section of
  `docs/forever-quirks.md`: `` (`wow-ui-source@d9c22e3:Interface/AddOns/Blizzard_FrameXML/Camelot/EquipmentFlyout.lua:304-307`) ``.
  Its `:648` still reads `if ( id ~= INVSLOT_AMMO ) then` at `e52e9b1` (C5).
- **OR-14.** `docs/ARCHITECTURE.md:219`: `## Frame layering`. The hub is 366 lines (E1).
- **OR-08.** See D2.

## G. Suites, lint, complexity

```
$ ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua
  … PASS  toc paths: the check is falsifiable, a planted stale path fails and a live one passes
1655 passed, 0 failed, 51 skipped, 1706 total
exit 0
$ KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua
1652 passed, 0 failed, 54 skipped, 1706 total
exit 0
$ ~/.claude/dev-copilot/bin/ka0s-bounded luacheck .
Total: 0 warnings / 0 errors in 209 files
exit 0
$ ~/.claude/dev-copilot/bin/ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle
OutfitterReborn 1.1.0 — automated tests — 20261208-012530
  complexity  pass  — 0 warnings (fun rate 0.00), 51390 NLOC / 6441 funcs, avg NLOC 7.1, avg CCN 2.3 (max 15), avg tokens 63.7 (recorded, non-gating)
  verdict: green
  record:  newest bundle 20261106-010454 measured 7f512f0, 137 commit(s) behind HEAD — its figures describe a tree this one is no longer
exit 0
```

`.luacheckrc` lines:

- `:8`: `exclude_files = { "libs/", "tests/_kit/", "docs/audits/", "docs/reviews/", "docs/revendor/", "_dev/" }`
- `:10`: ``-- No top-level `ignore`: a blanket reaches every file, …``
- `:36`: `files["tests/"] = {`

Every `docs/automated-tests/*/manifest.json` reads `"release": null`, with `"blindFiles": 0` and
`"crashedFiles": 0`. The kit gates are declared in `tests/run.lua`:

- `:228` `test_skin_values`
- `:229` `test_skin_switch`
- `:231` `test_eol`
- `:232` `test_layout_cap`
- `:234` `test_lizard_sighted`
- `:236` `test_toc_paths`

The default census over the cap:

```
$ git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | wc -l
209
$ git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | xargs wc -l | sort -rn | sed -n 2,4p
    996 tests/test_dock.lua
    993 core/Compat.lua
    983 tests/test_secrets.lua
```

## H. Code-only greps that came back clean (`libs/` and `tests/_kit/` excluded)

Each of these printed nothing:

- `(Send|Register)Message\("Ka0s_`
- `WOW_PROJECT_|GetBuildInfo` (`tests/` excluded)
- the clients-§11 `ForeverDB` grep
- `SetFrameStrata("`
- `SetFrameLevel\([0-9]`
- `SettingsPanel|HideUIPanel|ToggleGameMenu|OpenToCategory` (`tests/` excluded)
- `LSM30_`
- `DevTools_Dump`, outside `libs/`. The one hit is a word in the kit's client-globals list,
  `tests/_kit/client_globals_live.lua:521`.
- `"(Sample|Mock)[a-z]+` (`tests/` excluded)
- `stockDefault|EllesmereUIDB`
- `ScrollUp-Up|ScrollDown-Up`
- `place *= *{`
- `onRightClick`
- `tooltipPlace`
- `__releaseChrome|__PatchLSM30Border`
- `diagnosticsEnablesLogging`

Two greps hit, and every hit is compliant:

- `Create\("Keybinding"\)|SetBinding\(|SaveBindings|KeybindListener` hits only the addon's own
  `NS.Outfits.SetBinding` (`modules/Outfits.lua:550`) and its callers, not the client API.
- `MakeCloseButton(` (`tests/` excluded) hits two lines: `core/CoreSetup.lua:294`,
  `return lib.MakeCloseButton(parent, onClick, addonName)`, and `core/WidgetsSetup.lua:433`.
