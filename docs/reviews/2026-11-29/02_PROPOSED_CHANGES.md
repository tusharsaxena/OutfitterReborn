# Proposed changes — review 2026-11-29

**Standard used:** Ka0s WoW Addon Standard **v2.122.0**, fetched over the network from
`https://raw.githubusercontent.com/tusharsaxena/WowAddonStandards/master` (the `STANDARDS.md` index
plus the 32 section files it links). The sibling `../WowAddonStandards` checkout was not used: its
HEAD `b83f039` is not origin/master `1647801`, so it failed the freshness check.

Findings are in `01_FINDINGS.md`. Change IDs are `C-n`.

## HLD

### Theme A: this addon never calls a Blizzard flyout function (F-001)

**Rationale.** FLY-TAINT-01 stopped the addon writing Blizzard's flyout list. Calling Blizzard's
open and close functions from a hook is the same fault, one level up. The values are Blizzard's, but
they are written while execution carries this addon's taint, and Blizzard's per-frame `OnUpdate`
keeps re-reading them. The only taint-free open is the player's own click on Blizzard's arrow. The
outward drawer already shows that arrow on every slot by default.

**Alternatives considered:**
- *Gate `postClick` on `InCombatLockdown()`.* Rejected. It closes the in-combat open only. An open
  out of combat still leaves `flyoutLocked` tainted for the session, and the blocked swap comes
  later, in combat.
- *Queue the open for `PLAYER_REGEN_ENABLED`.* Rejected. A queued call still runs from addon code,
  so it is just as tainted. `events-frames-taint-§2`'s queue is for secure attribute writes.
  `options-ui-§2`'s "no defer-and-replay" reasoning (a surface popping open after combat) points the
  same way.
- *`popout:Click()` instead of the handler.* Rejected. A `:Click()` from tainted code runs the
  `OnClick` tainted too.
- **Chosen:** drop the forced open and close. Keep the drawer, which only shows, hides and anchors.
  A locked flyout is never closed from here: `showArrows` defers hiding that one arrow until
  Blizzard's own close.

**Trade-off.** INV §3.11's "click an empty slot, or one with an item on the cursor, to open the
flyout" goes away. The arrow beside the slot does the same thing in one click. This is a behavior
change and needs an owner ruling before C-1 lands. If the owner keeps the feature, the honest
alternative is a documented, accepted taint risk, recorded in the deviations register. This review
does not recommend that.

### Theme B: a stand-down in lockdown finishes when lockdown lifts (F-002, F-003)

**Rationale.**
- The latch has one queue that survives the stand-down: `NS.SecureQueue`, which `standDown` clears
  **before** the modules suspend, so a module's own queued write survives
  (`core/LifecycleSetup.lua:146-149`).
- The drawer's put-back is exactly the kind of work that must wait out lockdown, so it should use
  that queue. Do not add a second regen listener, which would be a parallel teardown path (anti-pattern #85).
- The broker overlay's raw registration moves to the module's own lifecycle, through the same seam
  every other registration uses.

**Alternatives considered:**
- *Let the doll hooks run `DrawerSync` while stood down.* Rejected. A hook body that acts while
  disabled is the draw-gate shape `slash-commands-§7` forbids, just inverted.
- *Gate the ammo arrow's click on `IsStoodDown()` only.* Kept as belt-and-braces inside C-2, but it is
  not enough by itself: the arrows would still be shown and turned while "off".

### Theme C: small correctness and clarity fixes (F-004, F-005, F-006)

These are local edits with no behavior change visible to the player.

## Upstream change-set

None. No finding lands under `libs/` or `tests/_kit/`.

## LLD

### C-1: drop the forced flyout open and close; never close a locked flyout from addon code (F-001)

**Files:** `modules/QuickSlots.lua`, `docs/taint.md`, `docs/ARCHITECTURE.md` (Per-client features
table, if it names the click-to-open), `tests/test_quickslots.lua`, `docs/test-cases.md`, `README.md`.

**`postClick`** (`:214-235`): keep only the Forever ammo dispatch.

```lua
local function postClick(button)
    if not active() then return end
    if slotOf[button] == "AmmoSlot" then return QS.Ammo.SlotClick(button) end
    -- Nothing else: opening or closing Blizzard's flyout from here would run its handlers under this
    -- addon's taint (flyoutLocked, flyout.button and every button.location written tainted; F-001).
end
```

The ammo slot keeps its PostClick because `QS.Ammo.*` is this addon's own frame.

**`showArrows(false)`** (`:513-524`):
- Drop the `EquipmentFlyout_Hide()` call.
- For a popout whose `flyoutLocked` is set, leave that arrow shown and record it in a file-local
  `pendingHide[popout] = true`.
- A single `EquipmentFlyoutFrame:HookScript("OnHide", …)`, installed once in `QS.Install`, hides each
  pending arrow that `drawerWanted()` no longer wants and clears the set. Its body only calls
  `popout:Hide()`, a widget method, so it writes no Blizzard field.
- Order the work so `placeFlyout` still runs first.

**Header comments** (`:9-23`, `:209-213`): state the rule as "no Blizzard flyout function is called
from this file".

**Tests:**
- Replace the cases that pin the forced open (`tests/test_quickslots.lua:428-494`: "an empty slot, or
  an item on the cursor, opens the flyout…", "a click on the button the flyout is open on closes it",
  "an empty slot opened, closed and clicked again…", "a lock left set by a flyout closed elsewhere…")
  with a guard case. Spy every flyout global in `mock_world` (`EquipmentFlyoutPopoutButton_OnClick`,
  `EquipmentFlyout_Show`, `EquipmentFlyout_Hide`, `EquipmentFlyoutPopoutButton_ShowAll`/`_HideAll`).
  Drive `PostClick` on an empty slot, with a cursor item, and on the open slot. Assert each spy was
  called **0** times. The case also asserts that the addon's own PostClick hook ran (a counter wrapped
  around `postClick` through the test seam, ≥ 1 per click), so zero calls cannot pass vacuously
  (`testing-§12`).
  - `-- red under:` restore `:234`.
