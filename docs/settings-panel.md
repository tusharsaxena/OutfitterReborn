# Settings panel

How Ka0s Outfitter Reborn is configured (documentation-§3, Tier 1; options-ui). The panel is
LibKa0s-Options, built from the rows in `NS.Schema`; categories are registered eagerly at
`OnInitialize` and page bodies are built on first open (options-ui-§1, §5). It is reached from the
game's **Settings → AddOns → Ka0s Outfitter Reborn**, from `/or config`, and from a left-click on
the minimap button.

The options stay in the addon: four subcategories, below options-ui-§4's five-subpanel threshold, so
there is no LoadOnDemand split (H21; the comment is in `settings/OptionsSetup.lua`).

## Pages

| Page | Covers |
|---|---|
| General | Master controls, item tooltips and how outfits change (automatic changes, equip behavior), the window fade, the skin, and key bindings |
| Outfit Bar | Whether the bar shows, opacity in combat; its layout (Grouped or Collapsed), the icons (their size, how they mark the worn outfit, their border), category labels, and its window frame (background and border) |
| Outfit Window | The character sheet's button and slot check boxes, and the window's gap from the sheet, scale and opacity; the sheet's item flyout (its sort and worn-item filter, and the flyout arrows); which item sections the list shows and which marks an outfit row draws |
| Profiles | AceDB profiles: settings only; outfits belong to each character |

Every row's tooltip says its default (options-ui-§32). The library adds the sentence to the rows it
composes; this addon's own rows carry it in their locale string, before a *Needs ...* or *Multiplied by
...* ending, and `tests/test_settings.lua` holds each one to the row's real default.

## Landing page

The parent category (`OutfitterRebornMainPanel`), built from `NS.LANDING` (`settings/General.lua`):
the logo, the TOC's Notes, a **Slash Commands** section generated from `NS.COMMANDS`
(`NS.Slash:LandingRows()`), and a **Credits** line naming John Stephen (mundocani), the maintainer and
the earlier maintainers, testers and translators. It replaces the fork's About panel.

## General

`settings/General.lua`, page `general`. Tabs in declaration order:

### Master controls

Composed by `H.MasterControls` from one declaration, the canonical rows in canonical order
(options-ui-§15), with nothing omitted because the outfit bar is a real movable frame.

