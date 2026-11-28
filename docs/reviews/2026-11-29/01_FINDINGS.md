# Ka0s Outfitter Reborn — review findings (2026-11-29)

**Verdict: blocking issues.** One taint path is still open: the quick-slot click opens Blizzard's
equipment flyout from addon code. That reopens the FLY-TAINT-01 symptom, `ADDON_ACTION_BLOCKED` on
`PickupInventoryItem`, through a second route. The other findings are disabled-state gaps and nits.

**Scope:** the whole addon at `f36e745` (`master`, clean tree), the WoW default for an empty
directive. That is the TOC load list, `tests/`, `tools/` and the docs the findings cite.
`docs/audits/2026-11-29/` (a standards audit running in parallel) is out of scope. `libs/` and
`tests/_kit/` are vendored and were checked by vendor-sync only.

**Profile:** `profile=wow kind=addon`, which matches the caller's `Detected repo profile:` line.
Clients: `retail+forever` (`roster_clients.py OutfitterReborn`).

**Standard:** v2.122.0, fetched over the network from raw `master` on 2026-11-29. The sibling
`../WowAddonStandards` checkout reads v2.122.2, but its HEAD `b83f039` is not origin/master
`1647801`, so it was not used. Every fix direction below was checked against the fetched copy.

## Measurement run

All runs used `~/.claude/dev-copilot/bin/ka0s-bounded` from the repo root (`B` below). Output
went to the session scratchpad, and nothing was written into the repo.

| Suite | Result | Command |
|---|---|---|
| luacheck | **pass**: 0 warnings / 0 errors in 209 files | `B luacheck .` |
| Headless suite, Retail profile | **pass**: 1635 passed, 0 failed, 50 skipped, 1685 total | `B lua5.1 tests/run.lua` |
| Headless suite, Forever profile | **pass**: 1631 passed, 0 failed, 54 skipped, 1685 total | `KA0S_KIT_CLIENT=forever B lua5.1 tests/run.lua` |
| `--list` inventory (both profiles) | **pass**: Total 1684, Skipped 1. Byte-identical to committed `docs/test-cases.md` after CR normalization | `B lua5.1 tests/run.lua --list` (and with `KA0S_KIT_CLIENT=forever`) |
| Seed tool cases | **pass**: 17 passed | `python3 -m pytest -q tools/seeds` |
| Offline perf (`tests/perf.lua`) | **ran**, both profiles, exit 0. Retail bytes/iter: equipPlan 235855.9, zoneFlips 118022.7, triggerFanout 107677.4, tooltips 138493.6 (tooltipsAbsent 138493.6), gaGeneration 468126.7, dockIdle 192.3. Capture-off and capture-on allocate the same within 34 B on every pair | `B lua5.1 tests/perf.lua` (and with `KA0S_KIT_CLIENT=forever`) |
| Complexity (sighted, kit rev 62) | **pass**: 0 warnings, max CCN 15, 6359 funcs, 50860 NLOC. No blind-file or crashed-file line | `B bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` |
| `make test` | **not applicable**: no root `Makefile` | — |
| Vendor sync | **pass**: `libs/LibKa0s/` and `tests/_kit/` match a `git archive` of LibKa0s `v1.114.0` (the `CLAUDE.md` tag) after CR normalization. The one difference is the documented prune of `media/sounds/callout/` (`docs/revendor/2026-11-25-v1.114.0/01_DELTA.md:22`) | `git -C ../LibKa0s archive v1.114.0 LibKa0s testkit` → `diff -rq` |
| Cross-addon, 4 classes | **measured**. 19 roster addons (from sibling `ADDONS.md` @ `b83f039`). Vendored tags are split mid re-vendor sweep: v1.113.0 ×14, v1.114.0 ×2 (BankLedger, OutfitterReborn), v1.119.0 ×1, v1.120.0 ×2. **Class 1:** 36 roots (`or`, `outfitterreborn` here), 0 collisions, 0 raw `SLASH_*` in loaded source. **Class 2:** 4 distinct minor lines, which is the tag split. Each Ka0s major differs in minor across tags; no file of this addon has the same minor as a sibling copy with different bytes (top-level `libs/LibKa0s/*.lua`, against AbsorbTracker, CharacterLedger and LootHistory). **Class 3:** the `diff -rq` lines against AbsorbTracker are the tag split plus per-addon icon prunes. **Class 4:** one Retail value (120105) and one Forever value (16001); this addon's `120105, 16001` is correct for `retail+forever` | the overlay's four loops, run from `../` |