- Add a `test_drawer` case for the deferred arrow:
  - lock a flyout and stand the drawer down;
  - the arrow is still shown and `EquipmentFlyout_Hide` was not called;
  - fire the flyout's OnHide; the arrow hides.
  - `-- red under:` restore `:520`.
- **The count moves.** Four cases go and at least two arrive. Regenerate `docs/test-cases.md` with
  `lua tests/run.lua --list` and update the README `Tests-…` badge in the same commit (`testing-§5`).

**Risk:**
- A player used to click-to-open loses it. That is why the owner ruling comes first.
- Forever's `RefreshVisualState` post-hook repaints only, so it is unaffected.
- The `complexity` watch list should not move: `postClick` gets simpler.

### C-2: the drawer's stand-down survives lockdown (F-002)

**Files:** `modules/QuickSlots.lua`, `docs/taint.md:177`, `tests/test_disabled.lua`.

**`QS.Suspend`:**

```lua
function QS.Suspend()
    QS.Ammo.Close()
    -- In lockdown DrawerSync writes nothing, and the doll hooks and Dock's regen are down with the
    -- addon: hand the put-back to the queue the stand-down keeps (core/LifecycleSetup.lua).
    NS.SecureQueue.Run("quickslots.drawer", QS.DrawerSync)
end
```

`SecureQueue.Run` runs it at once out of lockdown, which is today's path. In lockdown it files it for
`PLAYER_REGEN_ENABLED`. `DrawerSync` reads `drawerWanted()`, which reads `NS.IsStoodDown()`, so the
queued run puts Blizzard's arrows back. If the addon stood back up in the meantime, the queued run
re-syncs to the current state instead (`performance-§6`: rebuild from current state).

**Ammo arrow** (`:709`): `pop:SetScript("OnClick", function() if active() then QS.Ammo.Toggle() end end)`.

**`Ammo.Open`** (`modules/QuickSlots_Ammo.lua:376`): add `or NS.IsStoodDown()` to the first guard.

**Comments:** correct `modules/QuickSlots.lua:69` and `docs/taint.md:177` to name the queue.

**Tests:** add "Disabled (Outfitter): a stand-down in lockdown puts the drawer back when lockdown
lifts", with `-- red under:` restore the bare `QS.DrawerSync()` in `QS.Suspend`. Shape:
1. Lock combat, stand down, and assert the arrow is still outward.
2. Assert `SecureQueue` has one waiting key.
3. Unlock and fire `PLAYER_REGEN_ENABLED`; assert the arrow is at Blizzard's anchor and hidden.
4. On the Forever profile, click the ammo arrow while stood down and assert no registration was added.

The count moves by one: regenerate the inventory and badge in the same commit.

**Standards:** `slash-commands-§7` (complete stand-down), anti-pattern #85 (no second teardown path:
this reuses the latch's own queue), `events-frames-taint-§2` (lockdown read through `InCombatLockdown`).

### C-3: the broker overlay's combat registration follows the module lifecycle (F-003)

**File:** `modules/Broker.lua`.