| Row | Path | Reaction |
|---|---|---|
| Enable Ka0s Outfitter Reborn | `enabled` | `NS.ApplyEnabled`: the stand-down latch's `disabled` hold |
| General visibility | `visibility` (`always`, `inCombat`, `outOfCombat`, `never`) | `NS.OnVisibilityChanged()`; governs the bar, after `bar.shown`. Out of combat, test mode sets it aside (preview-mode, *Placement outranks a visibility rule out of combat*); in combat it governs again, and the stored value never changes |
| Master scale | `scale` | `NS.Bar.ApplyScale()`; the bar only (the note points to *Outfit window scale*), over the bar's 1.25 base (`Bar.BASE_SCALE`), so 1.0 draws as 1.25 did before |
| Master opacity | `alpha` | `NS.Bar.ApplyAlpha()` |
| Lock frame | `locked` | `NS.Bar.SetLocked(v)` |
| Debug console | `state.debugConsole` | `NS.DebugLog:ConsoleCheckbox()` (session; Reset all turns it off) |
| Minimap button | `global.minimap.shown` | `NS.Launcher:IsShown()`/`SetShown()`; exempt from reset. The launcher's Show window entry has a key binding of its own, **Toggle outfit window** (`CLICK OutfitterRebornToggleWindow:LeftButton`, first in `Bindings.xml`), set on the Keybindings tab below or in Options → Keybindings |
| Test mode | `state.testMode` | `NS.Preview.Start`/`Stop` (session; Reset all ends it) |
| Reset position | button | Resets `bar.position` (the Outfit Bar page's General tab has the same button, writing the same row) |
| Reset all settings | button | `NS.ShowResetAll("settings")`; an accept after combat starts is refused through `O.RefuseInCombat` (options-ui-§2), and `/or resetall` keeps no combat rule |

The Master reactions are resolved at call time. The host stamps `default = false` on the two session
rows, so the reset's session sweep reaches them (design §3.6).

### Behavior

| Subgroup | Path | Default | Label |
|---|---|---|---|
| Tooltips | `tooltip.usedBy` | `true` | Show which outfits use an item |
| Tooltips | `tooltip.compare` | `true` | Compare items with your outfits |
| Outfit changes | `auto.enabled` | `true` | Switch outfits automatically |
| Outfit changes | `equip.muteSounds` | `true` | Mute sounds while changing outfits |
| Outfit changes | `equip.showErrors` | `true` | Show equip errors |
| Outfit changes | `equip.announceKeys` | `true` | Announce outfits worn by key binding |
| *(last, no heading)* | act | button | Delete all outfits… (`NS.Popups.ShowDeleteAll("settings")`; an accept after combat starts is refused through `O.RefuseInCombat`, while `/or deleteall` keeps its own combat line) |

The tooltip reactions are `NS.Tooltips.Refresh()` and `NS.Compare.Refresh()`; the hook bodies read
both rows themselves. `auto.enabled` has no `onChange`: the trigger binder's `SETTINGS_CHANGED`
handler is the one route, so the panel, `/or auto`, the key bindings and a profile change all reach
it the same way. The act is drawn by `NS.GENERAL_AFTER_GROUP["Behavior"]`, after the tab's last row
(options-ui-§7). Tooltips comes first so the act follows *Outfit changes*, the subject it belongs to
(settings rework 2026-12-09). Until that rework the tooltip rows were a tab of their own and the
flyout's row (`quickSlots.enabled`, then the click-to-open, which #4 dropped) closed this tab under a *Character sheet* heading;
it is now on Outfit Window > Character sheet > Item flyouts.

The General Defaults tooltip names what it resets: Master controls, Behavior, Window and the skin, then
`H.KEYBINDS_UNCHANGED`.

### Window

The fade (LibKa0s#98, FF-2) and Tool window scale (LibKa0s#167): the library's four rows from
`H.FadeRows({ base = "general", page = "general", toolScale = TOOL_SCALE })`,
registered after Behavior and before the skin rows, so the tab sits after Master controls and Behavior and
before Skin and Keybindings (options-ui, *The Window tab*). Each row's default is read from `defaults/Profile.lua`.

| Path | Default | Label |
|---|---|---|
| `general.fade` | `true` | Fade windows and displays |
| `general.fadeIn` | `0.2` | Fade-in duration (s): 0 to 1 in 0.05 steps, 0 = no fade; disabled while the fade is off |
| `general.fadeOut` | `0.2` | Fade-out duration (s): the same range; disabled while the fade is off |
| `general.toolScale` | `1` | Tool window scale: 0.5 to 2 in 0.05 steps; the size of the debug console, copy, performance, icon browser and skin picker windows, separate from Master scale; never disabled |

Tool window scale's tooltip is the library's, composed from the windows `settings/General.lua`'s `TOOL_SCALE` names
(LibKa0s#179): "Scales this addon's debug console, copy, performance, icon and skin picker windows. Separate from
Master scale."

No `onChange` of this addon's (Tool window scale carries the library's own, which resizes the open windows at once,
each around its center): `OnInitialize` registered `profile.general` with the library (`NS.RegisterFade`), which reads it at
every show and hide. What fades: the outfit window (in only: it holds secure children, so it hides at once), the
outfit bar (to and from its resting alpha, Master opacity times the combat opacity) and the dialogs, each through
`core/WidgetsSetup.lua`'s fade seam; and the library's own windows (the debug console, the perf panel, the icon
browser and the skin picker, those two fading in only). Not faded: the ammo picker (a flyout on its slot, like
Blizzard's), the slot check boxes over the sheet, the sheet button, menus, tooltips and popups, and the rows and
buttons inside a window or the bar. Escape hides a dialog or the debug console at once.

### Skin

`H.AppearanceTab({ owner = addonName, get = NS.SkinChoice, set = NS.WriteSkinChoice })`, the
library's tab, which draws every row itself. The eight rows stay schema rows with `skipRender`, so
the defaults resolve, every reset reaches them and `/or set skin.skin` validates:

| Path | Default |
|---|---|
| `skin.source` | `ka0s` |
| `skin.skin` | `ka0s` on Retail, `forever` on WoW Forever (`NS.DEFAULT_SKIN`, `core/SkinSetup.lua`) |
| `skin.ignorePanel` | `true` |
| `skin.ignoreFonts` | `false` |
| `skin.font` | `""` |
| `skin.texture` | `""` |
| `skin.outline` | `hud` |
| `skin.pickerSeen` | `false` |

### Keybindings

`H.KeybindingsTab({ bindings = NS.BINDINGS })`: the addon's key bindings, last (options-ui-§20). The
General Defaults tooltip ends with `H.KEYBINDS_UNCHANGED`: no reset changes a key.

## Outfit Bar

`settings/OutfitBar.lua`, page `bar` (smoke round 2 design G6). The bar is drawn as a Ka0s window:
the skin's title band is its header, with the title *Outfits* on the left and a lock, a minimize mark, a
settings mark and a close on the right, and the header drags it. Tabs in declaration order:

### General

| Path | Default | Label |
|---|---|---|
| `bar.shown` | `false` | Show outfit bar |
| `bar.combatAlpha` | `1.0` (0 to 1, step 0.05) | Opacity in combat (%) |
| `bar.position` | `TOPLEFT 200 -200` | Outfit bar position (`skipRender`; encodes `profile.windows.bar`) |
| `bar.folded` | `false` | Outfit bar minimized (`skipRender`; the header's minimize mark writes it, MIN-OR) |
| *(after the tab)* | button | Reset position: `NS.ApplyDefault` on `bar.position`, the Master button's twin |

### Layout

| Path | Default | Label |
|---|---|---|
| `bar.layout.mode` | `grouped` (`grouped`, `collapsed`) | Grouping: Grouped is one block per category under its label; Collapsed is every shown outfit in one block with no labels, and every Labels row is hidden (a note stands in) |
| `bar.vertical` | `false` | Vertical layout |
| `bar.layout.perLine` | `0` (0 to 20) | Maximum icons per line (0 = no limit) |
| `bar.layout.growH` | `auto` (`auto`, `right`, `left`) | Horizontal growth direction |
| `bar.layout.growV` | `auto` (`auto`, `down`, `up`) | Vertical growth direction |
| `bar.layout.padding` | `8` (0 to 20) | Padding (px) |
| `bar.layout.spacing` | `4` (0 to 20) | Spacing (px) |

### Icons

Under *Size and highlight*: `bar.icons.size` (`32`, 16 to 64, *Icon size (px)*) and `bar.worn.style`
(`both`; `both`, `mark`, `border`, `none`; *Worn outfit highlight*: the corner check, the accent
edge, both or neither on a worn outfit's icon). The highlight row was on the first tab (then *Display*) until the settings
rework 2026-12-09, which moved it here because it changes each icon's look and merged the one-row
*Size* subsection. Then, under *Border*, the library's Border block (`H.BorderGroup`,
prefix `bar.icons.`, on the skin's icon family): show, style, size, color and *Use class color*
with *Use the skin's border*, then this addon's *Use the skin's color*
(`bar.icons.borderColorFromSkin`). With both companions on, a button wears the skin's own window
icon outline (`icon.outline`, else `icon.border`), not the HUD edge: the bar always draws a window
background, and Ka0s Default's black HUD edge on it read as no border (review of smoke round 3 E5).
*Show border* (`bar.icons.borderShow`) is the only edge a button draws, in every skin: on, the
skin's edge or the player's; off, none (smoke round 3 E5: the button no longer takes `S.SquareIcon`,
whose permanent outline edge read as an inverted switch under Ka0s Default and a dead one under the
other skins; game icon art is cropped by the library's icon crop instead, `NS.SetIcon`, 0.08 a side,
and a glyph drawn whole).

### Labels

`bar.labels.show` (`true`, *Show category labels*), then the library's Font block (`H.FontGroup`,
prefix `bar.labels.`): face, size, flags (From skin first), shadow, color and *Use class color*, with
*Use the skin's font*, then this addon's *Use the skin's color* and *Use the skin's shadow*. The
block's rows dim while the labels are off, the swatch excepted. Every row of the tab carries
`shownWhen` Grouped (options-ui-§22): while the Layout tab's *Grouping* is Collapsed no label draws,
so the rows are hidden, not dimmed, and one note in their place says labels draw only while Grouped.
One label per category, drawn as
HUD text through `S.HudFont`, its face resolved through `S.Resolve`: with *Ignore fonts* on, the
labels draw the stored face whatever *Use the skin's font* says (skinning-§6).

### Frame

The Background block (`H.ColorPair`,
`bar.bgColor` with `bar.useClassColorBg`) with this addon's *Use the skin's background*
(`bar.bgFromSkin`), and the Border block (`H.BorderGroup`, prefix `bar.frame.`, on the skin's bar
family) with *Use the skin's color*. While *Use the skin's background* is on, the bar is drawn
exactly as a Ka0s window and the colors wait; off, they draw on a plate of the bar's own. *Show
border* (`bar.frame.borderShow`) follows skinning-§6 (smoke round 3 E7, the owner's ruling: follow
the standard). It is dimmed (reading ticked, its tooltip saying why) only while *Use the skin's
border* (`bar.frame.borderStyleFromSkin`) is on under a skin with a real bar border style (Azeroth,
High Contrast, WoW Default, WoW Midnight): the skin's edge then draws whatever the switch says. Under
a skin whose style is None (Ka0s Default and the rest) the skin has no border of its own, so the row
stays live and governs; with the companion off it governs in every skin. The row keeps the
composer's own `disabledIf` and `skinValue` (OptionsCompose minor 18, read at call time, so a skin
switch moves the dimming), and the bar draws through `S.BarBorder`. Where it governs it reaches both
layers: on, the plate draws the player's style and thickness and the chrome the skin's window edge;
off, the plate draws no edge and the skin's window edge is dropped (`S.Shell`'s `noBorder`, replayed
on every skin switch).

**No second switches** (options-ui-§15): scale, opacity, the lock, Reset position and General
visibility are the Master controls' and govern this one frame. The header's lock writes `locked`
and its close writes `bar.shown = false`, the same rows (in test mode the close only dismisses the
bar for that test session and writes nothing); its minimize mark writes `bar.folded`; hiding the bar in combat is General
visibility, which the combat opacity row's tooltip points to. Every color has its FromSkin
companion, default on (skinning-§6).

No row has an `onChange`: the bar re-renders on `SETTINGS_CHANGED` for any `bar.*` path.
`bar.position` reads and writes `POINT X Y` through its own get/set, refuses anything but a screen
corner and two numbers, and decodes every write into a new table, so a reset copies the default. Its
default is the defaults tree's `windows.bar`, encoded, and the load-time shape check skips it, since
its own get/set are its storage.

## Outfit Window

`settings/OutfitWindow.lua`, page `window` (smoke round 3 E11): everything configurable about the
docked outfit window and the sheet surfaces it brings. The Master controls govern the bar only, so
the window has a scale and an opacity of its own here (settings review 2026-12-30, D-1), which Master
scale and Master opacity never multiply, and no lock: it follows the sheet.
The Defaults tooltip lists what it resets, as every page's does (options-ui-§33). Tabs in declaration order:

### Character sheet

| Subgroup | Path | Default | Label |
|---|---|---|---|
| Outfit window | `window.sheetButton` | `true` | Show the button on the character sheet: off, the button stays hidden (still anchored); the window opens from the minimap button, a key binding or `/or show` |
| Outfit window | `window.slotBoxes` | `true` | Show slot check boxes: off, no box shows for any selection |
| Outfit window | `window.dockGap` | `0` (0 to 40) | Window spacing (px): sheet units right of the dock's edge; never the alone test window |
| Outfit window | `window.scale` | `1.25` (0.5 to 2, step 0.05) | Outfit window scale: the window's own scale over UIParent's (`NS.Window.Scale`), the alone test window's too; its dialogs keep their size. The window is placed again at once; it holds secure buttons, so a change made in combat lands when combat ends |
| Outfit window | `window.opacity` | `1.0` (0.2 to 1, step 0.05) | Outfit window opacity (a percent readout): the alpha the window's fade-in ends at (`NS.Window.Opacity`). Never 0, so an invisible window never catches clicks |
| Item flyouts | `quickSlots.enabled` | `true` | Sort the flyout, leave out worn items: the flyout's order and worn-item filter, and on WoW Forever the ammo slot's click (the ammo picker). The fork's slot click-to-open went with #4, so the key keeps its old name; the slot click that opens a flyout now (OR-CF, `modules/QuickSlots_Click.lua`) is always on and reads neither row. Reacts with `NS.QuickSlots.SetEnabled(v)`; the hook bodies read the row themselves |
| Item flyouts | `window.drawer` | `true` | Show flyout arrows and open outward, on the character sheet whether or not the window is open (Forever smoke feedback S7): off, the arrows and flyouts stay Blizzard's, and a slot click opens a flyout only where Blizzard shows the slot's arrow (the Equipment Manager pane) |

The two *Item flyouts* rows are two states of the sheet's item flyout, side by side since the settings
rework 2026-12-09 moved `quickSlots.enabled` here from General > Behavior: the sort row is the
flyout's lists (and the Forever ammo slot's click), the drawer row its arrows and where it opens. Neither depends on the other
or on the outfit window, so neither carries a `disabledIf`; their tooltips say so. The sort row's
literal is declared in `settings/OutfitWindow.lua`, since a page's rows sort by declaration order.

### List

| Path | Default | Label |
|---|---|---|
| `window.sections.unused` | `true` | Show Odds 'n ends (*Item sections*) |
| `window.sections.warbound` | `true` | Show Warbound until equipped |
| `window.sections.boe` | `true` | Show Unopened |
| `window.marks.em` | `true` | Show the Equipment Manager mark (*Outfit rows*): off, the name takes its place |
| `window.marks.trigger` | `true` | Show the automation mark |
| `outfits.defaultIcon` | `132724` | Default outfit icon (IC-OR): the icon an outfit with none of its own draws (NS.OutfitIcon's last rung: its window row, its bar button, a worn outfit's broker icon), the broker's idle icon and the sheet button. A FileDataID; `skipRender`, drawn by the library's `O.IconChooser` (Options minor 39) closing the tab under *Outfit rows*: the preview, *Choose icon...* and *Reset icon*, FileDataID-only (no swatch, and the browser it opens offers no Glyphs or Markers tab: the opener asks the lease for a FileDataID-only request, IconBrowser minor 4, ORB-17), on the outfit menu's own browser lease (`NS.IconBrowser.DefaultOpener()`; the outfit window closing leaves a browser it opened alone, ORB-9), whose Recommended tab then lists the default and every trigger's icon. Plural `outfits`: an `outfit.<field>` path is an outfit's own row |

Only `quickSlots.enabled` has an `onChange`, and the page draws no color, font or border block, so no
FromSkin companion or composed group is owed. Each other surface follows a `window.*` write (`SETTINGS_CHANGED`) and a profile
switch (`PROFILE_CHANGED`) itself: modules/Dock.lua (the button, the drawer, the scale and opacity; the gap through the
follow's corner compare), modules/SlotEnables.lua (the boxes) and modules/Window.lua (the sections and
marks, redrawn on the follow tick). `outfits.defaultIcon` the same way: the window, the bar, the
broker and the sheet button's icon each take its write and a profile switch.

`window.marks.em` hides the mark only. The Equipment Manager store itself is not a setting: an
outfit's gear menu carries *Save in equipment manager* directly below *Rename...*, with *On* and *Off*
radios ticking the outfit's true state, on the same path as the mark's click (`NS.EM.SetStored`, smoke
round 3 E12), so an outfit can be saved or removed with the mark off. The menu stays open on a pick;
both refuse in combat, and in test mode the radios are grayed.

## Profiles

`settings/Profiles.lua`, page `profiles`, registered last: a copy of AceDBOptions' table through
AceConfigDialog, under one line saying that profiles hold settings only and that outfits belong to
each character. See [profiles.md](profiles.md).

## Not settings

Per-outfit editing (the trigger, its parameters, the icon, the bar toggle) lives in the outfit window
and its dialogs, through `NS.OutfitSchema`'s instance rows (H12, [schema.md](schema.md)); no settings
page shows an outfit.

## Fixed by design

What a player can see, or the addon decides, that stays fixed on purpose (options-ui-§27). A living
register: a row goes when its element does, and goes back to the owner when its *Re-open when* happens.

| Element | Where | Fixed value | Why | Re-open when | Ruled |
|---|---|---|---|---|---|
| Height and count of the outfit window's rows | `modules/Window_Rows.lua` `Rows.ROW_H`, `Rows.COUNT` | 18 px, 14 rows | The window is docked to the character sheet and sized to it (complex window geometry) | A player asks for denser or larger rows | 2026-12-31, the owner's yes to OR-23 of `docs/audits/2026-12-30/` |
| The outfit bar's own scale | `modules/Bar.lua` `Bar.BASE_SCALE` | 1.25 | The owner's figure of 2026-11-09, and the base that *Master scale* multiplies | *Master scale* stops reaching the bar | 2026-12-31, the owner's yes to OR-23 of `docs/audits/2026-12-30/` |
| How often mounting and swimming are checked | `modules/States.lua` `POLL_PERIOD` | 0.5 seconds | It has no meaning to a player, and a faster check costs time every frame | The client gains an event for both | 2026-12-31, the owner's yes to OR-23 of `docs/audits/2026-12-30/` |
| Wait before the addon starts its first pass over the outfits after login | `modules/Outfits_Seed.lua` `LOAD_DELAY` | 1 second | It keeps that pass out of the login frames, and has no meaning to a player | The pass moves to the library's idle queue | 2026-12-31, the owner's yes to OR-23 of `docs/audits/2026-12-30/` |
| Outfit window width | `modules/Window.lua` (`Win.WIDTH`) | 260 px | The columns inside a row are laid out for it (complex window geometry) | outfit names are reported as cut off | 2026-12-31, `settings/2026-12-30` D-2 |
| Outfit window layer | `modules/Dock.lua` (`ApplyLayers`) | one step above the character sheet | It has to stay with the sheet it is docked to; any other layer would put it behind the sheet or over other windows | the window can stand on its own | 2026-12-31, `settings/2026-12-30` D-2 |
| Order of the outfit list | `modules/Window_ListModel.lua` (`CompareOutfits`) | by name, Complete before Accessories | The list is for finding an outfit, and outfits carry no other order a player can set | outfits gain an order the player can arrange | 2026-12-31, `settings/2026-12-30` D-2 |
| Order of outfits on the bar | `modules/Bar.lua` (`Bar.LiveSource`) | the order they were made | A button keeps its place when an outfit is renamed or added | a player asks to arrange or sort the bar | 2026-12-31, `settings/2026-12-30` D-2 |
| Dimmed marks in the list | `modules/Window_Rows.lua` (`DIM_ALPHA`, `EM_DIM_ALPHA`) | 40% and 35% | Dimming means off or not saved. At full strength the mark would say the opposite | a skin gains a token for a dimmed mark | 2026-12-31, `settings/2026-12-30` D-2 |
| Dialog sizes (new outfit, rebuild, trigger, progress) | `modules/Dialog_*.lua` | 320 to 420 px wide, scale 1 | Forms laid out around their fields (complex window geometry); each can be dragged | a translation does not fit, or a player asks for larger dialogs | 2026-12-31, `settings/2026-12-30` D-2 |
| Limits in the dialogs | `modules/Dialog_Rebuild.lua`, `modules/Triggers_Params.lua` | 6 stats, 32 entries in a trigger's list | The form has room for six rows; the list limit keeps a trigger's check short | a player reaches either limit | 2026-12-31, `settings/2026-12-30` D-2 |
| Slot check box size | `modules/SlotEnables.lua` (`BOX_SIZE`) | 14 px, over the slot's corner | It has to fit the slot without covering the item | a sheet addon changes the slot size | 2026-12-31, `settings/2026-12-30` D-2 |
| Character sheet button's size and place | `modules/Dock.lua`, `modules/Sheet.lua` | as the tabs beside it | It is one of the sheet's own tabs (`DEV-SKIN-SHEET-BUTTON`) | the game or a sheet addon changes its tabs | 2026-12-31, `settings/2026-12-30` D-2 |
| Flyout and ammo picker geometry | `modules/QuickSlots.lua`, `modules/QuickSlots_Ammo.lua` | the game's own, 5 a row | They line up with the game's flyout and its arrows | the game changes its flyout | 2026-12-31, `settings/2026-12-30` D-2 |
| Outfit bar minimum width | `modules/Bar_Layout.lua` (`MIN_WIDTH`) | 160 px | Narrower, the title and the four marks overlap | the header loses a mark | 2026-12-31, `settings/2026-12-30` D-2 |
| Outfit bar header | `modules/Bar_Chrome.lua` | always shown: title and lock, minimize, settings and close marks | It is the handle the bar is dragged by | the bar gains another way to be moved | 2026-12-31, `settings/2026-12-30` D-2 |
| Outfit bar at full opacity while hovered, and its fade back | `modules/Bar.lua` (`RestingAlpha`, `BAR_FADE`) | on, 0.5 seconds | A faded button has to be readable before it is clicked, and it only happens below full opacity | a player asks for a bar that stays faint | 2026-12-31, `settings/2026-12-30` D-2 |
| Worn mark and worn border on a bar icon | `modules/Bar_Buttons.lua` | 14 px mark, 2 px border | They fit the smallest icon (16 px) without hiding it | a player using large icons cannot see the mark | 2026-12-31, `settings/2026-12-30` D-2 |
| Tooltip on a bar button | `modules/Bar_Buttons.lua` (`onEnter`) | always | The buttons have no names, so the tooltip is how two alike icons are told apart | the bar can draw outfit names | 2026-12-31, `settings/2026-12-30` D-2 |
| Compare tooltips: how many and which | `modules/Tooltips_Compare.lua` (`MAX`, `MIN_QUALITY`) | 5, uncommon or better, highest level first | More would run off the screen, and gray and white items are not outfit upgrades | a player asks for more, or for white items | 2026-12-31, `settings/2026-12-30` D-2 |
| Where the key binding notice shows | `core/LauncherSetup.lua` (`NS.WearBoundOutfit`) | the game's error text area | It is the game's place for a short answer to a key press | the game removes or moves that text | 2026-12-31, `settings/2026-12-30` D-2 |
| Chat window for this addon's lines | `core/CoreSetup.lua` (the shared printer) | the default chat window | Every Ka0s addon prints through one shared printer | the shared printer can target another window | 2026-12-31, `settings/2026-12-30` D-2 |
| Broker hover menu's close delay | `modules/Broker.lua` (`HOVER_GRACE`) | 0.3 seconds | Shorter, the menu closes while the pointer crosses to it | a player reports it closing too soon or staying open | 2026-12-31, `settings/2026-12-30` D-2 |
| Wait between two equip passes, and after a cast | `modules/Equip.lua` (`MIN_INTERVAL`), `modules/PlayerState.lua` (`CAST_END_DELAY`) | 1.5 and 0.5 seconds | A faster pass would ask for the next swap before the game has finished the last one | the client reports when a swap has settled | 2026-12-31, `settings/2026-12-30` D-2 |
| Repeat guard on the *Wear outfit* keys | `modules/OutfitStack.lua` (`BINDING_REPEAT`) | 0.75 seconds | Without it a double press takes the outfit straight off again | the keys stop toggling | 2026-12-31, `settings/2026-12-30` D-2 |
| Number of *Wear outfit* keys | `Bindings.xml`, `modules/Outfits.lua` (`MAX_BINDING`) | 10 | Client limit: bindings are declared in a file the game reads at load | a player runs out of keys | 2026-12-31, `settings/2026-12-30` D-2 |
| When *Dining* stops | `modules/States.lua` (`FULL`) | 85% health and mana | The trigger's own text promises it. If it changes, it belongs in that trigger's settings | a player asks for another point | 2026-12-31, `settings/2026-12-30` D-2 |
| Waits set by the game's rules | `modules/States.lua` (`SPIRIT_REENABLE`), `modules/Inventory_Lists.lua` (`SWAP_FLOOR`) | 5 seconds without casting for Spirit; 30 seconds for a swapped-in trinket | They copy the game's rules, so another value would be wrong | the game changes either rule | 2026-12-31, `settings/2026-12-30` D-2 |
| Background waits and retries | `modules/States.lua`, `States_Zone.lua`, `Inventory.lua`, `EquipmentManager.lua`, `Dock.lua`, `Companion.lua` | 0.01 to 10 seconds; 30 tries for a pet | They let the game settle and have no meaning to a player | a player reports a late change or a missed pet | 2026-12-31, `settings/2026-12-30` D-2 |
| Blizzard equipment sets become outfits | `modules/EquipmentManager.lua` (`EM.Sync`) | always, both ways | It is the addon's scope (`docs/scope.md`), and turning it off would strand the outfits made from sets | a player asks to keep the two apart | 2026-12-31, `settings/2026-12-30` D-2 |
| Gear put on with the window open joins the selected outfit | `modules/OutfitStack_Watch.lua` (`recordInto`) | always | That is how an outfit is edited; close the window to try gear on | a player reports an outfit changed by accident | 2026-12-31, `settings/2026-12-30` D-2 |
| Skin picker at first login | `core/OutfitterReborn.lua` | 2 seconds in | It appears once per profile, before a player could set anything | the picker returns on later logins | 2026-12-31, `settings/2026-12-30` D-2 |
