# Known limitations

What Ka0s Outfitter Reborn does not do yet, does differently from the fork, or has not confirmed in a
client (documentation-§3, Tier 2: spilled from `ARCHITECTURE.md`). The O-numbers are the design's
open issues (§14); a row here leaves when its check passes or its owner rules.

## Translations

- **The six overlays carry only what the fork translated.** deDE, frFR, zhCN, zhTW, koKR and ruRU are
  generated from the fork's string tables by `tools/rekey-locales.lua`; a string the port rewrote or
  added has no line there and shows in English on those clients.

## Behavior changes from the fork

- **The window hides for the length of combat** (O4, C40) and comes back when combat ends if the
  character sheet is open. Its list rows hold secure buttons, so any in-combat Show, Hide or move on the
  window is a blocked action. Dialogs stay open through the suspend (O30). Recorded as deviation D2.
- **The window is docked, not movable** (D2). It follows the character sheet and has no saved
  position. If following ever fails, it parents to the sheet instead, which works but pins the sheet.
  Only test mode's alone window drags, out of combat and for that test session (smoke round 3 E3).
- **No migration** (R4). 2.0.0 starts from a fresh store: outfits, options and scripts from the old
  addon are not read. Blizzard equipment sets come back as outfits.
- **Key assignments are lost** (H11): the bindings have new names so they cannot collide with a
  legacy install.
- **No `Outfitter_*` globals** (H3, O42). FishingBuddy, ArkInventory, OutfitterFu, third-party stat
  plugins and `/script` macros that called them stop working; the public surface is
  `OutfitterReborn.API.v1`.
- **No Custom scripts** (R3). An outfit with a hand-written script has no equivalent; the shipped
  triggers cover every preset.
- **Automatic changes are per profile** (O35): on the shared Default profile, `/or auto off` affects
  every character on it.
- **Smart unequip forgets across `/reload`** (O9): a trigger that equipped an outfit before a reload
  will not remove it after one, because "did equip" is runtime state.
- **Rename no longer emits worn and removed events** (O16); no trigger relies on them.
- **A click on an empty slot, or with an item on the cursor, opens no item flyout** (owner ruling
  2026-12-13, [tusharsaxena/OutfitterReborn#4](https://github.com/tusharsaxena/OutfitterReborn/issues/4);
  review 2026-11-29 F-001). The fork forced Blizzard's flyout open on those clicks from addon code, which
  left the flyout tainted, so a later weapon swap from it in combat could be blocked. Open a flyout with
  the slot's arrow (shown beside every slot while *Show the flyout arrows and open flyouts outward* is
  on). WoW Forever's ammo slot keeps its click: it opens the addon's own ammo picker, not Blizzard's
  flyout.
- **Picking an item up from its slot opens the flyout only where the slot's arrow is shown, and only
  out of combat** (OR-CF, 2026-12-17). The click reaches Blizzard's own arrow (`modules/QuickSlots_Click.lua`,
  [taint.md](taint.md)), so with the drawer off and the Equipment Manager closed the click only picks the
  item up. While a slot is armed its arrow lights on hover, and in Retail's 8 px where the arrow overlaps
  the slot a click also picks the item up. A slot hovered at the very start of a fight, if lockdown is
  already up when `PLAYER_REGEN_DISABLED` arrives, stays armed until the fight ends: a click on it then
  opens its flyout through Blizzard's own handlers, never a blocked action.

## The character sheet and its hosts

What the round of 2026-11-05 accepted rather than fixed (smoke round 2 design G2, G3); each is a row
in [smoke-tests.md](smoke-tests.md) §12 for the owner's eye.

- **Chonky's tab row sits right-heavy.** ChonkyCharacterSheet centers its row of tab icons for its
  own count; the sheet button after the last tab makes the row about 18 px right-heavy. Accepted:
  this addon never moves another addon's tabs (and moving them would fight Chonky and risk O29).
- **The tab's Hider strip on Chonky.** The button copies Blizzard's tab, Hider strip included; Chonky's
  own extra tab draws none. Which reads better beside Chonky's tabs is the owner's call in §12.
- **The flyout gaps differ by a few pixels.** With the window open, a right-column slot's first item
  stands about 11 px from its slot (the arrow's visible 8 px plus the item frame's 3 px border); the
  left column's outward flyout reads 8 px. Both are level with their slot; the weapons' flyouts are
  Blizzard's.
