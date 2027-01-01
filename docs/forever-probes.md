# WoW Forever probes

The open WoW Forever probes: client behavior the code assumes and the owner has not yet measured in game
(documentation-§3, Tier 2; forever-quirks-§1). Each value below was coded from the port inventory's best
evidence ([`superpowers/specs/2026-11-08-forever-port-inventory.md`](superpowers/specs/2026-11-08-forever-port-inventory.md),
section 4; what the owner answered on 2026-11-08 is in
[`superpowers/specs/2026-11-08-forever-port-probes.md`](superpowers/specs/2026-11-08-forever-port-probes.md))
and is marked `-- PROBE Pn` at its site.

There is no `probe` verb: each entry gives the steps, which are the `/dump` lines below and the smoke rows
in [`smoke-tests.md`](smoke-tests.md) sections 14 and 17. The owner's in-game pass of 2026-11-09 passed
those sections as behavior, but no reading was recorded, so each probe stays open until its `Result:` is
filled.

The `Result:` lines are the owner's alone, written with the date and the client build (`1.60.1, build
70862` is the shape [`forever-quirks.md`](forever-quirks.md) uses). An agent never fills one. An answered
entry stays here as its record; a result that contradicts the safe default becomes a finding in the
OutfitterReborn-specific section of [`forever-quirks.md`](forever-quirks.md) and a code change at the
site.

## P14: the vanilla item stat keys

- **Run:** wear chest gear that carries a vanilla bonus (spell damage, healing, attack power, mana per
  five, hit or defense), then `/dump C_Item.GetItemStats(GetInventoryItemLink("player",5))`. Smoke row
  F2-2 (section 14).
- **Read:** the key each bonus answers under. The Retail-style shape (`ITEM_MOD_STAMINA_SHORT`) is
  already confirmed; the six vanilla keys are not.
- **Safe default:** `STAT_KEYS` in `modules/ItemStats.lua` reads Forever's GlobalStrings names
  `ITEM_MOD_SPELL_DAMAGE_DONE_SHORT`, `ITEM_MOD_SPELL_HEALING_DONE_SHORT`, `ITEM_MOD_ATTACK_POWER_SHORT`,
  `ITEM_MOD_MANA_REGENERATION_SHORT`, `ITEM_MOD_HIT_RATING_SHORT` and `ITEM_MOD_DEFENSE_SKILL_RATING_SHORT`.
  A wrong key scores that stat 0; nothing errors.
- **Result:**

## P17: dungeon and battleground ids

- **Run:** inside Warsong Gulch, Arathi Basin and Alterac Valley, and inside any vanilla dungeon,
  `/dump GetInstanceInfo()`. Smoke rows F2-3 and F2-5 (section 14).
- **Read:** the third return (difficulty id) in the dungeon; the eighth (instance map id) in each
  battleground.
- **Safe default:** `FOREVER_DIFFICULTY_GROUPS.dungeonNormal = { 1 }` in `defaults/TriggerData.lua`, and
  the Classic map ids 30, 529 and 489 on the `BG_AV`, `BG_AB` and `BG_WSG` rows of `Z.rows` in
  `defaults/Zones.lua`. A wrong id leaves that trigger unmatched; the generic battleground row still
  matches by instance type.
- **Result:**

## P18: raid difficulty ids

- **Run:** inside Zul'Gurub or AQ20, then inside Molten Core, `/dump GetInstanceInfo()`. Smoke row F2-4
  (section 14).
- **Read:** the third and fourth returns, the difficulty id and its name.
- **Safe default:** `FOREVER_DIFFICULTY_GROUPS.raid20 = { 148, 242, 255 }` and `raid40 = { 9 }` in
  `defaults/TriggerData.lua`. A wrong id leaves that difficulty toggle unmatched. 242 and 255 are Hyjal
  Summit's only ids in the game data, added by the owner's ruling of 2026-12-31; smoke row SEED-OR-1
  (section 54) reads which one the raid answers.
- **Result:**

## P25: the flyouts

- **Run:** with the outfit window open, open Head's, Hands', Main Hand's and Ranged's flyouts, then
  `/dump CharacterHeadSlot.flyoutDirection, CharacterHandsSlot.flyoutDirection, CharacterMainHandSlot.flyoutDirection, CharacterRangedSlot.flyoutDirection, EquipmentFlyoutFrame.NavigationFrame ~= nil`.
  Smoke row F5-4 (section 17).
- **Read:** the directions were answered on 2026-11-08 (Head RIGHT, Hands LEFT, Main Hand and Ranged
  UP). Still open is the rim tint: whether the flyout's `buttonFrame.bgN` pieces and
  `NavigationFrame.BottomBackground` take the skin's `win.border` on Forever.
- **Safe default:** `rimTextures` in `modules/QuickSlots.lua` tints only the pieces that exist, each
  restored exactly when the window goes; a missing piece is skipped. The arrows follow each slot's own
  `flyoutDirection` (`foreverAnchor`).
- **Result:**

## P27: the side-tab strip's geometry

- **Run:** with the character sheet open,
  `/dump CharacterFrameModeTab6:GetSize(), CharacterFrameModeTab6:GetPoint(1), CharacterFrame.ModeTabs:GetHeight(), CharacterFrameModeTab6:IsShown()`,
  and `/dump CharacterFrameModeTab1.Icon:GetSize()`. Smoke row F5-1 (section 17).
- **Read:** tab 6's height (its width, 55, and the strip's height, 384, were answered on 2026-11-08), the
  spacing between two shown tabs, and the strip's icon size.
- **Safe default:** `MODE_TAB_W, MODE_TAB_H = 55, 55` and `MODE_TAB_GAP = 4` in `modules/Sheet.lua`,
  used only when the live tabs give no size or spacing; `SIDE_TAB_ICON_SIZE = 32` in `modules/Dock.lua`.
  A wrong value misplaces or missizes the sheet button; nothing errors.
- **Result:**
