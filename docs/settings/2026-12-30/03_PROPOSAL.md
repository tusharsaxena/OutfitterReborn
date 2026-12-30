# 03 - Proposal (2026-12-30)

Two new sliders for the outfit window, clearer words, one tab renamed, and a list of what stays fixed. No row changes page,
tab or section, and no stored path moves.

## The target panel

`+` new, `~` label or name changed. Every host row's tooltip also gains its default (D-7).

| Page > tab | Section | Rows, in order |
|---|---|---|
| General > Master controls | | unchanged; the library's. The *Master scale* note changes with D-1 |
| General > Behavior | Tooltips | Show which outfits use an item; Compare items with your outfits |
| General > Behavior | Outfit changes | Switch outfits automatically; ~ Mute sounds while changing outfits; Show equip errors; ~ Announce outfits worn by key binding |
| General > Behavior | (no heading) | the *Delete all outfits…* button |
| General > Window, Skin, Keybindings | | unchanged; the library's |
| Outfit Bar > ~ General | (no heading) | Show outfit bar; Opacity in combat (%); the *Reset position* button |
| Outfit Bar > Layout | (no heading) | Grouping; Vertical layout; ~ Maximum icons per line (0 = no limit); ~ Horizontal growth direction; ~ Vertical growth direction; Padding (px); Spacing (px) |
| Outfit Bar > Icons, Labels, Frame | | same rows |
| Outfit Window > Character sheet | Outfit window | Show the button on the character sheet; Show slot check boxes; ~ Window spacing (px); + Outfit window scale; + Outfit window opacity |
| Outfit Window > Character sheet | Item flyouts | ~ Sort the flyout, leave out worn items; ~ Show flyout arrows and open outward |
| Outfit Window > List | | same rows |
| Profiles, landing page | | unchanged |

### Mockup: Outfit Window > Character sheet

```
Outfit window
[ x Show the button on the character sheet ] [ x Show slot check boxes ]
[ ~ Window spacing (px)     0 ]              [ + Outfit window scale    1.25 ]
[ + Outfit window opacity  100% ]

Item flyouts
[ ~ x Sort the flyout, leave out worn items ] [ ~ x Show flyout arrows and open outward ]
```

The window beside the sheet, at the scale's ends and at the default (width by height, before the sheet's own scale):

```
0.5   130 x 160 px
1.25  325 x 400 px   today
2     520 x 640 px
```

Opacity: 100% is solid as today; 20% is a faint window whose rows can still be clicked.

## Decisions

### D-1 A scale and an opacity for the outfit window

`SETTINGS:gap:modules/Window.lua:scale-and-opacity`. Settles SC-1. **Recommended: build.**

| Field | Scale | Opacity |
|---|---|---|
| Element | the docked outfit window, `modules/Window.lua:361` | the same window, `modules/Dock.lua:567` |
| Kind | row | row |
| Control | slider | slider, percent readout |
| Label | *Outfit window scale* | *Outfit window opacity* |
| Tooltip | "Scales the outfit window beside the character sheet. Its dialogs keep their size. Default: 1.25." | "Opacity of the outfit window. Default: 100%." |
| Default | 1.25, today's value | 1, today's value |
| Range | 0.5 to 2, step 0.05 | 0.2 to 1, step 0.05 |
| Scope | profile | profile |
| Placement | Outfit Window > Character sheet > Outfit window | the same |
| Hot path | no; read when the window is built, shown or changed | no; read by the fader at a show, and when changed |
| Apply | live. The window holds secure buttons, so a change made in combat lands when combat ends | live |
| Stored key | new: `window.scale` | new: `window.opacity` |
| Test | the default draws as today; the bounds hold on `/or set`; a write and a profile switch reach the window and dock it again; nothing runs in lockdown | the default is today's; bounds; the fade-in ends at the stored opacity |
| Smoke | open the sheet and the window, move the slider: it resizes at once and stays flush with the sheet | lower it: the window turns see-through, and opening it fades in to that level |
| Clients | both | both |

Consequences:

- *Master scale*'s note becomes "Applies to the outfit bar. The outfit window has its own scale on Outfit Window > Character
  sheet." *Master scale* does not multiply the new slider, so neither tooltip carries the Multiplied ending.
- *Outfit window* goes from three rows to five.
- The test window that stands alone in test mode uses the same scale, so its centered place follows it.
- 20% is the lowest opacity so the window can never be invisible and still catch clicks.

If only the scale is wanted, the opacity joins the fixed list, because the window sits beside a sheet the game draws solid.

### D-2 Write down what stays fixed

