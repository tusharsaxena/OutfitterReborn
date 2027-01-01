# 01 - Inventory (2026-12-30)

- **Addon:** Ka0s Outfitter Reborn 2.2.0, at commit `6cebfc2`
- **Vendored library:** LibKa0s v1.150.0
- **Standard:** v2.153.1
- **Clients:** Retail and WoW Forever
- **Follows:** `docs/settings-rework/2026-12-09/` (closed; its rulings D1 to D3 are carried forward). There is no earlier
  coverage or panel review bundle.
- **Asked for by players:** nothing. There is no open issue on the repository, and the CurseForge journal holds no comment
  for this addon.

Read from the code. The rows came from the loaded schema (the test harness, Retail profile), with labels and tooltips
resolved through `locales/enUS.lua`. The rows are the same on both clients.

## The renderer's rules, as read

- Tabs follow the first appearance of each `group`, in registration order. Host tabs without `before` come last, and the Skin
  tab takes the place of its rows' group, keyed `Appearance` and labeled *Skin*.
- A section heading is drawn once per contiguous run of one `subgroup`. A row with none draws no heading.
- `afterGroup` fires after the tab's last row, also when that row is `skipRender`.
- The library adds *Default: ...* at hover to a row it composed, as long as the tooltip still starts with the library's own
  words. A host row, or a composed row given the host's tooltip, gets nothing (`libs/LibKa0s/OptionsDefaultLine.lua:107`).

## Settings rows

*Tooltip* is the text before the library's default sentence. *Label chars* counts characters.

