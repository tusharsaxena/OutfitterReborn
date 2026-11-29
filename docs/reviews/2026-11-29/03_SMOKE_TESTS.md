# Smoke tests: review 2026-11-29

Run these in the client after the changes in `02_PROPOSED_CHANGES.md` land. The headless suites were
already measured (`01_FINDINGS.md` → Measurement run). After applying the changes, re-run the gate
once before logging in:

`lua tests/run.lua && KA0S_KIT_CLIENT=forever lua tests/run.lua && ~/.claude/dev-copilot/bin/ka0s-bounded luacheck . && python3 -m pytest -q tools/seeds`

## Pre-flight

- Retail 12.1.5 (`## Interface: 120105`) and WoW Forever 1.60.1 (`16001`). Each section says which
  client it needs.
- Character: one with a two-weapon setup and at least one other weapon in the bags (main hand / off
  hand are `INVSLOTS_EQUIPABLE_IN_COMBAT`). On Forever, a hunter with a bow or gun, two ammo types in
  the bags, and a quiver.
- Enable error reporting: `/console scriptErrors 1` and `/console taintLog 1`. To clear the taint
  log, `/reload` and delete `Logs/taint.log` from the client folder first.
- To see blocked actions: install BugSack/BugGrabber, or watch for the red "Interface action failed
  because of an AddOn" text.
- Defaults: `/or resetall`, confirm, then `/reload`. `quickSlots.enabled` and `window.drawer` must be on.
- A target dummy for combat (any capital city's training dummies).

## T-1: C-1, the quick-slot click no longer taints the flyout (F-001)

**Before the fix (repro).** Retail, default settings.
1. Open the character sheet (`C`). Take the off-hand off so its slot is empty.
2. Left-click the empty off-hand slot. The flyout opens (the click-to-open feature).
3. Click away to close it. Hit the dummy until in combat.
4. Click the off-hand slot's **arrow** and pick a weapon from the flyout.
5. **Expected before the fix:** "Interface action failed because of an AddOn", or BugSack reports
   `ADDON_ACTION_BLOCKED` on `PickupInventoryItem` blaming OutfitterReborn. `taint.log` names
   `flyoutLocked` or `location` tainted by OutfitterReborn.

**After the fix.**
1. Repeat steps 1–2. Clicking the empty slot does **not** open the flyout. The slot's arrow is shown
   beside it (drawer on).
2. Click the arrow. The flyout opens outward, with worn items hidden, sorted, and the rim tinted
   while the window shows.
3. Enter combat and pick a weapon from that flyout. It equips. There is no red text, no BugSack
   entry and no OutfitterReborn line in `taint.log`.
4. Repeat on WoW Forever with the main-hand slot.
5. With the outfit window open and a flyout locked open, run `/or set window.drawer false`. The
   flyout stays until you close it; when it closes, its arrow hides. No Lua error.

**Pass:** steps 1–5 hold on both clients, and `taint.log` has no OutfitterReborn entry touching
`EquipmentFlyout*`.
**Fail:** any blocked action, or the arrow left shown after the flyout closes with the drawer off.

## T-2: C-2, a stand-down in combat puts the drawer back after combat (F-002)

**Setup:** WoW Forever. Character sheet open on the paper doll, `window.drawer` on, the ammo slot's
arrow visible.

**Steps:**
1. Enter combat with the dummy. While in combat, type `/or disable`.
2. Leave combat (stop attacking and wait for the combat icon to clear).
3. Click where the ammo arrow was.
4. Close the sheet, reopen it, then run `/or enable`.
5. Repeat steps 1–2 on Retail and look at the left-column arrows.

**Expected:**
- After 2: every arrow is back at Blizzard's anchor and art, and the ammo arrow is hidden.
- After 3: no picker opens, nothing prints, and `/or diagnostics` → registrations lists no ammo-picker
  events.
- After 4: the drawer is outward again.
- After 5: on Retail the arrows are hidden and unmirrored after combat.

**Pass:** all of the above, with no Lua error.

## T-3: C-3, the broker overlay drops its combat registration (F-003)

**Setup:** Retail with an LDB display (Titan Panel, ChocolateBar or similar) showing "Ka0s Outfitter
Reborn: Outfits".

**Steps:**
1. Hover the broker until the outfit menu opens, then move away.
2. Type `/or disable`.
3. Type `/run local f=OutfitterRebornBrokerClick print(f:IsEventRegistered("PLAYER_REGEN_DISABLED"))`.
4. Type `/or enable`, hover the broker again, enter combat and leave combat.

**Expected:**
- Step 3 prints `false`.
- After step 4 the overlay is hidden at combat start (hovering in combat shows no secure click).
  Leaving combat raises no error, and a hover after combat works.

**Pass:** `false` at step 3, and the hover works normally after re-enable.

## T-4: C-4, combat wait (F-004)

**Setup:** Retail. An outfit with the "In combat" trigger off, plus any outfit you can wear by key.

**Steps:**
1. Enter combat. Press the outfit's key binding (or `/or wear <name>`).
2. Wait 10 s in combat, then leave combat.

**Expected:** the swap happens within about 1.5 s of combat ending. `/or zone` during combat shows
"update wanted: true" and no repeating "Next equipment update" countdown.

**Pass:** the swap lands after combat, and there is no swap or error during combat.

## T-5: C-5 and C-6 (F-005, F-006)

**Steps:**
1. Settings → Profiles → Reset Profile. Then `/reload`.
2. Open the bank. With every outfit's items present, run `/or missing`. Then bank an outfit item,
   move it to the bags and back so one outfit is missing an item, and run `/or missing` again.

**Expected:**
- After 1: no Lua error, and the defaults are back.
- After 2: the first run prints "No items are missing" in chat with no console pointer. The second
  writes the report to the debug console with one chat pointer.

**Pass:** both behave as described.

## Regression suite

1. `/reload`. No Lua error, and the login prints only the normal lines.
2. A fresh character (no SavedVariables row) logs in, the defaults populate, and the skin picker
   appears once about 2 s after login.
3. ADDON_LOADED → PLAYER_LOGIN → PLAYER_ENTERING_WORLD with BugSack open: nothing.
4. Wear an outfit from the window, the bar, a key binding and `/or wear`. Swap triggers (mount,
   fishing). Each one swaps.
5. Enter and leave combat with the outfit window open. The window hides for combat and comes back
   after.
6. Switch profiles, then switch back. The bar and window follow.
7. Open each settings page (General, Outfit Bar, Outfit Window, Profiles) and toggle every
   checkbox once. Each takes effect, and Defaults restores it.
8. `/or disable`, then type `/or`, `/or config` and `/or help`. All three answer. `/or wear X` refuses
   with one line. Then `/or enable`.
9. Cross-addon: with several Ka0s addons loaded, type each one's root slash command and confirm it
   reaches its own addon. Open Settings → AddOns and confirm each addon and each of its pages appears
   exactly once.

## Taint-specific

T-1 is the taint repro. After the full pass, also run:
1. Open the Equipment Manager pane on Retail, close it, and enter combat.
2. Open a flyout through its arrow and swap a weapon.
3. **Pass:** no blocked action, and no OutfitterReborn line in `taint.log`.

## Sign-off

| ID | Tested? | Pass/Fail | Notes |
|---|---|---|---|
| C-1 (T-1) | | | |
| C-2 (T-2) | | | |
| C-3 (T-3) | | | |
| C-4 (T-4) | | | |
| C-5 (T-5.1) | | | |
| C-6 (T-5.2) | | | |
| Regression | | | |
| Taint | | | |
