# Settings rework 2026-12-09: inventory and diagnosis

Phase 1 of `/dev-copilot:wow-settings-rework` (dev-copilot 2.13.1), run on branch
`feat/2026-12-09-addon-polish`. This file and `02_PROPOSAL.md` are read-only research: no addon code
was edited. There was no earlier settings-rework bundle to build on.

- **Standard:** Ka0s WoW Addon Standard **v2.128.0** (2026-12-08), fetched from
  `tusharsaxena/WowAddonStandards@master` on 2026-12-09 (`STANDARDS.md`, then by its Sections list:
  `options-ui`, `skinning`, `preview-mode`, `launcher`, `savedvariables`, `localization`, `testing`,
  `documentation`, `anti-patterns`).
- **Library:** vendored LibKa0s **v1.129.0** (`CLAUDE.md` provenance line).
- **Ratified deviations read:** `docs/ARCHITECTURE.md` → `## Documented deviations`. None of its rows
  touches the settings layout. Its trailing note records that four subcategories is compliance with
  options-ui-§4 (H21), not a deviation.
- **Fresh audit and review:** `docs/audits/2026-12-08/` and `docs/reviews/2026-12-08/` raise no
  settings-layout finding. OR-17 (`settings/OptionsSetup.lua:60`, the `C_Timer.After` slider
  throttle) is a timer finding and is out of scope here.

## 1. Pages, in panel order

| Key | Title | File | Tabs (strip order) | Defaults button | Registers when |
|---|---|---|---|---|---|
| (parent) | Ka0s Outfitter Reborn | `settings/OptionsSetup.lua` `buildMain` | none: landing body (options-ui-§5) | none | always |
| `general` | General | `settings/General.lua:227-250` | Master controls, Behavior, Tooltips, Skin (host tab keyed `Appearance`), Keybindings (host) | yes. Tooltip: "Restore every General setting on this profile to its addon default: Master controls, Behavior, Tooltips and the skin." plus `KEYBINDS_UNCHANGED` (`:234-235`) | `Settings.RegisterCanvasLayoutSubcategory` exists |
| `bar` | Outfit Bar | `settings/OutfitBar.lua:256-270` via `NS.RegisterTabbedPage` | Display, Layout, Icons, Labels, Frame | yes. "Restore every Outfit Bar setting to its default. The bar's position is reset too." | as above |
| `window` | Outfit Window | `settings/OutfitWindow.lua:108-116` via `NS.RegisterTabbedPage` | Character sheet, List | yes. "Restore every Outfit Window setting to its default." | as above |
| `profiles` | Profiles | `settings/Profiles.lua:28-62` | none: AceConfigDialog (options-ui-§3, §13 exemption) | none | AceDBOptions, AceConfig, AceConfigDialog and AceGUI all present, and `NS.db` open |

The TOC loads `settings\Schema.lua`, `Slash.lua`, `OptionsSetup.lua`, then `General.lua`,
`OutfitBar.lua`, `OutfitWindow.lua`, `Profiles.lua` (`OutfitterReborn.toc:157-165`). No page with rows
of its own sits inside an `if Library then` guard. Profiles is the only optional page, and it holds
no schema rows.

Four sub-pages counting Profiles, so options-ui-§4's five-sub-panel trigger for a load-on-demand
options addon is not reached.

## 2. Row inventory

Columns: **Flags** = solo / skipRender / disabledIf / shownWhen / startsLine. **Read by** = the
readers outside the settings page files (grep of `core/`, `modules/`). **Surface** = what the row
actually changes.

### 2.1 General (`general`)