- **The EllesmereUI label's face is read when it is placed.** The *Outfits* tab copies the face of
  EllesmereUI's own Equipment label each time it is placed (a sheet open, a sheet kind change), so a
  font changed in EllesmereUI shows on the next placing, not at once. Its active color is read at
  paint time, with a fallback when `EllesmereUI.ELLESMERE_GREEN` is absent.
- **The flyout's rim is near black under Ka0s Default.** While the outfit window holds Blizzard's
  equipment flyout, its rim takes the skin's window border color (smoke round 3 E1, the accepted
  deviation `DEV-SKIN-FLYOUT-TINT` in [ARCHITECTURE.md](ARCHITECTURE.md#documented-deviations)). Ka0s
  Default's border is black, so the rim reads as a dark edge rather than Blizzard's gold; the owner
  accepted that with the ruling. Another skin's border color shows as that color. The flyout is
  Blizzard's again as soon as the window closes or another window opens it.
- **Test mode's alone window cannot stand alone while parked.** A window that fell back to the sheet
  holder (following failed) cannot show without the sheet; in test mode the bar still shows the
  samples.

## Living beside the old addon

- If the old Outfitter is also loaded, both change gear: the addon warns once at login and does not
  hold its triggers (O2, owner ruling). Disable the old one.
- The old addon keeps `/outfitter`; this one answers only to `/or` and `/outfitterreborn`, so the two
  never compete for a command.
- `/or` itself has not been checked against other common addons (O3).

## Not covered

- **Warband bank.** Not scanned, so warbound items there read as missing (O19).
- **Item stats.** `GetItemStats` combined primary keys on adaptive gear are aliased by hand, and
  Spirit scores 0 on current items (O20).
- **Icon search** covers named icon sets only (O33).
- **Trinket Queue's skip-while-active rule is inactive on frFR and koKR** (F-004). Their `Use:`
  duration patterns are inherited from the fork and cannot match a real tooltip, so an active trinket
  reads as not active there. The fix waits on the client's real tooltip lines, captured by
  smoke S-04 of the 2026-11-04 review ([`reviews/2026-11-04/03_SMOKE_TESTS.md`](reviews/2026-11-04/03_SMOKE_TESTS.md));
  the patterns are not written from memory.
- **Pet trigger picker.** The trigger dialog's pet field offers None, the stored pet and the summoned
  pet, not the owned-pet list: that needs a journal walk Compat does not publish yet
  (`Compat.OwnedPets()`, due when `core/Compat.lua` splits; it is at its line budget).

## WoW Forever, step 1

The port's first step (the 2026-11-08 design, `superpowers/specs/2026-11-08-forever-port-design.md`)
makes the addon Forever-compatible; these wait for step 2 or for an open probe.

- **The ammo slot** (ruling D1, tusharsaxena/OutfitterReborn#1) is in outfits, opt-in per outfit, but
  an outfit cannot empty it (the client keeps it naming a carried type), the Equipment Manager's sets
  never hold it (probe P11), and the bank's deposit and withdraw lists leave an outfit's ammo out. It
  changes out of combat only, as every swap does. The slot's arrow, and a click on the empty slot, open
  the addon's own ammo picker (the owner's report, 2026-11-28; Blizzard's flyout lists no ammo). The
  picker cannot empty the slot either: the client keeps the slot naming a type while any of it is
  carried (`forever-quirks.md`).
- **The sheet is the player's to open** (the owner's report, 2026-11-09). Forever's CharacterFrame
  OnShow compares the player frame's secret health values, which raises when addon code opened it.
  `/or show`, the minimap menu's *Show window* and the broker menu's *Open outfit window* keep the wish and print
  *Open the character sheet to see the outfit window.*; the next sheet open brings the window. The
  broker display's left-click and the *Toggle outfit window* key open it through a secure click on the
  character micro button (#2, `taint.md`). The key's action can only change out of combat: a sheet
  opened or closed in combat leaves it stale until combat ends, so one press may close the sheet or
  print the hint instead.
- **Spell ranks** (D10, ruled 2026-12-14): the built-in form and aura triggers match every rank WoW
  Forever has in its 1.60.1 DB2 tables: *Druid: Bear Form* also fires in Dire Bear Form (9634),
  *Druid: Prowl* at ranks 2 and 3 (6783, 9913) and *Rogue: Stealth* at ranks 2 to 4 (1785 to 1787),
  each a Forever-only key in `defaults/TriggerData.lua`. The other spell-keyed triggers (Ghost Wolf,
  Feign Death, Cat, Travel and Moonkin Form, Shadowmeld) have one rank there. A rank a later Forever
  build adds is found by `wow-validate-seeds forever` and ships by the same ruling. The *Spellcast* and
  *Has Buff* lists are the player's own: they match the ids listed, so a ranked spell lists each rank
  the player wants matched.
- **No Forever seed data:** no Forever spec outfits, optimizer weights for the vanilla stats, or
  gathering and lockpicking tooltip wording beyond Retail's.
- **Spec cases on the forever kit profile** run on the mock's Retail spec lists (three or four per
  class), answered through `C_SpecializationInfo` as Forever answers; Forever's one spec per class
  (probe P1) is not modeled in the mock yet.
- **Open probes** (P14 vanilla stat keys, P17 dungeon and battleground IDs, P18 raid IDs, P25 the
  flyouts, P27 the side-tab strip's geometry): each value is coded from the inventory's best evidence,
  marked `-- PROBE Pn` at its site, and checked by a row in `smoke-tests.md` sections 14 to 18. Each
  probe's steps, safe default and the owner's `Result:` line are on [`forever-probes.md`](forever-probes.md).

## Client checks still owed

Each is a row in [smoke-tests.md](smoke-tests.md) with its pass criterion.

| # | Assumption | Fallback if it fails |
|---|---|---|
| O5 | Find Fish tracking is spellID 43308 in `C_Minimap.GetTrackingInfo` | Texture 133888 |
| O7 | `Category-enUS: Inventory` is accepted | `Misc` |
| O8 | `ToggleCharacter` from an insecure CLICK binding works in combat | The "opens when combat ends" line |
| O10 | Spec triggers on `ACTIVE_PLAYER_SPECIALIZATION_CHANGED` | A rejection shows in `/or diagnostics` |
| O11 | No `ADDON_ACTION_BLOCKED` from the window or its rows out of combat | — |
| O17 | The item, uniqueness, account-bound, usability, stats, Azerite and bank-container APIs on 12.x | A tooltip or ladder fallback per API |
| O18 | `EQUIPMENT_SETS_CHANGED` timing inside a save | Widen the ignore window, or match the set id |
| O22 | The lockpicking line's composed GlobalString | `L["Requires Lockpicking"]` (row D4) |
| O23 | `ChangeActionBarPage` in combat (Fishing) | Skipped in lockdown, retried on regen |
| O27 | Druid and rogue form spell IDs | A forms dump under `/or debug` |
| O29 | The sheet button, a tab after the Equipment Manager tab (stock) or Chonky's last tab icon, or the *Outfits* text tab above EllesmereUI's Equipment label, overlaps nothing on any of the three sheets | Move it (`NS.Sheet.ButtonAnchor`) |
| O31 | The window title fits 260 px | Shorten it |
| O34 | The Equipment Sets tooltip line | Suppression through `AddLinePreCall` |
| O38 | The title submenu with 200+ titles | — |
| O41 | `GetPrimaryTooltipInfo()` field names for the player-only "Used by outfits" gate | No line on an inventory tooltip (fails safe) |
| O44 | Equipment Manager saves in combat | Refused with a line |
| H8 | LibKa0s-Skin falls back to the client's locale font for zhCN, zhTW, koKR and ruRU | Conditional deviation row D7 |

## Frame layering

The window and the slot checkboxes take their layer from the character sheet rather than a fixed
strata, so they never poke through a window that covers the sheet. The checkboxes take the highest
strata among the sheet and its 18 slot buttons, so a sheet addon that lifts its slots (Chonky puts
them in `HIGH`) lifts the boxes too. The cost: another addon that redraws the sheet at a higher level
after the follow tick can sit over the checkboxes until the next tick re-syncs them, and a level is
capped at `LAYERS.LEVEL.MAX` (9990), under the client's ceiling.