| Page | Tab | Section | Path | Type | Label | Label chars | Tooltip | Default | Range or choices | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| General | Master controls | (none) | `enabled` | bool | Enable Ka0s Outfitter Reborn | 28 | Turn the addon off without unloading it. | true |  | startsLine; onChange | library: MasterControls | core/LifecycleSetup.lua (NS.ApplyEnabled) | the whole addon |
| General | Master controls | (none) | `visibility` | string | General visibility | 18 | When this addon's display is shown at all. | always | always=Always, inCombat=Only in combat, never=Never, outOfCombat=Only out of combat | onChange | library: MasterControls | modules/Bar.lua | outfit bar |
| General | Master controls | (none) | `scale` | number | Master scale | 12 | Scales the whole addon's display. Applies to the outfit bar. The outfit window follows the character sheet. | 1 | 0.5/2/0.05 | startsLine; onChange | library: MasterControls | modules/Bar.lua | outfit bar |
| General | Master controls | (none) | `alpha` | number | Master opacity | 14 | Opacity of the whole addon's display. | 1 | 0/1/0.05 | onChange | library: MasterControls | modules/Bar.lua | outfit bar |
| General | Master controls | (none) | `locked` | bool | Lock frame | 10 | Stop the frame being dragged or resized. Locks the outfit bar. | false |  | startsLine; onChange | library: MasterControls | core/LauncherSetup.lua, modules/Bar.lua, modules/Bar_Chrome.lua | outfit bar |
| General | Master controls | (none) | `state.debugConsole` | bool | Debug console | 13 | Show this session's developer log window. | false |  |  | library: MasterControls | core/DebugLogSetup.lua | debug console |
| General | Master controls | (none) | `global.minimap.shown` | bool | Minimap button | 14 | Show this addon's button on the minimap. | true |  | startsLine | library: MasterControls | core/LauncherSetup.lua | minimap |
| General | Master controls | (none) | `state.testMode` | bool | Test mode | 9 | Show placeholder content, so the display can be seen and placed without waiting for the real thing. | false |  |  | library: MasterControls | modules/Preview.lua | bar and window |
| General | Behavior | Tooltips | `tooltip.usedBy` | bool | Show which outfits use an item | 30 | Adds a line to an item's tooltip naming every outfit that uses it. | true |  | onChange | host | modules/Tooltips.lua | item tooltips |
| General | Behavior | Tooltips | `tooltip.compare` | bool | Compare items with your outfits | 31 | Shows the items your outfits wear in that slot beside an item's tooltip. | true |  | onChange | host | modules/Tooltips_Compare.lua | item tooltips |
| General | Behavior | Outfit changes | `auto.enabled` | bool | Switch outfits automatically | 28 | Lets outfits with a trigger equip and unequip themselves. Turning this off stops every trigger; outfits you wear by hand are unaffected. | true |  |  | host | modules/Broker.lua, modules/Triggers_Binder.lua, modules/Window.lua, modules/Window_Rows.lua | decision: triggers |
| General | Behavior | Outfit changes | `equip.muteSounds` | bool | Mute sound effects while changing outfits | 41 | Silences the equip sounds during a swap and restores them afterwards. | true |  |  | host | modules/Equip.lua | sound |
| General | Behavior | Outfit changes | `equip.showErrors` | bool | Show equip errors | 17 | Prints a line in chat when an item can't be equipped during an outfit change. | true |  |  | host | modules/Equip.lua | chat |
| General | Behavior | Outfit changes | `equip.announceKeys` | bool | Announce outfit changes from key bindings | 41 | Shows 'Outfit equipped' on screen when a key binding wears or removes an outfit. | true |  |  | host | core/LauncherSetup.lua | on-screen notice |
| General | Window | (none) | `general.fade` | bool | Fade windows and displays | 25 | Fade this addon's windows and displays in when they open and out when they close, instead of showing and hiding them at once. | true |  |  | library: FadeRows | the library fader and tool windows (core/WidgetsSetup.lua NS.RegisterFade) | every window and the bar |
| General | Window | (none) | `general.fadeIn` | number | Fade-in duration (s) | 20 | How long a window or display takes to fade in, in seconds. 0 shows it at once. | 0.2 | 0/1/0.05 | disabledIf | library: FadeRows | the library fader and tool windows (core/WidgetsSetup.lua NS.RegisterFade) | every window and the bar |
| General | Window | (none) | `general.fadeOut` | number | Fade-out duration (s) | 21 | How long a window or display takes to fade out, in seconds. 0 hides it at once. | 0.2 | 0/1/0.05 | disabledIf | library: FadeRows | the library fader and tool windows (core/WidgetsSetup.lua NS.RegisterFade) | every window and the bar |
| General | Window | (none) | `general.toolScale` | number | Tool window scale | 17 | Scales this addon's debug console, copy, performance, icon and skin picker windows. Separate from Master scale. | 1 | 0.5/2/0.05 | onChange | library: FadeRows | the library fader and tool windows (core/WidgetsSetup.lua NS.RegisterFade) | the library tool windows |
| General | Skin (key `Appearance`) | (none) | `skin.source` | string | Skin source | 11 | Where this addon's look comes from: the Ka0s skin chosen below, or EllesmereUI. | ka0s | 1, 2 | skipRender; onChange | library draws it (AppearanceTab) | core/SkinSetup.lua | every surface |
| General | Skin (key `Appearance`) | (none) | `skin.skin` | string | Skin | 4 | The Ka0s skin this addon wears. Changes every window and panel right away. | ka0s | 1, 2, 3, 4, 5, 6, 7, 8, 9 | skipRender; onChange | library draws it (AppearanceTab) | core/SkinSetup.lua | every surface |
| General | Skin (key `Appearance`) | (none) | `skin.ignorePanel` | bool | Ignore settings panel | 21 | Keep this addon's settings panel in the game's own look. Its windows still wear the skin. | true |  | skipRender; onChange | library draws it (AppearanceTab) | core/SkinSetup.lua | every surface |
| General | Skin (key `Appearance`) | (none) | `skin.ignoreFonts` | bool | Ignore fonts | 12 | Keep every font in this addon as the game draws it. The skin still colors the text. | false |  | skipRender; onChange | library draws it (AppearanceTab) | core/SkinSetup.lua | every surface |
| General | Skin (key `Appearance`) | (none) | `skin.font` | string | Font | 4 | The font this addon's text uses, over the skin's own. Empty keeps the skin's. |  |  | skipRender; onChange | library draws it (AppearanceTab) | core/SkinSetup.lua | every surface |
| General | Skin (key `Appearance`) | (none) | `skin.texture` | string | Texture | 7 | The texture this addon's bars use, over the skin's own. Empty keeps the skin's. |  |  | skipRender; onChange | library draws it (AppearanceTab) | core/SkinSetup.lua | every surface |
| General | Skin (key `Appearance`) | (none) | `skin.outline` | string | Font outline | 12 | Where the skin outlines this addon's text: all of it, its HUD text only, or nowhere. | hud | 1, 2, 3 | skipRender; onChange | library draws it (AppearanceTab) | core/SkinSetup.lua | every surface |
| General | Skin (key `Appearance`) | (none) | `skin.pickerSeen` | bool | Skin picker seen | 16 | Whether the first-run skin picker was closed on this profile. | false |  | skipRender | library draws it (AppearanceTab) | core/SkinSetup.lua | every surface |
| Outfit Bar | Display | (none) | `bar.shown` | bool | Show outfit bar | 15 | Shows a bar of outfit buttons you can click to wear or remove an outfit. | false |  |  | host | modules/Bar.lua, modules/Preview.lua | outfit bar |
| Outfit Bar | Display | (none) | `bar.combatAlpha` | number | Opacity in combat (%) | 21 | To hide the bar in combat, set General visibility on General > Master controls. Multiplied by Master opacity on General > Master controls. | 1 | 0/1/0.05 |  | host | modules/Bar.lua | outfit bar |
| Outfit Bar | Display | (none) | `bar.position` | string | Outfit bar position | 19 | The outfit bar's screen corner and offset, as POINT X Y (for example TOPLEFT 200 -200). | TOPLEFT 200 -200 |  | skipRender | host | modules/Bar.lua (profile.windows.bar) | outfit bar |
| Outfit Bar | Display | (none) | `bar.folded` | bool | Outfit bar minimized | 20 | The outfit bar shows only its Outfits band. The minimize mark on the band switches it. | false |  | skipRender | host | modules/Bar_Chrome.lua | outfit bar |
| Outfit Bar | Layout | (none) | `bar.layout.mode` | string | Grouping | 8 | Grouped: one row of icons per category (one column in the vertical layout), each under its label. Collapsed: every outfit the bar shows in a single group with no labels, and the Labels tab's rows are hidden. | grouped | collapsed=Collapsed, grouped=Grouped |  | host | modules/Bar_Chrome.lua | outfit bar |
| Outfit Bar | Layout | (none) | `bar.vertical` | bool | Vertical layout | 15 | One column per category. | false |  |  | host | modules/Bar.lua | outfit bar |
| Outfit Bar | Layout | (none) | `bar.layout.perLine` | number | Per row or column (0 = one line) | 32 | How many icons a row (or a column, in the vertical layout) holds before the next one starts. 0 keeps each category on one line. | 0 | 0/20/1 |  | host | modules/Bar.lua | outfit bar |
| Outfit Bar | Layout | (none) | `bar.layout.growH` | string | Grow horizontally | 17 | Which way the bar grows when it gets wider. Automatic grows away from the screen edge it is nearest. | auto | auto=Automatic, left=Left, right=Right | startsLine | host | modules/Bar.lua | outfit bar |
| Outfit Bar | Layout | (none) | `bar.layout.growV` | string | Grow vertically | 15 | Which way the bar grows when it gets taller. Automatic grows away from the screen edge it is nearest. | auto | auto=Automatic, down=Down, up=Up |  | host | modules/Bar.lua | outfit bar |
| Outfit Bar | Layout | (none) | `bar.layout.padding` | number | Padding (px) | 12 | Space between the icons and the bar's edge, in pixels. | 8 | 0/20/1 | startsLine | host | modules/Bar.lua | outfit bar |
| Outfit Bar | Layout | (none) | `bar.layout.spacing` | number | Spacing (px) | 12 | Space between two icons, and between two rows or columns, in pixels. | 4 | 0/20/1 |  | host | modules/Bar.lua | outfit bar |
| Outfit Bar | Icons | Size and highlight | `bar.icons.size` | number | Icon size (px) | 14 | The width and height of each outfit icon, in pixels. | 32 | 16/64/1 |  | host | modules/Bar.lua | outfit bar |
| Outfit Bar | Icons | Size and highlight | `bar.worn.style` | string | Worn outfit highlight | 21 | How the bar marks an outfit you are wearing: a check mark in its corner, a border in the skin's highlight color, both, or nothing. | both | border=Border, both=Mark and border, mark=Corner mark, none=None |  | host | modules/Bar_Buttons.lua | outfit bar |
| Outfit Bar | Icons | Border | `bar.icons.borderShow` | bool | Show border | 11 | Draw a border around this element. | true |  | startsLine; composed | library: BorderGroup | modules/Bar_Buttons.lua | outfit bar |
| Outfit Bar | Icons | Border | `bar.icons.borderStyle` | string | Border style | 12 | The border texture. | Solid | list | startsLine; composed; disabledIf=bar.icons.borderStyleFromSkin | library: BorderGroup | modules/Bar_Buttons.lua | outfit bar |
| Outfit Bar | Icons | Border | `bar.icons.borderSize` | number | Border thickness (px) | 21 | Border edge width, in pixels. | 1 | 0/16/1 | composed; disabledIf=bar.icons.borderStyleFromSkin | library: BorderGroup | modules/Bar_Buttons.lua | outfit bar |
| Outfit Bar | Icons | Border | `bar.icons.borderColor` | color | Border color | 12 | The color the border is drawn in. Not read while Use class color is on, except for its opacity, which always applies. | 0.00/0.00/0.00/1.00 |  | startsLine; composed | library: BorderGroup | modules/Bar_Buttons.lua | outfit bar |
| Outfit Bar | Icons | Border | `bar.icons.useClassColorBorder` | bool | Use class color | 15 | Draw this border in the class color instead of the swatch beside it. | false |  | composed | library: BorderGroup | modules/Bar_Buttons.lua | outfit bar |
| Outfit Bar | Icons | Border | `bar.icons.borderStyleFromSkin` | bool | Use the skin's border | 21 | Draw this border in the skin's icon border style and thickness. The border style and thickness pickers are not read while this is on. | true |  | startsLine; composed | library: BorderGroup | modules/Bar_Buttons.lua | outfit bar |
| Outfit Bar | Icons | Border | `bar.icons.borderColorFromSkin` | bool | Use the skin's color | 20 | Draw this border in the skin's color. The Border color swatch is not read while this is on, and Use class color comes first. | true |  | startsLine | host | modules/Bar_Buttons.lua | outfit bar |
| Outfit Bar | Labels | (none) | (note) | note | Category labels are drawn only while Grouping is Grouped (Outfit Bar > Layout). |  |  |  |  | shownWhen bar.layout.mode=collapsed | host |  |  |
| Outfit Bar | Labels | (none) | `bar.labels.show` | bool | Show category labels | 20 | Names each row of the bar: Complete outfits, Accessories. | true |  | shownWhen bar.layout.mode=grouped | host | modules/Bar_Chrome.lua | outfit bar |
| Outfit Bar | Labels | Font | `bar.labels.font` | string | Font | 4 | The face this text is drawn in. Needs Show category labels. | Ka0s Prototype | list | startsLine; composed; disabledIf; shownWhen bar.layout.mode=grouped | library: FontGroup | modules/Bar_Chrome.lua | outfit bar |
| Outfit Bar | Labels | Font | `bar.labels.fontSize` | number | Font size | 9 | Height of the text, in points. Needs Show category labels. | 11 | 6/32/1 | composed; disabledIf; shownWhen bar.layout.mode=grouped | library: FontGroup | modules/Bar_Chrome.lua | outfit bar |
| Outfit Bar | Labels | Font | `bar.labels.fontColor` | color | Font color | 10 | The color the text is drawn in. Not read while Use class color is on, except for its opacity, which always applies. Needs Show category labels. | 1.00/0.82/0.00/1.00 |  | startsLine; composed; shownWhen bar.layout.mode=grouped | library: FontGroup | modules/Bar_Chrome.lua | outfit bar |
| Outfit Bar | Labels | Font | `bar.labels.useClassColorFont` | bool | Use class color | 15 | Draw this text in the class color instead of the swatch beside it. Needs Show category labels. | false |  | composed; disabledIf; shownWhen bar.layout.mode=grouped | library: FontGroup | modules/Bar_Chrome.lua | outfit bar |
| Outfit Bar | Labels | Font | `bar.labels.fontFlags` | string | Font flags | 10 | Outline and monochrome rendering. From skin follows Font outline on the General page > Skin; any other choice is drawn as picked. Needs Show category labels. | @skin | =None, @skin=From skin, MONOCHROME=Monochrome, OUTLINE, MONOCHROME=Monochrome outline, OUTLINE=Outline, THICKOUTLINE=Thick outline | composed; disabledIf; shownWhen bar.layout.mode=grouped | library: FontGroup | modules/Bar_Chrome.lua | outfit bar |
| Outfit Bar | Labels | Font | `bar.labels.fontShadow` | bool | Font shadow | 11 | Draw a soft shadow behind the text, for legibility over bright art. Needs Show category labels. | false |  | composed; disabledIf; shownWhen bar.layout.mode=grouped | library: FontGroup | modules/Bar_Chrome.lua | outfit bar |
| Outfit Bar | Labels | Font | `bar.labels.fontFromSkin` | bool | Use the skin's font | 19 | Draw this text in the skin's font. The font picker is not read while this is on. The skin and its font are set on the General page > Skin. Needs Show category labels. | true |  | startsLine; composed; disabledIf; shownWhen bar.layout.mode=grouped | library: FontGroup | modules/Bar_Chrome.lua | outfit bar |
| Outfit Bar | Labels | Font | `bar.labels.fontColorFromSkin` | bool | Use the skin's color | 20 | Draw the labels in the skin's HUD label color. The Font color swatch is not read while this is on, and Use class color comes first. Needs Show category labels. | true |  | startsLine; disabledIf; shownWhen bar.layout.mode=grouped | host | modules/Bar_Chrome.lua | outfit bar |
| Outfit Bar | Labels | Font | `bar.labels.fontShadowFromSkin` | bool | Use the skin's shadow | 21 | Draw the labels with the skin's shadow. Font shadow is not read while this is on. Needs Show category labels. | true |  | disabledIf; shownWhen bar.layout.mode=grouped | host | modules/Bar_Chrome.lua | outfit bar |
| Outfit Bar | Frame | Background | `bar.bgColor` | color | Background color | 16 | The background color. Not read while Use class color is on, except for its opacity, which always applies. | 0.06/0.06/0.08/0.90 |  | startsLine; composed | library: ColorPair | modules/Bar_Chrome.lua | outfit bar |
| Outfit Bar | Frame | Background | `bar.useClassColorBg` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false |  | composed | library: ColorPair | modules/Bar_Chrome.lua | outfit bar |
| Outfit Bar | Frame | Background | `bar.bgFromSkin` | bool | Use the skin's background | 25 | Draw the bar as a window of the skin: its background, border and header band. While this is on the Background color rows and the border's style, thickness and color are not read; Show border still hides the edge, except under a skin whose own border style Use the skin's border follows. | true |  | startsLine | host | modules/Bar_Chrome.lua | outfit bar |
| Outfit Bar | Frame | Border | `bar.frame.borderShow` | bool | Show border | 11 | Draw a border around the bar. While Use the skin's border is on under a skin with a border style of its own, the border is the skin's, so this switch is dimmed and not read; under a skin with no border style it stays yours, and turning Use the skin's border off makes it yours in every skin. | true |  | startsLine; composed; disabledIf | library: BorderGroup | modules/Bar_Chrome.lua | outfit bar |
| Outfit Bar | Frame | Border | `bar.frame.borderStyle` | string | Border style | 12 | The border texture. | Solid | list | startsLine; composed; disabledIf | library: BorderGroup | modules/Bar_Chrome.lua | outfit bar |
| Outfit Bar | Frame | Border | `bar.frame.borderSize` | number | Border thickness (px) | 21 | Border edge width, in pixels. | 1 | 0/16/1 | composed; disabledIf | library: BorderGroup | modules/Bar_Chrome.lua | outfit bar |
| Outfit Bar | Frame | Border | `bar.frame.borderColor` | color | Border color | 12 | The color the border is drawn in. Not read while Use class color is on, except for its opacity, which always applies. | 0.00/0.00/0.00/1.00 |  | startsLine; composed | library: BorderGroup | modules/Bar_Chrome.lua | outfit bar |
| Outfit Bar | Frame | Border | `bar.frame.useClassColorBorder` | bool | Use class color | 15 | Draw this border in the class color instead of the swatch beside it. | false |  | composed | library: BorderGroup | modules/Bar_Chrome.lua | outfit bar |
| Outfit Bar | Frame | Border | `bar.frame.borderStyleFromSkin` | bool | Use the skin's border | 21 | Draw this border in the skin's border style and thickness. A skin with no border style of its own leaves them to the pickers and Show border. | true |  | startsLine; composed | library: BorderGroup | modules/Bar_Chrome.lua | outfit bar |
| Outfit Bar | Frame | Border | `bar.frame.borderColorFromSkin` | bool | Use the skin's color | 20 | Draw this border in the skin's color. The Border color swatch is not read while this is on, and Use class color comes first. | true |  | startsLine | host | modules/Bar_Chrome.lua | outfit bar |
| Outfit Window | Character sheet | Outfit window | `window.sheetButton` | bool | Show the button on the character sheet | 38 | Shows the button beside the Equipment Manager tab that opens and closes the outfit window. With it off, open the window from the minimap button, a key binding or /or show. | true |  |  | host | modules/Dock.lua | character sheet button |
| Outfit Window | Character sheet | Outfit window | `window.slotBoxes` | bool | Show slot check boxes | 21 | While an outfit is selected in the window, puts a check box on each character-sheet slot to choose which slots the outfit sets. With it off, use the window's Slots: All and None buttons. | true |  |  | host | modules/SlotEnables.lua | character sheet slot boxes |
| Outfit Window | Character sheet | Outfit window | `window.dockGap` | number | Gap from the character sheet (px) | 33 | Space between the character sheet's right edge and the outfit window, in pixels. | 0 | 0/40/1 | startsLine | host | modules/Dock.lua | outfit window place |
| Outfit Window | Character sheet | Item flyouts | `quickSlots.enabled` | bool | Sort the item flyout and leave out what you're wearing | 54 | When you open a character-sheet slot's flyout with its arrow, lists the items that fit it best first and leaves out the ones you already wear. On WoW Forever it also lets a click on the ammo slot open the ammo picker. The slot arrows are the next setting, and they work with this one off. | true |  | onChange | host | modules/QuickSlots.lua | character sheet flyouts |
| Outfit Window | Character sheet | Item flyouts | `window.drawer` | bool | Show the flyout arrows and open flyouts outward | 47 | Shows the flyout arrow on every character-sheet slot and opens every flyout away from the character: the left column to the left, the right column to the right, the bottom row down. It works with or without the outfit window. With it off, the arrows and flyouts stay as the game draws them. | true |  |  | host | modules/QuickSlots.lua | character sheet flyouts |
| Outfit Window | List | Item sections | `window.sections.unused` | bool | Show Odds 'n ends | 17 | Lists the soulbound items none of your outfits uses, under the outfits. | true |  |  | host | modules/Window_ListModel.lua | outfit window list |
| Outfit Window | List | Item sections | `window.sections.warbound` | bool | Show Warbound until equipped | 28 | Lists the warbound items that become soulbound once equipped, under the outfits. | true |  |  | host | modules/Window_ListModel.lua | outfit window list |
| Outfit Window | List | Item sections | `window.sections.boe` | bool | Show Unopened | 13 | Lists the items still in their original Binds on Equip state, under the outfits. | true |  |  | host | modules/Window_ListModel.lua | outfit window list |
| Outfit Window | List | Outfit rows | `window.marks.em` | bool | Show the Equipment Manager mark | 31 | Shows the Equipment Manager's icon on each outfit row: full when the outfit is stored there, dimmed when it is not. | true |  |  | host | modules/Window_Rows.lua | outfit window rows |
| Outfit Window | List | Outfit rows | `window.marks.trigger` | bool | Show the automation mark | 24 | Shows a lightning mark on each outfit that has a trigger, dimmed while the trigger or automatic outfit changes are off. | true |  |  | host | modules/Window_Rows.lua | outfit window rows |
| Outfit Window | List | Outfit rows | `outfits.defaultIcon` | number | Default outfit icon | 19 | The icon an outfit with no icon of its own shows: on its row in the window, on the outfit bar and on the Outfits data broker. The character sheet's button shows it too. | 132724 |  | skipRender | host | modules/Outfits.lua (NS.DefaultOutfitIcon), Bar, Dock, Broker, Window | window rows, bar buttons, broker, sheet button |

