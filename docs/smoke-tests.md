# Smoke tests

The in-game checks no headless run can reach: real rendering, layering, taint, and client behavior
the design could not measure ahead of time (audit-review-history). The owner runs them end to end
before a release. Each row has a pass criterion, and every row can run on the 2.2.0 build; section 10 maps what the headless gate leaves unverified to the
rows that verify it. Section 11 is the sheet, window and broker round of 2026-11-04, the owner's CP4
pass; section 12 is smoke round 2 of 2026-11-05 (the sheet button, slots, flyouts, menus, the
outfit bar and test mode), the owner's CP5 pass; section 13 is smoke round 3 of 2026-11-05 (the flyout,
the sheet button's icon, the bar's options, test mode's placement and menu, the Outfit Window page),
the owner's R7 pass. Sections 14 to 18 are the WoW Forever port (2026-11-08 design): each runs on the
Forever client unless a row says Retail, and a row tagged with a probe settles a value the build took
from the inventory's best evidence (`-- PROBE Pn` at the code site); the open probes, their steps and
the owner's `Result:` lines are on [`forever-probes.md`](forever-probes.md). Section 22 is the window chrome
of the LibKa0s v1.105.0 adoption (2026-11-17): the docked test strips and the window's footer.
Section 24 is that adoption's report verbs (2026-11-18): `missing`, `zone` and `iteminfo` in the
debug console. Section 25 is the skin-defaults run (LibKa0s v1.108.0, 2026-11-20): the looks and the
tooltip lines that now follow the skin. Section 26 is the owner's feedback batch of 2026-11-24, and
section 27 its round 2: a menu's selected entry reads apart (LibKa0s v1.113.0). Section 28 is the
ForeverDB adoption (LibKa0s v1.114.0, 2026-11-25): an outfit tooltip's missing items on WoW Forever,
retired by section 29 (ISF-OR-01, 2026-11-25), where this addon stops reading ForeverDB. Section 30
is the 2026-11-29 audit and review remediation, one batched pass the owner runs before its merge.
Section 31 is the LibKa0s v1.124.0 re-vendor's adoptions (2026-12-01). Section 32 is the test and sim
mode re-look (2026-12-09): what the sample outfits now draw. Section 33 is the LibKa0s v1.130.0
re-vendor's adoptions (2026-12-09). Section 40 is the owner's ruling D10 (2026-12-14): every spell
rank on WoW Forever. Section 44 is the fade and its General > Window tab (LibKa0s#98, 2026-12-15), with Tool window scale (LibKa0s#167, 2026-12-28)
and the windows its tooltip names (LibKa0s#179, 2026-12-29).
Section 45 is the test and sim mode re-look of 2026-12-16: test mode under the fade.
Section 46 is the slot click that opens its flyout (OR-CF, 2026-12-17). Section 47 is the window
titles that read the bare name (2026-12-18). Section 48 is the frame budgets fix round (2026-12-20).
Section 49 is icon art cropped 0.08 through the library (LibKa0s v1.138.0, 2026-12-22). Section 50 is
the test and sim mode re-look of 2026-12-26: the outfit window's list after test mode. Section 51 is
that re-look of 2026-12-30: test mode's full and empty states. Sections 52 to 55 are the pre-release
run of 2026-12-31: its fixes, the settings review, the seed re-validation and the debug log. The Release
load check is the release build loading clean on each client (releasing-§2.B7).

## Sign-off

| Date | Build | Result |
|---|---|---|
| — | — | Not run yet. The headless gate is green at P5 (`docs/automated-tests/`, newest bundle); the first full pass is before the 2.0.0 tag |
| 2026-11-24 | Retail and WoW Forever | PASS (owner, 2026-11-24): S6 on Retail, and section 25's SD1 to SD12 on both clients |
| 2026-11-25 | Retail and WoW Forever | PASS (owner, 2026-11-25): section 28's SEEDS-OR-1 and SEEDS-OR-2 on WoW Forever, and SEEDS-OR-3 on Retail |
| 2026-12-10 | Retail and WoW Forever | PASS (owner-marked 2026-12-10): S2, RB3, RT1, R3S4 and R3W1; section 32's TSM-OR-1 to TSM-OR-5 (TSM-OR-4 on WoW Forever); section 33's SM-RV130-OR-1 to SM-RV130-OR-3 |

## How to run it

- Install the build as `Interface\AddOns\OutfitterReborn\`, with the old `Outfitter` folder **disabled**
  unless a row says otherwise.
- Use a character with a few equipment sets, a profession, and access to a battleground queue.
- Turn on `/or debug on` before starting and keep the console open; copy it into the result of any
  failed row.
- Note the client build in the Sign-off row.

## 1. Load and identity

| # | Check | Pass when |
|---|---|---|
| L1 | Log in | No Lua error; nothing is printed except the first-run skin picker on a new profile |
| L2 | The AddOns list | The entry reads **Ka0s Outfitter Reborn** with the 128 px logo; Category is accepted (O7) |
| L3 | `/or version` and `/outfitterreborn version` | Both print `[OR]` and `2.2.0` |
| L4 | `/reload` | No error; settings kept |

## 2. Settings panel

| # | Check | Pass when |
|---|---|---|
| S1 | Settings → AddOns → Ka0s Outfitter Reborn | The landing page shows the logo, the notes, the command list and the credits line |
| S2 | General (settings rework 2026-12-09: rewritten; Result: pass (owner-marked 2026-12-10)) | Tabs in order: Master controls, Behavior, Window (added 2026-12-15, after that pass; checked in section 44), Skin, Keybindings. Behavior shows the *Tooltips* heading and its two rows, then *Outfit changes* and its four, then *Delete all outfits…* last, under *Outfit changes* |
| S3 | Master controls | Every row reads and writes; Reset all asks first, and resets the profile only |
| S4 | Skin | Choosing a skin repaints the panel; the choice survives `/reload` |
| S5 | Keybindings | The Toggle outfit window binding is listed first under the addon's own header, then Toggle outfit bar |
| S6 | Profiles | The note above AceDBOptions says outfits are per character; switching profiles applies the new profile's skin. The outfits note shows on no other addon's Profiles page (Aura Master's, say; owner report 2026-11-22) |
| S7 | Outfit Bar | Every row reacts at once on the bar |

## 3. Launcher, key bindings and slash

| # | Check | Pass when |
|---|---|---|
| K1 | Minimap button left-click | Opens the settings panel |
| K2 | Minimap button right-click | The library menu: Enabled, Locked, Test mode, Show window, Open settings, Open skin selector |
| K3 | Minimap button tooltip | The brand and "Current outfit: …" |
| K4 | `/or` and `/or help` | The command list, with the alias line |
| K5 | `/or disable`, then a feature verb | The one disabled line; `/or enable` restores |
| K6 | Show window key, out of combat and in combat | Toggles the window, and from combat prints that it opens when combat ends (O8) |
| K7 | `/or wear [combat] A; B` | Wears B out of combat and A in combat |

## 4. Debug, diagnostics and performance

| # | Check | Pass when |
|---|---|---|
| D1 | `/or debug on`, `/or debug` | The console opens with one Init line (brand, version, schema, profile, outfit counts) |
| D2 | `/or diagnostics` | The report is appended, with the brand in both markers, the addon's ten sections (identity, settings, state, worn, outfits, zone, equip, bindings, rejected, timing), and no error | pass (the owner's word, 2027-01-01) |
| D3 | `/or diagnostics` while disabled | Still runs |
| D4 | `/or perf start`, `measure a`, a fight, `measure b`, a fight, `finish`, `/reload`, `report` | A report and one JSON line |

## 5. The outfit window and the sheet

| # | Check | Pass when |
|---|---|---|
| W1 | Open the character sheet, click the sheet button | The window docks to the right of the sheet and follows it when the sheet moves |
| W2 | Raise another window over the sheet | It covers the outfit window and the slot checkboxes too |
| W3 | Enter combat with the window open | It hides at once; no `ADDON_ACTION_BLOCKED`; it returns when combat ends (O4, O11) |
| W4 | Escape | Closes the window |
| W5 | Slot checkboxes | Beat the item buttons and any addon drawing over them; tri-state works |
| W6 | The sheet button | Shows on the stock sheet, sits after the Equipment Manager tab, matches the tab icons' size and overlaps nothing; S1 to S3 check each sheet (O29) |
| W7 | The window title | Fits (O31) |
| W8 | In combat with the window gone: change an outfit from the bar, press a wear key, rebind a key on the Keybindings tab | The wear follows the client's combat rules; the window's secure rows are not rebuilt until combat ends; a binding change in combat is refused or waits, never half-applied; no `ADDON_ACTION_BLOCKED` appears (O11) |
| W9 | The icon browser's search (Change icon...); the Title submenu on a character with 200+ titles | Search on Recommended and Equipped and bags finds icons by item or trigger name, on Game icons by texture id; the submenu opens in 30-row chunks with "More" and stays usable (O38) |

## 6. Wearing and triggers

| # | Check | Pass when |
|---|---|---|
| T1 | Wear a Complete outfit, then an Accessory, then remove it | The Complete outfit's items come back |
| T2 | `/reload` with an Accessory worn | The stack is restored |
| T3 | Fishing, a gathering node, riding, swimming | Each trigger wears and removes its outfit |
| T4 | Enter a battleground and an arena | The map's outfit is worn over the generic one; `/or zone` shows the map ID and the active ids |
| T5 | Druid forms, rogue stealth, a spec change | Each trigger fires (O10, O27) |
| T6 | A lockbox tooltip | LOCKPICKING fires (O22, row D4) |
| T7 | Find Fish tracking | FISHING's tracking restore works (O5) |
| T8 | An error inside a trigger | Updates keep working afterward; `/or zone` reports no stuck bracket |
| T9 | Blizzard equipment sets | Each shows as an outfit, a save from the addon appears in the Equipment Manager (O18), and a save is refused in combat (O44) |
| T10 | Wear an outfit that holds two unique-equipped items of one family (two of the same unique ring or trinket, or past an equipped-limit category's count) | The outfit is worn in full with no "unique-equipped" error; if the client still refuses one item, the rest is worn, the error does not repeat on every update, and `/or zone` shows no stuck bracket (O17 uniqueness shape) |
| T11 | Fishing with a pole outfit, entering combat with Fishing worn | The action bar page change is skipped in combat and applied when combat ends (O23) |
| T12 | A boss encounter (a raid or dungeon boss) with triggers on and `/or debug on` | No Lua error while health, power, auras or item links read as secret values; a trigger that needs one holds its outfit instead of flapping; `/or diagnostics` after the fight shows no stuck bracket |
| T13 | A potion or trinket with a use duration | The duration the addon reads matches the tooltip; record the item and the client build when it does not (O15) |

## 7. Bar, bank, tooltips and quick slots

| # | Check | Pass when |
|---|---|---|
| B1 | Show the outfit bar; drag it by its header; lock; vertical | Position saved; opacity in combat applies |
| B2 | Test mode | The bar and the window fill with sample outfits under a Test mode strip each; nothing is worn |
| B3 | Bank open: deposit, withdraw, `missing` | Items move; the missing list (in the debug console since RP1) is right |
| B4 | An item's tooltip | Lists the outfits that use it; comparisons draw (O34, O41) |
| B5 | Click a slot's arrow (since #4 a click on the slot itself opens nothing) | The flyout opens, sorted |
| B6 | With Pawn, then WeightsWatcher, loaded: open Rebuild (optimize) and pick each addon's stat category | Pawn lists one stat per visible scale and WeightsWatcher one per active weight; values match the addon's own tooltip; hiding a Pawn scale removes it the next time the list opens; nothing errors without either addon |

## 8. Locales and coexistence

| # | Check | Pass when |
|---|---|---|
| X1 | A zhCN, zhTW, koKR and ruRU client | Text renders in the skin's face, or the D7 row is written (H8) |
| X2 | The old Outfitter enabled too | One warning at login; `/or diagnostics` reports it |
| X3 | Common addons that register slash commands (e.g. a bag addon, a raid tool) | `/or` reaches this addon; record any collision (O3) |
| X4 | `/or diagnostics` after login | The O17 client APIs (uniqueness, warbound, usability, item stats, Azerite, bank container) answer, or their tooltip or ladder fallback is the one in use |

## 9. The skin switch

The same surfaces `tests/skin_surfaces.lua` declares for the headless skin-switch suite (design §9.5),
checked by eye in the client.

| # | Check | Pass when |
|---|---|---|
| SK1 | Open the window with an outfit selected, the outfit bar, the icon browser, and each dialog in turn (outfit, trigger with a field of each type, rebuild, the optimize progress); switch the skin from the Skin tab | Every one repaints at once with no `/reload`: the window and its scroll bar, a category, outfit and item row, the slot checkboxes in all three states and their accent edge, the footer buttons, the dialogs and their error line, the icon browser, the bar with its header band, labels, a button, its edge and its worn mark, and the test strips. The sheet button does **not** change: it wears the sheet's own tab (deviation `DEV-SKIN-SHEET-BUTTON`) |
| SK2 | Hover an item that an outfit holds, with comparisons on | The compare tooltips wear the skin; the stock comparison tooltips beside them keep Blizzard's look |
| SK3 | The character sheet under each skin | The sheet itself keeps Blizzard's look; only this addon's frames change |
| SK4 | Item icons in the list, the icon browser and the bar | Cropped with no art border showing; a 1 px edge in the window, in the icon browser and on the bar (the window outline: the bar always draws a window background) |
| SK5 | A dialog open over the window, then Escape twice | The dialog closes first, then the window |
| SK6 | Another addon moves the character sheet with the window open | The sheet still moves, and the window follows it |
| SK7 | Under Ka0s Default and one other skin, hover each title-bar control: the window's gear and close, the bar's lock, gear and close, each dialog's close (LibKa0s v1.105.0 smoke round 1, rulings 3 and 4; AD-86-OR) | Each shows a tooltip above it (below only at the screen's top edge) in the skin's tooltip title color: "Open settings", "Lock or unlock the outfit bar" with its second line, "Close"; at rest every control, the X included, draws the skin's icon color; under the pointer the gears and the lock take the link color and the X turns red |
| HB1 | Open the outfit window; look at its header, then click the gear (AD-86-OR) | Left to right at the top right: the gear, then the X, both the same size, evenly spaced, the X near the corner. The gear opens the Ka0s Outfitter Reborn settings and the window stays where it is; the X still closes the window |
| HB2 | Show the outfit bar (`/or bar show`); look at its header, then click its gear; click the lock twice (AD-86-OR) | Left to right at the band's right end: the lock, a gear, the X, evenly spaced, none overlapping the *Outfits* title, also on a bar holding a single outfit. The gear opens the settings on the Outfit Bar page. The lock still toggles (closed and open art) and the X still hides the bar; dragging the band left of the lock still moves an unlocked bar |
| HB3 | Open each dialog (an outfit's *Rename...*, *Trigger settings...*, a rebuild, an optimize) and look at its header (AD-86-OR) | Only the X sits at the top right, near the corner, with no gear (the dialogs opt out of settings); it closes the dialog and discards its edits, as before; on the optimize's progress dialog the X cancels the running search |

## 10. What the headless run cannot reach

The headless gate (design §13 step 11) mocks the client, so it proves the logic and leaves these to
this list. Each is checked by the rows named beside it; an O-number is a design §14 open issue marked
"client check", also listed in [known-limitations.md](known-limitations.md).

| Unverified headless | Why the harness cannot reach it | Rows |
|---|---|---|
| Real equips | The mock moves items by the plan; the client's swap timing, item locks and bag-full refusals are its own | T1, T2, T3, T10 |
| The unique-equip error path | The mock ranks unique keys from captured fixtures; the client's error and `GetItemUniquenessByID`'s 12.x shape are not mocked (O17) | T10, X4 |
| Docked layout, anchoring and strata against real CharacterFrame children | The layer mock records levels; it cannot see Blizzard's or another addon's frames redrawn over the sheet (O29, O31) | W1, W2, W5, W6, W7, SK6, ST1-ST9, EU1-EU7, CH1-CH7, WC1-WC3, RS1-RS5, RE1-RE5, RC1-RC5 |
| EllesmereUI's and ChonkyCharacterSheet's live frames | The harness stands in for the frames their sources build; their timing and their own hooks are theirs | EU1-EU7, CH1-CH7, RE1-RE5, RC1-RC5 |
| The outward drawer against Blizzard's flyout | The flyout is a recorded stand-in; the real arrow, flyout and hosts that share it are the client's | ST6-ST9, EU6, EU7, CH7, RS4, RS5, RE5, RC5 |
| How the host-matched sheet button and the bar's window look are drawn | The harness records textures, coords and colors, never the pixels; whether a tab reads like its neighbors is the eye's | RS1, RS2, RE1, RE2, RC1, RC2, RB2-RB8 |
| Cascading menus on a real screen | Screen edges, the client's menu and the strata of what a row opens are the client's | RM1-RM4 |
| Test mode's alone window | The stock sheet's spot and the UI scale are the client's | RT1-RT5 |
| Broker displays | LibDataBroker's object is real; how a display draws its text, icon tint, menu and tooltip is the display's | BR1-BR6 |
| The combat hide and restore of the window | Lockdown is a flag in the mock; implicit protection of the rows is assumed worst-case (O4, O11) | W3 |
| Refusals of secure rows and bindings in combat | The client's `ADDON_ACTION_BLOCKED` and binding protection are not emulated (O8, O11, O44) | K6, W8, T9 |
| Escape ordering | `UISpecialFrames` order is the client's | W4, SK5 |
| CJK and Cyrillic in skin faces | Glyph coverage is the font file's; the harness checks paths, not rendering (H8) | X1 |
| Pawn and WeightsWatcher live | Their globals are stubbed; the live scale and weight tables are theirs | B6 |
| Secret-value windows in an encounter | The harness seals values on demand; which reads the client seals, and when, is its own | T12 |
| O5 Find Fish tracking | `C_Minimap.GetTrackingInfo` IDs | T7 |
| O7 Category accepted | The AddOns list | L2 |
| O10 Spec event name on 12.x | Event delivery | T5 |
| O15 Item use-duration text | Tooltip text | T13 |
| O17 Client API shapes | The 12.x APIs | T10, X4 |
| O18 `EQUIPMENT_SETS_CHANGED` timing | Event timing inside a save | T9 |
| O22 Lockpicking line text | GlobalStrings | T6 |
| O23 `ChangeActionBarPage` in combat | Protection | T11 |
| O27 Druid and rogue form spell IDs | Spell IDs | T5 |
| O33 Icon search sources | `GetMacroIcons` on 120105 | W9 |
| O34 The Equipment Sets tooltip line | Tooltip data lines | B4 |
| O38 Title submenu with 200+ titles | Usability | W9 |
| O41 `GetPrimaryTooltipInfo()` field names | Tooltip info | B4 |
| O3 `/or` collision | Other addons | X3 |
| A selected entry's color on a real screen | The paint recorder proves the token per skin; whether the selected row reads apart at a glance is the eye's (skinning-§4) | MS1-MS4 |

## 11. Sheet, window and broker (2026-11-04)

The sheet and window feedback round (design
[2026-11-04](superpowers/specs/2026-11-04-sheet-and-window-feedback-design.md), G1 to G10), the owner's
CP4 pass. Sections 11.1 to 11.3 are one pass per sheet; play each in its own session so that only
that sheet's addon is enabled. Sections 11.4 and 11.5 run once, on any sheet.

Since section 12 (2026-11-05), the sheet button wears the host sheet's own tab and its icon is the
chest-armor icon (132724), the arrows show on every slot only while the window is open (otherwise
Blizzard's rule holds: only with the Equipment Manager pane), and a flyout's first item lines up with
its slot. The rows below are worded for the current build; where a look differs, section 12 is the
check.

Before each sheet pass:

- `/reload` with only that sheet's addon enabled: none for 11.1; **EllesmereUI** and
  **EllesmereUIBlizzardSkin** for 11.2; **ChonkyCharacterSheet** for 11.3.
- Have at least one outfit, so a row can be selected, and an item in the bags for a head or a
  shoulder slot, so a left-column flyout has something to list.
- `/fstack` names the frame under the cursor. A button reads `OutfitterRebornSheetButton`, the
  window `OutfitterRebornWindow`.

### 11.1 The stock sheet

| # | Do | See |
|---|---|---|
| ST1 | Press `C` to open the sheet on the Character tab | Three square tab icons at the top right of the character pane (stats, titles, Equipment Manager), then the outfit tab just to the right of the Equipment Manager one, the same size (its look: RS1); on the stock sheet the button was missing before this round. It is not next to the close X |
| ST2 | Hover the outfit tab, click it, click it again | The tooltip reads *Toggle the Outfitter window*; the first click opens the outfit window, the second closes it |
| ST3 | Open the window, then pick the Reputation tab, the Currency tab, then Character again | The outfit tab and the window leave with the Character pane and both come back with it |
| ST4 | Window open: compare the window's top and left edges with the sheet's; if a mover addon is loaded, drag the sheet | The window's top is level with the sheet's top edge, no 30 px drop, and its left edge touches the sheet's right edge; a dragged sheet takes the window with it |
| ST5 | Select an outfit in the window and look at the slot boxes | Small boxes (14 px, about half the old size): the left column's on each slot's top-right corner, the right column's on the top-left, the main hand's on the top-right and the off-hand's on the top-left. Each item's icon stays readable |
| ST6 | Window open: hover the Head slot and click its arrow; then the Hands slot's; then the Main Hand's | Head: the arrow sits on the slot's left side, pointing left, and the flyout opens to the left of the slot, over the empty space, not over the right column. Hands: arrow on the right, flyout to the right, as Blizzard has it. Main Hand: arrow below, flyout downward, as Blizzard has it. No `ADDON_ACTION_BLOCKED` |
| ST7 | Close the window with the sheet still open, then open the Head slot's flyout | Blizzard's drawer: the arrow on the slot's right, the flyout opening right |
| ST8 | Open the window, close the sheet with `C`, reopen the sheet (the window stays shut), open the Head slot's flyout | Blizzard's drawer again; nothing is left mirrored |
| ST9 | Open the Item Upgrade frame (an upgrade NPC) and open its item flyout, with and without the outfit window open | Its flyout opens where Blizzard puts it in both cases |

### 11.2 EllesmereUI

Its Character Sheet skin must be on (EllesmereUI options: *Blizzard skin*, the themed character sheet).
With it off, the sheet is the stock one and section 11.1 applies.

| # | Do | See |
|---|---|---|
| EU1 | In a fresh session, press `C` for the first time | The text tabs Character, Titles, Equipment at the top; the *Outfits* text tab sits directly above **Equipment** (RE1), not over the close X. It is there on this first open, not only on the second |
| EU2 | Close and reopen the sheet; then `/reload` and open it again | The button keeps its place above Equipment each time |
| EU3 | Open the window; pick Reputation, then Currency, then Character | The *Outfits* tab and the window leave with the Character tab and come back with it; on Reputation and Currency no *Outfits* tab floats over the tab strip |
| EU4 | Window open: compare its top and left edges with EllesmereUI's sheet frame; move the sheet | Top flush with the sheet's top, left edge on the sheet's right edge, and it follows the sheet |
| EU5 | Select an outfit | The small boxes sit on the same corners as on the stock sheet (left column top-right, right column top-left, main hand top-right, off-hand top-left), over EllesmereUI's square slot art, not under it |
| EU6 | Window open: open the Head, Hands and Main Hand flyouts | Head opens left with the arrow on its left, in EllesmereUI's flat flyout skin; Hands opens right, Main Hand down. The skin and our position both hold: the flyout is flat **and** on the left |
| EU7 | Close the window, open the Head flyout; then turn on EllesmereUI's *Hide Slot Flyout Arrows*, open the window and hover a left-column slot | Window closed: Blizzard's place (arrow right, opening right). Arrows hidden: no arrow is shown in either place, and a modified hover still opens the flyout on the left while the window is open |

### 11.3 ChonkyCharacterSheet

| # | Do | See |
|---|---|---|
| CH1 | Out of combat, press `C` | Chonky's wide sheet with its row of tab icons above the item-level readout; the outfit tab sits right after the last tab icon, the same size, in the same tab art (RC1) |
| CH2 | Enter combat (a training dummy), leave it, then open the sheet for the first time in a fresh session; repeat with a Mythic+ key running if one is at hand | While Chonky has not built its backdrop yet the button sits after the stock Equipment Manager tab; once Chonky's sheet shows, it is after Chonky's last tab icon. It never sits on the close X |
| CH3 | Pick Reputation, Currency, then Character, with the window open | The button and the window leave with the Character tab and come back with it |
| CH4 | Window open, Chonky's side panels all closed | The window's top is flush with Chonky's sheet top (its dark backdrop, not Blizzard's smaller frame) and its left edge touches the backdrop's right edge |
| CH5 | Open each Chonky side panel in turn: stats, Mythic+, raid, GearFinder; close each | With a panel open the window moves right so its left edge touches that panel's right edge; with two open, the rightmost one's; closing the panel brings the window back to the sheet's edge within a moment |
| CH6 | Change Chonky's Mythic+ panel scale, open that panel | The window still sits on the panel's right edge, not inside or past it |
| CH7 | Select an outfit; open the Head, Hands and Main Hand flyouts with the window open, then with it closed | The small boxes on the same corners as the stock sheet; window open: Head's drawer opens left, Hands right, Main Hand down; window closed: all Blizzard's. No `ADDON_ACTION_BLOCKED` |

### 11.4 Window chrome, rows and icons (any sheet)

| # | Do | See |
|---|---|---|
| WC1 | Look at the window's header; click the X | An X sits beside the gear and closes the window. The gear, the scroll buttons and the New outfit mark are flat, with no bevel; New outfit… and Slots: All / None keep their button frames |
| WC2 | Look at an outfit row, then click its Equipment Manager icon twice | Left to right: worn box, outfit icon, Equipment Manager icon, name, then the lightning and the gear at the right edge, all flat. The EM icon is full color for an outfit in the Equipment Manager and dimmed otherwise; each click toggles it, selected or not (R3M2), and the sheet's Equipment Manager list gains and loses the set |
| WC3 | Find an outfit with no icon and no trigger (make a new empty one) | Its icon is the game's chest-armor icon (132724), untinted and cropped like an item's. An outfit with an item's icon shows it edged and cropped like an item. The outfit bar and the broker object (11.5) show the same icons |
| WC4 | On a native outfit, gear menu, *Change icon…*: visit Recommended, Equipped and bags, Game icons, Glyphs; type in the search; pick a glyph with a color and Choose; then reopen and Cancel | There is no Markers tab. Search filters the open tab. The chosen glyph shows in its color on the row, on the bar and on the broker object; Cancel changes nothing |
| WC5 | On an Equipment Manager outfit: Change icon… pick a glyph; then a game icon; then *Outfitter chooses* | Glyph: the row, bar and broker show it, while the sheet's Equipment Manager list keeps the set's own icon. Game icon: it becomes the set's icon there too. Outfitter chooses: back to the trigger's icon, else an item's |

### 11.5 The Outfits broker

Needs a broker display (Titan Panel, ChocolateBar, Bazooka or similar).

| # | Do | See |
|---|---|---|
| BR1 | Add *Ka0s Outfitter Reborn: Outfits* to the display; wear an outfit, then take it off | The text is the worn outfit's name with its icon; with none worn, the brand with the chest-armor icon, untinted. The minimap still has one Outfitter Reborn button |
| BR2 | Left-click it | A menu: the brand as the title, *Open outfit window*, *Automatic changes* with a tick when on, then each category with its visible outfits, each with its icon and a tick when worn. An outfit with missing items reads red, a banked one blue. Hidden outfits are not listed |
| BR3 | In the menu: click an Accessory, click it again, then click a Complete outfit other than the worn one | The Accessory goes on and gets its tick; it comes off; the new Complete outfit goes on and the old one's tick goes. The menu stays open throughout |
| BR4 | Shift-click an outfit; then click *Open outfit window*, once with the window shut and once with it open | Shift-click closes the menu and the set-current prompt asks. Open outfit window opens the sheet and the window when shut, and leaves them open when they already are; it never closes either |
| BR5 | Right-click the object; hover it | Right-click toggles the window. The tooltip shows the brand, the current outfit and both click hints |
| BR6 | `/or disable`, look at the object and open its menu; `/or enable` | Disabled: the text is the brand; the outfit rows and Open outfit window are grayed and a click prints the one refusal line; Automatic changes still toggles. Enabled: everything is back |

## 12. Smoke round 2 (2026-11-05)

The smoke round 2 pass (design
[2026-11-05](superpowers/specs/2026-11-05-smoke-round-2-design.md), G1 to G7, D1 to D10), the owner's
CP5 pass. Sections 12.1 to 12.3 are one pass per sheet, set up as section 11's are (one sheet addon
enabled per session, at least one outfit, a head or shoulder item and a hands or ring item in the
bags). Sections 12.4 to 12.7 run once, on any sheet. `/fstack` names what is under the cursor:
`OutfitterRebornSheetButton`, `OutfitterRebornWindow`, `OutfitterRebornBar`.

### 12.1 The stock sheet

| # | Do | See |
|---|---|---|
| RS1 | Press `C`; look at the tab row at the top right of the character pane, then hover each tab | After the Equipment Manager tab, a fourth tab drawn exactly like the three beside it: the same 33x35 size, the same dark tab background and the strip under it, its bottom on the same line, and the chest-armor icon inside. Hovering it lights it as hovering a Blizzard tab does. It overlaps nothing |
| RS2 | Click the outfit tab; click it again | Window open: the tab looks selected, as a selected Blizzard tab does (the lighter background, no strip, no hover light). Window closed: it is back to unselected. Blizzard's own tabs keep their own selection throughout |
| RS3 | Open the window and select an outfit | A box on every one of the 18 slots, visible at a glance: 14 px, with an edge in the skin's accent, over each item's icon and not under it |
| RS4 | Window open: look at every slot; close the window; open the window, click the Equipment Manager tab, then the stats tab | Window open: a flyout arrow on every slot, the weapons' included (left column on the slot's left, pointing left; right column on its right; weapons below). Window closed: no arrows. Leaving the Equipment Manager tab with the window open: the arrows stay |
| RS5 | Window open: open the Head flyout, then the Hands flyout, then the Main Hand flyout; close the window and open the Head flyout again (click it while holding an item, or with the slot empty) | Head: opens to the left, its first item level with the slot (same top), 8 px of arrow between them. Hands: opens to the right, first item level with the slot, about 11 px away. Main Hand: opens downward where Blizzard puts it. Window closed: Blizzard's place. No `ADDON_ACTION_BLOCKED` |

### 12.2 EllesmereUI

Its Character Sheet skin must be on, as in section 11.2.

| # | Do | See |
|---|---|---|
| RE1 | In a fresh session, press `C`; look at the text tabs, then hover the *Outfits* label | An *Outfits* text tab stacked directly above **Equipment** and centered on it: the same face and size (10) as Character, Titles and Equipment, no background, no border, white at about 60 % at rest and full white on hover, as its neighbors are. It is there on the first open |
| RE2 | Click *Outfits*; click it again; with the window open change EllesmereUI's accent color | Window open: the label in EllesmereUI's accent (green by default), as the selected text tab is drawn; closed: back to dim white. After an accent change the label takes the new accent on its next paint (hover it or reopen the window) |
| RE3 | Change EllesmereUI's font, then close and reopen the sheet | The *Outfits* label takes the new face once the sheet reopens (it copies the face when it is placed, a known limitation) |
| RE4 | Open the window and select an outfit | The boxes show on every slot, over EllesmereUI's square slot art, with the accent edge |
| RE5 | Window open: look at every slot, then open the Head, Hands and Main Hand flyouts; then turn on EllesmereUI's *Hide Slot Flyout Arrows* and look again | Arrows on every slot while the window is open; Head opens left and Hands right, each first item level with its slot, in EllesmereUI's flat flyout skin; Main Hand down, untouched. With *Hide Slot Flyout Arrows* on: no arrow anywhere, and a modified hover still opens a flyout where described |

### 12.3 ChonkyCharacterSheet

| # | Do | See |
|---|---|---|
| RC1 | Out of combat, press `C`; look at Chonky's tab row | The outfit tab right after the last tab icon, in the same tab art and size. The row sits about 18 px right-heavy (accepted: Chonky centers its row for its own tabs, and this addon never moves them) |
| RC2 | Look closely at the strip under the tabs: Blizzard's tabs, Chonky's purple transmog tab at the left, and the outfit tab | The outfit tab carries Blizzard's Hider strip under it; Chonky's own extra tab has none. **Owner to judge** which reads better; record the call (keep the strip, or drop it on Chonky) |
| RC3 | Click the outfit tab; click it again | Selected while the window is open, unselected after, as on stock |
| RC4 | Open the window and select an outfit; open and close Chonky's stats, Mythic+, raid and GearFinder panels | The boxes are visible on every slot (before this round Chonky's slots, in a higher strata, covered them) and stay visible with a panel open; `/fstack` over a slot names the box above the slot button |
| RC5 | Window open: look at every slot; open the Head, Hands and Main Hand flyouts; close the window | As RS4 and RS5: arrows on every slot while the window is open, the left column opening left and the right column right, each first item level with its slot, Main Hand untouched; window closed: no arrows, Blizzard's place. No `ADDON_ACTION_BLOCKED` |

### 12.4 Icons and the window header (any sheet)

| # | Do | See |
|---|---|---|
| RI1 | Make a new empty outfit; show the bar; with nothing worn, look at the Outfits broker object | The outfit's icon is the game's chest-armor icon (132724), untinted and cropped like an item icon, on its row and its bar button. The broker shows the brand with the same icon, untinted. No gold coat hanger anywhere |
| RI2 | On a character with the seeded spec outfits (a new character, or after `/or deleteall`): look at each spec outfit; on one, *Change icon...*, pick a game icon, then reopen and pick *Outfitter chooses* | Each spec outfit shows its specialization's icon. The picked icon replaces it; *Outfitter chooses* brings the spec icon back. An Equipment Manager outfit keeps its set's icon |
| RG1 | Look at the window's header; hover the gear, then the X | The gear and the X are drawn at the same size and the same tint at rest, and both brighten the same way on hover. The gear still opens the settings |

### 12.5 Cascading menus (any sheet)

| # | Do | See |
|---|---|---|
| RM1 | Right-click an outfit; hover *Automation*, then a category; then hover *Key binding* | Each submenu opens beside its row, and every parent stays drawn. Hovering *Key binding* closes the Automation levels and opens its own |
| RM2 | Drag the outfit bar to the right edge of the screen; right-click a bar button and open *Automation*, then a category | Near the right edge a submenu opens to the left of its parent instead, and every level stays fully on screen |
| RM3 | In the menu: pick *Outfit 3* under *Key binding*; pick a title under *Title*; pick a trigger with no settings (no "..."); toggle *Show in outfit bar* and *Turn trigger off* | The menu stays open after each: the tick moves to the new choice, the key's old holder is renamed, and the parent row's label follows (*Automation:* the new trigger) |
| RM4 | In the menu, in turn: *Rename...*, *Delete*, *Update to current items*, *Rebuild for...*, *Trigger settings...*, *Change icon...*, a trigger with settings ("..."), and with the bank open a *Bank* move; then open a menu and click outside every level | Each closes every level, and the dialog, popup or window it opens is on top, never under a menu. A click outside closes them all; a click inside any level does not. Right-clicking a bar button, then `/or bar hide`, closes that menu; a menu the window opened stays when the bar hides |

### 12.6 The outfit bar (any sheet)

| # | Do | See |
|---|---|---|
| RB1 | With test mode off, `/or bar show`, `/or bar hide`, `/or bar toggle` twice, `/or bar`, `/or bar foo`; bind *Toggle outfit bar* and press it; click the bar header's X | Show and hide do; toggle and the bare verb flip it; `foo` prints *bar takes show, hide or toggle*. The key flips it. The X hides it and *Show outfit bar* unticks on the Outfit Bar page |
| RB2 | Look at the bar; drag it by its header; click the header's lock, try to drag; right-click the header | A Ka0s window: the skin's background, edge and title band, *Outfits* on the left of the band, a lock and an X on the right, each category's row labeled (*Complete outfits*, *Accessories*). The header drags it. Locked, it does not move and *Lock frame* on General → Master controls is ticked. The right-click opens the Outfit Bar page. There is no separate handle above the bar |
| RB3 (Result: pass (owner-marked 2026-12-10)) | Outfit Bar → Icons → Size and highlight: each *Worn outfit highlight* value while wearing an outfit; Outfit Bar → General: *Opacity in combat* at 50 % and fight; *Reset position* there and on Master controls | Mark and border: the corner check and an accent edge; Corner mark and Border: one each; None: neither. In combat the bar draws at half its opacity. Both Reset buttons put the bar back at its start |
| RB4 | Layout: *Vertical layout*; *Maximum icons per line* 2; *Padding* 0 then 20; *Spacing* 0 then 20; each *growth direction*; with both on *Automatic*, drag the bar to each screen corner and add an outfit | Vertical stands each category in a column; 2 wraps every two icons; padding and spacing move as named; an explicit direction grows that way and a drag never makes the bar jump or flip; on Automatic the bar grows away from the nearest screen edges | pass (the owner's word, 2027-01-01) |
| RB5 | Icons: *Icon size* 16, then 64; the Border block with *Use the skin's border* and *Use the skin's color* off: show off and on, a style, a thickness, a color, *Use class color* | Every icon resizes and the bar fits them. With the skin's border and color on the edge is the skin's window icon outline; off, each Border row changes it as named |
| RB6 | Labels: *Show category labels* off and on; the Font block: face, size, outline, shadow, color and *Use class color*, each with its *Use the skin's ...* companion off; then the vertical layout | Each part changes as named only with its companion off; off, the labels go and the rows close up. Vertical: each label sits over its column, truncated to its width |
| RB7 | (Superseded by R3B2: *Show background* is gone.) Frame: *Show background* off and on; *Use the skin's background* off, then a *Background color*, *Use class color*, and the Border block | Background off: no chrome, the buttons alone. Skin's background off: the bar draws in the picked color with the picked border; on, it is a Ka0s window again |
| RB8 | Switch the skin with the bar showing | The band, the background, the edges, the labels and the worn highlight all repaint at once |

### 12.7 Test mode (any sheet)

| # | Do | See |
|---|---|---|
| RT1 (Result: pass (owner-marked 2026-12-10)) | With the character sheet closed, `/or test` | The outfit window shows **alone**, where it sits beside a stock character sheet, with *Test mode: sample outfits, nothing equipped* under its title. Seven samples: one worn (its box ticked), one with a trigger (the lightning), one with a spec icon (the default icon on WoW Forever), one in the Equipment Manager (its mark), one red for missing items with the default icon, one with a dimmed lightning and *(Disabled)* after its name, and one in the banked color with a colored shirt glyph; no item sections. The bar shows the samples under its band with its own strip, and drags for the session as R3T1 to R3T3 say |
| RT2 | Click each sample, its worn box, its EM mark, its gear; hover it; try *New outfit...*; open the sheet and look at the slots | Nothing is worn and nothing changes (the worn box keeps its drawn state); the tooltip says *Sample outfit (test mode). Nothing is equipped.*; *New outfit...* is disabled; no sample is selected, so no slot box and no *Slots* button shows |
| RT3 | Press `C`, then `C` again | The sheet opens and the window docks beside it as usual, still with the samples and the strip; closing the sheet puts it back alone |
| RT4 | Click the window's X; open the sheet; click the outfit tab; close everything and press Escape on the alone window in a new test session (`/or test` twice) | The X hides it and test mode stays on (the bar keeps its strip; the minimap menu's *Test mode* is ticked). Opening the sheet does not bring it back; the outfit tab does, docked. Escape hides it the same way |
| RT5 | With test mode on and the window alone, attack a training dummy | Test mode ends with one chat line, the alone window goes before combat locks it, and the bar shows real outfits again. `/or test` in combat refuses with a line |
| RT6 | With *Show outfit bar* ticked, `/or test`; click the bar header's X; `/or bar show`; `/or bar hide`; press *Toggle outfit bar* twice; `/or test` to end it; then untick *Show outfit bar* and repeat with a fresh `/or test` and `/or bar hide` | In test mode each hide puts the bar away for that test session only: test mode stays on, *Show outfit bar* stays ticked, and the slash words print *Outfit bar hidden (shown) for this test session*. Show and the key bring it back. When test mode ends the bar is back as before (ticked: shown; unticked: hidden), and a new test session shows it again |

## 13. Smoke round 3 (2026-11-05)

The smoke round 3 pass ([plan](superpowers/plans/2026-11-05-smoke-round-3.md), decisions E1 to E12),
the owner's R7 pass. It supersedes two rows of section 12: RB7's *Show background* is gone (E6), and
RT1's placement is now the screen center, draggable (E3). Sections 13.1 to 13.3 are one pass per sheet,
set up as section 12's are; sections 13.4 to 13.7 run once, on any sheet. Run 13.4's border rows, and
the flyout-tint rows (R3S1, R3S5, R3E1, R3C1), under Ka0s Default and under one other skin with a
colored window border. E1, E7 and E12 are built to the owner's rulings of 2026-11-05 (the plan's
*Owner rulings on the held items*); E1 is the accepted deviation `DEV-SKIN-FLYOUT-TINT`
([ARCHITECTURE.md](ARCHITECTURE.md#documented-deviations)).

### 13.1 The stock sheet

| # | Do | See |
|---|---|---|
| R3S1 (E1) | Window open: open the Head flyout; page it if it has a second page; then close the window with the flyout still open (or reopen the flyout with the window closed) | Window open: the flyout's whole rim, its paging strip and a second page's pieces included, is in the skin's window border color, near black under Ka0s Default and that skin's color under the other; the open slot's own glow is untouched. Window closed: the rim is Blizzard's gold again, no dark or gray piece left |
| R3S5 (E1) | Window open with the Head flyout up: switch the skin in General; then open Item Upgrade (or an Item Interaction or Runeforge window) and open its item flyout; back on the sheet with the window and a flyout open, type `/or disable`, then `/or enable` and open the window and a flyout again | The rim takes the new skin's border color at once. The other window's flyout draws Blizzard's gold, not the skin's. After `/or disable` the rim is Blizzard's; enabled again with the window open, the next flyout is tinted again. No `ADDON_ACTION_BLOCKED` |
| R3S6 (E1) | Window open with a flyout up: attack a training dummy | The window steps aside before combat locks it and the flyout's rim is Blizzard's gold through the fight; after it, with the window back, the next flyout is tinted. No `ADDON_ACTION_BLOCKED` |
| R3S2 (E2) | Window open, an outfit selected: open the Head flyout, then the Hands flyout; close each | While a flyout is open, its slot's check box stays on top of the flyout's slot highlight, as it is with the flyout closed. After the close the box is where it was, and the other slots' boxes never moved. No `ADDON_ACTION_BLOCKED` |
| R3S3 (E10) | Press `C`; compare the outfit tab with the Equipment Manager tab beside it; hover it; open the window | The chest-armor icon is the same size as the neighbors' icons, centered where theirs are, with the tab's bevel showing around it; the tab's bottom and spacing match the tabs between themselves; its border, hover light and selected look are those of the Blizzard tabs |
| R3S4 (E11; Result: pass (owner-marked 2026-12-10)) | Outfit Window → Character sheet → Outfit window: untick *Show the button on the character sheet*, then tick it; untick *Show slot check boxes* with an outfit selected; then under Item flyouts untick *Show flyout arrows and open outward*; back under Outfit window set *Window spacing (px)* to 20, then 0 | The tab goes and comes back in place; `/or show` still opens the window without it. No box on any slot; ticked again, they return for the selection. With the window open no arrow shows and a flyout opens at Blizzard's place. At 20 the window stands 20 px right of the sheet, at 0 flush again |

### 13.2 EllesmereUI

| # | Do | See |
|---|---|---|
| R3E1 (E1) | As R3S1 | Window open: the rim Blizzard draws is in the skin's border color (where EllesmereUI's own flyout look hides Blizzard's rim, nothing of this addon's shows over it); window closed: the flyout looks exactly as EllesmereUI draws it without this addon |
| R3E2 (E2) | As R3S2 | The box stays over the flyout on EllesmereUI's square slot art, with its accent edge |
| R3E3 (E10) | Press `C`; look at the *Outfits* text tab | Unchanged from round 2 (the owner passed it): stacked above *Equipment*, in its face, size and color |
| R3E4 (E11) | As R3S4 | The same, with the *Outfits* text tab as the button and EllesmereUI's arrows (*Hide Slot Flyout Arrows* off) |

### 13.3 ChonkyCharacterSheet

| # | Do | See |
|---|---|---|
| R3C1 (E1) | As R3S1, on Chonky's slots | Window open: the rim in the skin's border color; window closed: Blizzard's gold again, on every slot Chonky shows |
| R3C2 (E2) | As R3S2, with Chonky's stats panel open | The box stays over the flyout and its highlight (Chonky's slots are already `HIGH`), and over the slot once the flyout closes |
| R3C3 (E10) | Press `C`; compare the outfit tab with Chonky's tab icons | The icon is the same size as Chonky's tab icons and on the same line as them, the tab spaced from its neighbor as they are from each other (the row's right-heavy offset of RC1 stays accepted) |
| R3C4 (E11) | As R3S4 | The same on Chonky's tab row and slots |

### 13.4 The outfit bar (any sheet)

| # | Do | See |
|---|---|---|
| R3B1 (E5) | Outfit Bar → Icons, under Ka0s Default and then another skin: *Show border* on, then off; then with *Use the skin's border* and *Use the skin's color* off, on and off again | On: every button carries a visible edge (the skin's window icon outline, gray under Ka0s Default, or the picked one); off: no edge at all on any button, in both skins and both companion states. Never inverted |
| R3B2 (E6) | Open Outfit Bar → Frame | There is no *Show background* row; the tab starts with the Background block. The bar always draws a background |
| R3B3 (E7) | Frame, *Use the skin's border* on: under Ka0s Default hover *Show border*, set it off, then on; switch to Azeroth (a real bar border style) and hover it again, then back to Ka0s Default; then turn the companion off and set *Show border* off, then on; each with *Use the skin's background* on, then off; then switch the skin with it off | Companion on under Ka0s Default (None): *Show border* is live; off, the bar has no edge, on, the edge (the picked one on the plate) shows. Under Azeroth: the row is dimmed and ticked, its tooltip says why, and the skin's edge shows whatever the switch says; back under Ka0s Default the row is live again and the switch governs. Companion off, *Show border* off: no edge in either background state, in every skin, and it stays off across the skin switch; on: the skin's edge (or the picked one on the plate) comes back (skinning-§6) |
| R3B4 (E8) | On a fresh profile (Profiles → New), look at Layout | *Padding (px)* reads 8 and *Spacing (px)* 4, and the bar draws 8 px in from its edges with 4 px between icons |
| R3B5 (E9) | Layout: hover *Grouping*; set it to *Collapsed*; open the Labels tab; set *Vertical layout*; set *Grouping* back to *Grouped* | The tooltip explains Grouped and Collapsed. Collapsed: every shown outfit in one group, no category label, the Labels tab's rows hidden with one note naming *Grouping* in their place; vertical, one column. Grouped: one labeled row per category again |

### 13.5 Test mode (any sheet)

| # | Do | See |
|---|---|---|
| R3T1 (E3) | With the sheet closed, `/or test` | The window opens in the middle of the screen and the bar just to its left (about 8 px apart), not stacked |
| R3T2 (E3) | Drag the window by its header; open the sheet with `C`, close it; `/or test` twice | The window moves and stays where dropped; docked, it follows the sheet; with the sheet closed it is back at the drop. The new session starts centered again (nothing saved) |
| R3T3 (E3) | Drag the bar; `/or test` to end test mode; then a new `/or test`, *Reset position*, end it | The dragged place is saved: the bar stays there after test mode ends. In the new session the bar starts beside the window again; Reset position puts it at its start, and test mode's end leaves it there |
| R3T4 (E3) | With test mode on and the window alone, start a drag and attack a training dummy | Test mode ends before lockdown, the window goes, and no `ADDON_ACTION_BLOCKED` |
| R3T5 (E4) | Click a sample's gear; open *Automation* and a category, then *Key binding*; hover a grayed row; click one | The menu opens for the sample and every submenu cascades. Every row that would change data is grayed, its tooltip *Not available in test mode*, and a click does nothing: no real outfit changes. After test mode ends a real outfit's menu is whole |

### 13.6 The Outfit Window page (any sheet)

| # | Do | See |
|---|---|---|
| R3W1 (E11) | Settings → AddOns → Ka0s Outfitter Reborn: open *Outfit Window*; hover each row; hover the Defaults button (settings rework 2026-12-09: rewritten; the page as it is since 2026-12-31 is SET-OR-6; Result: pass (owner-marked 2026-12-10)) | The page sits between Outfit Bar and Profiles, with the tabs Character sheet and List. Character sheet shows *Outfit window* (*Show the button on the character sheet*, *Show slot check boxes*, *Window spacing (px)*), then *Item flyouts* (*Open the item flyout when you click an empty slot or drop an item on it*, then *Show flyout arrows and open outward*), each heading once. Every row has a tooltip; the two flyout rows' tooltips say they work apart, and Defaults names the flyout's click-to-open |
| R3W2 (E11) | List: untick *Show Odds 'n ends*, *Show Warbound until equipped* and *Show Unopened*, each with the window open | Each section leaves the list at once; ticked again, it returns |
| R3W3 (E11) | List: untick *Show the Equipment Manager mark*, then *Show the automation mark* | The EM icon goes and the name starts where it was; the lightning goes from outfits with a trigger. Ticked again, both return |
| R3W4 (E11) | Change a few rows, then switch to another profile and back | Each surface (the tab, the boxes, the arrows, the gap, the sections, the marks) follows the profile at once |

### 13.7 The Equipment Manager mark and menu (any sheet)

E12, built to the owner's ruling: one click saves or removes, whether or not the outfit is selected.
The client saves a set from the gear worn at the moment, so a save wears the outfit first and makes
the set once the swap lands.

| # | Do | See |
|---|---|---|
| R3M1 (E12) | Hover the EM icon of an outfit not in the Equipment Manager, then of one that is | Not stored: *Not stored in the Equipment Manager*, then *Click to save in the Equipment Manager*. Stored: *Stored in the Equipment Manager*, then *Click to remove from the Equipment Manager* |
| R3M2 (E12) | With no outfit selected, click the dimmed EM icon of an outfit you are not wearing; then click its full icon | One click: the outfit is worn, and a moment later its icon is full and the sheet's Equipment Manager list has the set with that gear. The second click: the icon dims and the set leaves the list, the outfit kept as an Outfitter outfit |
| R3M6 (E12) | Click an outfit to select it; click its dimmed EM icon; then its full icon | The same as R3M2 on the selected outfit: one click saves it (the set appears, the icon fills, the outfit stays selected with its slot boxes), one click removes it. No click is spent on selecting or wearing first |
| R3M3 (E12) | Open an outfit's gear menu | *Save in equipment manager* sits directly below *Rename...*; its submenu has *On* and *Off*, the outfit's state ticked. Pick the other one: the menu stays open, the change is the same as R3M2's click, and the tick moves once the save lands |
| R3M4 (E12) | Attack a training dummy; in combat, click an EM icon, then pick On or Off in the menu | Refused with *Outfits can't be changed in combat.*; nothing is worn and the Equipment Manager is unchanged. A full Equipment Manager shows its popup before anything is worn |
| R3M5 (E12) | `/or test`: hover sample 4's EM icon and another sample's; open a sample's gear menu, then *Save in equipment manager* | The tooltip gives the sample's drawn state and *Not available in test mode*. The submenu opens, and *On* and *Off* are grayed |

## 14. WoW Forever: per-client data (OR-F2, 2026-11-08)

Sections 14 to 21 passed: the owner's in-game pass, 2026-11-09 ("everything looks good").

On WoW Forever. Each row checks a value the build took from the inventory's best evidence where a
probe is still open; the code site is marked `-- PROBE Pn`, and the probe's entry and `Result:` line are on
[`forever-probes.md`](forever-probes.md). Retail is unchanged by this step.

| # | Do | See |
|---|---|---|
| F2-1 (D2) | Select an outfit with the character sheet open; equip a gun or bow, then save the outfit | A slot box sits on the ranged slot, clear of the off-hand's box; the outfit records the ranged item and wears it back |
| F2-2 (D9, P14) | Rebuild an outfit by a stat; open the stat list | Haste, Versatility and Mastery are not offered. Spell damage, healing, attack power, mana per five, hit and defense are, each with the client's label; an item carrying one scores it above 0 |
| F2-3 (D7, P17) | Make an outfit with *Instance Difficulty*, *Equip in normal dungeons* only; enter a vanilla dungeon | The toggles are open world, normal dungeons, 20 player raids and 40 player raids, nothing else. In the dungeon the outfit goes on (`/dump GetInstanceInfo()` third return is 1) |
| F2-4 (D7, P18) | The same with *Equip in 20 player raids*, then *Equip in 40 player raids*; enter Zul'Gurub or AQ20, then Molten Core | The outfit goes on in each. Record `/dump GetInstanceInfo()`'s third return: 148 for the 20-player raid, 9 for the 40 |
| F2-5 (D3, P17) | Open the trigger picker's PvP list; then queue Warsong Gulch, Arathi Basin and Alterac Valley with an outfit on each | The list holds Battleground and the three battlegrounds only, no arena. Each battleground wears its own outfit over the generic one; record `/dump select(8, GetInstanceInfo())` (489, 529, 30 expected) |
| F2-6 (P4) | As a night elf druid, make an outfit on *Druid: Prowl*; cast Shadowmeld | The outfit goes on (Shadowmeld is 20580 on Forever and feeds the stealth state) |

## 15. WoW Forever: Retail-only triggers absent (OR-F3, 2026-11-08)

On WoW Forever, unless a row says Retail. Each feature below is declared `clients = { "retail" }` and is
never built on Forever: no picker entry, no setting, no saved value read. No probe is open for this step.

| # | Do | See |
|---|---|---|
| F3-1 (D6, D5) | Open the trigger picker's Quest list | Only *Quest Turn-in*. No Argent Tournament, Vigilance on Wings, Flame Leviathan, Multiphase Survey or Pet Battle |
| F3-2 | As a druid, open the picker's Class list; log in a new druid | Caster, Bear, Cat, Travel, Moonkin and Prowl; no *Tree of Life*, and the new druid's first login seeds no *Druid: Tree of Life* outfit |
| F3-3 (P19) | Make an outfit on *Fishing*; open its automation settings; wear it | No *Select Track Fish* toggle; the minimap tracking is unchanged. Auto loot, Click-to-Move and the action-bar page still work |
| F3-4 (D5) | Make an outfit on *Cooking*; open its settings; open the Cooking window | No fire-pet toggles ("No settings"). The outfit goes on with the window and comes off when it closes |
| F3-5 | Open *In Dungeon*'s and *Swimming*'s settings | No *Equip in Arena instances*, no *Don't equip in Vashj'ir* |
| F3-6 (Retail) | The same five checks on Retail | Every row above is back: the quests, Pet Battle, Tree of Life, Track Fish, the fire pets, arenas and Vashj'ir |

## 16. WoW Forever: behavior guards (OR-F4, 2026-11-08)

On WoW Forever, unless a row says Retail. No probe is open for this step.

| # | Do | See |
|---|---|---|
| F4-1 | As a warrior in spec 2, make an outfit with a two-handed axe in each hand, then wear it | No second two-hander is equipped in the off hand (WoW Forever has no Titan's Grip); the off hand is left empty |
| F4-2 | Target a player; make an outfit on *Target*, add the target; retarget them, then a player sharing their first name only | The list entry reads "First Surname" with no realm suffix. The outfit goes on for that character and not for the other |
| F4-3 | Make an outfit on *Dance* and wear it | The character dances, with no Lua error |
| F4-4 | Dock the window on the character sheet; open and close the bags and the spellbook over it | The window keeps to the sheet's layer, with no Lua error |
| F4-5 (Retail) | F4-1 to F4-4 on Retail as a Fury warrior | Fury grips the second two-hander; a target entry reads "Name-Realm"; the dance and the dock are unchanged |

## 17. WoW Forever: the sheet button and the drawer (OR-F5, 2026-11-09)

On WoW Forever, unless a row says Retail. Probes P25 (the flyouts) and P27 (the side-tab strip's geometry and
template) are settled by these rows: the sizes, the gap and the template's regions are coded from the inventory's
best evidence. Each probe's reading is recorded on [`forever-probes.md`](forever-probes.md).

| # | Do | See |
|---|---|---|
| F5-1 (D8, P27) | Open the character sheet | The Outfitter button is the last button of the outer side-tab strip, directly below Statistics, the same width as the strip's tabs, at the strip's spacing, wearing the strip's tab art with the default outfit icon. No Lua error at login |
| F5-2 (D8) | Collapse and expand the inner right pane; switch to Reputation, Skills, PvP, Currency and Statistics and back | The button stays below Statistics through both pane states. It hides off the Character tab and comes back on it, as on Retail |
| F5-3 (D8) | Click the button twice | The first click opens the Outfitter window and the button reads selected; the second closes it and the button reads unselected. The strip's own tab stays on Character, and no mode switches |
| F5-4 (D4, P25) | With the window open, look at every slot; open Head's, Hands', Main Hand's and Ranged's flyouts | Every slot shows its arrow, Ranged's included, pointing as Blizzard draws it. Head's flyout opens right, Hands' left, the weapons' and Ranged's up, each where Blizzard opens it. Closing the window hides the arrows |
| F5-5 (D4) | Turn off *Show the flyout arrows* on the Outfit Window page with the window open | The arrows hide; turning it on shows them again |
| F5-6 (Retail) | F5-1 to F5-5 on Retail | The button sits right of the Equipment Manager tab; the left column's arrows and flyouts open outward, as before |

## 18. WoW Forever: load and the port shape (OR-F6, 2026-11-09)

On WoW Forever, unless a row says Retail. The TOC declares `## Interface: 120105, 16001`.

| # | Do | See |
|---|---|---|
| F6-1 | Install the build in the Forever client's `Interface\AddOns\OutfitterReborn\`; open the AddOns list at the character screen; log in | The addon is listed without *Out of date*, loads with no Lua error, and `/or version` prints 2.2.0 |
| F6-2 | With no saved settings, log in | The skin is *WoW Forever* (the per-client default); `/or skin` offers the others |
| F6-3 (P1) | Log in a new character | *Normal* and *Birthday Suit* are seeded, plus the class outfits for a druid, rogue or shaman. Record which spec outfits appear: Forever has one specialization per class |
| F6-4 | `/or diagnostics` | It prints with no Lua error, and nothing in it reads as failed |
| F6-5 (Retail) | F6-1 to F6-4 on Retail | The same, on Ka0s Default, with one spec outfit per specialization |

## 19. WoW Forever smoke feedback 1 (2026-11-09)

The owner's checks for `docs/superpowers/specs/2026-11-09-forever-smoke-feedback-design.md`. On WoW Forever unless a
row says Retail. Run the sheet rows on the stock sheet, on EllesmereUI's skin, and on ChonkyCharacterSheet with
*Skin Character Tabs* on and off.

| # | Do | See |
|---|---|---|
| FS1-1 (S1) | Chonky, *Skin Character Tabs* on: open the character sheet | The Outfitter button is one more tab at the end of Chonky's row under the sheet, the same size, at the same spacing, in Chonky's tab art with the outfit icon in its round mask. Its glow is yellow while the window shows, and its tint follows the neighbors |
| FS1-2 (S1) | Chonky, *Skin Character Tabs* off | The button is the last tab of the vertical strip, the same size as the tabs above it and lined up with them |
| FS1-3 (S2) | Chonky: open the window | The window's top edge is level with Chonky's visible top border line |
| FS1-4 (S3) | Chonky: look at the slot arrows | Each arrow touches its slot, with no gap |
| FS1-5 (S4) | Stock: switch to Reputation, Skills, PvP, Currency and Statistics; click the Outfitter button from one of them | The button stays at the bottom of the strip on every tab. The click opens the Character tab and the window |
| FS1-6 (S5) | Stock, EllesmereUI, and Chonky with its tabs off: open the window | The window starts at the sheet's edge and is wider. The tabs lie over an empty band of its own background, and the title, list and footer start right of the tabs. Nothing floats in empty space. Open a Chonky side panel: the window moves past it and loses the band |
| FS1-7 (S6) | Any client and skin: point at an outfit row, its check box, its EM mark and its gear | The row lights up in the skin's hover color, and stays lit over its controls. The check box and EM mark take an accent wash, and the gear brightens as the title gear does. Switch the skin: the colors follow |
| FS1-8 (S7) | With the window closed, open the character sheet; then open the Equipment Manager (Retail) and the window | Every slot shows its arrow. The left column's flyouts open left, the right column's right and the bottom row's down, on the plain Character tab, on the Equipment Manager and with the window open |
| FS1-9 (S7) | Turn off *Show flyout arrows and open outward* | The arrows and flyouts are Blizzard's own again; turned on, they are outward | pass (the owner's word, 2027-01-01) |
| FS1-10 (Retail) | FS1-7 to FS1-9 on Retail | The same |

## 20. WoW Forever smoke feedback 2 (2026-11-09)

The owner's second pass over section 19 (FS1-1, Chonky's bottom row, passed). Same clients and sheets.

