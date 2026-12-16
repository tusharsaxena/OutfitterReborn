# Taint

Every place Ka0s Outfitter Reborn meets the secure environment (documentation-§3, Tier 2: spilled from
`ARCHITECTURE.md`; events-frames-taint): the queue, the rules every hook keeps, and each secure
surface with what it costs in combat.

## The queue

`core/SecureQueue.lua`, `NS.SecureQueue`:

- `Run(key, fn)` runs `fn` at once when `NS.Compat.InCombatLockdown()` is false. In lockdown it stores
  `fn` under `key`, latest wins, and registers `PLAYER_REGEN_ENABLED` on its own AceEvent target.
- `Flush()` runs every stored write on `PLAYER_REGEN_ENABLED` (or when called) and drops the event
  once the queue is empty. `Clear()` drops everything without running it (stand-down).

Every protected write the addon makes goes through it: secure attributes on the list rows, strata,
level and parent on the outfit window (events-frames-taint-§2).

## Rules

- **Nothing is written into a Blizzard frame or table** (skinning-§7). The fork's
  `PaperDollSidebarTabs` nudge, `CharacterLevelText:Hide()` and `StackSplitFrame:Hide()` are gone, and
  the flyout's function replacement became `hooksecurefunc`. One accepted exception, in the
  register in [ARCHITECTURE.md](ARCHITECTURE.md#documented-deviations): the equipment flyout's rim
  tint, `DEV-SKIN-FLYOUT-TINT` (below).
- **No Blizzard flyout function is called from addon code** (events-frames-taint-§10, anti-pattern
  #131; tusharsaxena/OutfitterReborn#4). `EquipmentFlyoutPopoutButton_OnClick`, `EquipmentFlyout_Show`
  and `EquipmentFlyout_Hide` run from a hook body would write the flyout's lock, button and item
  locations tainted (below), so none is called; `tests/test_removed_apis.lua` fails on a live call.
- **Hooks are post-hooks**: `hooksecurefunc`, `HookScript` and `TooltipDataProcessor` post-calls,
  never a replaced function. None can be unhooked, so every hook body checks `NS.IsStoodDown()` first.
- **Prefixed names.** Frames are `OutfitterReborn*` and popups `OUTFITTERREBORN_*`, so a legacy
  install's `OutfitterFrame`, `OutfitterItem0..13` and `OUTFITTER_*` never collide.
- **Key bindings are insecure, but one.** The 15 binding buttons are plain hidden buttons with `CLICK`
  bindings; a press refuses through `NS.StoodDownRefusal()` before anything else. On WoW Forever the
  *Toggle outfit window* key's button is secure (below, #2); its PostClick refuses the same way.

## The secure surfaces

### The outfit list's secure buttons

Each list row owns a `SecureActionButtonTemplate` child (`OutfitterRebornListRow<n>Secure`) that wears
a Blizzard equipment set with a hardware click. A protected child restricts its parent and its
anchors, so in combat:

- The window is **hidden inside `PLAYER_REGEN_DISABLED`**, while protected calls are still allowed,
  and shown again at `PLAYER_REGEN_ENABLED` if the sheet is open. That replaces the fork's in-combat
  `Hide()` from the sheet's OnHide hook and its silently dropped strata write. It is also what lets
  the window go into `UISpecialFrames`: `CloseSpecialWindows` can never hit a protected Hide (C13).
- The secure child is anchored with `SetAllPoints(row)` **at birth only**. Secure buttons in the list
  cannot be re-anchored, so the rows are fixed and the window is moved instead (the fork's comment at
  `Outfitter._ListItem:disableSecureActions`, kept).
- The rows' secure attributes are disarmed before the window hides and rearmed through the queue.

### The window's layer and test mode

`Dock.ApplyLayers` copies the sheet holder's strata and level onto the window through
`NS.SecureQueue.Run("dock.layers", …)`, because the window has secure children. The slot checkboxes
hold no secure frames and may restack in combat, to the host strata (the highest among
`CharacterFrame` and its slot buttons). While Blizzard's `EquipmentFlyoutFrame` is open on one of the
18 sheet slots (it is `HIGH`, one level under its slot button,
wow-ui-source@297d7aa:Interface/AddOns/Blizzard_FrameXML/EquipmentFlyout.xml:38 and
EquipmentFlyout.lua:330-332), they take the flyout's strata when it is higher and a level over its
frames (smoke round 3 E2), and drop back to the host's when it closes. The lift is read only out of
lockdown (`SE.OpenFlyout` answers nil in it), so a flyout opened in combat is lifted once lockdown
ends; the flyout itself is only read, never written.

Test mode's alone window is the same protected frame. It is shown, placed (the one `TOPLEFT` point,
at `Dock.AloneSpot`, the screen center or the session's drop) and dressed (`Window.SetTestMode`) only
through `Dock.Refresh`, never in lockdown. Its drag (smoke round 3 E3) starts only out of lockdown and
only while it stands alone; the drop clears the client's user-placed flag and re-issues the one point,
and the hide at `PLAYER_REGEN_DISABLED` stops a move in progress before lockdown: `/or test` is refused in combat, and combat ends test mode at `PLAYER_REGEN_DISABLED`,
before lockdown, hiding the alone window with it. The sample rows arm no secure button: the list
carries no item section in test mode, and every row handler refuses a `preview:` id (the gear opens a browse-only menu whose data rows are
disabled no-ops).

### The sheet button

`OutfitterRebornSheetButton` is a plain, insecure button that copies the host's tab art; it is
anchored and repainted out of the stand-down only, which is allowed in combat. It inherits no
Blizzard template (`PaperDollSidebarTabTemplate`'s OnLoad indexes `PAPERDOLL_SIDEBARS` by id) and
never moves Blizzard's or another addon's tabs.

### The equipment flyout (the quick slots and the outward drawer)

`modules/QuickSlots.lua` meets Blizzard's equipment flyout through post-hooks only, and calls none of
its handlers (#4, below): a `HookScript` OnHide on `EquipmentFlyoutFrame` (the drawer's deferred arrow
hide), a `HookScript` PostClick on WoW Forever's ammo slot alone (the addon's own ammo picker) and
`hooksecurefunc` on the globals
`EquipmentFlyout_UpdateItems`, `EquipmentFlyoutPopoutButton_SetReversed`,
`EquipmentFlyoutPopoutButton_HideAll` and (Forever) `EquipmentFlyoutPopoutButton_RefreshVisualState`
(wow-ui-source@297d7aa:Interface/AddOns/Blizzard_FrameXML/EquipmentFlyout.lua:238, :598, :633;
F-UI Camelot/EquipmentFlyout.lua:731). A missing global is skipped, never hooked. `modules/SlotEnables.lua` adds `HookScript` OnShow and OnHide
on `EquipmentFlyoutFrame` itself (the stand-down latch first), which only restack the addon's own
slot boxes over it (smoke round 3 E2).

**Blizzard's flyout list is never written (FLY-TAINT-01, the owner's `ADDON_ACTION_BLOCKED` on
Retail, 2026-11-27).** Until then post-hooks on `flyoutSettings.getItemsFunc` and `postGetItemsFunc`
filtered and sorted Blizzard's own item tables in place. `EquipmentFlyout_UpdateItems` copies each
display entry into `button.location` (wow-ui-source live, EquipmentFlyout.lua:285-286) and the click
hands it to `EquipmentManager_RunAction`, so a flyout click in combat ran `PickupInventoryItem`
from a value this addon had written, and the client blocked it and named this addon. Now neither
function is hooked: the `EquipmentFlyout_UpdateItems` post-hook reads the shown buttons' locations,
works the order out in its own table (`QS.FlyoutOrder`), hides a button whose item is already worn
and anchors the rest to Blizzard's grid cells (`QS.ArrangeFlyout`). A position and a shown flag
carry no taint into a click, so it also runs in combat. The order is per page.

**The click-to-open and the locked-flyout close are gone (owner ruling 2026-12-13,
[tusharsaxena/OutfitterReborn#4](https://github.com/tusharsaxena/OutfitterReborn/issues/4); review
2026-11-29 F-001, its fix C-1; events-frames-taint-§10 and anti-pattern #131).** The slot buttons'
`HookScript` PostClick body opened the flyout on an empty slot or with an item on the cursor by calling
`EquipmentFlyoutPopoutButton_OnClick`, and closed an open one with it or with `EquipmentFlyout_Hide`;
the drawer's `showArrows` called `EquipmentFlyout_Hide` on a locked flyout before it hid that arrow. A
hook body runs with this addon's taint, and so does every Blizzard function it calls, so these writes
were tainted (wow-ui-source@ab5cb85:Interface/AddOns/Blizzard_FrameXML/EquipmentFlyout.lua):

- `EquipmentFlyoutPopoutButton_OnClick` writes `self.flyoutLocked` (:623, :627) and calls
  `EquipmentFlyout_Show`, which writes `flyout.button = itemButton` (:167);
- `EquipmentFlyout_UpdateItems` writes `button.id` (:282) and `button.location` (:286);
- `EquipmentFlyout_OnHide` writes `popoutButton.flyoutLocked = false` and `self.button = nil`
  (:101-104).

In combat a pick from that flyout read the tainted `self.location` and `self.id` in
`PaperDollFrameItemFlyoutButton_OnClick`
(wow-ui-source@ab5cb85:Interface/AddOns/Blizzard_UIPanels_Game/Mainline/PaperDollFrame.lua:2043-2048)
and went on to `EquipmentManager_RunAction` and `PickupInventoryItem`, which the client can block as
`ADDON_ACTION_BLOCKED` blamed on this addon. Now the 18 slot buttons carry no click hook, so a flyout opens
and closes only through the slot's own arrow or Blizzard's own paths (a player click, Escape, the
doll's hide: the flyout is parented to `PaperDollFrame`, EquipmentFlyout.lua:329 and
PaperDollFrame.lua:350), and Blizzard's handler runs untainted. The drawer no longer closes a locked
flyout either: `showArrows` leaves that arrow shown and records it, and the `EquipmentFlyoutFrame`
OnHide hook hides it once Blizzard's own OnHide has cleared the lock (`settleArrows`, which reads no
latch because the hide is the drawer's put-back; out of lockdown,
or at the next `DrawerSync`). The kit models no taint, so the client check is smoke T-1
([smoke-tests.md](smoke-tests.md) §30.1), now a regression check: an in-combat pick is not blocked.

**A slot click opens its flyout through the slot's own arrow (OR-CF, the owner's request
2026-12-16/17).** Left-clicking an equipped item on the sheet picks it up and also opens that slot's
flyout, out of combat, on both clients, and the #4 ruling above still stands: no Blizzard flyout
function is called, nothing is clicked from code (`:Click()`), and no field of the flyout or its
buttons is written. `modules/QuickSlots_Click.lua` adds `HookScript` OnEnter and OnLeave on the sheet's
slot buttons (no click hook) and OnLeave on their arrows, and `HookScript` OnShow and OnHide on
`EquipmentFlyoutFrame`, `PaperDollFrame` and `CharacterFrame`. While the pointer is over a filled slot,
out of combat, with an empty cursor, no modifier key down, the slot's arrow shown and the flyout
closed, it **arms** that slot's own Blizzard arrow (`slot.popoutButton`):

- `SetHitRectInsets` stretches the arrow's hit box over the slot, computed from both frames' live
  edges at arm time (Retail's arrow overlaps the slot by 8 px; WoW Forever's sits 5 px off it, and the
  drawer may have moved it outward);
- on WoW Forever, where F-UI puts the arrow at the slot's level - 3 (`Camelot/PaperDollFrame.lua:1919-1923`),
  `SetFrameLevel` raises it to the slot's level + 1; Retail's arrow is above its slot already and its
  level is not written;
- `SetPropagateMouseClicks(true)` and `SetPropagateMouseMotion(true)` pass the click, the drag and the
  slot's tooltip on to the slot beneath.

Why this is taint-clean: **one hardware click reaches both of Blizzard's handlers**. The engine
dispatches the left-button click to the arrow's XML OnClick (`EquipmentFlyoutPopoutButton_OnClick`,
which locks and opens the flyout) and then to the slot's (`PaperDollItemSlotButton_OnClick`, which
picks the item up), each from a hardware event and so each untainted. Every flyout write
(`flyoutLocked`, `flyout.button`, `button.id`, `button.location`) is made by Blizzard's own code, exactly
as when the player clicks the arrow. **No Lua write reaches the flyout's state**: the addon writes only
C-side properties (hit rect, level, propagation) of two unprotected frames, which carry no Lua taint.
The owner's probes on WoW Forever, 2026-12-17: P2, the flyout opens locked with the item on the cursor
and the tooltip still showing; P3, drag, right-click (use) and shift-click (link) unchanged; P5,
`issecurevariable` true after the click for the arrow's `flyoutLocked`, `EquipmentFlyoutFrame.button`
and each shown flyout button's `location` and `id`. Retail is assumed to behave the same (owner
ruling, 2026-12-17); smoke §46 checks both.