Committed artifacts that disagree with today's run:

- **`docs/automated-tests/RESULTS.md`** has its newest bundle at `20261106-010454`, measured at
  `7f512f0`. The runner reports it is 115 commits behind HEAD. It records 5785 funcs / 46646 NLOC /
  1537 cases, against today's 6359 / 50860 / 1685. This is stale, not non-compliant: it gets
  regenerated at release.
- `docs/test-cases.md` and the README `Tests-1684/1684` badge agree with the fresh `--list`.

In-client checks are not in this block. They are in `03_SMOKE_TESTS.md`.

**Census scopes used:**
- Default authored scope: `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'` gives 209 files.
  The largest is `tests/test_dock.lua` at 996 lines, so no file is in `layout-§1`'s 1000–1500 band
  or over the cap. Command: `… | tr '\n' '\0' | xargs -0 wc -l | awk '$2!="total" && $1>1000'`,
  which printed nothing.
- Runtime scope (the TOC load list): used for class 1 and for the raw `RegisterEvent` census in
  F-003. `git ls-files 'modules/*.lua' 'core/*.lua' 'settings/*.lua' | xargs grep -n 'RegisterEvent('`,
  excluding `SafeRegister*` and `Unregister*`, finds 1 hit: `modules/Broker.lua:285`.

---

## Critical

### F-001 `[taint]` The quick-slot click runs Blizzard's flyout open and close from addon code, so the flyout's lock, button and item locations are written tainted

- **Where:** `modules/QuickSlots.lua:214-235` (`postClick`, installed with `HookScript("PostClick", postClick)` at `:723` and `:729`):
  - `:220`: `EquipmentFlyoutPopoutButton_OnClick(popout)` (close)
  - `:222`: `EquipmentFlyout_Hide()` (close)
  - `:233`: `if popout.flyoutLocked then EquipmentFlyoutPopoutButton_OnClick(popout) end`
  - `:234`: `EquipmentFlyoutPopoutButton_OnClick(popout)` (forced open)
  - Second route: `showArrows`, `:520`: `if popout.flyoutLocked and type(EquipmentFlyout_Hide) == "function" then EquipmentFlyout_Hide() end`
- **Problem:** a `HookScript` body runs with this addon's taint, and so does every Blizzard function
  it calls. At wow-ui-source@ab5cb85 (`live`), `Interface/AddOns/Blizzard_FrameXML/EquipmentFlyout.lua`:
  - `EquipmentFlyoutPopoutButton_OnClick` writes `self.flyoutLocked = true` (`:627`) and calls
    `EquipmentFlyout_Show` (`:628`).
  - `EquipmentFlyout_Show` writes `flyout.button = itemButton` (`:167`).
  - `EquipmentFlyout_UpdateItems` writes `button.id = id` (`:282`) and `button.location = location` (`:286`).
  - `EquipmentFlyout_OnHide` writes `popoutButton.flyoutLocked = false` and `self.button = nil` (`:101-104`).

  All of these writes happen under addon taint. The fields stay tainted afterwards, because
  Blizzard's own readers re-taint themselves when they read them: `EquipmentFlyout_OnUpdate` reads
  `button.popoutButton.flyoutLocked` every frame and calls `EquipmentFlyout_UpdateFlyout` (`:80-81`),
  and `EquipmentFlyout_OnEvent` reads `self.button` (`:109-117`). In combat, a click on a flyout item
  reads the tainted `self.location` / `self.id` in `PaperDollFrameItemFlyoutButton_OnClick`
  (`Blizzard_UIPanels_Game/Mainline/PaperDollFrame.lua:2043-2048`, where weapons pass
  `INVSLOTS_EQUIPABLE_IN_COMBAT`). That goes to `EquipmentManager_RunAction` and then
  `PickupInventoryItem`.