| # | Do | See |
|---|---|---|
| FS2-1 (R2-1) | Chonky: with the sheet open, turn *Skin Character Tabs* off, then on again | Each time, the Outfitter button follows the strip on the next frame. Off, it is the last tab of the vertical strip in its art and size. On, it is the end of the bottom row in Chonky's skin |
| FS2-2 (R2-2) | Stock, EllesmereUI, and Chonky with its tabs on the right: open the window | The rows, the title and the footer start flush with the tabs' right edge, with no empty gap past the tabs |
| FS2-3 (R2-3) | Look at the footer | The button reads *New outfit*, with no ellipsis |
| FS2-4 (R2-4) | Switch through the skins with an outfit selected | New outfit, All and None share one border and fill, and New outfit's label reads clearly in every skin. All and None are a step dimmer |
| FS2-5 (R2-5) | Drag the character sheet around with the window open (Chonky, EllesmereUI or a mover addon) | The window stays fixed to the sheet's edge while it moves, with no stretch and snap |
| FS2-6 (Retail) | FS2-3 to FS2-5 on Retail | The same |

## 21. WoW Forever smoke feedback 3 (2026-11-09)

The owner's third pass. On both clients unless a row says WoW Forever.

| # | Do | See |
|---|---|---|
| FS3-1 (Forever) | Open the character sheet on the stock sheet and on Chonky | The main hand's and the ranged slot's arrows point left and their flyouts open left; the off-hand's and the ammo slot's point right and open right. Each arrow wears the side art at the side's size |
| FS3-2 (Forever) | Look at the ammo slot; click its arrow; pick ammo from the list | The ammo slot has an arrow like the others. Superseded by AMMO-1 to AMMO-6 (2026-11-28): the arrow opens the addon's own ammo picker, not Blizzard's flyout, which lists no ammo. Ammo is not saved into outfits yet (tusharsaxena/OutfitterReborn#1) |
| FS3-3 | Open the outfit window; compare it with a pre-change screenshot | The window is 1.25x its old size and still docks flush at the sheet's edge and top |
| FS3-4 | Show the outfit bar with Master scale at 1.0 | The bar draws as it did at 1.25 before. Master scale still multiplies it |
| FS3-5 | Hover the *Ka0s Outfitter Reborn: Outfits* broker; move onto the menu; move off both | The outfit menu drops under the display, stays while the pointer is on the display or the menu, and closes a moment after it leaves both. It ends with the two click hints |
| FS3-6 | Left-click the broker; right-click it | The left-click opens the character sheet with the outfit window. The right-click opens the settings |

### 21.1 The broker's left-click taint (owner's report, 2026-11-09)

| # | Do | See |
|---|---|---|
| FS3-7 (Forever) | Character sheet closed: left-click the Outfits broker (Bazooka or another display) | The sheet opens on the Character tab with the outfit window, and there is **no** Lua error (before: `TextStatusBar.lua:110: attempt to compare a secret number value (execution tainted by 'OutfitterReborn')`) |
| FS3-8 (Forever) | Character sheet closed: `/or show`, the *Toggle the Outfitter window* key, and the hover menu's *Open outfit window* | Each prints *Open the character sheet to see the outfit window.* and opens nothing. Opening the sheet then brings the window. No Lua error |
| FS3-9 (Retail) | FS3-7 and FS3-8 on Retail | The broker's left-click opens the sheet with the window. The other three open the sheet with the window as before |

### 21.2 The gear's target (2026-11-09)

| # | Do | See |
|---|---|---|
| FS3-10 | Retail and Forever: point just right of, left of, above and below an outfit row's gear, then click there | The gear lights as on the art itself, and the click opens the outfit menu. The target runs to the row's right edge, as far again on the left, and the row's full height |

### 21.3 The ammo slot's glow (2026-11-09)

| # | Do | See |
|---|---|---|
| FS3-11 (Forever) | Retired 2026-11-28 | Blizzard's flyout no longer opens on the ammo slot (the ammo picker replaced it, AMMO-1), so its glow is never placed there |

## 22. Window chrome: the docked test strip and the footer (LibKa0s v1.105.0 adoption, AD-88-OR, AD-89-OR, 2026-11-17)

Retail and Forever. Preview-mode's *Where the strip sits* and standalone-windows' *The footer* (standard
v2.113.0): the strips are placed by the library's docking, and the window's bottom row is the library's
footer.

| # | Do | See |
|---|---|---|
| WCF1 (AD-88-OR) | With the sheet closed, `/or test`; look at the alone window's top | The amber *Test mode: sample outfits, nothing equipped* strip sits directly under the title divider, full width, with nothing between them; the list starts right under it, nothing covered; the title reads *Outfitter Reborn* with no mode word |
| WCF2 (AD-88-OR) | Same session: look at the outfit bar; switch the skin (Ka0s Default, EllesmereUI, another) from the Skin tab | The bar's strip hangs flush under its header band, full width, and the icons start below it. After each switch the strip still sits flush under the band (EllesmereUI's flush 25 px band included) |
| WCF3 (AD-88-OR, Forever) | Stock sheet with the side-tab strip down the window's edge: `/or test`, press `C` | Docked, the window's strip starts at the divider's left edge, right of the tabs, as the title and list do |
| WCF4 (AD-89-OR) | `/or test` off; open the window and select an outfit; look at its bottom edge under each skin | A 1 px hairline in the skin's divider color runs across the bottom band, with no filled strip under it. *New outfit* sits on the left and *Slots: All None* on the right, each centered in the 24 px band below the hairline; the list's last row ends above the hairline. Labels, tooltips and clicks are as before |
| WCF5 (AD-89-OR, Forever) | Stock, EllesmereUI and Chonky with the side-tab strip down the window's edge: open the window | The footer's hairline starts right of the tabs, as the title divider does, and *New outfit* starts flush with the rows |