Every saved value is written back exactly on a disarm: the pointer leaving the slot, `CURSOR_CHANGED`
(the pick-up itself), `MODIFIER_STATE_CHANGED`, `PLAYER_EQUIPMENT_CHANGED`, `ITEM_LOCK_CHANGED`,
`PLAYER_REGEN_DISABLED` (before lockdown), the drawer re-anchoring, showing or hiding the arrows, the
paper doll's or CharacterFrame's hide, and the stand-down. The flyout's OnShow and OnHide re-check on
the next frame, since the OnShow runs inside the arrow's OnClick and a setter written there could stop
the click reaching the slot. **The lockdown rule (probe P4):** `SetPropagateMouseClicks` called in combat
lockdown raised `ADDON_ACTION_BLOCKED` on the arrow, so every arm and disarm setter is treated as
lockdown-forbidden. Arming refuses in lockdown or combat, and every disarm goes through `NS.SecureQueue`
(`quickslots.click`): in lockdown it calls no setter at all and finishes at `PLAYER_REGEN_ENABLED`, filed
again on every disarm call so a stand-down (which clears the queue before the modules' Suspend) keeps it.
The level goes back as its old offset from the slot's level, so a CharacterFrame raised while armed
leaves the arrow where it belongs. The
addon can never raise the block; the worst case, a slot still armed if lockdown is already up when
`PLAYER_REGEN_DISABLED` arrives, keeps the arm for that fight, and a click on it then opens the flyout
through Blizzard's own secure handlers. Smoke T-1 ([smoke-tests.md](smoke-tests.md) §30.1) and §46 are
the client checks.

**The flyout's rim tint** (smoke round 3 E1, the accepted deviation `DEV-SKIN-FLYOUT-TINT`,
skinning-§7; owner ruling 2026-11-05). It is the one place this addon colors a Blizzard frame.
`QS.TintSync` (`modules/QuickSlots.lua`) decides who holds the flyout: this addon does while it is
stood up, the outfit window is visible and `EquipmentFlyoutFrame.button` is one of the 18 paper-doll
slots. While it holds it, the rim (`buttonFrame.bg1..bgN`, the pieces `_createFlyoutBG` adds as a page
needs them, and `NavigationFrame.BottomBackground`; EquipmentFlyout.xml:61-86, .lua:121-135 at
wow-ui-source@297d7aa) is desaturated and given the skin's `win.border` through `SetVertexColor`.
Each texture's own vertex color and desaturation are read before its first tint, so a piece Blizzard
makes while tinted is never recorded with the tint. Tint only: no new art, no reparenting, no anchor
change, and the slot `Highlight` (the open slot's glow) is never touched. None of these textures is
protected.

The restore paths, each writing every recorded texture back exactly and then forgetting it, so a
let-go flyout is never written again:

- **The window closes** (or the sheet hides it): Dock's window `OnHide` calls `DrawerSync`, which
  calls `TintSync` first.
- **Another host opens the flyout** (Item Upgrade, Item Interaction, Runeforge): the
  `EquipmentFlyout_UpdateItems` post-hook runs before that flyout shows (wow-ui-source@297d7aa:Interface/AddOns/Blizzard_FrameXML/EquipmentFlyout.lua:226-228)
  and finds a slot that is not the sheet's.
- **The stand-down**: `QS.Suspend` runs `DrawerSync` through `NS.SecureQueue` (`quickslots.drawer`), and `tintWanted` reads `NS.IsStoodDown()`.
- **A skin with no `win.border`**: `tintRim` restores instead of tinting.

A skin change re-tints through `NS.Skin.OnLooksChanged(QS.TintSync)`. Nothing is written in combat
lockdown (`TintSync` and the update hook return under `InCombatLockdown`); the window hides before
lockdown, so the restore has already run by then.

While the paper doll is on screen and `window.drawer` is on, the drawer is out, whether or not the
outfit window is (Forever smoke feedback S7, superseding design 2026-11-04 G8's "only while the window
shows"; 2026-11-05 G3). On Retail:

- **Every slot's arrow is shown.** Blizzard's popout template is hidden, and only the Equipment
  Manager pane shows the arrows (its OnShow and OnHide call `EquipmentFlyoutPopoutButton_ShowAll`
  and `_HideAll`, wow-ui-source@297d7aa:Interface/AddOns/Blizzard_UIPanels_Game/Mainline/PaperDollFrame.lua:2316-2319, 2345-2346). `DrawerSync` shows each slot's own
  `button.popoutButton`, weapons included, **per button with Show and Hide**, and never calls
  `ShowAll` or `HideAll`, which write `flyoutLocked` from this context. When the window goes it hides
  them again, unless the Equipment Manager pane is shown (those arrows are Blizzard's); a locked
  flyout's arrow stays until that flyout closes the player's way, then the `EquipmentFlyoutFrame` OnHide
  hook hides it, so none outlives its arrow and none is closed from here (#4, above). Alpha is never
  touched, so EllesmereUI's *Hide Slot Flyout Arrows* keeps working.
- **The `HideAll` post-hook** shows them again while the window still wants them (leaving the
  Equipment Manager tab with the window open). It only shows arrows; it never reopens a flyout.
- Each left-column popout arrow is re-anchored `RIGHT` to its slot's `LEFT` and its coords mirrored.
  Blizzard anchors it once, `LEFT` to the slot's `RIGHT` (-8, 0)
  (wow-ui-source@297d7aa:Interface/AddOns/Blizzard_UIPanels_Game/Mainline/PaperDollFrame.lua:1529-1532).
- **The flyout is re-anchored to its slot.** After `EquipmentFlyout_UpdateItems` anchors
  `buttonFrame` `TOPLEFT` to the arrow's `TOPRIGHT` (wow-ui-source@297d7aa:Interface/AddOns/Blizzard_FrameXML/EquipmentFlyout.lua:334-338), the post-hook
  clears it and, for a character-sheet slot's horizontal flyout, anchors it to the slot itself past
  the arrow's visible 8 px: right column `TOPLEFT` to the slot's `TOPRIGHT` (8, y), left column
  `TOPRIGHT` to the slot's `TOPLEFT` (-8, y), with `y = BORDERWIDTH - (slot height - EFITEM_HEIGHT) / 2`,
  so the first item is level with the slot. The weapons' vertical flyouts keep Blizzard's anchor. A
  flyout this file moved is put back on Blizzard's anchor the next time it is not wanted, read off
  the button's own host's `flyoutSettings`, so the Item Upgrade, Item Interaction and Runeforge
  frames that share the flyout keep theirs.
- `EquipmentFlyoutPopoutButton_SetReversed`'s post-hook re-mirrors a moved arrow's coords.

On WoW Forever (F-UI, wow-ui-source@9dc84f0 branch `forever`) the arrows are rotated atlases
anchored by each slot's `flyoutDirection`. The drawer never writes that field:

- each arrow is anchored by F-UI's own rule for the outward direction (`Camelot/PaperDollFrame.lua:1976-1989`),
  flush on a slot whose `BorderFrame` art is hidden (Chonky), and drawn with that direction's art,
  size and turn, again from a `RefreshVisualState` post-hook after every Blizzard repaint;
- the main hand and ranged slot open left, the off-hand and ammo slot right;
- the `EquipmentFlyout_UpdateItems` post-hook anchors `buttonFrame` by F-UI's formula for that
  direction (`Camelot/EquipmentFlyout.lua:420-433`);
- the ammo slot, which F-UI gives no arrow, gets a button of the addon's own, set as the slot's
  `popoutButton` so the drawer places and paints it with the others. That field is the one value this
  addon writes on a Blizzard frame. It is not made from `EquipmentFlyoutPopoutButtonTemplate`: that
  template's OnLoad adds the button to Blizzard's popout list, so `EquipmentFlyoutPopoutButton_HideAll`
  would read and write a lock this addon set, and its OnClick would run Blizzard's flyout. The arrow
  opens `modules/QuickSlots_Ammo.lua`'s picker instead (Blizzard's flyout lists no ammo:
  `GetInventoryItemsForSlot(0, t)` answers none, the owner's probe 2026-11-28). The picker is an addon
  frame; its pick is a cursor write (`PickupContainerItem`, then `PickupInventoryItem(0)`) from addon
  code, so it is refused in combat lockdown, and the picker closes on `PLAYER_REGEN_DISABLED`.

These are Show, Hide, anchor, texcoord, atlas, size and rotation writes on the arrows,
`buttonFrame` and the glow, none of them protected. Every one is **out of combat only** (each hook
and `QuickSlots.DrawerSync` return in lockdown, and Dock's regen re-syncs), and each hook reads the
stand-down first. The doll's OnShow and OnHide, the window's (for the tint), a `window.*` write and
Dock's regen call `DrawerSync`, which puts Blizzard's arrows, anchors and art back when the doll is
gone. The stand-down calls it through `NS.SecureQueue` (`quickslots.drawer`): out of lockdown it runs
at once, and in lockdown it waits for `PLAYER_REGEN_ENABLED` on the queue the stand-down keeps, since
Dock's regen and the doll hooks are down with the addon. While stood down the Forever ammo arrow's
click and `Ammo.Open` refuse, so the picker registers nothing. No Blizzard function is replaced, and
the drawer's own writes touch no Blizzard table, and it calls no Blizzard flyout function (#4, above).

### Opening the character sheet on WoW Forever

Forever's `CharacterFrameMixin:OnShow` sets the player frame's status text, comparing secret health
values (F-UI `Camelot/CharacterFrame.lua:710-729` -> `TextStatusBar.lua:110`). Under taint that
raises: "attempt to compare a secret number value (execution tainted by 'OutfitterReborn')". So no
code path here opens a closed CharacterFrame on Forever. `NS.Dock.Open` keeps the wish and prints
the hint instead (`OPENS_SHEET`). Switching tabs on an open frame fires no OnShow and stays
allowed. Two player clicks open it untainted: the broker's secure click (below) and the window key.

### The window key's secure click on WoW Forever (#2)

On Forever, `OutfitterRebornToggleWindow` (the *Toggle outfit window* binding's target, the same name
on both clients so no key unbinds) is a hidden `SecureActionButtonTemplate` button built by
`core/LauncherSetup.lua`. Retail keeps the plain button, since addon code may open the sheet there.

- While the sheet is closed and the addon stands up, its action is `type = "click"` on
  `CharacterMicroButton`, so the key press, a hardware event, runs Blizzard's `ToggleCharacter`
  untainted. While the sheet is open, or the addon is stood down, the action is cleared, so the press
  never closes an open sheet and a stood-down key opens nothing.
- It is registered for the down edge only with `useOnKeyDown = true`, so the action and the plain
  keys act on the same edge.
- Its PreClick notes whether the sheet was closed. Its PostClick, addon code, asks the refusal helper,
  then opens the window when the press opened the sheet (`NS.Dock.Open`), and otherwise runs the
  launcher's Show window handler (`NS.Dock.Toggle(true)`).
- The action follows CharacterFrame's OnShow and OnHide (`NS.WindowKey.Install`, from `Dock.Install`),
  and Dock's stand-down and stand-up, through `NS.SecureQueue` (`windowkey.action`): in lockdown the
  write waits for `PLAYER_REGEN_ENABLED`, and the queued write reads the sheet's state when it runs.
  So a sheet opened or closed in combat leaves the action stale for that fight: one press can click
  the micro button on an open sheet (closing it, and the window with it) or open nothing and print the
  hint. Combat's end puts it right.

### The broker's secure click

While the pointer is on the Outfits broker display, out of lockdown and standing up,
`OutfitterRebornBrokerClick` (a `SecureActionButtonTemplate` button) lies over the display at its
screen rect, parented to UIParent and never anchored to the display, so no foreign frame is
restricted.

- Its left button is `type1 = "click"` on `CharacterMicroButton` while the sheet is closed, so the
  player's own click runs Blizzard's `ToggleCharacter` untainted.
- Its PostClick, which is addon code, then opens the window or the settings.
- It hides when the pointer leaves it, at `PLAYER_REGEN_DISABLED`, and at the stand-down (queued
  past lockdown). The stand-down also drops that registration at once, closes a hover menu of ours
  and stops the hover watcher's OnUpdate; the stand-up registers it again.
- Its attributes and position are written only out of lockdown.

### Combat-gated acts

Saving to or removing from the Equipment Manager (the row's EM mark and the menu's *Save in equipment
manager*, `NS.EM.SetStored`) is refused in combat with a line, before anything is worn (O44); the
bank verbs and Delete all outfits refuse in combat with a line. `ChangeActionBarPage` from the Fishing
trigger is skipped in lockdown and retried on regen (O23).

## Owed to a client

Headless runs cannot see taint. The smoke test checks that no `ADDON_ACTION_BLOCKED` or
`ADDON_ACTION_FORBIDDEN` appears out of combat or across a combat edge with the window open (O11), and
that the Show window binding works from combat (O8).