### Host tabs and drawn widgets

| Page > tab | Widget | Kind |
|---|---|---|
| General > Master controls | *Reset position*, *Reset all settings* | library |
| General > Behavior | *Delete all outfits…*, last on the tab, unheaded | host widget (`afterGroup`) |
| General > Skin | skin grids, ignore boxes, font, texture, outline | library |
| General > Keybindings | 15 bindings under one intro line | library |
| Outfit Bar > Display | *Reset position*, the twin of the Master button (kept, smoke round 2 ruling G6) | host widget (`afterGroup`) |
| Outfit Window > List | *Default outfit icon*, the library's icon chooser | host widget (`afterGroup`) |
| Profiles | AceDBOptions under one note line | not drawn by the row renderer |

Page Defaults: General, Outfit Bar and Outfit Window have the button; Profiles has none. No other control is drawn twice, and
every page registers without an optional library except Profiles, which needs the Ace config libraries.

Per-outfit choices (trigger, its parameters, icon, bar check box) live in the outfit menu and its dialogs, not in the panel.

### Location texts

`modules/Bar_Chrome.lua:177` and `settings/OutfitBar.lua:109` name *General > Master controls*. `settings/OutfitBar.lua:198`
names *Outfit Bar > Layout*. All three are right today.

### Density

Ceilings: 12 rows a section, 6 sections a tab.