## 23. Tooltip placement (LibKa0s v1.105.0 adoption, AD-92-OR, 2026-11-18)

Retail and Forever. Standalone-windows' *Tooltip placement* (standard v2.113.0): a body element's
tooltip opens beside the whole window group, right then left, its top level with the element; never at
the cursor, never at the element's corner. Title-bar tooltips (SK7) are unchanged.

| # | Do | See |
|---|---|---|
| TP1 (AD-92-OR) | Open the window alone (sheet closed) in the screen's middle; hover a category with a description, an outfit with a missing or banked item, an outfit's EM mark, and an item row under a selected outfit | Each tooltip opens just right of the window's right edge (a 2 px gap), its top level with the hovered row's (the mark's) top, and it does not move with the pointer. The words are as before |
| TP2 (AD-92-OR) | Drag the alone window against the screen's right edge; hover the same rows | Each tooltip opens just left of the window's left edge, top level with the row, never over the window |
| TP3 (AD-92-OR, amended by the review fixes) | Hover an item row whose slot another outfit fills with a different item, then hold Shift (comparisons on), with the window in the middle, then at the right edge | The item tooltip sits beside the window as in TP1 / TP2. Both the stock comparison tooltips and Outfitter's own (line 1 *<outfit> \| Outfitter*) open further out on the same side, never back over the item tooltip or the window; the item tooltip's point is not undone by them |
| TP4 (AD-92-OR) | Press `C` with the window docked to the sheet; hover rows | The tooltips open right of the window; with no room there, left of it (over the sheet, which is Blizzard's) |
| TP5 (AD-92-OR) | Show the outfit bar; hover a button, then move the bar to the screen's right edge and hover it again; `/or test` and hover a sample button and a sample row | Each tooltip opens beside the whole bar (right, then left at the edge), top level with the button, never over the bar. The samples read *Sample outfit (test mode). Nothing is equipped.* |
| TP6 (AD-92-OR) | Hover the outfit tab on the character frame, and an item in a bag with an outfit holding it | Unchanged (out of scope): the tab's tooltip sits at its right as before, and the bag item's tooltip is where the client puts it, the compare tooltips beside it |
| TP7 (AD-92-OR review fixes) | Clear the item cache (a fresh login), open the window and hover an item row of an item not seen this session, near the screen's bottom edge | When the item's lines arrive the tooltip grows and is placed again: still beside the window, its bottom on the screen, top level with the row where it fits |

## 24. Reports in the debug console (LibKa0s v1.105.0 adoption, AD-79-OR, 2026-11-18)

Retail and Forever. `debug-logging-§15` (standard v2.113.0): a report is written to the debug console
whether or not logging is on, the console opens, and chat gets exactly one pointer line; refusals stay
in chat.

| # | Do | See |
|---|---|---|
| RP1 (AD-79-OR) | `/or debug off`, close the console; open the bank with an outfit holding an item you no longer have; `/or missing` | The console opens with a `/or missing` header, the intro and the missing item under `[Report]`; chat has one line, *missing: N lines written to the debug console. Use Copy to share it.*; logging is still off (the console's toggle reads Off) |
| RP2 (AD-79-OR) | Close the bank, `/or missing`; open it with nothing missing, `/or missing` | Bank closed: *You must have your bank open ...* in chat, the console stays closed and gains nothing. Nothing missing: *No items are missing* in chat, nothing in the console |
| RP3 (AD-79-OR) | Close the console; `/or zone` (in the open world, then in a battleground or arena) | The console opens with the instance line, the zone outfits line and the equipment lines; one pointer line in chat. Copy pastes plain text |
| RP4 (AD-79-OR) | Close the console; `/or iteminfo ` then shift-click an item into the line; then `/or iteminfo nonsense` | The link line reads `[Item name]` in Copy, then `id`, `bonus`, `mods` and the other fields; one pointer in chat. `nonsense`: *Not a readable item link.* in chat, the console stays closed |

## 25. Skin defaults (LibKa0s v1.108.0, SD-SK-OR, LibKa0s#97, 2026-11-20)

Retail and Forever. `skinning-§6`, §7 and §9 (standard v2.116.0): every look this addon draws follows the
skin unless the owner ruled it fixed, and the lines it writes on a client tooltip or frame take the
skin's colors. Run each check under Ka0s Default first, then under one light-window skin and one other
(WoW Midnight, High Contrast).

| # | Do | See |
|---|---|---|
| SD1 (SD-SK-OR.1, SD-LK-97.17) | Pick an outfit, Optimize it for a stat with the genetic search; watch the progress window | The bar's empty track is a dark band, and the fill grows over it in the accent color in the skin's bar texture (a flat bar under Ka0s Default, the skin's own texture elsewhere). Switch the skin while it runs: both move |
| SD2 (SD-SK-OR.2) | Open New outfit, a trigger dialog, Rebuild and the progress window; read the push buttons (Done, Cancel, Rebuild, Add a stat, the capture buttons, Use summoned pet) | Each label is in the skin's button text color and face (Done, the primary, in the primary button's), not the client's small white; a skin switch with a dialog open moves them |
| SD3 (SD-SK-OR.3) | Same dialogs: read the checkbox labels (High speed, Disable in combat, Turn this trigger off, Complex, the build-from checks, a bool trigger field) | Each label is in the skin's body text color and face, matching the dialog's other labels |
| SD4 (SD-SK-OR.4) | Select an outfit and read its item rows under each skin | Each item name is in the skin's body face (not the client's small font) and still in its quality color; an uncached item reads muted |
| SD5 (SD-SK-OR.5) | Hover an outfit with a trigger and a missing item; with UberTooltips on, one with a trigger and nothing missing | The outfit's name is in the skin's tooltip title color (gold under Ka0s Default) and the trigger's description in its tooltip body color (light gray under Ka0s Default, was white); Missing and Banked unchanged |
| SD6 (SD-SK-OR.6) | Hover a bag item an outfit holds, one that is in no Blizzard equipment set (so the line is appended) | The *Equipment Sets:* line is in the skin's tooltip title color, the outfit names in their status colors. Switch the skin and hover again: the names take the new skin's colors at once |
| SD7 (SD-SK-OR.7) | Hover a category with a description, an outfit's EM mark; `/or test` and hover a sample row and a sample bar button | Line 1 is in the skin's tooltip title color and the rest in its body color (no more gold body lines); placement as TP1 and TP5 |
| SD8 (SD-SK-OR.8) | Hover the minimap button | *Current outfit: ...* is in the same color as the library's own status lines above it |
| SD9 (SD-SK-OR.9) | Bind an outfit to a key; press it twice | *<outfit> equipped* / *unequipped* shows on the error frame in green under Ka0s Default, and in the skin's "good" color under another skin |
| SD10 (owner U-7) | Hover the outfit tab on the character frame | *Toggle the Outfitter window* is in the skin's tooltip title color; the tab itself keeps the host sheet's look |
| SD11 (owner U-22) | Give one outfit a glyph with no color (pick white in the icon browser) and another a glyph with a color; look at the window rows, the outfit bar and the Outfits broker's hover menu | The uncolored glyph draws in the skin's icon tint (soft gray under Ka0s Default, no longer pure white) and moves with a skin switch; the colored one keeps its color. In the broker menu both glyphs show whole (uncropped) in those tints; item icons there stay cropped |
| SD12 (SD-RV-OR) | Settings, Outfit Bar, Frame tab | The Background block shows *Background color*, *Use class color* and *Use the skin's background*, and nothing else: no second *Use the skin's color* row |

## 26. Owner feedback batch (LibKa0s v1.112.0, standard v2.119.0, FB-OR, 2026-11-24)

Retail and Forever. The owner's findings of 2026-11-24 (Ka0sAddonsCommonTasks
`docs/2026-11-24-FEEDBACK_BATCH/`). The Result column is the owner's to fill.

| # | Do | See | Result |
|---|---|---|---|
| FB1 (FB-OR-01) | Open the outfit window and the outfit bar; then open New outfit, a trigger dialog, Rebuild and the optimize progress window | The outfit window reads settings · close and the bar lock · settings · close, each gear opening settings. Every dialog's title bar carries the close alone (no gear), 6 px from the top right | |
| FB2 (FB-OR-02, owner O1) | Retail with Chonky (or Forever with tabs down the sheet's right edge): open the character sheet and the outfit window docked beside it, with the side tabs over the window's left edge | The hairline above *New outfit* runs the window's whole width, edge to edge; *New outfit* has not moved (it still starts just right of the tabs); the list and title still start right of the tabs | |
| FB3 (FB-OR-03, owner O2) | Open New outfit with the name empty, under Ka0s Default, Slate, Glass and High Contrast; then type a name; compare with Skin Tester's Normal / Primary / Disabled buttons | Empty name: *Done* looks like Skin Tester's *Disabled* (the plain button box, the dim label), no longer dim text on the bright primary fill. With a name it turns into the primary look; clearing the name takes it back. *Cancel* is unchanged | |

## 27. A selected entry reads apart (LibKa0s v1.113.0, standard v2.120.0, FB2-OR-01, 2026-11-24)

Retail and Forever. Round 2 of the owner's feedback batch (Ka0sAddonsCommonTasks
`docs/2026-11-24-FEEDBACK_BATCH/R2_SMOKE_FEEDBACK.md`, decision D3): a menu's current entry is drawn in
the menu's selected color, apart from the other rows in every skin. By the owner's ruling of 2026-11-24 on
round 2 that color is Ka0s Default's gold in every skin, on Forever the default WoW Forever skin included
(no longer its tan accent); a skin's own selected color stands in only where the gold sits too near its
text, which no shipped skin does. The Result column is the owner's to fill.

| # | Do | See | Result |
|---|---|---|---|
| MS1 (FB2-OR-01) | Under Ka0s Default, then Azeroth, then Slate (on Forever, also WoW Forever): right-click an Accessory outfit with a trigger; tick *Turn trigger off* and *Ignore in comparison tooltips*; open *Key binding*, *Title* and *Automation* | Every ticked row, a toggle or a choice, has its tick in the column at the left and its text in gold, in every skin (Slate and WoW Forever included, not their accent); unticked rows keep the plain text color. A ticked toggle shows one tick, not two, and its label lines up with the choice rows' | |
| MS2 (FB2-OR-01) | Wear an accessory outfit; hover the Outfits broker on a display (Titan Panel, ChocolateBar or similar) under Ka0s Default, Azeroth and Slate (on Forever, also WoW Forever); turn *Automatic changes* on | The worn outfit's row and *Automatic changes* carry the tick in the column and their text in gold, in every skin; each outfit row still shows its own icon, and an outfit not worn reads plain | |
| MS3 (FB2-OR-01) | Under Azeroth, then Slate (on Forever, also WoW Forever), open New outfit and drop both of its *Automation:* pickers (the category, then the trigger); then the Rebuild dialog's stat picker | The row of the current value is gold in every skin, apart from the other rows' text (Azeroth's parchment, Slate's and WoW Forever's own), never the skin's accent; under Ka0s Default it is gold as before | |
| MS4 (FB2-OR-REV) | Under Ka0s Default: put one item of an accessory outfit in the bank and wear the outfit anyway (its row in the window reads in the banked color); bank an item of a second outfit too, not worn; hover the Outfits broker | The worn outfit's row is in the selected color (gold), not the banked color, with its tick in the column; the second outfit, not worn, keeps the banked color. Take the first off: its row goes back to the banked color | |

## 28. Missing items described from ForeverDB (LibKa0s v1.114.0, SF-OR-02, LibKa0s#105, 2026-11-25)

Retired by section 29 (ISF-OR-01): the switch and the ForeverDB read are gone. The rows stay as the
record of what passed.

WoW Forever unless a row says Retail. ForeverDB is optional (`## OptionalDeps`), and the switch is
Outfit Window > List > Outfit rows > *Describe missing items from ForeverDB*, on by default. To make an
item missing, build an outfit while wearing it, then sell or mail the item away (or pick one from a
friend's link the client has never shown you, so it is not cached). The Result column is the owner's to
fill.

| # | Do | See | Result |
|---|---|---|---|
| SEEDS-OR-1 (with ForeverDB) | ForeverDB 2026.11.24.46 enabled. Log in; check `/run print(C_AddOns.IsAddOnLoaded("ForeverDB"))`, then hover the outfit with the missing item in the outfit window, then check again | Before the hover it prints `false` (nothing loads it at login, unless another addon such as Command Center did); after, `true`. The tooltip's *Missing:* line draws the item's name in its quality color (green, blue, purple...), and a level the character has not reached follows it in the missing red, as `(level 40)`; at or above that level there is no suffix. Turning the switch off draws the plain red list again. `/or diag` shows the `ForeverDB: present=yes loaded=yes` line | PASS (owner, 2026-11-25) |
| SEEDS-OR-2 (without ForeverDB) | ForeverDB disabled in the AddOns list. Log in and hover the same outfit | No Lua error; the *Missing:* line is the plain list in the missing red, as before this change. The switch's tooltip says it needs the ForeverDB addon. `/or diag` shows `ForeverDB: present=yes loaded=no` | PASS (owner, 2026-11-25) |
| SEEDS-OR-3 (Retail) | On Retail, open Outfit Window > List; hover an outfit with a missing item | There is no ForeverDB switch on the page, and the *Missing:* line is the plain list as before. `/or set window.foreverdb false` is refused (Retail has no such setting) and nothing changes | PASS (owner, 2026-11-25) |

## 29. ForeverDB leaves Outfitter Reborn (ISF-OR-01, 2026-11-25)

Only Drop Watcher reads ForeverDB now. Outfitter Reborn names it nowhere: not in `## OptionalDeps`,
not on the Outfit Window page, not in its tooltip code. Make an item missing as in section 28. The
Result column is the owner's to fill.

| # | Do | See | Result |
|---|---|---|---|
| ISF-OR-1 (Forever, ForeverDB enabled, Drop Watcher disabled) | Log in; check `/run print(C_AddOns.IsAddOnLoaded("ForeverDB"))`; hover the outfit with the missing item in the outfit window; check again | Both checks print `false`: Outfitter Reborn never loads ForeverDB. The *Missing:* line draws the item in its quality color, with `(level N)` while you are below its level, when the game has the item loaded; an item the game has not loaded is the plain red name. No Lua error | |
| ISF-OR-2 (Forever and Retail) | Open Outfit Window > List > Outfit rows; type `/or set window.foreverdb false` | There is no *Describe missing items from ForeverDB* switch on either client, and the command is refused as an unknown setting | |
| ISF-OR-3 (Forever, a profile that had the switch off) | Before updating, turn *Describe missing items from ForeverDB* off on a second profile; update, log in, `/reload` | No Lua error; `/dump OutfitterRebornDB.profiles` shows no `foreverdb` key under any profile's `window`, and `OutfitterRebornDB.global.schemaVersion` is 2. **Owner to confirm:** on WoW Forever the *Missing:* line is now always described from the game's answer (quality color, level suffix) and this profile's *off* is not carried over: there is no setting left for the plain list. Note here if you want a client-agnostic switch back | |
| ISF-OR-4 (Retail) | On Retail, hover an outfit with a missing item | The *Missing:* line is the plain list in the missing red, as it always was | |

## Help glyph (2026-11-27)

The owner picked the help and missing-icon glyphs (Ka0sAddonsCommonTasks round 6). Unrun.

| ID | Check | Result |
|---|---|---|
| GLYPH-1 | Open an outfit whose slot state is unknown (a slot the outfit neither sets nor clears): the slot's unknown mark is an outlined ring with a question mark (game-icons `gi:help`), not the bare **?**. | |
| FLY-TAINT-1 (Retail, then Forever) | With BugSack on, open the character sheet and a ring or trinket slot's flyout out of combat: note the order. Then pull a target dummy and, in combat, open a weapon slot's flyout and click another weapon in it; do the same with a trinket. Out of combat, turn Quick slots off and open a flyout again. | No `ADDON_ACTION_BLOCKED ... PickupInventoryItem()` naming OutfitterReborn, and the swap happens (or the game's own "can't do that in combat" for armor). The flyout still lists by upgrade track, then item level, with "place in bags" last and items you already wear left out (a gap may remain at the end of the last row). With Quick slots off, the flyout is the game's own order with every item. | |

## Ammo picker (WoW Forever, 2026-11-28)

The owner's report: the ammo slot's arrow did nothing on an empty slot, and Blizzard's flyout never
listed ammo (`GetInventoryItemsForSlot(0, t)` answers none). The arrow now opens a picker of the addon's
own, drawn as Blizzard's flyout (DEV-SKIN-AMMO-PICKER). A hunter with a gun or bow and two or more kinds of ammo in
the bags. Run AMMO-1 to AMMO-3 on the stock sheet, on ChonkyCharacterSheet and on EllesmereUI. Unrun.

| ID | Check | Result |
|---|---|---|
| AMMO-1 | Ammo slot empty, ammo in the bags: click the ammo slot's arrow. Then open another slot's flyout beside it to compare. | The picker opens to the right of the arrow and looks like the other slots' flyouts: the same parchment frame, item buttons and spacing, and the gold glow hugging the ammo slot at its size (on Chonky's larger slot too). One button per kind of ammo your ranged weapon fires (a gun bullets, a bow or crossbow arrows), each with its total count, best item level first. The arrow wears its open art. | |
| AMMO-2 | Click a button in the panel. | That ammo goes into the ammo slot (the slot shows its icon and count), the panel closes, and nothing is left on the cursor. | |
| AMMO-3 | With ammo in the slot, open the panel again and hover each button; then pick the other kind. With the outfit window open, open the panel and another slot's flyout. | The worn kind is left out, as the other flyouts leave the worn item out. The tooltip is the item's, beside the panel. Picking the other kind switches the slot to it. With the window open the panel's rim takes the same tint as the other flyouts' rim, and its own gold back when the window closes. | |
| AMMO-4 | Ammo slot empty: click the slot itself, not the arrow. Then click the arrow twice. | The slot click opens the panel. The arrow's first click closes it, the second opens it again. | |
| AMMO-5 | Open the panel; pull a target dummy. In combat, click the arrow. | Entering combat closes the panel. In combat the arrow prints *Ammo can't be changed in combat* and opens nothing. No `ADDON_ACTION_BLOCKED` naming OutfitterReborn. | |
| AMMO-6 | Open the panel, then open another slot's flyout; open it again and close the character sheet; bank or sell all your ammo and click the arrow. | Another slot's flyout closes the panel, and so does closing the sheet. With no ammo carried the arrow prints *No ammo in your bags*; with only the worn kind carried, *No other ammo in your bags*. | |

## 30. Audit and review remediation (2026-11-29)

The in-client checks of the 2026-11-29 run: the review's smoke steps
(`docs/reviews/2026-11-29/03_SMOKE_TESTS.md`, T-1 to T-5, the regression and taint passes) and the
audit's skin-picker step (`docs/audits/2026-11-29/05_EXECUTION_PLAN.md`, S1.5), batched into one pass
by the [remediation design](superpowers/specs/2026-11-29-audit-review-design.md) (D2). The owner runs it
before the merge go-ahead. Unrun: the builder never marks a step passed.

Pre-flight, for every row:

- Retail 12.1.5 (`## Interface: 120105`) and WoW Forever 1.60.1 (`16001`); each row says which client
  it needs.
- A character with two weapons worn and another weapon in the bags. On Forever, a hunter with a bow or
  gun, two kinds of ammo in the bags and a quiver.
- `/console scriptErrors 1` and `/console taintLog 1`. To start a clean taint log, `/reload` and delete
  `Logs/taint.log` from the client folder first. BugSack and BugGrabber installed to see blocked
  actions (or watch for the red *Interface action failed because of an AddOn* text).
- Defaults: `/or resetall`, confirm, `/reload`. `quickSlots.enabled` and `window.drawer` are on.
- A target dummy for combat (any capital city's training dummies).

### 30.1 T-1: the quick-slot click-to-open (F-001), Retail

Click-to-open was kept at first (design D1) and recorded as the accepted deviation
`DEV-TAINT-QS-CLICK`. The owner dropped it on 2026-12-13
([#4](https://github.com/tusharsaxena/OutfitterReborn/issues/4), review fix C-1), and the deviation is
retired. T-1 is now a regression check: expect no block. The rows of §36 cover the rest of #4.

| # | Do | See | Result |
|---|---|---|---|
| T-1a (regression, #4; expectation amended by OR-CF, 2026-12-17) | Retail, default settings. Open the character sheet (`C`) and take the off-hand off so its slot is empty. Left-click the empty off-hand slot, then click it again holding an item on the cursor (put the item back after). Open the off-hand flyout with its **arrow**, close it with the arrow. Hit the dummy until in combat. Click the off-hand slot's **arrow** and pick a weapon from the flyout | The click on the empty slot and the click with an item on the cursor open no flyout (a filled slot clicked with an empty cursor now does: §46). The in-combat pick equips the weapon. No *Interface action failed because of an AddOn*, no BugSack `ADDON_ACTION_BLOCKED` on `PickupInventoryItem` blaming OutfitterReborn, and no `taint.log` line naming `flyoutLocked` or `location` tainted by OutfitterReborn | pass (owner-marked 2026-12-17) |
| T-1b (a fresh session) | `/reload`. Open the sheet, open the off-hand flyout with its **arrow** only, enter combat and pick a weapon from it | The weapon equips. No blocked action, no BugSack entry, no OutfitterReborn line in `taint.log` | pass (owner-marked 2026-12-16) |

### 30.2 T-2: a stand-down in combat puts the drawer back after combat (F-002)

| # | Do | See | Result |
|---|---|---|---|
| T-2a (Retail) | The paper doll open, `window.drawer` on. Enter combat with the dummy; in combat type `/or disable`. Leave combat (stop attacking until the combat icon clears) | The arrows stay out for the length of combat. When combat ends every slot arrow hides and the left column goes back to Blizzard's anchor and art (unmirrored). No Lua error | |
| T-2b (Forever) | The same setup, with the ammo slot's arrow visible. Enter combat, `/or disable`, leave combat. With the addon still disabled, click where the ammo arrow was (or the ammo slot's arrow if it shows) | After combat every arrow is back at Blizzard's anchor and art and the ammo arrow is hidden. The click opens no picker, prints nothing and equips no ammo; `/or diagnostics` → registrations lists no ammo-picker events | |
| T-2c (Retail, then Forever) | The same setup. Enter combat, `/or disable`, then `/or enable` in the same combat; let combat end. Then close the sheet, reopen it | After combat the drawer is outward again, matching the enabled state at that point (not put back). Reopening the sheet keeps it outward. No Lua error | |

### 30.3 T-3: the broker overlay drops its combat registration (F-003, OR-10)

Retail, with an LDB display (Titan Panel, ChocolateBar or similar) showing *Ka0s Outfitter Reborn:
Outfits*.

| # | Do | See | Result |
|---|---|---|---|
| T-3a | Hover the Outfits broker until its menu opens, then move away. Type `/or disable`. Type `/run local f=OutfitterRebornBrokerClick print(f:IsEventRegistered("PLAYER_REGEN_DISABLED"))` | It prints `false` | |
| T-3b | Type `/or enable`, hover the broker again, then enter and leave combat. Run the `/run` line of T-3a again out of combat | The overlay hides when combat starts (hovering in combat gives no secure click). Leaving combat raises no error, a hover after combat works, and the `/run` line prints `true` | |
| T-3c | Hover the broker so its menu is open. Leaving the pointer on the display, press Enter and type `/or disable`, so the menu is still open when the command runs. Then move the pointer off the display | The menu closes at once, and it does not reopen or flicker when the pointer leaves the display. `/or enable` afterwards: a hover opens it normally | |

### 30.4 T-4: the combat wait (F-004)

Retail. An outfit with the *In combat* trigger off, plus any outfit you can wear by key.

| # | Do | See | Result |
|---|---|---|---|
| T-4 | `/or debug` on. Enter combat. Press the outfit's key binding (or `/or wear <name>`, or let a trigger ask). Wait 10 s in combat, run `/or zone`, then leave combat | No swap and no error in combat. The debug log does not walk the equip gates again every 1.5 s while in combat, and `/or zone` shows `update wanted: true` with no repeating *Next equipment update* countdown. The swap happens right after combat ends (`PLAYER_REGEN_ENABLED`), within about 1.5 s | |

### 30.5 T-5: the profile reset and `/or missing` (F-005, F-006)

Retail (T-5.2 also on Forever if convenient).

| # | Do | See | Result |
|---|---|---|---|
| T-5.1 | Settings → Profiles → Reset Profile, confirm, then `/reload`. Run `/or diagnostics` | No Lua error. The profile is back at its defaults, every outfit is kept, and `/or diagnostics` still shows `schema stored=2` | |
| T-5.2 | With the debug console closed: close the bank and run `/or missing`. Open the bank with every outfit's items present and run `/or missing`. Then make one outfit miss an item (bank it, or move it away) and run `/or missing` again | Bank closed: the refusal (*You must have your bank open ...*) in chat, the console stays closed. Nothing missing: the one *No items are missing* line in chat, the console stays closed. Something missing: the report opens in the debug console, with one chat pointer | |

### 30.6 S1.5: the skin picker previews in test mode (OR-13)

Retail (Forever too if convenient).

| # | Do | See | Result |
|---|---|---|---|
| S1.5a | With the outfit bar and the outfit window hidden and test mode off, run `/or skin` | The bar and the window fill with sample outfits under the test strip, wearing the picked skin | |
| S1.5b | In the open picker, click the eye twice | The first click turns test mode off (the samples go), the second turns it on again | |
| S1.5c | Close the picker with Apply; run `/or skin` again and close it with the X; again, and close it with Escape (one close per showing) | Each close puts things back as they were before the picker opened: the bar and window hidden, test mode off | |
| S1.5d | `/or test` (test mode on) first, then `/or skin`, then close the picker | Test mode stays on after the close | |
| S1.5e | Settings → Reset all (or `/or resetall`), confirm | The first-run picker comes back with test mode on; closing it turns test mode off (new: `spec.preview` also runs on a profile event's showing) | |
| S1.5f | Enter combat and run `/or skin` | Refused by the library's own line; nothing opens and test mode does not change | |

### 30.7 Regression

| # | Do | See | Result |
|---|---|---|---|
| R-1 | `/reload` | No Lua error; the login prints only the normal lines | |
| R-2 | A fresh character (no SavedVariables row) logs in | The defaults populate, and the skin picker appears once, about 2 s after login | |
| R-3 | With BugSack open, watch `ADDON_LOADED` → `PLAYER_LOGIN` → `PLAYER_ENTERING_WORLD` | Nothing is reported | |
| R-4 | Wear an outfit from the window, the bar, a key binding and `/or wear`; let the swap triggers fire (mount, fishing) | Each one swaps | |
| R-5 | Enter and leave combat with the outfit window open | The window hides for combat and comes back after | |
| R-6 | Switch profiles, then switch back | The bar and the window follow | |
| R-7 | Open each settings page (General, Outfit Bar, Outfit Window, Profiles) and toggle every checkbox once; then Defaults | Each toggle takes effect, and Defaults restores it | |
| R-8 | `/or disable`, then type `/or`, `/or config` and `/or help`; then `/or wear X`; then `/or enable` | The first three answer; `/or wear X` refuses with one line | |
| R-9 | With several Ka0s addons loaded, type each one's root slash command; open Settings → AddOns | Each command reaches its own addon; each addon and each of its pages appears exactly once | |

### 30.8 Taint

T-1 (30.1) is the taint repro. After the full pass:

| # | Do | See | Result |
|---|---|---|---|
| TAINT-1 | Retail: open the Equipment Manager pane, close it, and enter combat. Open a flyout through its arrow and swap a weapon | No blocked action, and no OutfitterReborn line in `taint.log` | |

### 30.9 Sign-off

| ID | Tested? | Pass/Fail | Notes |
|---|---|---|---|
| T-1 (F-001, a regression check since #4: expect no block) | | | |
| T-2 (F-002) | | | |
| T-3 (F-003, OR-10) | | | |
| T-4 (F-004) | | | |
| T-5.1 (F-005) | | | |
| T-5.2 (F-006) | | | |
| S1.5 (OR-13) | | | |
| Regression | | | |
| Taint | | | |

Not in this pass: AR-6 (OR-08, OR-11, OR-12, OR-14) changed only docs, packaging config and comments.
When the release zip is built, the owner can check that `.pytest_cache` is not in it.

## 31. LibKa0s v1.124.0 adoptions (2026-12-01)

The in-client checks of the v1.124.0 re-vendor's M2 items (Ka0sAddonsCommonTasks
`docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`, bundle `docs/revendor/2026-12-01-v1.124.0/`). Retail and WoW
Forever unless a row says which. Unrun: the builder never marks a step passed. The Result column is the
owner's to fill.

### 31.1 RV124A-OR: tooltip placement and the icon browser's lease

Nothing here should look different: the title-bar and body tooltips are placed by the Tooltip major's
`PlaceOr` and hidden by its `HideFor`, and the icon browser is held by IconBrowser's `Lease`.

| # | Do | See | Result |
|---|---|---|---|
| SM-RV124A-OR-1 (tooltips) | Open the outfit window and show the outfit bar. Hover the window's settings mark, then the bar's lock, settings and close marks; move straight from one mark to the next; then drag the bar to the top edge of the screen and hover its lock again | Each mark's tooltip opens just above it (below it at the top edge), never at the cursor, and goes when the pointer leaves; moving from one mark to the next shows the next mark's tooltip and never hides it. No Lua error | |
| SM-RV124A-OR-2 (body tooltips) | Hover an outfit row, an item row (an item the client has not shown this session, so its data arrives late) and an outfit bar button; with the window near the right screen edge, hover an item row again | Each tooltip opens beside the whole window (or the whole bar), top level with the row, right of it, and left of it near the right edge; an item tooltip that grows after it opens stays beside the window and on the screen, and its compare tooltips open further out on the same side | |
| SM-RV124A-OR-3 (icon browser) | Outfit menu > *Change icon...*: pick a glyph and a color and choose it. Open the settings window (`/or config`), then open *Change icon...* again from the outfit window and type `/run SettingsPanel:Hide()`. Then `/or disable`, try *Change icon...*, `/or enable` and try again | The choice draws on the outfit's row and bar button. The browser stays open when the settings window hides (a profile switch leaving it open is covered headlessly). `/or disable` closes it and *Change icon...* opens nothing; after `/or enable` it opens on the outfit's icon. No Lua error | |


### 31.2 IC-OR: the default outfit icon

A new setting: Settings > Outfit Window > List, under *Outfit rows*, *Default outfit icon* (the library's
icon chooser row). The icon it picks is what an outfit with no icon of its own shows, the broker's idle
icon and the character sheet button's.

| # | Do | See | Result |
|---|---|---|---|
| SM-IC-OR-1 (the row) | Make a new empty outfit (no icon, no trigger). Open Settings > Outfit Window > List | Under *Outfit rows* the *Default outfit icon* row shows the chest-armor icon (132724), *Choose icon...* and a grayed *Reset icon*; no color swatch. Hovering each control shows its tooltip | |
| SM-IC-OR-2 (choose) | Click *Choose icon...* (or the preview), pick a game icon on *Game icons* and Choose; with nothing worn, look at the window, the outfit bar, the Outfits broker object and the character sheet's Outfitter button | The browser opens on Recommended with the chest-armor icon selected and named *Default outfit icon*, followed by the triggers' icons (no "Outfitter chooses", no outfit's items). After Choose the preview, the empty outfit's row and bar button, the broker icon and the sheet button all show the picked icon, untinted and cropped. An outfit with its own icon keeps it | |
| SM-IC-OR-3 (sheet looks) | With EllesmereUI or Chonky Character Sheet (Retail) or on WoW Forever's side tab, repeat SM-IC-OR-2's pick | The sheet button's icon in that look is the picked icon | |
| SM-IC-OR-4 (no glyph, reset, profiles) | Open the browser from the row and look at its tabs. Close it, open the outfit menu's *Change icon...* on any outfit and look again. Then click the row's *Reset icon*. Then pick a game icon again, switch to another profile and back | From the row the browser offers no *Glyphs* and no *Markers* tab, so no glyph can be picked (ORB-17, LibKa0s v1.129.0); from the outfit menu the same browser has both tabs back. *Reset icon* puts the chest-armor icon back everywhere. The other profile shows its own default (chest armor) on every surface, and switching back shows the pick | |
| SM-IC-OR-5 (refusals) | Enter combat and click *Choose icon...*; then out of combat `/or disable` and click it; `/or enable` | In combat the row refuses with the gray notice and opens nothing. Disabled, it opens nothing; after `/or enable` it opens. No Lua error | |
| SM-IC-OR-6 (window close, ORB-9) | With the outfit window open on the character sheet, open Settings > Outfit Window > List and click *Choose icon...*; then press `C` to close the character sheet. Then open the outfit window again, open the outfit menu's *Change icon...* and press `C` | The first browser stays open after the sheet and the outfit window close, and Choose still writes the default icon. The outfit menu's browser closes with the window. No Lua error | |


## 32. Test and sim mode re-look (2026-12-09)

What test mode's sample outfits draw after the re-look (bundle `docs/test-sim/2026-12-09/`, the
`04_PLAN.md` ledger). Retail and WoW Forever unless a row says which. Unrun: the builder never marks a
step passed. The Result column is the owner's to fill.

| # | Do | See | Result |
|---|---|---|---|
| TSM-OR-1 (TS-1, both clients) | `/or test`. Settings > Outfit Bar > Icons > *Size and highlight*: set *Worn outfit highlight* to each value in turn and look at the bar | Test Outfit 1's icon, and only it, shows the corner check and the accent edge under *Mark and border*, the check alone under *Corner mark*, the edge alone under *Border*, and neither under *None*. Clicking it still equips nothing | pass (owner-marked 2026-12-10) |
| TSM-OR-2 (TS-2, both clients) | `/or test` and look at the window's Accessories rows | Test Outfit 6 shows the fishing icon, a dimmed lightning (fainter than Test Outfit 2's), and *Test Outfit 6 (Disabled)* in the skin's disabled color | pass (owner-marked 2026-12-10) |
| TSM-OR-3 (TS-3, both clients) | `/or test` and look at the window's Accessories rows; switch the skin once | Test Outfit 7's name is in the skin's banked color, unlike every other sample, and it repaints with the skin | pass (owner-marked 2026-12-10) |
| TSM-OR-4 (TS-6, WoW Forever) | `/or test` on WoW Forever and look at Test Outfit 3 on the bar and the window | Test Outfit 3 shows the default chest icon, like Test Outfit 5, never a blank or question-mark icon | pass (owner-marked 2026-12-10) |
| TSM-OR-5 (TS-7, both clients) | `/or test` and look at Test Outfit 7 on the window and the bar | The icon is a shirt glyph in light blue, drawn whole and borderless on the window row and colored on the bar button. Note whether the bar crops the glyph's edges (side finding SF-2 of the bundle) | pass (owner-marked 2026-12-10) |


## 33. LibKa0s v1.130.0 adoptions (2026-12-09)

The in-client checks of the v1.130.0 re-vendor's adoptions (Ka0sAddonsCommonTasks
`docs/2026-12-09-ADDON_POLISH/`, bundle `docs/revendor/2026-12-09-v1.130.0/`). Retail and WoW Forever
unless a row says which. Unrun: the builder never marks a step passed. The Result column is the
owner's to fill.

| # | Do | See | Result |
|---|---|---|---|
| SM-RV130-OR-1 (placement, G-12) | Settings > General > Master controls: set *General visibility* to *Never*, then tick *Test mode*. Untick it. Set *General visibility* to *In combat* and tick *Test mode* again; then pull a training dummy | Under both values test mode shows the bar with its sample outfits and strip, and the bar can be dragged. Unticking under *Never* hides it again, and *General visibility* still reads *Never*. The pull ends test mode with its one line, and from then on the bar shows or hides as it did before test mode | pass (owner-marked 2026-12-10) |
| SM-RV130-OR-2 (combat refusal, LibKa0s Options minor 41) | Out of combat click Settings > General > Master controls > *Reset all settings*, leave the popup up and pull a training dummy, then click *Yes*. Repeat with General > Behavior > *Delete all outfits…* and its popup's *Delete all outfits* | Each accept does nothing: settings and outfits are as they were, and chat shows the gray *settings are locked during combat* notice once for the fight, never "Outfits can't be deleted in combat.". Out of combat both popups work as before. No Lua error | pass (owner-marked 2026-12-10) |
| SM-RV130-OR-3 (Needs tail, OptionsCompose minor 22) | Settings > Outfit Bar > Labels with Grouping on *Grouped*: hover each row under *Font*, *Use the skin's color* and *Use the skin's shadow*; untick *Show category labels* and hover them again | Every tooltip ends "Needs Show category labels.", after any class-color sentence; the rows dim while the labels are off, the swatch excepted, as before | pass (owner-marked 2026-12-10) |

## 34. Perf findings remediation (2026-12-10)

The in-client check of Ka0sAddonsCommonTasks `docs/2026-12-10-PERF_FINDINGS_REMEDIATION/` for this
addon. Unrun: the builder never marks a step passed. The Result column is the owner's to fill.

| # | Do | See | Result |
|---|---|---|---|
| PF-S-OR1 (WoW Forever, a hunter with a bow or gun) | Make an outfit of your worn gear. `/or perf start`, `/or perf measure a`, fight a few mobs with Auto Shot for 30 s or more, leave combat, `/or perf finish`, `/reload`, `/or perf report`. Then swap a bag item into a worn slot by hand and move an item between two bags | In the report, `bagSync`'s cost per call (total ms over calls) is below the 0.49 ms of capture 20261210-121303 (record the figure: it settles what a shot costs, one bag alone or one bag plus the worn slots), and a `statePoll` row is present. The outfit window and the outfit's worn mark still follow the hand swap and the bag move. No Lua error | |

## 35. LibKa0s v1.132.0 re-vendor (2026-12-13)

The in-client checks of the v1.132.0 re-vendor (Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`,
item RV-OR, bundle `docs/revendor/2026-12-13-v1.132.0/`). Retail and WoW Forever unless a row says
which. Unrun: the builder never marks a step passed. The Result column is the owner's to fill.

| # | Do | See | Result |
|---|---|---|---|
| RV132-OR-1 (load, both clients) | `/reload`, open the character sheet and the outfit window, then open the settings from the minimap button and click through every settings page and its tabs | No Lua error. The window, the bar and every settings tab look and work as before the re-vendor | pass (owner-marked 2026-12-16) |
| RV132-OR-2 (LibKa0s#138, both clients) | `/or test` with the character sheet closed, then open it; hover every sample on the bar and in the window | Only the sample outfits and their tooltips show. Your character's name and realm appear nowhere in anything the addon draws (Blizzard's own character sheet title is not the addon's) | pass (owner-marked 2026-12-16) |
| RV132-OR-3 (LibKa0s#136, both clients) | `/or perf start`, `/or perf measure a`, wait 20 s, `/or perf finish`, `/or perf report` | The report's context lines start with `client:` naming the client and its interface number. On WoW Forever the `who:` line shows your full regional name (first name and surname) and the realm ruleset, not `Name-` | pass (owner-marked 2026-12-16) |

## 36. Quick slots without click-to-open (OR-4, #4, 2026-12-13)

The in-client checks of item OR-4 (Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`; owner ruling
2026-12-13: drop click-to-open). No Blizzard flyout function is called from addon code any more, and a
locked flyout's arrow hides only after that flyout closes. Retail and WoW Forever unless a row says
which. Unrun: the builder never marks a step passed. The Result column is the owner's to fill. T-1
(§30.1) is the in-combat regression check.

| # | Do | See | Result |
|---|---|---|---|
| OR4-1 (slot clicks, both clients; expectation amended by OR-CF, 2026-12-17) | Default settings. Open the character sheet. Left-click an empty slot; left-click a filled slot while holding an item from the bags on the cursor | Neither click opens Blizzard's flyout. The held item drops into the slot as the game does it. No Lua error. (A filled slot clicked with an empty cursor now opens its flyout: §46, CF-1) | pass (owner-marked 2026-12-17) |
| OR4-2 (arrow open and close, both clients) | Open a slot's flyout with its arrow; click the arrow again; open it again and press Escape; open it again and click another slot's arrow | Each arrow click toggles the flyout, Escape closes it, and the second arrow moves the flyout to its own slot. The list is sorted with worn items left out, as before. No Lua error | pass (owner-marked 2026-12-16) |
| OR4-3 (sheet closed with a flyout open, both clients) | With *Show flyout arrows and open outward* on, open a left-column slot's flyout with its arrow and leave it open. Close the character sheet (`C`), then reopen it | The flyout closes with the sheet and does not come back on its own. On reopening every arrow is shown, turned outward, and none is stuck in its open (reversed) look. No Lua error | pass (owner-marked 2026-12-16) |
| OR4-4 (drawer turned off with a flyout open, Retail) | The sheet open, the drawer on. Open a slot's flyout with its arrow. With it still open, `/or set window.drawer false` | The open flyout and its arrow stay; every other arrow hides at once. Close the flyout with its arrow: that arrow hides then. `/or set window.drawer true` brings every arrow back. No Lua error | pass (owner-marked 2026-12-16) |
| OR4-5 (Equipment Manager pane, Retail) | The drawer on, a slot's flyout open with its arrow. Click the Equipment Manager tab, then back to the character stats tab | Blizzard's own handling: the flyout closes when the pane hides, and the arrows show again afterward (the drawer is still on). No arrow is left hidden or stuck open. No Lua error | pass (owner-marked 2026-12-16) |
| OR4-6 (ammo slot, WoW Forever, a hunter) | Pick up a stack of ammo from the bags and left-click the ammo slot with it on the cursor (or left-click the slot while it is empty); close the picker; then click the ammo slot's arrow | Both still open the addon's ammo picker (not Blizzard's flyout), and a pick equips out of combat as before | pass (owner-marked 2026-12-16) |
| OR4-7 (settings text, both clients) | Settings > Outfit Window > Character sheet: hover the first *Item flyouts* row, then the page's Defaults button | The row reads *Sort the flyout, leave out worn items*, and its tooltip says the flyout opens with the slot's arrow. Defaults names "item flyouts". Unticking the row gives Blizzard's own order with worn items back in | pass (owner-marked 2026-12-16) |

## 37. The window key opens a closed sheet on WoW Forever (OR-2, #2, 2026-12-14)

The in-client checks of item OR-2 (Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`). On WoW
Forever the *Toggle outfit window* key's button is now a secure click on the character micro button
while the sheet is closed (`taint.md`, *The window key's secure click*). Bind the key first (General >
Keybindings, or the client's Keybindings page). Unrun: the builder never marks a step passed. The
Result column is the owner's to fill.

| # | Do | See | Result |
|---|---|---|---|
| OR2-1 (closed sheet, WoW Forever) | Out of combat, the character sheet closed. Press the *Toggle outfit window* key | The sheet opens on the character tab with the outfit window docked on it. No *Open the character sheet* line in chat, and no Lua error: in particular no `TextStatusBar.lua:110: attempt to compare a secret number value (execution tainted by 'OutfitterReborn')` | pass (owner-marked 2026-12-16) |
| OR2-2 (open sheet, WoW Forever) | Press the key again; open the sheet with `C`, then press the key twice | The first press closes the window and the sheet. With the sheet opened by `C`, the presses open and then close the window (the second press takes the sheet with it). The sheet is never closed by a press that should open the window. No Lua error | pass (owner-marked 2026-12-16) |
| OR2-3 (stood down, WoW Forever) | `/or disable`, the sheet closed. Press the key; then `/or enable` and press it again | Disabled: the sheet stays closed and chat says the addon is disabled. Enabled again: the press opens the sheet and the window. No Lua error | pass (owner-marked 2026-12-16) |
| OR2-4 (combat, WoW Forever) | The sheet closed, enter combat (a training dummy) and press the key; then open the sheet with `C` in combat and press the key; leave combat and press it with the sheet closed | In combat a press with the sheet closed opens it (the window follows when combat ends, with the usual line). A press on a sheet opened in combat may close it (one stale press is accepted). After combat the key opens the sheet and window again. No `ADDON_ACTION_BLOCKED` or Lua error | pass (owner-marked 2026-12-16) |
| OR2-5 (unchanged paths, both clients) | WoW Forever: the sheet closed, `/or show`, then the minimap menu's *Show window*. Retail: the sheet closed, press the key, then `/or show` | Forever: both still print *Open the character sheet to see the outfit window.* and open nothing; the next sheet open brings the window. Retail: the key and `/or show` open the sheet and the window as before, and the key stays bound after `/reload` on both clients | pass (owner-marked 2026-12-16) |

## 38. Ammo in outfits (OR-1, #1, WoW Forever, 2026-12-14)

The in-client checks of item OR-1 (Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`; ruling D1 and
the owner's ruling 2026-12-13: ammo is opt-in per outfit, on by default for new outfits saved on a
hunter or a character whose ranged weapon fires ammo, and a missing type shows in the missing-items
report). WoW Forever only: a hunter with a bow or crossbow, a stack of arrows, and a gun with a stack of
bullets in the bags (or two kinds of arrows). Unrun: the builder never marks a step passed. The Result
column is the owner's to fill.

| # | Do | See | Result |
|---|---|---|---|
| OR1-1 (save) | Wear the bow and the arrows. Open the outfit window, click *New Outfit*, keep *Current items*, look at *Include worn ammo*, name it "Arrows" and click Done. Do the same on a mage (or a character with no ranged weapon) | On the hunter the check is ticked; on the mage it is unticked. The dialog is one row taller than on Retail and nothing overlaps. With the hunter's "Arrows" selected, the ammo slot on the sheet has a ticked checkbox in the outfit's look, the same size as the other slots' boxes and not hiding the ammo count | pass (owner-marked 2026-12-16) |
| OR1-2 (wear) | Equip the gun and switch the ammo slot to bullets (the ammo picker). Make an outfit "Bullets" from that. Wear "Arrows", then "Bullets", then "Arrows" again | Each wear swaps the ranged weapon and the ammo together: the ammo slot shows the outfit's ammo with its full count, the stack stays where it was in the bags, nothing is left on the cursor, and no Lua error | pass (owner-marked 2026-12-16) |
| OR1-3 (combat) | Wearing "Bullets", pull a target dummy and press the "Arrows" outfit's key (or click its bar button) in combat; then leave combat | Nothing changes in combat and no `ADDON_ACTION_BLOCKED` names OutfitterReborn. When combat ends the bow and the arrows go on | pass (owner-marked 2026-12-16) |
| OR1-4 (opt-in) | Select "Arrows" and untick the ammo slot's box; wear "Bullets", then "Arrows". Tick it again. Then make an outfit from *Current items* with *Include worn ammo* unticked and wear it after "Bullets" | With the box unticked, wearing "Arrows" leaves the bullets in the ammo slot. Ticking it records the ammo now worn. The unticked outfit never touches the ammo slot | pass (owner-marked 2026-12-16) |
| OR1-5 (missing) | Sell or bank every stack of the arrows, then hover "Arrows" in the outfit window and type `/or missing` | The tooltip's *Missing:* line names the arrows, the row shows the missing mark, and `/or missing` lists them. Wearing "Arrows" prints that it can't find them and leaves the ammo slot as it is | pass (owner-marked 2026-12-16) |
| OR1-6 (Equipment Manager and Birthday Suit) | Wear "Birthday Suit"; then save "Arrows" in the Equipment Manager (row mark or gear menu) and wear it from there | Birthday Suit takes the gear off but leaves the ammo slot alone. An Equipment Manager outfit shows no box on the ammo slot and never changes it (Blizzard's sets do not store ammo) | pass (owner-marked 2026-12-16) |
| OR1-7 (spent ammo, review OR-REV) | Wear "Arrows" (your only arrows), then shoot until the stack is gone. With the outfit selected and the window open, tick the ammo slot's box while no ammo is worn, then click *All* | Running out makes no temporary outfit and leaves "Arrows" holding its arrows. The ammo box stays unticked with no ammo worn, and *All* ticks every other slot without changing the outfit's ammo | pass (owner-marked 2026-12-16) |

## 39. The trigger audit and the picker regroup (OR-3, #3, 2026-12-14)

The in-client checks of item OR-3 (Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`; the per-client
verdicts are in [`superpowers/specs/2026-12-14-trigger-audit-design.md`](superpowers/specs/2026-12-14-trigger-audit-design.md)).
The owner's ruling (2026-12-13): untested triggers stay visible with a smoke row each, so every
*untested* verdict has a row below, on the clients its title names. *In Dungeon* (F3-5) is now
*Instance Type*. Run with `/or debug on`. Unrun: the builder never marks a step passed. The Result
column is the owner's to fill.

| # | Do | See | Result |
|---|---|---|---|
| OR3-1 (picker, Retail, a druid) | Right-click an outfit > *Automation*; open each category in turn. Then New outfit and drop its *Automation:* category picker | Categories, in order: General, Activities, PvP, Questing, Druid, Specialization. No *Entertainment*. General holds *Instance Type*, *Instance Difficulty*, *Has Buff*, *Target*, *Trinket Queue*, *Boot Queue*, *In Zones*, *Spellcast*, *Dance When Worn* and *Summon Pet When Worn*, and no *Spirit Regeneration*. Activities holds *Pet Battle* and no *Spellcast*. Questing holds the four content quests and *Quest Turn-in*. Specialization holds the spec rows and *Chosen Specializations*. No Lua error | pass (owner-marked 2026-12-16) |
| OR3-2 (picker, WoW Forever, a druid) | The same | Categories: General, Activities, PvP, Druid. No *Questing*, *Specialization* or *Entertainment*. General also holds *Spirit Regeneration*. Activities holds *Quest Turn-in* and no *Pet Battle*. Druid holds its forms, *Druid: Prowl* and the one spec row. *Chosen Specializations* appears nowhere. No Lua error | pass (owner-marked 2026-12-16) |
| OR3-3 (picker, both clients, a rogue) | Open the rogue's class category | *Rogue: Lockpicking* sits beside *Rogue: Stealth* (and, on WoW Forever, the spec row). Activities no longer lists it | pass (owner-marked 2026-12-16) |
| OR3-4 (migration, both clients) | Before installing this build: on WoW Forever give an outfit the *Talent Tree* trigger, and on Retail give one *Spirit Regen*. Install the build and log in; then `/reload` | At the first login, one chat line per such outfit names it and says its trigger does nothing on this client and was removed. The outfit keeps its items and icon and shows no automation mark. The `/reload` prints no line again. Other outfits' triggers are untouched | pass (owner-marked 2026-12-16) |
| OR3-5 *Instance Type* (both clients) | An outfit on *Instance Type* with *Equip in 5-man instances* only; enter a dungeon, then leave | The outfit goes on inside and comes off outside. The trigger's settings dialog is titled *Instance Type* | pass (owner-marked 2026-12-16) |
| OR3-6 *Instance Difficulty* (Retail) | An outfit with *Equip in normal dungeons* only; enter a normal dungeon, then a heroic one | On in the normal dungeon, off in the heroic one | pass (owner-marked 2026-12-16) |
| OR3-7 *Has Buff* (both clients) | An outfit listing a buff you can cast on yourself; cast it, let it fade; then repeat in combat | On while the buff is up, off when it fades. In combat (Retail) a secret aura holds the outfit rather than flapping, with no Lua error | pass (owner-marked 2026-12-16) |
| OR3-8 *Target* (both clients) | Already passed (F4-2, F4-5); re-check once with the new name | The picker and dialog read *Target*; targeting a listed creature wears the outfit | pass (owner-marked 2026-12-16) |
| OR3-9 *Trinket Queue* (both clients) | List two on-use trinkets in the upper slot; use the first | When it goes on cooldown the second is equipped within about a second | pass (owner-marked 2026-12-16) |
| OR3-10 *Boot Queue* (both clients) | List two on-use boots (or one boot and your normal boots); use the first | The ready pair is equipped when the used pair goes on cooldown; the row reads *Boot Queue* | pass (owner-marked 2026-12-16) |
| OR3-11 *In Zones* (both clients) | List your current zone, leave it, come back; then list a minimap sub-zone | On inside each, off outside | pass (owner-marked 2026-12-16) |
| OR3-12 *Spellcast* (both clients; it is under General now) | List a spell with a cast time; cast it, then another spell | On when the cast starts, off when another spell is cast | pass (owner-marked 2026-12-16) |
| OR3-13 *Summon Pet When Worn* (both clients) | Pick a companion; wear the outfit | The companion is summoned about 2 s later | pass (owner-marked 2026-12-16) |
| OR3-14 *Herbalism* (both clients) | Hover an herb node that is orange or red to you, then move off | On while hovering, off a second after. Record the node's tooltip lines if it does not fire | pass (owner-marked 2026-12-16) |
| OR3-15 *Mining* (both clients) | The same with a mining node | As OR3-14 | pass (owner-marked 2026-12-16) |
| OR3-16 *Skinning* (both clients) | Hover a skinnable corpse that is orange or red to you | As OR3-14. A gray (trivial) corpse does not fire, by design | pass (owner-marked 2026-12-16) |
| OR3-17 *Riding* (both clients) | Mount, then dismount | On while mounted, off on dismount. Default guards: not in a dungeon or battleground | pass (owner-marked 2026-12-16) |
| OR3-18 *Swimming* (both clients) | Swim, then leave the water | On in the water, off about 2.5 s after leaving it | pass (owner-marked 2026-12-16) |
| OR3-19 *Fishing* (Retail) | Wear the outfit; cast Fishing | Find Fish tracking is selected while worn and restored when removed (T7) | pass (owner-marked 2026-12-16) |
| OR3-20 *Dining* (both clients) | Eat or drink below 85 % health or mana | On while eating or drinking, off when both are above 85 % or the buff ends | pass (owner-marked 2026-12-16) |
| OR3-21 *Falling* (both clients) | Jump off a ledge high enough to fall for a few seconds | On after about 4 s of falling, off on landing | pass (owner-marked 2026-12-16) |
| OR3-22 *Resting* (both clients) | Enter an inn, then leave it | On inside, off outside | pass (owner-marked 2026-12-16) |
| OR3-23 *Cooking* (Retail) | Open the Cooking window, then close it; with *Summon Pierre* on if you own Pierre | On while the window is open (the pet summoned), off when it closes | pass (owner-marked 2026-12-16) |
| OR3-24 *Pet Battle* (Retail; it is under Activities now) | Start and finish a pet battle | On at the battle's start, off at its end | pass (owner-marked 2026-12-16) |
| OR3-25 *PvP Flagged* (both clients) | `/pvp` on, then off once the flag drops | On when flagged, off when not | pass (owner-marked 2026-12-16) |
| OR3-26 *Argent Tournament* (Retail) | Mount an Argent Tournament steed | On while riding it, off after | pass (owner-marked 2026-12-16) |
| OR3-27 *Vigilance on Wings* (Retail) | On the quest, ride an Aviana's Guardian | On while riding, off after | pass (owner-marked 2026-12-16) |
| OR3-28 *Flame Leviathan* (Retail) | Enter a Flame Leviathan encounter vehicle in Ulduar, exit it out of combat | On in the vehicle, off after exiting once combat ends | pass (owner-marked 2026-12-16) |
| OR3-29 *The Multiphase Survey* (Retail) | With the quest, enter Nagrand (Draenor); complete it or leave | On in Nagrand while on the quest, off after | pass (owner-marked 2026-12-16) |
| OR3-30 *Quest Turn-in* (both clients; under Activities on WoW Forever) | Talk to a quest giver to turn in a completed quest | On at the turn-in window, off when it closes | pass (owner-marked 2026-12-16) |
| OR3-31 *Druid: Caster Form* (both clients) | Shift into a form and back to caster | On in caster form (about 0.1 s late), off in a form | pass (owner-marked 2026-12-16) |
| OR3-32 *Druid: Bear Form* (both clients) | Shift into Bear Form. On WoW Forever at level 40 or above also shift into Dire Bear Form | On in Bear Form. On WoW Forever also on in Dire Bear Form (9634, owner ruling D10; §40 D10-1) | pass (owner-marked 2026-12-16) |
| OR3-33 *Druid: Cat Form* (both clients) | Shift into Cat Form and out | On in the form, off out of it | pass (owner-marked 2026-12-16) |
| OR3-34 *Druid: Travel Form* (both clients) | The same with Travel Form | As OR3-33 | pass (owner-marked 2026-12-16) |
| OR3-35 *Druid: Moonkin Form* (both clients) | The same with Moonkin Form | As OR3-33 | pass (owner-marked 2026-12-16) |
| OR3-36 *Druid: Tree of Life* (Retail) | Cast Incarnation: Tree of Life | On while it lasts, off after | pass (owner-marked 2026-12-16) |
| OR3-37 *Druid: Prowl* (both clients) | Prowl. On WoW Forever with Prowl rank 2 or 3 trained, Prowl again | On while prowling. On WoW Forever also on at rank 2 or 3 (6783, 9913, owner ruling D10; §40 D10-2) | pass (owner-marked 2026-12-16) |
| OR3-38 *Rogue: Lockpicking* (both clients) | Hover a locked lockbox that is orange or red to you | On while hovering. Record the box's tooltip lines on Retail if it does not fire (the wording is unverified there) | pass (owner-marked 2026-12-16) |
| OR3-39 *Rogue: Stealth* (both clients) | Stealth and unstealth. On WoW Forever with Stealth rank 2 or higher, stealth again | On while stealthed. On WoW Forever also on at rank 2 to 4 (1785 to 1787, owner ruling D10; §40 D10-3) | pass (owner-marked 2026-12-16) |
| OR3-40 *Shaman: Ghost Wolf* (both clients) | Cast Ghost Wolf and cancel it | On in the form, off after | pass (owner-marked 2026-12-16) |
| OR3-41 *Hunter: Feign Death* (both clients) | Feign Death and stand up | On while feigning, off after | pass (owner-marked 2026-12-16) |
| OR3-42 *Chosen Specializations* (Retail) | Tick one spec; switch to it, then to another | On about 0.5 s after switching to the ticked spec, off after switching away | pass (owner-marked 2026-12-16) |
| OR3-43 *Spirit Regeneration* (WoW Forever, a mana user) | Cast a spell that costs mana, then wait 5 s without casting | Off during the five seconds after the cast, back on after them | pass (owner-marked 2026-12-16) |
| OR3-44 spec rows (Retail; WoW Forever) | Retail: an outfit on your second spec's row; switch spec. WoW Forever: the seeded spec outfit; `/reload` | Retail: on about 0.5 s after the switch, off on switching back. Forever: the class's one spec row is under the class's category and wears its outfit at login | pass (owner-marked 2026-12-16) |
| OR3-45 zones (Retail) | Enter a battleground and an arena with an outfit on *Battleground*, *Arena* and that map's row | The map's outfit is worn over the generic one, and `/or zone` shows the map id and the active ids (T4) | pass (owner-marked 2026-12-16) |

## 40. Every spell rank on WoW Forever (OR-D10, owner ruling D10, 2026-12-14)

The owner's ruling D10 (2026-12-14, "need more than just rank 1"): the built-in form and aura triggers
match every rank WoW Forever has, not only rank 1. The rank ids are Forever-only keys in
`defaults/TriggerData.lua`, taken from the frozen 1.60.1 DB2 (`seed-research/2026-11-15-forever/`);
Retail's tables are unchanged. Run with `/or debug on`. Unrun: the builder never marks a step passed.
The Result column is the owner's to fill.

| # | Do | See | Result |
|---|---|---|---|
| D10-1 *Druid: Bear Form* (WoW Forever, a druid level 40 or above) | Give an outfit *Druid: Bear Form*. Shift into Dire Bear Form, then back to caster | The outfit is on in Dire Bear Form and off in caster form. No Lua error | pass (owner-marked 2026-12-16) |
| D10-2 *Druid: Prowl* (WoW Forever, a druid with Prowl rank 2 or 3) | Give an outfit *Druid: Prowl*. Prowl with the highest rank, then break it | On while prowling, off after. No Lua error | pass (owner-marked 2026-12-16) |
| D10-3 *Rogue: Stealth* (WoW Forever, a rogue with Stealth rank 2 or higher) | Give an outfit *Rogue: Stealth*, with *Enable auto loot while equipped* on. Stealth with the highest rank, then unstealth | On while stealthed (auto loot on), off after (auto loot back as it was). No Lua error | pass (owner-marked 2026-12-16) |
| D10-4 Retail unchanged (Retail, a druid and a rogue) | Bear Form, Prowl and Stealth with outfits on their triggers | Each is on in its form or aura and off after, as OR3-32, OR3-37 and OR3-39 | pass (owner-marked 2026-12-16) |

## 41. LibKa0s v1.133.0 re-vendor (RV133-OR, 2026-12-14)

The in-client check of the v1.133.0 re-vendor (Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md`,
item RV133-OR, bundle `docs/revendor/2026-12-14-v1.133.0/`). Unrun: the builder never marks a step passed.
The Result column is the owner's to fill.

| # | Do | See | Result |
|---|---|---|---|
| RV133-OR-1 debug console minimize (both clients) | `/reload`, then `/or debug`. Click the minimize mark (between Clear and the settings mark), then click it again | No Lua error. The title bar reads Copy, Clear, minimize, settings, close. The console folds to its title bar without moving, and expands back to the height it had | pass (owner-marked 2026-12-16) |

## 42. The outfit bar folds to its band (MIN-OR, ruling D8, 2026-12-14)

The in-client checks of the outfit bar's minimize mark (Ka0sAddonsCommonTasks
`docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md`, ruling D8; standalone-windows, *The minimize mark*).
Retail and WoW Forever unless a row says which. Unrun: the builder never marks a step passed. The Result
column is the owner's to fill.

| # | Do | See | Result |
|---|---|---|---|
| MIN-OR-1 the mark (both clients) | `/or bar show`. Look at the bar's Outfits band, then hover each mark on it | The band reads, left to right after the title: lock, minimize, settings, close. The minimize mark's tooltip says *Minimize window*. Hovering it holds the bar at full opacity, as the other marks do | pass (owner-marked 2026-12-16) |
| MIN-OR-2 fold and expand (both clients) | Click the minimize mark, then click it again | Folded, only the Outfits band shows, at the same width and in the same place; the mark turns to expand and its tooltip says *Expand window*. Expanded, every outfit button and label is back where it was. No Lua error | pass (owner-marked 2026-12-16) |
| MIN-OR-3 bottom corner (both clients) | Drag the bar to the bottom half of the screen so it grows up, fold it, drag the folded band a little, then expand it | Folding and expanding never move the band. After the drag the expanded bar opens from where you dropped the band, not lower or higher | pass (owner-marked 2026-12-16) |
| MIN-OR-4 it stays folded (both clients) | Fold the bar, `/reload`, then switch to another profile and back on the Profiles page | After the reload the bar is still folded. A profile that never folded its bar shows it expanded; switching back shows the first profile's bar folded again, in its saved place | pass (owner-marked 2026-12-16) |
| MIN-OR-5 in combat (both clients) | Fold or expand the bar in combat (attack a training dummy) | It folds and expands in combat; no blocked-action message and no Lua error | pass (owner-marked 2026-12-16) |
| MIN-OR-6 test mode (both clients) | `/or test`, fold the bar, then end test mode | Folded in test mode the band keeps the amber test strip under it. After test mode the bar is still folded (the fold is the profile's, like the lock) | pass (owner-marked 2026-12-16) |
| MIN-OR-7 the window has none (both clients) | Open the character sheet with the outfit window docked; also `/or test` with the sheet closed | The outfit window carries no minimize mark, docked or in test mode's stand-alone place (ruling D2) | pass (owner-marked 2026-12-16) |

## 43. Test and sim mode re-look (2026-12-14)

What test mode shows of the 2026-12-13 batch's features after the re-look (bundle `docs/test-sim/2026-12-14/`,
the `04_PLAN.md` ledger). Retail and WoW Forever unless a row says which. Unrun: the builder never marks a
step passed. The Result column is the owner's to fill.

| # | Do | See | Result |
|---|---|---|---|
| TSM-OR-6 (TS-1, Retail) | `/or test`. Click Test Outfit 2's gear > *Automation*, open *Questing*; then Test Outfit 6's gear > *Automation* | Test Outfit 2's row reads *Automation: Quest Turn-in*, and *Quest Turn-in* is ticked under *Questing*. Test Outfit 6's reads *Automation: Fishing*; *Fishing...* sits under *Activities*; *Turn trigger off* is ticked. Every row is grayed with *Not available in test mode* | pass (owner-marked 2026-12-16) |
| TSM-OR-7 (TS-1, WoW Forever) | The same on WoW Forever | The categories are General, Activities, PvP and your class; no *Questing*. *Quest Turn-in* is ticked under *Activities* for Test Outfit 2; Test Outfit 6 as on Retail | pass (owner-marked 2026-12-16) |
| TSM-OR-8 (TS-2, both clients) | With test mode off, fold the outfit bar. `/or test`; expand the bar; fold it; end test mode | Test mode starts on the band with the amber strip under it and no buttons. Expanded, the seven sample outfits show. Folded again and test mode ended, the bar stays folded, with no strip | pass (owner-marked 2026-12-16) |
| TSM-OR-9 (TS-3, WoW Forever) | The sheet closed, `/or test` (the window alone mid-screen). Press *Toggle outfit window*; press it again | The first press opens the character sheet with the outfit window docked on it, still listing the sample outfits under the strip. The second closes both. Test mode stays on (the bar keeps its strip). No Lua error | pass (owner-marked 2026-12-16) |

## 44. The fade and the Window tab (FF-OR, LibKa0s#98, 2026-12-15)

The in-client checks of the LibKa0s v1.134.0 re-vendor and the fade (Ka0sAddonsCommonTasks
`docs/2026-12-15-FADE_AND_FOLDED_MARKER/00_PLAN.md`, items FF-1 and FF-2; bundle `docs/revendor/2026-12-15-v1.134.0/`).
The routed frames: the outfit window (it holds secure children, so it fades in only and hides at once), the
outfit bar and the dialogs; the library's own windows (the debug console, the perf panel) follow the same tab.
The folded mode marker (FF-3) changes nothing here: folded, the bar keeps its amber test strip (MIN-OR-6).
Retail and WoW Forever unless a row says which. Unrun: the builder never marks a step passed. The Result
column is the owner's to fill.

| # | Do | See | Result |
|---|---|---|---|
| FF-OR-1 the Window tab (both clients) | `/or config`, General page | The tabs read Master controls, Behavior, Window, Skin, Keybindings. Window holds *Fade windows and displays* (ticked), *Fade-in duration (s)* and *Fade-out duration (s)*, both at 0.2 | pass (owner-marked 2026-12-16) |
| FF-OR-2 the outfit bar fades (both clients) | `/or bar show`, then `/or bar hide` | The bar fades in over about 0.2 s and settles at the Master opacity; hiding, it fades out and then disappears. No Lua error | pass (owner-marked 2026-12-16) |
| FF-OR-3 bar reversal (both clients) | Bind *Toggle outfit bar*; press it twice quickly while the bar shows | The second press catches the fade-out: the bar fades back in from where it was and never blinks out | pass (owner-marked 2026-12-16) |
| FF-OR-4 bar opacity (both clients) | Set Master controls > opacity to 50 %, `/or bar hide`, `/or bar show`; hover the bar, move away | The bar fades in to half opacity, not full. Hover still brings it to full opacity, and moving away still eases it back down | pass (owner-marked 2026-12-16) |
| FF-OR-5 the outfit window (both clients) | Open the character sheet and the outfit window with the sheet button; close it with the button | The window fades in beside the sheet. It closes at once (it holds secure rows, so it never fades out). Right after a close, one click opens it again | pass (owner-marked 2026-12-16) |
| FF-OR-6 the dialogs (both clients) | On the outfit window, *New outfit*; close it with X. Open it, press Cancel. Open it, press Escape | The dialog fades in and fades out on X and Cancel. Escape closes it at once. No dialog half-shows | pass (owner-marked 2026-12-16) |
| FF-OR-7 dialog reversal (both clients) | Open *New outfit*, press X and click *New outfit* again before it has faded | The dialog fades back in from where it was and stays open, with an empty name | pass (owner-marked 2026-12-16) |
| FF-OR-8 library windows follow (both clients) | `/or debug`, close it with X | The debug console fades in and out with the same timing as the bar | pass (owner-marked 2026-12-16) |
| FF-OR-9 0 s is instant (both clients) | Window tab: set both durations to 0. Repeat FF-OR-2 and FF-OR-6 | The bar and the dialogs appear and vanish at once | pass (owner-marked 2026-12-16) |
| FF-OR-10 the switch off (both clients) | Window tab: untick *Fade windows and displays* | Both sliders gray out. Repeat FF-OR-2, FF-OR-5 and FF-OR-6: nothing fades | pass (owner-marked 2026-12-16) |
| FF-OR-11 per profile (both clients) | Turn the fade off on one profile; switch to another on the Profiles page, then back | The other profile still fades (on, 0.2 s). Back on the first, nothing fades | pass (owner-marked 2026-12-16) |
| FF-OR-12 test mode (both clients) | `/or test` with the sheet closed, then end test mode | The bar (with its amber strip) and the stand-alone window fade in; ending test mode fades the bar out with its strip, which never vanishes before the bar does | pass (owner-marked 2026-12-16) |
| FF-OR-13 Tool window scale (both clients; RV-OR, LibKa0s#167) | General > Window: set the fourth row, *Tool window scale* (0.5 to 2, at 1), to 1.5 with the debug console open (`/or debug`). Open the copy window (the console's Copy), the performance panel (`/or perf`), the icon browser (*Choose icon...* in an outfit's editor) and the skin picker (`/or skin`). Fold the console. Set the row back to 1. Then at 2, on the smallest screen you use, drag the console, `/reload` and open it | The console grows around its own center; each window is larger and opens where it did before; the outfit window and the outfit bar do not change size; folded, the console's title bar stays put; at 1 every open one returns to its size; at 2 the title bar and close mark can be reached, and after the reload it is on screen. No Lua error | pass (owner-marked 2026-12-29) |
| FF-OR-14 the default in a tooltip (both clients; RV-OR, LibKa0s#168) | Hover three rows the library composes: General > Master controls > Master scale, General > Window > Fade-in duration (s) and Outfit Bar > Labels > Font size | Each tooltip gives the default once ("Default: 1.", "Default: 0.2 seconds.", "Default: 11."), before any "Needs ..." line. No Lua error | pass (owner-marked 2026-12-29) |
| FF-OR-15 Tool window scale names this addon's windows (both clients; R2-OR, LibKa0s#179) | General > Window: hover *Tool window scale*. Then open each window it names: `/or debug`, the console's Copy, `/or perf`, an outfit's menu > *Change icon...*, and `/or skin` | The tooltip says "Scales this addon's debug console, copy, performance, icon and skin picker windows. Separate from Master scale.", then "Default: 1."; no export or simulator window is named, and each of the five opens. No Lua error | | pass (the owner's word, 2027-01-01) |

Owed by the LibKa0s v1.148.0 re-vendor (2026-12-28; `docs/revendor/2026-12-28-v1.148.0/`, RV-OR of Ka0sAddonsCommonTasks `docs/2026-12-28-ISSUE_BATCH/`): FF-OR-13 and FF-OR-14, new. Results blank.

Owed by the LibKa0s v1.149.0 re-vendor (2026-12-29; `docs/revendor/2026-12-29-v1.149.0/`, R2-OR of Ka0sAddonsCommonTasks `docs/2026-12-29-ISSUE_BATCH_2/`): FF-OR-15, new. Result blank.

## 45. Test and sim mode re-look (2026-12-16)

Test mode under the fade after the re-look (bundle `docs/test-sim/2026-12-16/`, the `04_PLAN.md` ledger).
Retail and WoW Forever unless a row says which. Unrun: the builder never marks a step passed. The Result
column is the owner's to fill.

| # | Do | See | Result |
|---|---|---|---|
| TSM-OR-10 (TS-1, both clients) | With the bar off (*Show outfit bar* unticked) and the fade on at 0.2 s, `/or test`; end test mode, and at once turn it on again | Test mode's bar fades in with the amber strip already under its band. Ending it, the bar fades out still showing the sample outfits and the strip; turned back on before it is gone, it fades back in from where it was, the strip never leaving. No Lua error | pass (owner-marked 2026-12-17) |
| TSM-OR-11 (TS-2, both clients) | Test mode on, the fade on: `/or bar hide`, then `/or bar show` | The bar fades out with its strip and the samples, and test mode stays on (the window keeps its strip). It fades back in with the strip. After test mode ends, *Show outfit bar* is as it was | pass (owner-marked 2026-12-17) |
| TSM-OR-12 (TS-3, both clients) | The sheet closed, the fade on: `/or test` (the window alone mid-screen), then end test mode | The window fades in with its strip under the title band. Ending test mode, the window vanishes at once, without a fade-out, while the bar (if it was off) fades out | pass (owner-marked 2026-12-17) |

## 46. A slot click opens its flyout (OR-CF, 2026-12-17)

The owner's request of 2026-12-16/17: left-clicking an equipped item on the character sheet picks it up
and also opens that slot's flyout, out of combat, on both clients. `modules/QuickSlots_Click.lua` arms
the slot's own arrow while the pointer is over a filled slot, so the one click reaches Blizzard's arrow
and slot handlers; no Blizzard flyout function is called ([taint.md](taint.md)). This section is numbered
46 because §45 was already taken. Pre-flight as §30 (`/console scriptErrors 1`, `/console taintLog 1`,
BugSack, a target dummy, default settings so *Show flyout arrows and open outward* is on).
Unrun: the builder never marks a step passed. The Result column is the owner's to fill.

| # | Do | See | Result |
|---|---|---|---|
| CF-1 (WoW Forever) | Open the character sheet. With an empty cursor and no modifier key, left-click the equipped head item | The item is on the cursor and the head slot's flyout is open beside the slot, locked (it stays open when the pointer moves away; the arrow shows its open art). The tooltip showed while hovering the slot. Put the item back | pass (owner-marked 2026-12-17) |
| CF-2 (WoW Forever) | On a filled slot: press, drag the item off and drop it back; right-click an on-use item (a trinket); shift-click an item into chat | The drag picks the item up as before, the right-click uses the item, the shift-click links it, each exactly as without the addon, and none of them opens a flyout. No Lua error | pass (owner-marked 2026-12-17) |
| CF-3 (WoW Forever) | `/or set window.drawer false` (no arrows shown) with the Equipment Manager closed. Left-click a filled slot, put the item back, then `/or set window.drawer true` | With no arrow shown the click only picks the item up and opens no flyout. With the drawer back on, CF-1 works again | pass (owner-marked 2026-12-17) |
| CF-4 (WoW Forever) | Hover a filled slot (armed) and, keeping the pointer on it, enter combat (hit the dummy). Left-click the slot in combat; leave combat | No Lua error and no `ADDON_ACTION_BLOCKED` (BugSack, the red *Interface action failed* text). In combat the click does only what the game does without the addon and opens no flyout; or, if the slot stayed armed because lockdown came first (the documented worst case, [known-limitations.md](known-limitations.md)), it opens the flyout with no blocked action. After combat CF-1 works again | pass (owner-marked 2026-12-17) |
| CF-5 (WoW Forever, T-1 regression) | Out of combat, open a slot's flyout by left-clicking its item (CF-1) and put the item back; close the flyout. Enter combat, open a weapon slot's flyout with its **arrow** and pick a weapon from it | The weapon equips. No blocked action, no BugSack entry, no `taint.log` line naming OutfitterReborn | pass (owner-marked 2026-12-17) |
| CF-6 (WoW Forever, taint proof) | Left-click the equipped head item (the flyout opens, CF-1), then `/run local f=EquipmentFlyoutFrame print(issecurevariable(CharacterHeadSlotPopoutButton,"flyoutLocked"), issecurevariable(f,"button")) for i,b in ipairs(f.buttons or {}) do if b:IsShown() then print(i, issecurevariable(b,"location"), issecurevariable(b,"id")) end end` | Every value printed is `true` (no tainting addon named) | pass (owner-marked 2026-12-17) |
| CF-8 (both clients) | Hover a filled slot (armed) and keep the pointer on it for a few seconds, moving it inside the slot | The item's tooltip shows and stays while the pointer is on the slot, as without the addon, and hides when the pointer leaves | pass (owner-marked 2026-12-17) |
| CF-9 (WoW Forever) | Open your bags over the character sheet and click a bag so it comes to the front. Left-click a filled slot (the item comes up and the flyout opens), put the item back and close the flyout. Hover the slot's arrow and `/fstack` | The arrow sits just under its slot as before (its frame level 3 below the slot's), and clicking the arrow itself still opens and closes the flyout | pass (owner-marked 2026-12-17) |
| CF-7 (Retail) | CF-1 to CF-6 and CF-8 on Retail (the owner assumed Retail behaves as WoW Forever; CF-6 with the same `/run` line) | As on WoW Forever, each row | pass (owner-marked 2026-12-17) |

## 47. Window titles read the bare name (WT-OR, 2026-12-18)

The owner's ruling of 2026-12-18: a window's title bar reads the addon's name without the brand word
(Ka0sAddonsCommonTasks docs/2026-12-18-WINDOW_TITLES). The settings category, the key-binding header,
the broker label and the diagnostics markers keep "Ka0s Outfitter Reborn". Unrun: the builder never
marks a step passed. The Result column is the owner's to fill.

| # | Do | See | Result |
|---|---|---|---|
| WT-OR-1 (both clients) | `/or debug`; then `/or perf start` (and `/or perf finish`); then the outfit menu's *Change icon...* | The console's title bar reads **Outfitter Reborn — Debug**, the perf panel's **Outfitter Reborn — Perf Run**, the icon browser's **Outfitter Reborn**; none says "Ka0s". Settings → AddOns and Options → Keybindings still read **Ka0s Outfitter Reborn** | pass (owner-marked 2026-12-19) |

## 48. Frame budgets fix round (PL-R-OutfitterReborn, 2026-12-20)

The perf audit's fix round (Ka0sAddonsCommonTasks docs/2026-12-19-PERF_LOADS_WINDOWS): the outfit
window repaints from kept caches, the genetic search yields within 4 ms a frame, the broker hover and
the Title submenu reuse kept lists, the login's SavedVariables work waits out combat, and the opens
are timed in `/or debug` ([performance.md](performance.md#the-fix-round-pl-r-outfitterreborn-2026-12-20)).
Unrun: the builder never marks a step passed. The Result column is the owner's to fill.

| # | Do | See | Result |
|---|---|---|---|
| PL-OR-1 (both clients) | With 50 or more outfits, open the character sheet and scroll the outfit window with the mouse wheel, top to bottom and back | Each wheel step moves at once with no hitch; every row shows the right outfit, icon and status color | owner reported pass (2026-12-25) |
| PL-OR-2 (both clients) | Click several outfits in the window; fold and unfold a category; switch skins once | The selection moves at once; a fold or unfold has no hitch and the counts are right; after the skin switch the rows repaint in the new skin | owner reported pass (2026-12-25) |
| PL-OR-3 (both clients) | Close and reopen the character sheet; wear an outfit; move an item an outfit uses into the bank or another bag | The window reopens at once with the same list and folds; the worn mark and the missing or banked status colors follow the wear and the move | owner reported pass (2026-12-25) |
| PL-OR-4 (both clients) | `/or test`, then `/or test` again | Test mode starts and stops with no hitch; the real list comes back as it was | owner reported pass (2026-12-25) |
| PL-OR-5 (both clients) | Hover the Outfits broker twice; then create an outfit and hover again; move an item an outfit uses and hover again | The menu opens quickly; the new outfit is listed in its sorted place; the status colors match the window's | owner reported pass (2026-12-25) |
| PL-OR-6 (both clients) | New outfit, *Best for* a stat (Stamina), Done; and a stat no item has | The outfit is built from the same items as before this round; a stat no item has still shows the dialog's warning line | owner reported pass (2026-12-25) |
| PL-OR-7 (both clients) | An outfit's menu, *Title*: read the list; earn or lose a title if you can (or `/reload` after one), then open it again | The known titles are listed, sorted, as before; a newly earned title is listed the next time | owner reported pass (2026-12-25) |
| PL-OR-8 (both clients) | Rebuild a complex (two-stat) smart outfit, first normally, then with *High speed* checked | Both finish with an outfit; no stutter while either runs; high speed finishes sooner. Owner's call: is high speed fast enough at up to three 4 ms resumes (about 12 ms) a frame, against the old 100 ms a frame? | owner reported pass (2026-12-25) |
| PL-OR-9 (both clients) | `/or debug on`; open the outfit window, fold a category, open an outfit's menu, hover the Outfits broker, build a *Best for* outfit; then `/or diagnostics` | The console has `[TIMING]` lines for `outfit window (first)`, `outfit list rebuild`, `outfit menu`, `outfits broker menu` and `simple search`, each with ms and heap; an over-budget line says so. The report has a `timing` section: `large data loads: none`, then a line per label | owner reported pass (2026-12-25) |
| PL-OR-10 (both clients) | Start a fight (a target dummy), `/reload` mid-fight, keep fighting 5 s, then leave combat | Nothing is seeded, worn or bound during the fight; about a second after combat ends the addon finishes loading (the triggers work, Equipment Manager sets are mirrored) | owner reported pass (2026-12-25) |
| PL-OR-11 (both clients) | `/or debug on` and play normally for a few minutes, swapping outfits and opening the window | No `long frame` line names Outfitter Reborn's work; if one does, copy it into the result | owner reported pass (2026-12-25) |

## 49. Icon art cropped 0.08 through the library (IR-R-OutfitterReborn, 2026-12-22)

The owner's ruling R10 of 2026-12-21 (Ka0sAddonsCommonTasks docs/2026-12-21-IS_REDESIGN_LK140): game
icon art is cropped 0.08 a side through LibKa0s (v1.138.0), replacing the 0.07 of the hand-written
crops. The window rows, the bar, the broker object and its menu, and the sheet button all crop through
the library now; WoW Forever's side-tab button, drawn whole before, was cropped too, until owner
call C2 of 2026-12-22 put it back to whole like its neighbors (FU-OR-TAB, IR-OR-3). Glyphs stay whole.
The library's re-vendor also brings #140 (a title that does not fit slides left and ends in an
ellipsis) and #160 (kept bodies). Unrun: the builder never marks a step passed. The Result column is
the owner's to fill.

| # | Do | See | Result |
|---|---|---|---|
| IR-OR-1 (both clients) | Open the character sheet and the outfit window; show the outfit bar; look at item and outfit icons in the rows and on the bar | Every game icon is cropped a touch tighter than before (0.08 a side), except the Forever side tab (IR-OR-3): no bevel or art border at any edge; the 1 px skin edge still frames each one. Glyph outfit icons are drawn whole | owner reported pass (2026-12-25) |
| IR-OR-2 (Retail) | Look at the character sheet's Outfitter tab button on the stock sheet | The outfit icon in the tab is cropped (no bevel), sized and centered as before against the neighboring tabs | owner reported pass (2026-12-25) |
| IR-OR-3 (Forever) | Open the character sheet on the stock strip; look at the Outfitter side tab | The outfit icon fills the tab as the mode tabs' icons do, **drawn whole like its neighbors** (owner call C2, FU-OR-TAB); still whole after a *Default outfit icon* change in settings. On ChonkyCharacterSheet the round masked icon is unchanged | owner reported pass (2026-12-25) |
| IR-OR-4 (both clients) | With nothing worn, look at the Outfits broker object (a display such as Titan Panel or ElvUI's datatext); hover it and read the menu | The broker icon is cropped (no bevel); the menu rows' item icons are cropped and glyphs drawn whole | owner reported pass (2026-12-25) |
| IR-OR-5 (both clients) | Narrow the outfit window to its minimum width; open the icon browser (*Change icon...*) and `/or debug` | Each title reads whole, or slides left and ends in an ellipsis where it does not fit; no title runs under the title-bar marks (LibKa0s #140) | owner reported pass (2026-12-25) |
| IR-OR-6 (both clients) | In settings, switch between the side rail's pages and back; switch the profile; switch skins | Each page comes back at once with its controls and values as they were, repainted in the new skin after the switch (LibKa0s #160 kept bodies) | owner reported pass (2026-12-25) |
| IR-OR-7 (both clients) | Give an outfit a glyph icon (*Change icon...*, Glyphs tab, e.g. a sword in a color) and another a game icon; show the outfit bar; switch skins and back | On the bar the glyph is drawn whole, as in its outfit window row, and the game icon cropped 0.08 a side; still so after the skin switch and after the bar reorders its buttons | owner reported pass (2026-12-25) |

## 50. Test and sim mode re-look (2026-12-26)

The outfit window's cached list across test mode (bundle `docs/test-sim/2026-12-26/`, TS-1, the
`04_PLAN.md` ledger): a change made while test mode shows the samples is in the real list when it ends.
Unrun: the builder never marks a step passed. The Result column is the owner's to fill.

| # | Do | See | Result |
|---|---|---|---|
| TSM-OR-13 (TS-1, both clients) | Open the character sheet with the outfit window docked. `/or test`; move an item one of your outfits uses into another bag; `/or test` again | The window lists your real outfits again, and the moved item shows where it now is, with no `/reload`. No Lua error | ruled passed (owner, 2026-12-26) |

## 51. Test and sim mode re-look (2026-12-30)

The held states of test mode (bundle `docs/test-sim/2026-12-30/`, TS-1 and TS-2, the `04_PLAN.md`
ledger): `/or test full` and `/or test empty`. Unrun: the builder never marks a step passed. The Result
column is the owner's to fill.

| # | Do | See | Result |
|---|---|---|---|
| TSM-OR-14 (TS-1, both clients) | `/or test full`; scroll the outfit window's list to its end with the wheel and the scroll bar; look at Test Outfit 8's row; then, in Outfit Bar > Layout, set *Maximum icons per line (0 = no limit)* to 4 and back to 0 | The window shows a scroll bar and reaches the last sample, Test Outfit 18. The bar shows eighteen outfits, in lines of 4 while the setting says so. Both carry the strip. Test Outfit 8's long name stays on its one line and ends in an ellipsis (TS-3). No Lua error | pass (the owner's word, 2027-01-01) |
| TSM-OR-15 (TS-2, both clients) | With test mode on, drag the bar and, with the sheet closed, the window; `/or test empty`; `/or test full`; then `/or test` | Empty shows the two category headers with nothing under them and a bar with no icons, both under the strip. Neither the bar nor the window moves on a swap. The last command ends test mode. No Lua error | pass (the owner's word, 2027-01-01) |

## 52. Pre-release fixes (2026-12-31)

The fixes the owner ruled in for the pre-release run of 2026-12-31. Unrun: the builder never marks a
step passed. The Result column is the owner's to fill.

| # | Do | See | Result |
|---|---|---|---|
| FX-OR-1 (OR-20, both clients) | `/or diagnostics`; press **Copy** in the console at once. Run it again and `/or disable` at once, then `/or enable` | The report starts at once, with both of its markers and no stutter. One of 100 lines or fewer is there whole; a longer one (many outfits) fills in within a moment. The copied text holds the whole report. A disable in time to catch a long one leaves one line saying how many lines were not written. No Lua error | pass (the owner's word, 2027-01-01) |
| FX-OR-2 (TS-3, both clients) | Rename an outfit to a name longer than the outfit window's row, and look at a long item name in the window's item sections | Each name stays on its one line and ends in an ellipsis, touching neither the rows beside it nor the marks at its right. Shorter names look as before | pass (the owner's word, 2027-01-01) |
| FX-OR-3 (TS-2, both clients) | The character sheet closed, *Outfit window scale* at 1.25, `/or test`. Set the scale to 2, then to 0.5. Drag the window and set the scale to 2; end test mode. `/or test` again, drag the bar and set the scale back to 1.25 | At each size the bar moves to just left of the centered window, never under it. With the window dragged, the bar stays where it is; with the bar dragged, it stays where you dropped it. The bar's size never changes. No Lua error | pass (the owner's word, 2027-01-01) |

## 53. Settings review (2026-12-31)

What the owner ruled in from the settings review (`docs/settings/2026-12-30/`). Unrun: the builder never
marks a step passed. The Result column is the owner's to fill.

| # | Do | See | Result |
|---|---|---|---|
| SET-OR-1 (D-1, both clients) | Open the character sheet and the outfit window without touching any setting. Then Settings > Outfit Window > Character sheet: move *Outfit window scale* to 0.5, 2 and back to 1.25. Set it to 1.5 in a fight, then leave the fight | Before any change the window looks exactly as before. It resizes at once and stays flush with the sheet's edge and top at every size. The change made in the fight shows when the window comes back after it. The label reads on one line. No Lua error | pass (the owner's word, 2027-01-01) |
| SET-OR-2 (D-1, both clients) | Same tab: lower *Outfit window opacity* to 20%, close and open the window, click an outfit in it, then put it back to 100%. Set the scale to 2, close the sheet, then `/or test` | The window turns see-through at once, opens by fading in to that level, and its rows still take clicks. At 100% it is solid as before. The test window stands centered at its new size under its strip, with the bar just left of it. The outfit bar never changes size or opacity. No Lua error | pass (the owner's word, 2027-01-01) |
| SET-OR-3 (D-3, both clients) | Settings > General > Behavior: read *Mute sounds while changing outfits* and *Announce outfits worn by key binding*, and hover both and *Compare items with your outfits* | Each label reads on one line. The mute tooltip says it turns the game's sound effects off during a change; the compare tooltip names the comparison key and the limit of five. Both switches still do what they did | pass (the owner's word, 2027-01-01) |
| SET-OR-4 (D-4, both clients) | Settings > Outfit Bar: read the first tab's name; hover *Opacity in combat (%)*; hover the lock on the bar's header | The first tab reads *General* and holds the bar's switch, the slider and *Reset position*. Both texts point to *the General page > Master controls* | pass (the owner's word, 2027-01-01) |
| SET-OR-5 (D-5, both clients) | Settings > Outfit Bar > Layout: read *Maximum icons per line (0 = no limit)*, *Horizontal growth direction* and *Vertical growth direction*; hover *Vertical layout*, then tick it with *Grouping* at Grouped and at Collapsed | Each label reads on one line. The tooltip matches both groupings: a column for each category, or one column. The bar draws as before with nothing changed | pass (the owner's word, 2027-01-01) |
| SET-OR-6 (D-1 and D-6, the page's layout, both clients) | Settings > AddOns > Ka0s Outfitter Reborn > Outfit Window: read both tabs, then turn each *Item flyouts* row off and on with the character sheet open | Character sheet shows *Outfit window* (*Show the button on the character sheet*, *Show slot check boxes*, *Window spacing (px)*, *Outfit window scale*, *Outfit window opacity*), then *Item flyouts* (*Sort the flyout, leave out worn items*, *Show flyout arrows and open outward*), each heading once and each label on one line. List is as before. Both rows still do what they did | pass (the owner's word, 2027-01-01) |
| SET-OR-7 (D-7, both clients) | Hover several rows on General > Behavior, on every Outfit Bar tab and on both Outfit Window tabs, then the *Defaults* button of General, Outfit Bar and Outfit Window | Each tooltip gives its default once, such as "Default: on." or "Default: 32 px.", before any *Needs* or *Multiplied by* ending. Each Defaults tooltip starts "Restore every ... setting on this profile to its default:" and lists what it covers | pass (the owner's word, 2027-01-01) |

## 54. Seed re-validation (2026-12-31)

What the owner ruled in from the seed re-validation (`docs/seed-research/2026-12-30-forever/`): Hyjal
Summit's two difficulty ids, 242 and 255, join *Equip in 20 player raids* on WoW Forever. Unrun: the
builder never marks a step passed. The Result column is the owner's to fill.

| # | Do | See | Result |
|---|---|---|---|
| SEED-OR-1 (P18, WoW Forever, once Hyjal Summit is open to you) | Give an outfit *Instance Difficulty* with *Equip in 20 player raids* only. Enter Hyjal Summit, run `/dump GetInstanceInfo()`, then leave | The outfit goes on inside and comes off outside. The third value is 242 or 255; record which. No Lua error | pass (the owner's word, 2027-01-01) |

## 55. Debug coverage (2026-12-31)

The log lines and the report the owner ruled in from the debug coverage check
(`docs/debug-coverage/2026-12-30/`, and `2026-12-31-2/` for DBG-OR-8). Turn on `/or debug on` first and keep the console open. Unrun: the
builder never marks a step passed. The Result column is the owner's to fill.

| # | Do | See | Result |
|---|---|---|---|
| DBG-OR-1 (DC-2, DC-3, DC-14, both clients) | Wear an outfit from the window, by its key, and by `/or wear` with a wrong name; wear one in a fight, then leave the fight | Each wear is a `[Stack]` line with the outfit and who asked, and an `[Equip]` line with the slots changed. The wrong name is a line. In the fight, one `waiting: combat` line and no repeat; the change follows when the fight ends | pass (the owner's word, 2027-01-01) |
| DBG-OR-2 (DC-4, DC-13, DC-19, both clients) | Give an outfit the Riding trigger; mount and dismount; tick its option that leaves it alone in dungeons and mount inside one; turn the trigger off | `MOUNTED on` and `off`, the trigger with the outfit's name and `equip` or `unequip`; inside, `nothing (in a dungeon or raid)`; then `not set up (off)`. No line repeats while you stay mounted or falling | pass (the owner's word, 2027-01-01) |
| DBG-OR-3 (DC-5, DC-6, DC-7, both clients) | Create, rename and delete an outfit; tick and clear a slot; swap a weapon by hand; make and delete a set in the game's Equipment Manager | One `[Outfit]` line per edit; one `[Stack] worn by hand` line with the slot and where it went; one `[EM]` line naming the set added or removed | pass (the owner's word, 2027-01-01) |
| DBG-OR-4 (DC-8, DC-9, DC-15, DC-16, DC-17, both clients) | Open and close the outfit window; show and hide the bar; `/or test` in a fight; deposit an outfit with the bank closed, then open; build an outfit for a stat | One line per change: the window and the bar with the reason when hidden, `[Test] refused (combat)`, `[Bank] ... refused (the bank is closed)` then how many items were to move, `[Opt]` with how many items | pass (the owner's word, 2027-01-01) |
| DBG-OR-5 (DC-10, DC-11, both clients) | `/reload`, then `/or debug on`; on the Profiles page switch, copy, reset and delete a spare profile | After the reload the trigger count from login is there. Each profile action is one `[Set]` line in words, the deletion included | pass (the owner's word, 2027-01-01) |
| DBG-OR-6 (DC-12, DC-18, both clients) | Change two settings, wear an outfit, `/or diagnostics`; then `/or disable` and run it again | The settings section lists those two (and any other setting off its default) with their values, not every setting. The worn outfits, each outfit with its trigger, missing items and key, the window and the bar with a reason are there. Disabled, it says zones are not followed. No Lua error | pass (the owner's word, 2027-01-01) |
| DBG-OR-7 (DC-2, DC-9, DC-20, both clients) | Stand still for a minute with the console open, then fight for a minute with nothing to change | No line while standing still. In the fight, only what changed: combat on and off, and a window or bar that hides | pass (the owner's word, 2027-01-01) |
| DBG-OR-8 (2026-12-31-2 DC-1 and DC-2, both clients) | Make a new outfit with a name already in use; rename one to a name in use; drop a Hearthstone on an outfit of the bar; wear an outfit whose *Companion* trigger has no pet chosen. On WoW Forever, with no ammo in the bags, click the ammo slot | One line each: `[Outfit] new '...': refused (That name is already used)`, `[Outfit] rename '...' to '...': refused (...)`, `[Outfit] item drop: refused (not equippable)`, `[Pet] not summoned for '...': no pet chosen`, `[Dock] ammo refused (none to list)`. The dialog and chat say what they said before. No Lua error | pass (the owner's word, 2027-01-01) |

## Release load check

- **REL-LOAD-1. The release build loads clean on each client (releasing-§2.B7).** With Lua errors on
  (`/console scriptErrors 1`, or BugSack), log in to the world on Retail, then `/reload`; repeat on WoW
  Forever. No Lua error and no taint warning at login or after the reload, on either client. **Fail:**
  any Lua error naming this addon or LibKa0s, at login or after the reload.
  Result: Retail: owner reported pass (2027-01-01); Forever: owner reported pass (2027-01-01)