`SETTINGS:gap:docs/settings-panel.md:fixed-by-design`. Settles SC-2. **Recommended: fixed**, all 28 rows of the draft below.
Documents only. They go in the same section as the audit's four rows (OR-23). If OR-23 is refused, this yes still creates
the section, with these rows. Any row can be taken out and built instead.

### D-3 Words on General > Behavior

`SETTINGS:words:General/Behavior`. Settles SR-1 to SR-3. **Recommended: fix.**

| Path | Label | Tooltip |
|---|---|---|
| `equip.muteSounds` | Mute sounds while changing outfits | "Turns the game's sound effects off during an outfit change and back on after it. Default: on." |
| `equip.announceKeys` | Announce outfits worn by key binding | "Shows 'Outfit equipped' on screen when a key binding wears or removes an outfit. Default: on." |
| `tooltip.compare` | unchanged | "While you hold the item comparison key, shows the items your outfits wear in that slot beside an item's tooltip: up to five, of uncommon quality or better. Default: on." |

Consequence: the README names the first label once, and follows.

### D-4 Outfit Bar > Display becomes General

`SETTINGS:words:Outfit Bar/Display`. Settles SR-4 and SR-5. **Recommended: fix.**

- The tab is named *General*.
- `bar.combatAlpha`: "Opacity of the outfit bar in combat. To hide it in combat instead, set General visibility on the General
  page > Master controls. Default: 100%. Multiplied by Master opacity on the General page > Master controls."