| Page > tab | Sections | Rows per section |
|---|---|---|
| General > Master controls | 1 | 8 |
| General > Behavior | 2 | 2, 4 |
| General > Window | 1 | 4 |
| Outfit Bar > Display | 1 | 2 |
| Outfit Bar > Layout | 1 | 7 |
| Outfit Bar > Icons | 2 | 2, 7 |
| Outfit Bar > Labels | 2 | 1, 9 |
| Outfit Bar > Frame | 2 | 3, 7 |
| Outfit Window > Character sheet | 2 | 3, 2 |
| Outfit Window > List | 2 | 3, 3 |

Nothing is over.

## Elements and knobs

`R` a row, `T` a skin token, `K` an allowed literal in `tests/run.lua`, `L` the library, `—` nothing. Four rows wait on the
audit's question OR-23, which drafts them as fixed.

| Element or knob | Where | Today | Kind | Reached by | Clients |
|---|---|---|---|---|---|
| Outfit bar: shown, layout, icon size, spacing, padding, grow direction | `modules/Bar.lua:179` | rows | size, what shows | `R:bar.*` | both |
| Outfit bar scale | `modules/Bar.lua:159` | 1.25 times *Master scale* | size | `R:scale`; the base is OR-23 | both |
| Outfit bar opacity, in and out of combat | `modules/Bar.lua:463` | rows | size | `R:alpha`, `R:bar.combatAlpha` | both |
| Outfit bar while hovered | `modules/Bar.lua:472` | full opacity | behavior | `—` SC-2 | both |
| Outfit bar fade back after a hover | `modules/Bar.lua:87` | 0.5 seconds | behavior | `—` SC-2 | both |
| Outfit bar place | `modules/Bar.lua:526` | saved on drag | position | `R:bar.position`, Reset position | both |
| Outfit bar minimum width | `modules/Bar_Layout.lua:33` | 160 px | geometry | `—` SC-2 | both |
| Outfit bar header, title and marks | `modules/Bar_Chrome.lua:296` | *Outfits*, four marks | what shows | `—` SC-2 | both |
| Outfit bar background and border | `modules/Bar_Chrome.lua:418` | skin, or the rows | look | `R:bar.bg*`, `R:bar.frame.*`, `T:win.*` (`bgFromSkin`, `borderStyleFromSkin`, `borderColorFromSkin`) | both |
| Outfit bar category labels | `modules/Bar_Chrome.lua:358` | skin, or the rows | look, what shows | `R:bar.labels.*`, `T:hud.*` with companions | both |
| Bar icon border | `modules/Bar_Buttons.lua:245` | skin, or the rows | look | `R:bar.icons.*`, `T:icon.*` with companions | both |
| Worn highlight on a bar icon: which kind | `modules/Bar_Buttons.lua:250` | both | what shows | `R:bar.worn.style`; color `T:of.bar.worn` | both |
| Worn mark size | `modules/Bar_Buttons.lua:278` | 14 px | size | `—` SC-2 | both |
| Worn edge thickness | `modules/Bar_Buttons.lua:53` | 2 px | size | `—` SC-2 | both |
| Tooltip on a bar button | `modules/Bar_Buttons.lua:291` | always | what shows | `—` SC-2; color `T:gtip.*` | both |
| Order of outfits on the bar | `modules/Bar.lua:233` | as made | what shows | `—` SC-2 | both |
| Outfit window scale | `modules/Window.lua:361` | 1.25 | size | `—` SC-1 | both |
| Outfit window opacity | `modules/Dock.lua:567` | 100% | size | `—` SC-1 | both |
| Outfit window width | `modules/Window.lua:39` | 260 px | size | `—` SC-2 | both |
| Outfit window list: row height and count | `modules/Window_Rows.lua:503` | 18 px, 14 rows | geometry | audit row OR-23 | both |
| Outfit window place | `modules/Dock.lua:158` | docked, 0 px gap | position | `R:window.dockGap`; docking is a recorded deviation | both |
| Outfit window layer | `modules/Dock.lua:215` | the sheet, one step up | position | `—` SC-2 | both |
| Outfit window sections and row marks | `modules/Window_ListModel.lua:11` | rows | what shows | `R:window.sections.*`, `R:window.marks.*` | both |
| Order of the outfit list | `modules/Window_ListModel.lua:89` | by name | what shows | `—` SC-2 | both |
| Dimmed marks in the list | `modules/Window_Rows.lua:65` | 35% and 40% | look | `—` SC-2 | both |
| Row hover wash, status colors, fonts, scrollbar | `modules/Window_Rows.lua:371` | skin | look | `T:icon.arrow`, `T:of.outfit.*`, `T:text.*` | both |
| Window hidden in combat | `modules/Dock.lua:132` | always | behavior | recorded deviation (docked secure window) | both |
| Character sheet button | `modules/Dock.lua:649` | shown | what shows | `R:window.sheetButton`; look `K` (DEV-SKIN-SHEET-BUTTON) | both |
| Character sheet button size and place | `modules/Dock.lua:307` | as the sheet it is on | size | `—` SC-2 | both |
| Slot check boxes | `modules/SlotEnables.lua:75` | shown; 14 px, 2 px in | what shows, size | `R:window.slotBoxes`; size `—` SC-2 | both |
| Item flyout: sorting, worn items, arrows, direction | `modules/QuickSlots.lua:246` | on | what shows | `R:quickSlots.enabled`, `R:window.drawer` | both |
| Item flyout rim tint | `modules/QuickSlots.lua:646` | skin | look | `T:win.border` (DEV-SKIN-FLYOUT-TINT) | both |
| Ammo picker | `modules/QuickSlots_Ammo.lua:70` | 5 a row, 37 px | look, size | `K` (DEV-SKIN-AMMO-PICKER); size `—` SC-2 | WoW Forever |
| Dialogs: new outfit, rebuild, trigger, progress | `modules/Dialog_Trigger.lua:32` | 320 to 420 px wide | size | `—` SC-2; look `T:*` | both |
| Tool windows | `settings/General.lua:162` | 1 | size | `R:general.toolScale` | both |
| Item tooltip: outfits line | `modules/Tooltips.lua:79` | on | what shows | `R:tooltip.usedBy`; colors `T:of.outfit.*`; `hot`, cached per link | both |
| Item tooltip: compare tooltips | `modules/Tooltips_Compare.lua:255` | on | what shows | `R:tooltip.compare` | both |
| Compare: how many, which quality | `modules/Tooltips_Compare.lua:46` | 5, uncommon or better | what shows | `—` SC-2 | both |
| Outfit tooltip in the window | `modules/OutfitTooltip.lua:43` | missing and banked items | what shows | the game option for detailed tooltips (`UberTooltips`) | both |
| Notice when a key wears an outfit | `core/LauncherSetup.lua:45` | on, error text area | what shows, output | `R:equip.announceKeys`, `T:of.message.equip`; place `—` SC-2 | both |
| Equip error lines | `modules/Equip_Moves.lua:159` | on, default chat window | what shows, output | `R:equip.showErrors`; window `—` SC-2 | both |
| Broker display: text and icon | `modules/Broker.lua:94` | worn outfit | what shows | the broker display addon owns it (`n/a`) | both |
| Broker hover menu close delay | `modules/Broker.lua:224` | 0.3 seconds | behavior | `—` SC-2 | both |
| Launcher tooltip and minimap button | `core/LauncherSetup.lua:25` | library | what shows | `L:Launcher`, `R:global.minimap.shown` | both |
| Fade of windows and the bar | `core/WidgetsSetup.lua:470` | 0.2 seconds | behavior | `R:general.fade*` | both |
| Default outfit icon | `modules/Outfits.lua:710` | 132724 | look | `R:outfits.defaultIcon` | both |
| Automatic changes | `modules/Triggers_Binder.lua:359` | on | trigger | `R:auto.enabled`, and each outfit has its own trigger settings | both |
| Sound during a change | `modules/Equip.lua:290` | muted | sound | `R:equip.muteSounds` | both |
| Wait between two equip passes | `modules/Equip.lua:35` | 1.5 seconds | interval | `—` SC-2 | both |
| Wait after a cast ends | `modules/PlayerState.lua:36` | 0.5 seconds | delay | `—` SC-2 | both |
| Repeat guard on the wear keys | `modules/OutfitStack.lua:33` | 0.75 seconds | threshold | `—` SC-2 | both |
| Dining stops at | `modules/States.lua:44` | 85% health and mana | threshold | `—` SC-2 | both |
| Spirit Regeneration wait | `modules/States.lua:43` | 5 seconds | delay | `—` SC-2 | WoW Forever |
| Trinket queue: least wait for a bag trinket | `modules/Inventory_Lists.lua:25` | 30 seconds | threshold | `—` SC-2 | both |
| Mount and swim check | `modules/States.lua:41` | 0.5 seconds | interval | audit row OR-23 | both |
| Login wait | `modules/Outfits_Seed.lua:31` | 1 second | delay | audit row OR-23 | both |
| Other background waits (aura scan, zone, bag sync, set save, window follow) | `modules/States.lua:38` | 0.01 to 10 seconds | interval | `—` SC-2 | both |
| Pet summon retries | `modules/Companion.lua:41` | 1 second apart, 30 tries | interval | `—` SC-2 | both |
| Skin picker at first login | `core/OutfitterReborn.lua:70` | 2 seconds in | delay | `—` SC-2 | both |
| Blizzard equipment sets become outfits | `modules/EquipmentManager.lua:403` | always | behavior | `—` SC-2 | both |
| Gear put on while the window is open joins the selected outfit | `modules/OutfitStack_Watch.lua:127` | always | behavior | `—` SC-2 | both |
| Wear outfit keys | `modules/Outfits.lua:35` | 10 | limit | `—` SC-2 | both |
| Rebuild stats and trigger list limits | `modules/Dialog_Rebuild.lua:24` | 6 stats, 32 list entries | limit | `—` SC-2 | both |
| High speed search | `modules/Dialog_Progress.lua:51` | off, per search | behavior | the dialog check box; its budget is audit row OR-21 | both |

## Baseline

`luacheck` 0 warnings, 0 errors in 217 files. Suite: Retail 1798 passed, 0 failed, 83 skipped; WoW Forever 1825 passed, 0
failed, 56 skipped. `tests/perf.lua`: 27 budget checks, 0 over. Seed tool: 17 passed.