| Path | Tab (`group`) | Subsection (`subgroup`) | Type | Flags | Read by | Surface it changes |
|---|---|---|---|---|---|---|
| `enabled` | Master controls | none | bool | composed | `NS.ApplyEnabled` | the addon (stand-down) |
| `visibility` | Master controls | none | string | composed | `NS.OnVisibilityChanged` | the outfit bar's visibility |
| `scale` | Master controls | none | number | composed | `NS.Bar.ApplyScale` | the outfit bar (notes: the window follows the sheet) |
| `alpha` | Master controls | none | number | composed | `NS.Bar.ApplyAlpha`, `modules/Bar.lua:434-438` | the outfit bar |
| `locked` | Master controls | none | bool | composed | `NS.Bar.SetLocked`, the bar header's lock | the outfit bar |
| `state.debugConsole` | Master controls | none | bool | composed, session | `NS.DebugLog` | the debug console |
| `global.minimap.shown` | Master controls | none | bool | composed, own storage (`minimap.hide`) | `NS.Launcher` | the minimap button |
| `state.testMode` | Master controls | none | bool | composed, session | `NS.Preview` | test mode (bar and window) |
| *(Reset position, Reset all settings)* | Master controls | none | buttons | composer's tail (`masterTail`, afterGroup) | `bar.position` default; `NS.ShowResetAll` | the bar's place; the profile |
| `auto.enabled` | Behavior | Outfit changes | bool | none | `modules/Triggers_Binder.lua:410-413`, `modules/Broker.lua:150` | triggers (a decision) |
| `equip.muteSounds` | Behavior | Outfit changes | bool | none | `modules/Equip.lua:290` | the equip path |
| `equip.showErrors` | Behavior | Outfit changes | bool | none | `modules/Equip.lua:385` | chat output of the equip path |
| `equip.announceKeys` | Behavior | Outfit changes | bool | none | `core/LauncherSetup.lua:42` | on-screen message for key bindings |
| `quickSlots.enabled` | Behavior | Character sheet | bool | none (onChange `NS.QuickSlots.SetEnabled`) | `modules/QuickSlots.lua:120-124` (every hook body's gate) | **the character sheet's item flyout** (click an empty slot, drop an item) |
| *(Delete all outfits…)* | Behavior | none (afterGroup `afterBehavior`, `:149-155`) | button | act | `NS.Popups.ShowDeleteAll` | this character's outfits |
| `tooltip.usedBy` | Tooltips | none | bool | none | `modules/Tooltips.lua:169` | item tooltips |
| `tooltip.compare` | Tooltips | none | bool | none | `modules/Tooltips_Compare.lua:256` | item tooltips (comparison frames) |
| `skin.source`, `skin.skin`, `skin.ignorePanel`, `skin.ignoreFonts`, `skin.font`, `skin.texture`, `skin.outline`, `skin.pickerSeen` | `Appearance` (drawn as Skin) | none | mixed | skipRender (all eight) | `core/SkinSetup.lua` | every window and panel's skin |
| *(Keybindings host tab)* | Keybindings | none | host | `H.KeybindingsTab({ bindings = NS.BINDINGS })` | the client's binding store | key bindings (never a profile value) |

### 2.2 Outfit Bar (`bar`)

| Path | Tab | Subsection | Type | Flags | Read by | Surface it changes |
|---|---|---|---|---|---|---|
| `bar.shown` | Display | none (leads, unheaded) | bool | none | `modules/Bar.lua:184` | the bar's visibility |
| `bar.worn.style` | Display | none | string | none | `modules/Bar_Buttons.lua:205` | **each outfit icon's look** (corner mark, accent border) |
| `bar.combatAlpha` | Display | none | number (%) | none | `modules/Bar.lua:438` | the bar's opacity in combat |
| `bar.position` | Display | none | string | skipRender, own get/set (`profile.windows.bar`) | the bar's drag stop | the bar's place |
| *(Reset position)* | Display | none (afterGroup, `:262-268`) | button | act | `bar.position` default | the bar's place: the Master button's twin |
| `bar.layout.mode` | Layout | none | string | none | `modules/Bar_Layout.lua` | the bar's geometry; selector for the Labels rows' `shownWhen` |
| `bar.vertical` | Layout | none | bool | none | `modules/Bar_Layout.lua` | geometry |
| `bar.layout.perLine` | Layout | none | number | none | `modules/Bar_Layout.lua` | geometry |
| `bar.layout.growH`, `bar.layout.growV` | Layout | none | string | `growH` startsLine | `modules/Bar.lua` SavePosition, Bar_Layout | geometry |
| `bar.layout.padding`, `bar.layout.spacing` | Layout | none | number | `padding` startsLine | `modules/Bar_Layout.lua` | geometry |
| `bar.icons.size` | Icons | **Size** (one row) | number | none | `modules/Bar_Buttons.lua` | the icons |
| `bar.icons.borderShow` … `useClassColorBorder`, `borderStyleFromSkin`, `borderColorFromSkin` | Icons | Border | composed `BorderGroup` (order 100) plus own `borderColorFromSkin` | composer's disabledIf | `modules/Bar_Buttons.lua` | the icons' border |
| *(note)* | Labels | none | note | shownWhen `bar.layout.mode == collapsed` | none | explains why the labels are hidden |
| `bar.labels.show` | Labels | none (leads, unheaded) | bool | shownWhen Grouped | `modules/Bar_Chrome.lua` | the category labels |
| `bar.labels.font` … `fontShadow`, `fontFromSkin`, `fontColorFromSkin`, `fontShadowFromSkin` | Labels | Font | composed `FontGroup` (order 100) plus two own companions | shownWhen Grouped; disabledIf labels off (swatch excepted, anti-pattern #74) | `modules/Bar_Chrome.lua` | the labels' font |
| `bar.bgColor`, `bar.useClassColorBg`, `bar.bgFromSkin` | Frame | Background | composed `ColorPair` (order 100) plus own `bgFromSkin` | none | `modules/Bar_Chrome.lua` | the bar's backdrop |
| `bar.frame.borderShow` … `borderColorFromSkin` | Frame | Border | composed `BorderGroup` (order 200) | composer's disabledIf on `borderShow` | `modules/Bar_Chrome.lua` | the bar's border |

### 2.3 Outfit Window (`window`)

| Path | Tab | Subsection | Type | Flags | Read by | Surface it changes |
|---|---|---|---|---|---|---|
| `window.sheetButton` | Character sheet | none | bool | none | `modules/Dock.lua:629` | the sheet's button that opens the window |
| `window.slotBoxes` | Character sheet | none | bool | none | `modules/SlotEnables.lua:322` | check boxes on the sheet's slots while an outfit is selected in the window |
| `window.drawer` | Character sheet | none | bool | none | `modules/QuickSlots.lua:316-319` (`drawerWanted`) | **the character sheet's item flyout**: arrows on every slot, flyouts open outward. Gated on the paper doll, *whether or not the outfit window is* (`:313-315`, Forever smoke S7) |
| `window.dockGap` | Character sheet | none | number (px) | startsLine | `modules/Dock.lua:157-173` | the docked window's offset from the sheet |
| `window.sections.unused`, `.warbound`, `.boe` | List | Item sections | bool | none | `modules/Window_ListModel.lua:133` | the window's list |
| `window.marks.em`, `window.marks.trigger` | List | Outfit rows | bool | none | `modules/Window_Rows.lua:293-297` | the window's outfit rows |
| `outfits.defaultIcon` | List | Outfit rows | number | skipRender; drawn by `O.IconChooser` in afterGroup `afterList` | `modules/Outfits.lua:663`, `Bar.lua:518`, `Broker.lua:358`, `Dock.lua:761` | the fallback icon on the window, the bar, the broker and the sheet button |

### 2.4 Library drop-ins and host hooks

- **Master controls:** `H.MasterControls{…}` (`settings/General.lua:37-58`). Its page, group and words
  are the composer's. The host attaches the get/set and onChange values and stamps `default = false`
  on the two session rows (`:90-102`). It passes `notes.scale`, `notes.locked` and
  `resetPositionTooltip` (options-ui-§15).
- **Skin tab:** `H.AppearanceTab{ owner, get, set }` (`:167`). Its key `Appearance` is the
  `group` of the eight skipRender skin rows, so the host tab takes that group's place in the strip
  (`libs/LibKa0s/OptionsTabbed.lua:90-115`). The tab and row words are the library's.
- **Keybindings tab:** `H.KeybindingsTab{ bindings = NS.BINDINGS }`, with no `before` and no `intro`,
  so it is the last tab (`:242`).
- **Composed blocks on the Outfit Bar page:** `BorderGroup` (Icons, Frame), `FontGroup` (Labels) and
  `ColorPair` (Frame). Every composed row is marked `composed`. The `*FromSkin` companions after a
  block are in the addon's own words (`settings/OutfitBar.lua:36-46`).
- **Icon chooser:** `H.IconChooser` (Options minor 39), drawn by the Outfit Window page's List
  `afterGroup`, on `NS.IconBrowser.DefaultOpener()`.
- **Hooks:** `NS.GENERAL_AFTER_GROUP = { [Master controls] = masterTail, [Behavior] = afterBehavior }`.
  The `bar` page has `afterGroup = { [Display] = Reset position }` and the `window` page has
  `afterGroup = { [List] = afterList }`. No page uses `beforeGroup` or `afterSubgroup`.
- **Duplicates:** Reset position is drawn on General > Master controls and on Outfit Bar > Display.
  Both buttons write the same row (`bar.position`). A recorded ruling keeps the second one: smoke
  round 2 design G6 (`docs/superpowers/specs/2026-11-05-smoke-round-2-design.md:138-141`) answered the
  owner question at `docs/superpowers/specs/2026-11-05-recon/bar.md:135` with "The bar page offers a
  Reset position button and the header lock that write **the same** paths", and commit `4e26cf6`
  shipped it. The bar header's lock is the third writer of `locked`. It is not a settings row.
- **Location strings** (` > ` in `locales/enUS.lua`): `:203` (combat opacity → "General > Master
  controls"), `:238` (header lock → "General > Master controls"), `:242` (Labels note → "Outfit Bar >
  Layout"). The General Defaults tooltip (`:62`) lists the tabs by name. No string names
  "General > Behavior", "Tooltips" or "Outfit Window > Character sheet" as a location.

## 3. The renderer's rules (vendored LibKa0s v1.129.0)

- **Tab order.** `NS.SchemaForPage` (`settings/Schema.lua:235-252`) orders a page's rows by the group's
  first appearance in `NS.Schema` (that is, by TOC load order, then by declaration order within a
  file). Within a group it orders by `order`, then by declaration position. `RenderTabbedSchema`
  (`libs/LibKa0s/OptionsTabbed.lua:43-55, 93-115`) makes one tab per group in that order. A host tab
  keyed by a group takes that group's place; any other host tab goes last unless it has `before`.
  **Consequence:** a row restamped to another page but left declared in an earlier-loading file is
  sorted by that earlier declaration. Moving a row between pages means moving its literal into the
  target page's file, at the right place.
- **Subsection headings.** `startSubgroup` (`libs/LibKa0s/OptionsFlow.lua:107-112`) draws a heading
  whenever `row.subgroup` differs from the last one drawn, so the heading is drawn once per
  contiguous run. A subgroup interrupted by another subgroup draws its heading twice. `startGroup`
  resets the tracker at each group boundary (`:80-92`).
- **Rows with no `subgroup`** draw no heading (`row.subgroup and …`). That is how a master switch can
  lead a tab unheaded. Such a row does not reset the tracker either.
- **Hooks.** `endGroup` and `endSubgroup` (`:165-191`) run for every row, **including a skipRender
  row** (the loop at `:366-386` calls them outside the `if not row.skipRender` branch). So the List
  tab's `afterList` fires after the skipRender `outfits.defaultIcon`, and an afterGroup act drawn after
  a tab's last row lands under whatever subsection heading was drawn last.
- **Host tabs** are placed after every schema tab unless `before` names one
  (`OptionsTabbed.lua:83-88`).

## 4. Diagnosis: where a player gets lost

**P1. One surface's switches are split across two pages, and the code comment that justified the
split is stale.** The character sheet's item flyout has two switches. *Open the item flyout when you
click an empty slot or drop an item on it* (`quickSlots.enabled`) is on **General > Behavior >
Character sheet** (`settings/General.lua:125-130`). *Show the flyout arrows and open flyouts outward*
(`window.drawer`) is on **Outfit Window > Character sheet** (`settings/OutfitWindow.lua:48-50`). They
are two different states, and both act on the same flyout on the same paper doll. A player asking
"why does the flyout open when I click an empty slot?" has to search two pages. The page header comment
keeps the drawer apart because it is "where the arrows sit while the window is open"
(`settings/OutfitWindow.lua:10-12`). Forever smoke S7 superseded that: the drawer follows the paper
doll "whether or not the outfit window is" (`modules/QuickSlots.lua:313-315`). Neither row depends on
the outfit window.

**P2. A name collides with another label.** "Character sheet" is a **subsection** on General >
Behavior and a **tab** on Outfit Window, and the two hold the two halves of P1. A player who found one
has no reason to look for the other.

**P3. A tab of one line.** General > **Tooltips** holds two bool rows (`settings/General.lua:136-145`)
that pair onto **one line**. options-ui-§13 says a tab holds at least two lines (SHOULD); a one-line
section belongs as a subsection of a related tab. Tooltips is not the page's first tab, not
Keybindings, not the only tab and not a host editor, so none of the exceptions applies.

**P4. A one-row subsection whose heading only restates its label.** Outfit Bar > Icons > **Size**
holds one row, *Icon size (px)* (`settings/OutfitBar.lua:165-167`). options-ui-§7 says a one-row
subsection SHOULD merge unless its heading says something the label does not, and "Size" says nothing
the label does not. (General > Behavior > *Character sheet* is also one row, but its heading does name
the surface its action-worded label leaves out. The code comment at `General.lua:123-124` says so, and
that is the §7 exception. P1 removes it anyway.)

**P5. A row filed under the wrong subject.** *Worn outfit highlight* (`bar.worn.style`) changes each
outfit **icon's** look: a check mark in its corner, an accent border on the button
(`modules/Bar_Buttons.lua:23, 205`). Its tooltip says "a border in the skin's highlight color". It sits
on **Display**, beside whether the bar shows and its combat opacity. The Icons tab, which holds the
icons' size and border, does not have it.

**P6. A destructive act reads as part of the last subsection.** *Delete all outfits…* closes
General > Behavior through `afterGroup`, with no heading of its own (options-ui-§7, correctly). But the
flow engine draws it straight after the *Character sheet* subsection's flyout row (section 3, Hooks), so
on screen it sits under the heading "Character sheet". A purge of every outfit under the character
sheet's heading reads as a sheet setting.

**Not a problem (checked):**

- *Reset position twice:* this is a recorded owner design (G6, section 2.4). It stays, and the page
  keeps both.
- *A page named for a code module:* none. General, Outfit Bar and Outfit Window are what the player
  sees.
- *Overloaded tabs:* none. The longest is Outfit Bar > Labels (the note, the switch, then the font
  block), about one screen.
- *Dependent row on another tab:* the Labels rows depend on Layout > Grouping. The note says where
  ("(Outfit Bar > Layout)", options-ui-§21), and the rows are hidden, not dimmed, per options-ui-§22.