- **Impact:** this is the same `ADDON_ACTION_BLOCKED` on `PickupInventoryItem`, blamed on this addon,
  that FLY-TAINT-01 (`e573166`) fixed for the list-sorting route. The open and close route was left
  in place. The file's header and `docs/taint.md` claim that Blizzard keeps its own state and that
  this file writes none of it (`modules/QuickSlots.lua:211-212`: "so Blizzard keeps its own state and
  this file writes none of it"). That claim is wrong for this path.
- **Reachability:** any player on the default profile (`defaults/Profile.lua:13`:
  `quickSlots = { enabled = true },`), on Retail or Forever. Clicking a character-sheet slot that is
  empty, or clicking one with an item on the cursor, opens the flyout this way (the documented
  quick-slot feature). `postClick` has no `InCombatLockdown()` read, so an open in combat is tainted at
  once. An open out of combat leaves `flyoutLocked` tainted on that slot's arrow for the rest of the
  session, so a later in-combat weapon swap from that slot's flyout is blocked.
- **Evidence and coverage:** static. Both are cited above: Blizzard's write sites and this file's
  call sites. The kit models no taint. `tests/test_quickslots.lua:112-121` replaces
  `EquipmentFlyoutPopoutButton_OnClick` with a recorder, and the cases at `:428-494` pin the forced
  open as correct behavior. So the suite cannot see this class: that is a modeling gap, not a sleeping
  assertion. In-client confirmation is smoke T-1 in `03_SMOKE_TESTS.md`.
- **Fix direction (compliant):** call no Blizzard flyout function from addon code. Remove the forced
  open and close from `postClick`. The drawer already shows every slot's own arrow by default
  (`window.drawer = true`), and a player click on that arrow runs Blizzard's handler untainted. Stop
  `showArrows` from closing a locked flyout itself (see `02` C-1). This removes a documented feature
  (INV §3.11's click-to-open), so it needs an **owner ruling**. Do not polish the call into a
  deferred one: `events-frames-taint-§2`'s queue is for secure attribute writes, and there is no
  untainted way to call Blizzard's handler from insecure code.

---

## Medium

### F-002 `[disabled-state]` A stand-down taken in combat lockdown leaves the outward drawer and the Forever ammo arrow live for the whole stood-down session; the ammo picker then opens and registers events while disabled

- **Where:**
  - `modules/QuickSlots.lua:741-744`: `function QS.Suspend()` / `QS.Ammo.Close()` / `QS.DrawerSync()`.
    `DrawerSync` returns in lockdown (`:661`: `if not installed or locked() then return end`).
  - The re-sync that the comments promise never comes. `Dock.Suspend` drops the regen events
    (`modules/Dock.lua:834`), and the doll hooks that would re-sync return first while stood down
    (`modules/Dock.lua:699` and `:710`: `if NS.IsStoodDown() then return end`).
  - The addon's own ammo arrow calls the picker with no gate: `modules/QuickSlots.lua:709`:
    `pop:SetScript("OnClick", function() QS.Ammo.Toggle() end)`. `Ammo.Open` checks only the client
    and the slot (`modules/QuickSlots_Ammo.lua:376`: `if not ON or not slot then return end`), then
    registers three events (`:381`).
- **Problem:** `slash-commands-§7` requires the stand-down to happen in the same turn as the write, or
  to be queued past lockdown. Here the drawer step is skipped in lockdown and never retried.
  `modules/QuickSlots.lua:69` ("PLAYER_REGEN_ENABLED syncs it") and `docs/taint.md:177` ("the regen
  re-syncs") both describe a re-sync that does not run while stood down.
- **Impact:**
  - Retail: every slot's arrow stays shown and the left column stays mirrored outward while the addon
    is "off".
  - Forever: the addon's own arrow stays clickable. A click opens the picker, which registers
    `BAG_UPDATE_DELAYED`, `PLAYER_EQUIPMENT_CHANGED` and `PLAYER_REGEN_DISABLED`, and can equip ammo,
    all while disabled.
  - This lasts until re-enable or `/reload`.
- **Reachability:** any player who takes the `disabled` hold (`/or disable`, the launcher, a profile
  switch) or the `perf` hold while in combat lockdown, with the paper doll on screen and
  `window.drawer` on (the default). Rare, but every piece of it is an ordinary, documented action.
- **Coverage:** `tests/test_disabled.lua:775-794` ("the outward drawer goes back to Blizzard's at
  stand-down") only stands down out of combat. The combat branch has no case.

### F-003 `[disabled-state]` The broker's secure click holds a raw `PLAYER_REGEN_DISABLED` registration that no stand-down drops

- **Where:** `modules/Broker.lua:285`: `o:RegisterEvent("PLAYER_REGEN_DISABLED")`, inside
  `buildOverlay`. `Broker.Suspend` (`:344-347`) hides the overlay through the queue and leaves the
  registration in place.
- **Problem:** this is the one raw `RegisterEvent` in loaded source (census above). It bypasses
  `NS.SafeRegisterEvent` / `NS.rejectedEvents`, which every other registration uses
  (`docs/ARCHITECTURE.md` → Event Subscriptions). It also breaks `slash-commands-§7`'s "every
  registration genuinely unregistered".
- **Impact:** while disabled, every combat start still enters the addon's handler (`self:Hide()`).
  Nothing is written or printed, so the cost is a dispatch and a broken contract, not data.
- **Reachability:** any player with an LDB display addon who hovered the Outfits broker once in the
  session (the overlay is built on the first hover), then turns the addon off. From then on, every
  combat start.
- **Coverage:** asleep. "Disabled 2+3" (`tests/test_disabled.lua:152-163`) compares registrations
  before and after, but its scene (`:100-125`) never hovers the broker. "disabled: the broker shows
  the brand" hovers only after the stand-down (`:553`), when `showOverlay` refuses to build the
  overlay. So no case ever owns the overlay's registration.

---

## Low

### F-004 `[perf]` The equipment update's combat gate re-arms a 1.5 s timer for the whole fight, although the combat-end edge already asks again

- **Where:** `modules/Equip.lua:221-225` (`waitOutCombat`: `st.lastUpdate = now` /
  `PS.SetMaybeInCombat(false)` / `scheduleUpdate()`), reached from `:239`
  (`{ name = "combat", pred = inCombat, action = waitOutCombat }`). The edge is
  `modules/PlayerState.lua:174-178` (`PLAYER_REGEN_ENABLED` → `NS.Equip.Batch(function() end)`),
  whose close re-schedules.
- **Problem:** while an update is pending in combat, a timer runs `E.Update`'s gate walk every 1.5 s
  until combat ends. The edge would be enough. The comment at `:227-228` describes "wait" gates as
  relying on the ending edge, but combat is the exception.
- **Impact:** a handful of no-op gate walks per fight. **Unverified:** no perf scenario covers a
  pending update in combat.
- **Reachability:** any player whose trigger or verb asks for a swap during combat, every such fight.

### F-005 `[naming]` A profile reset "runs the steps again", but the stamp the runner reads is account-wide, so nothing runs

- **Where:** `core/Database.lua:35-36` ("A reset profile starts from the defaults: its steps run again
  over it." / `if event == "OnProfileReset" then NS:RunMigrations() end`). The gate is `:64`
  (`if (g.schemaVersion or 0) < step.to then`), and `g` is `db.global`.
- **Problem:** after the login migration `global.schemaVersion` is already 2, so the reset's call
  runs no step. That is harmless today: a reset profile is the defaults, which already have the
  current shape. But the comment promises behavior a future `scope = "profile"` step would rely on.
- **Reachability:** a comment and a no-op call; no runtime effect today.

### F-006 `[design]` `/or missing` decides chat vs console by comparing a localized sentence

- **Where:** `modules/Commands.lua:109`
  (`if #lines == 1 and lines[1] == L["No items are missing"] then return out(lines[1]) end`), against
  `modules/Bank.lua:191` (`if #lines == 0 then lines[1] = L["No items are missing"] end`).
- **Problem:** the "none missing" state crosses the module boundary as display text. It works because
  both sides read the same `L` key, but a translator or a rewording edit on one side changes the
  routing silently.
- **Reachability:** any `/or missing` with the bank open. Today the behavior is correct; this is a
  maintainability hazard only.

---

No `[upstream]` and no `[cross-addon]` findings. Vendor sync is clean. The roster's tag split is a
re-vendor sweep in progress, a `/dev-copilot:wow-revendor-libka0s` question, not a defect here.