Consequence: the addon then has a General page and a General tab, so the two texts that point to *General > Master controls*
(the slider above and the bar's lock mark) say *the General page > Master controls*. The library already words it that way.

### D-5 Words on Outfit Bar > Layout

`SETTINGS:words:Outfit Bar/Layout`. Settles SR-6 to SR-8. **Recommended: fix.**

| Path | Label | Tooltip |
|---|---|---|
| `bar.layout.growH` | Horizontal growth direction | today's text, then "Default: Automatic." |
| `bar.layout.growV` | Vertical growth direction | today's text, then "Default: Automatic." |
| `bar.layout.perLine` | Maximum icons per line (0 = no limit) | "The most icons a row (or a column, in the vertical layout) holds before the next one starts. 0 keeps each group on one line. Default: 0." |
| `bar.vertical` | unchanged | "Draws each category as a column instead of a row. With Grouping at Collapsed, the single group is a column. Default: off." |
| `bar.layout.spacing` | unchanged | "Gap between two icons, and between two rows or columns, in pixels. Default: 4 px." |

### D-6 Words on Outfit Window > Character sheet

`SETTINGS:words:Outfit Window/Character sheet`. Settles SR-9 to SR-11. **Recommended: fix.**

| Path | Label | Tooltip |
|---|---|---|
| `quickSlots.enabled` | Sort the flyout, leave out worn items | today's text, then "Default: on." |
| `window.drawer` | Show flyout arrows and open outward | today's text, then "Default: on." |
| `window.dockGap` | Window spacing (px) | "Gap between the character sheet and the outfit window, in pixels. Default: 0 px." |

Consequence: `docs/known-limitations.md` and several smoke rows name the old labels and follow in the same change.

### D-7 Say the default in every tooltip, and one pattern for the Defaults buttons

`SETTINGS:words:all/defaults`. Settles SR-12 and SR-13. **Recommended: fix.** The 35 rows keep today's text, or the text
approved above, and gain the sentence, placed before any *Needs ...* or *Multiplied by ...* ending:

| Rows | Sentence |
|---|---|
| Behavior's six; *Show category labels*; *Show border* on Frame; *Use the skin's color* on Icons, Labels and Frame; *Use the skin's shadow*; *Use the skin's background*; the two sheet switches; the two flyout switches; List's five switches | "Default: on." |
| *Show outfit bar*, *Vertical layout* | "Default: off." |
| *Opacity in combat (%)* | "Default: 100%." |
| *Grouping* | "Default: Grouped." |
| the line limit | "Default: 0." |
| the two growth directions | "Default: Automatic." |
| *Padding (px)*, *Spacing (px)*, *Icon size (px)*, the window's spacing | "Default: 8 px.", "Default: 4 px.", "Default: 32 px.", "Default: 0 px." |
| *Worn outfit highlight* | "Default: Mark and border." |
| *Default outfit icon* | "Default: a chest armor icon." |

The Defaults buttons:

| Page | Tooltip |
|---|---|
| General | "Restore every General setting on this profile to its default: Master controls, Behavior, Window and the skin. Key bindings are not changed." |
| Outfit Bar | "Restore every Outfit Bar setting on this profile to its default: whether it shows, its place, layout, icons, labels and frame." |
| Outfit Window | "Restore every Outfit Window setting on this profile to its default: the sheet button, slot check boxes, item flyouts, what the list shows and the default outfit icon." With D-1, "the window's size and opacity" joins the list |

If D-3 to D-6 are refused, their rows keep today's words and still gain the default.

## Standards check

| Rule | Result |
|---|---|
| Landing page and *Profiles* page (options-ui-§5, §3) | untouched |
| *Master controls* first with its canonical set (§15, #68) | holds |
| *Window*, *Skin*, then *Keybindings* last with one intro line (§24, §20, #98) | holds |
| Tab strips: five, five and two tabs; page-wide Defaults; the tab is not stored (§13, #69) | holds |
| First tab *General* where it holds the switch (§13) | broken today, met by D-4 |
| Headings: *Show category labels* leads unheaded; no one-row section (§7, #71) | holds |
| Load-on-demand options (§4) | not needed; four pages |
| Units, location texts, dependent rows (§21) | hold, with D-4's two texts |
| Hidden, not dimmed, for an unpicked choice (§22) | holds on *Labels*, with its note |
| Class color companions (§17); reorder lists (§18, #75) | hold; none |
| Skin tab (skinning-§3), test mode switch (preview-mode), default keys (launcher-§6) | hold |
| New stored keys are additive (savedvariables-§1) | no migration step |
| Hot paths (§29, performance-§9) | D-1 adds none. The window's tick reads neither value. It adds two widgets to one tab |
| Density (§34) | highest section stays at 9 of 12 |
| Tests and docs (testing, documentation-§3) | each change brings its own; the case list and badge are generated again |

Nothing departs from the standard.

## Trade-offs

- **Own sliders, not Master scale.** Letting *Master scale* reach the window would resize it for everyone who scaled the bar.
- **1.25 as the shown default.** It is the number the window uses today. The bar shows 1 for its own 1.25, so the two sliders
  read differently at the same size.
- **Five label changes and a tab name.** Players relearn a few words once, and the names match the other Ka0s addons.
- **The fixed list is long.** Most rows are timings nobody sees. Writing them down stops each review from asking again.
- **Test churn.** Cases that find rows by the old labels, the strip case for Outfit Bar and `tests/dock_scene.lua` change.
- **Smoke records.** Passed rows keep their sign-off with the new names; the row that describes the Outfit Window page is
  rewritten and owes a new one.

## Fixed by design, draft

| Element | Where | Fixed value | Why | Re-open when | Ruled |
|---|---|---|---|---|---|
| Outfit window width | `modules/Window.lua` (`Win.WIDTH`) | 260 px | The columns inside a row are laid out for it (complex window geometry) | outfit names are reported as cut off | pending |
| Outfit window layer | `modules/Dock.lua` (`ApplyLayers`) | one step above the character sheet | It has to stay with the sheet it is docked to; any other layer would put it behind the sheet or over other windows | the window can stand on its own | pending |
| Order of the outfit list | `modules/Window_ListModel.lua` (`CompareOutfits`) | by name, Complete before Accessories | The list is for finding an outfit, and outfits carry no other order a player can set | outfits gain an order the player can arrange | pending |
| Order of outfits on the bar | `modules/Bar.lua` (`Bar.LiveSource`) | the order they were made | A button keeps its place when an outfit is renamed or added | a player asks to arrange or sort the bar | pending |
| Dimmed marks in the list | `modules/Window_Rows.lua` (`DIM_ALPHA`, `EM_DIM_ALPHA`) | 40% and 35% | Dimming means off or not saved. At full strength the mark would say the opposite | a skin gains a token for a dimmed mark | pending |
| Dialog sizes (new outfit, rebuild, trigger, progress) | `modules/Dialog_*.lua` | 320 to 420 px wide, scale 1 | Forms laid out around their fields (complex window geometry); each can be dragged | a translation does not fit, or a player asks for larger dialogs | pending |
| Limits in the dialogs | `modules/Dialog_Rebuild.lua`, `modules/Triggers_Params.lua` | 6 stats, 32 entries in a trigger's list | The form has room for six rows; the list limit keeps a trigger's check short | a player reaches either limit | pending |
| Slot check box size | `modules/SlotEnables.lua` (`BOX_SIZE`) | 14 px, over the slot's corner | It has to fit the slot without covering the item | a sheet addon changes the slot size | pending |
| Character sheet button's size and place | `modules/Dock.lua`, `modules/Sheet.lua` | as the tabs beside it | It is one of the sheet's own tabs (`DEV-SKIN-SHEET-BUTTON`) | the game or a sheet addon changes its tabs | pending |
| Flyout and ammo picker geometry | `modules/QuickSlots.lua`, `modules/QuickSlots_Ammo.lua` | the game's own, 5 a row | They line up with the game's flyout and its arrows | the game changes its flyout | pending |
| Outfit bar minimum width | `modules/Bar_Layout.lua` (`MIN_WIDTH`) | 160 px | Narrower, the title and the four marks overlap | the header loses a mark | pending |
| Outfit bar header | `modules/Bar_Chrome.lua` | always shown: title and lock, minimize, settings and close marks | It is the handle the bar is dragged by | the bar gains another way to be moved | pending |
| Outfit bar at full opacity while hovered, and its fade back | `modules/Bar.lua` (`RestingAlpha`, `BAR_FADE`) | on, 0.5 seconds | A faded button has to be readable before it is clicked, and it only happens below full opacity | a player asks for a bar that stays faint | pending |
| Worn mark and worn border on a bar icon | `modules/Bar_Buttons.lua` | 14 px mark, 2 px border | They fit the smallest icon (16 px) without hiding it | a player using large icons cannot see the mark | pending |
| Tooltip on a bar button | `modules/Bar_Buttons.lua` (`onEnter`) | always | The buttons have no names, so the tooltip is how two alike icons are told apart | the bar can draw outfit names | pending |
| Compare tooltips: how many and which | `modules/Tooltips_Compare.lua` (`MAX`, `MIN_QUALITY`) | 5, uncommon or better, highest level first | More would run off the screen, and gray and white items are not outfit upgrades | a player asks for more, or for white items | pending |
| Where the key binding notice shows | `core/LauncherSetup.lua` (`NS.WearBoundOutfit`) | the game's error text area | It is the game's place for a short answer to a key press | the game removes or moves that text | pending |
| Chat window for this addon's lines | `core/CoreSetup.lua` (the shared printer) | the default chat window | Every Ka0s addon prints through one shared printer | the shared printer can target another window | pending |
| Broker hover menu's close delay | `modules/Broker.lua` (`HOVER_GRACE`) | 0.3 seconds | Shorter, the menu closes while the pointer crosses to it | a player reports it closing too soon or staying open | pending |
| Wait between two equip passes, and after a cast | `modules/Equip.lua` (`MIN_INTERVAL`), `modules/PlayerState.lua` (`CAST_END_DELAY`) | 1.5 and 0.5 seconds | A faster pass would ask for the next swap before the game has finished the last one | the client reports when a swap has settled | pending |
| Repeat guard on the *Wear outfit* keys | `modules/OutfitStack.lua` (`BINDING_REPEAT`) | 0.75 seconds | Without it a double press takes the outfit straight off again | the keys stop toggling | pending |
| Number of *Wear outfit* keys | `Bindings.xml`, `modules/Outfits.lua` (`MAX_BINDING`) | 10 | Client limit: bindings are declared in a file the game reads at load | a player runs out of keys | pending |
| When *Dining* stops | `modules/States.lua` (`FULL`) | 85% health and mana | The trigger's own text promises it. If it changes, it belongs in that trigger's settings | a player asks for another point | pending |
| Waits set by the game's rules | `modules/States.lua` (`SPIRIT_REENABLE`), `modules/Inventory_Lists.lua` (`SWAP_FLOOR`) | 5 seconds without casting for Spirit; 30 seconds for a swapped-in trinket | They copy the game's rules, so another value would be wrong | the game changes either rule | pending |
| Background waits and retries | `modules/States.lua`, `States_Zone.lua`, `Inventory.lua`, `EquipmentManager.lua`, `Dock.lua`, `Companion.lua` | 0.01 to 10 seconds; 30 tries for a pet | They let the game settle and have no meaning to a player | a player reports a late change or a missed pet | pending |
| Blizzard equipment sets become outfits | `modules/EquipmentManager.lua` (`EM.Sync`) | always, both ways | It is the addon's scope (`docs/scope.md`), and turning it off would strand the outfits made from sets | a player asks to keep the two apart | pending |
| Gear put on with the window open joins the selected outfit | `modules/OutfitStack_Watch.lua` (`recordInto`) | always | That is how an outfit is edited; close the window to try gear on | a player reports an outfit changed by accident | pending |
| Skin picker at first login | `core/OutfitterReborn.lua` | 2 seconds in | It appears once per profile, before a player could set anything | the picker returns on later logins | pending |