- In `buildOverlay`, replace `o:RegisterEvent("PLAYER_REGEN_DISABLED")` (`:285`) with nothing. Add a
  local `armOverlay()` that calls `NS.SafeRegisterEvent(o, "PLAYER_REGEN_DISABLED", nil, NS.rejectedEvents)`.
  Call it from `showOverlay` once the overlay exists, and from `Broker.Resume` when `overlay` is non-nil.
- In `Broker.Suspend`, add `if overlay then overlay:UnregisterEvent("PLAYER_REGEN_DISABLED") end`.
  Unregistering an event is not a protected write, so it runs now, even in lockdown.
- Keep the overlay's own `OnEvent` (`self:Hide()` inside the `PLAYER_REGEN_DISABLED` gap,
  `events-frames-taint-§2` *The combat-start edge*).

**Tests:** in `tests/test_disabled.lua` "Disabled 2+3", hover the broker (`obj.OnEnter(M.UIParent)`)
in `scene()` before the `before` snapshot, so the overlay's registration is in `before` and must be
gone from `after`. `-- red under:` drop the `UnregisterEvent` from `Broker.Suspend`. The existing case
changes and no case is added, so the count does not move.

### C-4: the combat gate waits on the edge (F-004)

**File:** `modules/Equip.lua`.

Change `{ name = "combat", pred = inCombat, action = waitOutCombat }` so that `waitOutCombat` keeps
`st.lastUpdate = now` and `PS.SetMaybeInCombat(false)` but drops `scheduleUpdate()`. The
`PLAYER_REGEN_ENABLED` edge (`modules/PlayerState.lua:174-178`) closes a Batch, which schedules the
wanted update.

**Keep** the re-arm when only `Compat.InCombatLockdown()` is true and `PS.InCombat()` is false. That
is the boundary case `events-frames-taint-§2` warns about, where no regen edge from PlayerState is
guaranteed. So the action becomes:

```lua
local function waitOutCombat(PS, now)
    st.lastUpdate = now
    local flagged = PS.InCombat()
    PS.SetMaybeInCombat(false)
    if not flagged then scheduleUpdate() end   -- lockdown without the combat flag: no edge will ask
end
```

**Tests:** add a `tests/test_equip_bracket.lua` case. Shape:
1. Combat with an update pending: advance 5 s of timers and assert `E.Update` ran once.
2. Fire `PLAYER_REGEN_ENABLED`: the update runs.
3. `-- red under:` an unconditional `scheduleUpdate()`.

The count moves by one. Perf: there is no scenario today. If the owner wants a number, add a
`combatWait` scenario to `tests/perf_scenes.lua` that counts gate walks per simulated 10 s fight.

### C-5: drop the dead reset migration call and fix its comment (F-005)

**File:** `core/Database.lua:35-36`.

Delete the `OnProfileReset` → `RunMigrations` line and its comment. Replace them with a comment
stating that a reset profile is the defaults, which are always at the current shape.
`tests/test_reset.lua:85` reads the callback, so check it still passes. No count move.

### C-6: `/or missing` routes on a value, not on the sentence (F-006)

**Files:** `modules/Bank.lua`, `modules/Commands.lua`.

- `Bank.MissingReport` returns `lines, why, none`, where `none` is `true` when nothing is missing.
- `Commands.Missing` reads `none` instead of comparing `lines[1]`.

No count move: `test_bank` already pins both outputs.

## Standards conformance (per change)

| Change | Introduces a deviation? | Rule that shaped it |
|---|---|---|
| C-1 | No. It removes a call path. The behavior change needs an owner ruling, not a deviation row | `events-frames-taint-§9` (Blizzard source verified, cited at wow-ui-source@ab5cb85), `events-frames-taint-§2` (why queueing was rejected), `testing-§5` and `testing-§12` (badge moves; guard case falsifiable) |
| C-2 | No | `slash-commands-§7`; anti-pattern #85 (reuse the latch's queue, no parallel teardown); `performance-§6` |
| C-3 | No | `slash-commands-§7`; the addon's own `NS.SafeRegisterEvent` convention (`docs/ARCHITECTURE.md` → Event Subscriptions) |
| C-4 | No | `events-frames-taint-§2` (lockdown vs combat flag at the boundary kept explicit) |
| C-5 | No | `savedvariables-§1` (the runner owns the stamp) |
| C-6 | No | `localization` (no logic keyed on translated text) |

Complexity: none of the changes should push a function over CCN 15. C-1 and C-4 lower `postClick`'s
and `waitOutCombat`'s branch counts. Confirm at the next release regeneration; do not regenerate here.
