# Module map

Every authored file in the addon, its one job, and the load order (documentation-§3, Tier 1). The
TOC, `OutfitterReborn.toc`, is the load order and the authority on it; this page says why it is that
order. Every file the TOC loads has a row below, and so does every authored file that does not ship
([Not shipped](#not-shipped)). [Per-client features](#per-client-features) is the feature-by-feature
table of what Retail and WoW Forever each get (clients-§4).

## Load order

`libs → locales → core → defaults → modules → settings` (layout-§1). Each folder may read the
folders before it at file scope and anything at call time. A file that reads another at **file
scope** has a `# LOAD-BEARING` comment above its TOC line, or above the first line of its group, and
`tests/test_loadorder.lua` checks where each note sits and what the module notes name:

| TOC line | Why it is where it is |
|---|---|
| `locales\enUS.lua` | Creates `NS.L`, which `core\LauncherSetup.lua`, `defaults\*.lua` and every `settings\` file read at file scope |
| `locales\enUS_Triggers.lua`, `locales\enUS_Window.lua` | Read `NS.L` (created by `enUS.lua`) at file scope |
| `core\Namespace.lua` | `NS.PREFIX`, `NS.name`, `NS.BRAND` and the version fallback every file below reads |
| `core\MediaSetup.lua` | `NS.MediaFont`, which `core\Constants.lua` resolves `FONT_MONO` from at file scope |
| `core\EnvSetup.lua` | `NS.Version()`, called by `core\PerfSetup.lua` at file scope |
| `core\CoreSetup.lua` | `NS.Util.print` (reclaimed by `core\OutfitterReborn.lua` at file scope) and `NS.LIBKA0S_MISSING` (read by every stub below) |
| `core\SkinSetup.lua` | `RegisterOwner` at file scope, before EllesmereUI dispatches; `NS.SKIN_OPTIONS` is read by `settings\General.lua` at file scope |
| `core\Compat.lua` | `NS.Compat`, whose secret detectors `core\Secrets.lua` binds at file scope. Compat reaches `NS.Secrets` at call time only, so it may precede Secrets |
| `core\ClientSetup.lua` | `NS.CLIENT`, `NS.PerClient` and `NS.ForClientRows`, which `defaults\` and `modules\` read at file scope |
| `core\Secrets.lua` | `NS.Secrets`, captured at file scope by the modules that read possibly secret values |
| `core\LifecycleSetup.lua` | `NS.lifecycle`, which LibKa0s-Perf `:New` raises without |
| `core\PerfSetup.lua` | `NS.Perf`, captured at file scope by the modules |
| `core\DebugLogSetup.lua` | Needs `FONT_MONO`, `NS.State` and the printer, and precedes any `NS.Debug` call |
| `core\LauncherSetup.lua` | Reads `NS.Constants.LOGO_128` and `NS.L` at file scope; creates the binding buttons and the `BINDING_*` globals |
| `core\OutfitterReborn.lua` | `NewAddon(NS, addonName, …)` and the `NS.Print` reclaim at file scope, so it follows `core\CoreSetup.lua` |
| `modules\Inventory_Lists.lua` | Reads `NS.Inventory` (created by `modules\Inventory.lua`) at file scope |
| `modules\Outfits_Seed.lua` | Reads `NS.Outfits` (created by `modules\Outfits.lua`) at file scope |
| `modules\OutfitStack_Watch.lua` | Reads `NS.Stack` (created by `modules\OutfitStack.lua`) at file scope |
| `modules\Triggers_Params.lua` | `NS.TriggerParams.TYPES`, captured at file scope by `Triggers_Families.lua` and the condition files |
| `modules\Triggers_Families.lua` | `NS.TriggerFamilies` and the guards, captured at file scope by the three condition files |
| `modules\States_Zone.lua` | Reads `NS.States` (created by `modules\States.lua`) at file scope |
| `modules\Dialog_Outfit.lua`, `modules\Dialog_Trigger.lua`, `modules\Dialog_Rebuild.lua`, `modules\Dialog_Progress.lua` | Read `NS.Dialogs` (created by `modules\UIDialogs.lua`) at file scope |
| `modules\Bar_Layout.lua`, `modules\Bar_Chrome.lua`, `modules\Bar_Buttons.lua` | Read `NS.Bar` (created by `modules\Bar.lua`) at file scope; `Bar_Buttons.lua` also reads `NS.Outfits` there |
| `modules\QuickSlots_Sort.lua`, `modules\QuickSlots_Ammo.lua`, `modules\QuickSlots_Click.lua` | Read `NS.QuickSlots` (created by `modules\QuickSlots.lua`) at file scope |
| `settings\Schema.lua` | `NS.RegisterSchemaRows`, which `settings\General.lua` calls at file scope |
| `settings\OptionsSetup.lua` | `NS.Helpers` and `NS.RegisterTabbedPage`, captured at file scope by every page below |
| `settings\General.lua` … `settings\Profiles.lua` | General registers first and Profiles last; page order is registration order |

The libraries load first, each in its own folder under `libs/`, and are vendored read-only
(library-stack-§7). `Bindings.xml` is read by the client by name and is not in the TOC.

## Root

| File | Job |
|---|---|
| `OutfitterReborn.toc` | Metadata and the load order, with the `LOAD-BEARING` notes (toc-file-§1, §5) |
| `Bindings.xml` | The key bindings, as `CLICK` bindings on permanent hidden buttons (launcher-§6); not in the TOC |
| `README.md` | The player-facing page (documentation-§1) |
| `CLAUDE.md` | The agent stub: the standard, the doc pointers, the gate, the LibKa0s provenance and icons lines (documentation-§2) |
| `DEPENDENCIES.md` | The runtime and development toolchain (documentation-§7) |
| `LICENSE` | MIT, with John Stephen's original copyright kept |
| `.gitattributes`, `.gitignore`, `.luacheckrc`, `.pkgmeta` | Line endings (CRLF, `*.sh` LF), ignores, lint policy, packaging |

## core/

| File | Job |
|---|---|
| `core/Namespace.lua` | `NS.PREFIX` (`[OR]`), `NS.name`, `NS.BRAND`, `NS.SLASH`/`NS.SLASH_LONG`, the version fallback |
| `core/MediaSetup.lua` | `NS.Icon`, `NS.MediaFont` and the LibSharedMedia registration (LibKa0s-Media) |
| `core/Constants.lua` | `FONT_MONO`, `LOGO`/`LOGO_128`, `LAYERS` (with `STRATA_ORDER`/`STRATA_RANK` for the host strata and the `LEVEL.MAX` cap), `DEFAULT_OUTFIT_ICON` (fileID 132724) |
| `core/State.lua` | `NS.State`: session-only flags (`debug`, `testMode`, `legacyLoaded`) |
| `core/EnvSetup.lua` | `NS.Meta`, `NS.Version` (LibKa0s-Env) |
| `core/CoreSetup.lua` | `NS.Print`, `NS.SafeToString`, the `SafeRegister*` family, the window chrome, `NS.ResolveColor` (a swatch through its class-color companion), `NS.ShowTitleTip`, `NS.PlaceBodyTip` and `NS.ShowBodyTip` (a body element's plain tooltip in `gtip.title` and `gtip.body`), the icon crop proxies `NS.ICON_CROP`, `NS.IsIconArt`, `NS.CropIcon` and `NS.SetIcon` (game icon art cropped 0.08 a side, skinning-§11; drawn whole without the library) (LibKa0s-Core) |
| `core/SkinSetup.lua` | `NS.Skin`, the owner registration and its `of.*` tokens, the skin choice and picker seams, `NS.SkinBandGeometry` (where the title band lies, for the bar's header) (LibKa0s-Skin) |
| `core/Compat.lua` | `NS.Compat`: every version-variant client call and every LibKa0s-Compat member the addon consumes, the bank's containers and banker among them (`ContainerGroups`, `BankerKind`) ([compat-layer.md](compat-layer.md)) |
| `core/ClientSetup.lua` | The per-client picks (clients-§5): `NS.CLIENT`, read once from `Compat.ClientKey`, and `NS.PerClient` / `NS.ForClientRows` over it |
| `core/Secrets.lua` | `NS.Secrets`, the only file that inspects a possibly secret value, and the `NS.IsSecret`/`NS.Unsecret`/`NS.SafeNumber` aliases |
| `core/Bus.lua` | `NS.MSG`, `NS.NewBusTarget`, `NS.SendBus`, `NS.BusStandDown`/`BusStandUp` (LibKa0s-Bus; [message-bus.md](message-bus.md)) |
| `core/PoolSetup.lua` | `NS.Pool`, the array and keyed widget pools (LibKa0s-Pool) |
| `core/ItemSetup.lua` | `NS.Item`: `ItemIDFromLink`, `BonusIDsFromLink` on plain links only (LibKa0s-Item) |
| `core/WidgetsSetup.lua` | `NS.MakeDropdown`, `NS.OpenMenu` (the whole tree to the library's cascading menu, keep-open toggles and radios, each handing its tick to the library's `selected` so a ticked row draws its tick in the column and its label in the menu's selected color, act-and-close buttons; MenuUtil on a degraded install), `NS.CloseMenu`, `NS.CloseMenuFrom`, `NS.IconText`, `NS.MakeTestStrip` (docked through `opts.dock`), `NS.TEST_STRIP_HEIGHT`, `NS.MakeFooter`, `NS.FOOTER_HEIGHT`, `NS.HeaderButtons` (every window's title-bar marks, the stock minimize mark through `spec.minimize`, a hand-built strip without it on a degraded install), `NS.HEADER`, `NS.MakeFold` (a window's fold to its header, `W.Fold`; nil on a degraded install), the fade seam (`NS.RegisterFade`, `NS.Fader`, `NS.FadeShow`, `NS.FadeHide`, `NS.FadeShown`, `NS.FadeIsFading`: this addon's windows and bar through the library's fader, owner `OutfitterReborn`, LibKa0s#98; the plain Show, Hide and IsShown on a degraded install) (LibKa0s-Widgets) |
| `core/SecureQueue.lua` | `NS.SecureQueue`: a protected write runs now or waits out combat lockdown, latest per key; `Waiting` lists what is held, for the diagnostics report |
| `core/LifecycleSetup.lua` | `NS.lifecycle`, the one stand-down latch with its `disabled` and `perf` holds, `NS.ApplyEnabled`, `NS.IsStoodDown`, `NS.StoodDownRefusal` (LibKa0s-Lifecycle) |
| `core/PerfSetup.lua` | `NS.Perf`, the performance harness over `OutfitterRebornPerfDB` with its eleven fixed buckets (LibKa0s-Perf; [performance.md](performance.md)) |
| `core/DebugLogSetup.lua` | `NS.DebugLog`, the console with its init summary and diagnostics hook, `NS.Debug`, the `DebugOnce`/`DebugChanged`/`DebugAtEnable` gates and `DebugForget`, which re-arms a gate's key ([debug.md](debug.md)) |
| `core/LauncherSetup.lua` | `NS.Launcher` (one LDB object, minimap button and broker row), the 15 binding buttons (Toggle outfit window, Toggle outfit bar, ten wear keys, automation on and off, update; on WoW Forever the window key's is secure, kept in step with the sheet by `NS.WindowKey`), `NS.BINDINGS` and the `BINDING_*` globals (LibKa0s-Launcher) |
| `core/OutfitterReborn.lua` | `NewAddon`, the `NS.Print` reclaim, `OnInitialize` (DB, migrations, the fade's config (`NS.RegisterFade` over `profile.general`), the profile's skin, the enabled hold, launcher, options, slash) |
| `core/Database.lua` | AceDB, the profile callbacks, the migration runner, both `resolveRoot` functions ([schema.md](schema.md)) |

## defaults/

| File | Job |
|---|---|
| `defaults/Profile.lua` | `NS.defaults`, the AceDB defaults tree: the only place a default is hardcoded |
| `defaults/Items.lua` | `NS.ItemData`: slots, inventory types, alternates, aliases, ignored items, phantoms |
| `defaults/Zones.lua` | `NS.Zones.rows` and `BRAWL_MAP_IDS`: the single zone source, one row per battleground and arena |
| `defaults/TriggerData.lua` | The aura, form, NPC, difficulty, map, skill-line and pet ID tables the triggers and their state producers read; pure data, every key an ID |
| `defaults/Triggers.lua` | `NS.TriggerCatalog`: one data row per non-zone trigger, and `CATEGORY_ORDER` |
| `defaults/PreviewOutfits.lua` | The test-mode sample outfits (seven, one row state each: worn, a trigger, a spec icon, Equipment Manager, missing items and the default icon, a trigger switched off with a Disabled name, a banked name and a colored glyph; the two triggers are real `trigger` records, read on the live path by the window's lightning and the menu's Automation rows), and the two held states, `full` (eighteen, one with a name longer than its row) and `empty`; read by `modules/Preview.lua` for the bar and `modules/Window_ListModel.lua` for the window, and by `modules/OutfitMenu.lua` (`Get`) for a sample's browse-only menu; never by the store |

## modules/

In TOC order: the engine, then the triggers and their state producers, then the UI, the API and
the diagnostics sections.

**Engine**

| File | Job |
|---|---|
| `modules/PlayerState.lua` | `NS.PlayerState`: the combat, dead, cast and spec flags; the player's known titles, kept until a title event (`PS.KnownTitles`) |
| `modules/ItemInfo.lua` | `NS.ItemInfo`: link parse, item identity and comparison |
| `modules/Inventory.lua` | `NS.Inventory`: the bag and equipment scan, its cache and the bank-open rules |
| `modules/Inventory_Lists.lua` | The missing, unused, BoE, warbound, in-use and cooldown lists and their sections (extends `NS.Inventory`) |
| `modules/IconBrowserSetup.lua` | `NS.Glyph`: the glyph helpers (`IsGlyph`, `ValidColor`, `ValidFileId`, the one FileDataID test the default outfit icon reads, `Tint`, which answers the skin's `icon.tint` for no color, and `Markup`, a glyph's whole inline markup in its tint) from LibKa0s-IconBrowser, with a library-absent stub; `NS.IconBrowser` (`Open(id)`, `Close`, `IsOpen`, `Browser`, `Lease`, `DefaultOpener`): Change icon...'s library browser, held by `IB.Lease` (no db, no settings-window watch), opened for no outfit by the default outfit icon's chooser row (IC-OR), tabs Recommended and Equipped and bags ahead of Game icons and Glyphs, no Markers |
| `modules/Outfits.lua` | `NS.Outfits`: the outfit store and its one writer API; `NS.OutfitIcon`, the one outfit icon resolver (own icon, a seeded spec outfit's spec icon, the trigger's, the item rungs, then the default, `NS.DefaultOutfitIcon`: the profile's `outfits.defaultIcon`, 132724 until picked), and `NS.Outfits.SetIcon` |
| `modules/Outfits_Seed.lua` | The LoadPass: store repair, the built-in outfits' seed and the 1 s timer that runs the first one (extends `NS.Outfits`) |
| `modules/Outfits_Schema.lua` | `NS.OutfitSchema`: the per-outfit instance rows, `outfit.*` and `trigger.<TID>.*` |
| `modules/OutfitStack.lua` | `NS.Stack`: wear, remove, toggle, layers, recents, selection and title |
| `modules/OutfitStack_Watch.lua` | The inventory watch: the temporary outfit, window-open recording and `SWAP_COMPLETE` (extends `NS.Stack`) |
| `modules/Equip.lua` | `NS.Equip`: the bracket that cannot strand, its gates, execution and the muted SFX |
| `modules/Equip_Changes.lua` | `NS.Changes`: the pure change-list builder, unique-equip order and the optimize rules |
| `modules/Equip_Moves.lua` | `NS.Moves`: pickup, a move to an empty bag slot, the empty-slot lists and `/or unequip` |
| `modules/EquipmentManager.lua` | `NS.EM`: the Blizzard Equipment Manager mirror; `EM.SetStored`, the one path that saves an outfit in the Equipment Manager or takes it out (the EM mark's click and the gear menu's *Save in equipment manager*; a save wears the outfit first and stores once the swap lands), and `EM.Current`, the outfit that now stands for an id after a store |
| `modules/Bank.lua` | `NS.Bank`: deposit, withdraw and the missing-items report |
| `modules/ItemStats.lua` | `NS.Stats`: the stats the optimizer scores items by |
| `modules/ItemStats_Sources.lua` | `NS.StatSources`: Pawn and WeightsWatcher as optional stat sources |
| `modules/Optimize.lua` | `NS.Optimize`: the smart-outfit driver, the simple search, Trial and Rebuild |
| `modules/Optimize_Genetic.lua` | `NS.OptimizeGA`: the genetic search behind a complex smart outfit, resumed within 4 ms a frame (high speed: up to three resumes, at most 12 ms) |
| `modules/Companion.lua` | `NS.Companion`: the battle-pet reconciler |

**Triggers**

| File | Job |
|---|---|
| `modules/Triggers_Params.lua` | `NS.TriggerParams`: typed trigger parameters, validate, normalize, display and capture |
| `modules/Triggers_Families.lua` | `NS.TriggerFamilies`: the condition factories, guards and `TooltipHasLine` |
| `modules/Triggers_CondGeneral.lua` | The bespoke GENERAL (and PvP-flag) trigger conditions |
| `modules/Triggers_CondTrade.lua` | The bespoke TRADE trigger conditions |
| `modules/Triggers_CondQuest.lua` | The bespoke conditions of the quest triggers, Pet Battle, Dance When Worn and Summon Pet When Worn (the former ENTERTAIN rows, under GENERAL since the OR-3 audit) |
| `modules/Triggers_Effects.lua` | The triggers' save-and-restore side effects: auto-loot, tracking, click-to-move, bar page, pets |
| `modules/Triggers.lua` | `NS.Triggers`: the trigger registry, the `PSEUDO` table and the schema rows |
| `modules/Triggers_Binder.lua` | `NS.TriggerBinder`: bind, unbind, dispatch and apply |
| `modules/States.lua` | `NS.States`: auras, forms, the 0.5 s mounted and swimming poll, Dining, Spirit and the tooltip hooks |
| `modules/States_Zone.lua` | The zone producer, its derived tables and `/or zone`'s zone half |

**UI, API and diagnostics**

| File | Job |
|---|---|
| `modules/Commands.lua` | `NS.Commands`: the slash outfit verbs' handlers (the verb table is `settings/Slash.lua`'s) |
| `modules/Popups.lua` | `NS.Popups`: this addon's `StaticPopupDialogs` |
| `modules/Tooltips.lua` | `NS.Tooltips`: the "Used by outfits" line on item tooltips |
| `modules/Tooltips_Compare.lua` | `NS.Compare`: up to five comparison tooltips with the items your outfits use in the hovered slot |
| `modules/OutfitTooltip.lua` | `NS.OutfitTooltip`: an outfit's tooltip, for the window's rows and the bar's buttons; on WoW Forever, its missing items in their quality colors with the level they need, from the client's answer alone |
| `modules/Sheet.lua` | `NS.Sheet`: which character sheet is up (stock, EllesmereUI, ChonkyCharacterSheet), where on it the sheet button and the window go, where the neighbor tab's icon centers (`TabIconOffset`, smoke round 3 E10), and EllesmereUI's tab face and accent; reads only, anchors nothing |
| `modules/Dock.lua` | `NS.Dock`: the sheet holder, the sheet button in the host's tab look (deviation `DEV-SKIN-SHEET-BUTTON`), the window's show model (through the fader: it fades in and, holding secure children, hides at once; test mode alone or docked included; alone, centered and draggable for the session, `AloneSpot`), its follow and its layer sync; the Outfit Window page's sheet-button switch, dock gap, window scale and opacity, and the drawer's sync on a `window.*` write; `Dock.State`, whether the window is up and why not, for the debug line and the diagnostics report |
| `modules/Window.lua` | `NS.Window`: the outfit window's chrome (its settings and close marks through `NS.HeaderButtons`), list body, scroll bar, footer (the library's `W.Footer`), test strip (docked under `frame.titleBar`) and render, at its own scale and opacity (`window.scale`, `window.opacity`: `Win.Scale`, `Win.Opacity`); the left inset under a side-tab strip (`Win.SetLeftInset`); redrawn on a `window.*` write or a profile switch |
| `modules/Window_ListModel.lua` | `NS.WindowListModel`: what the outfit list shows, in order; the sample outfits with no item section in test mode; an item section the Outfit Window page turned off left out; the caches the window and the broker share (statuses, sorted ids, item sections), dropped by what moves them (`LM.Invalidate`) |
| `modules/Window_Rows.lua` | `NS.WindowRows`: the list's 14 rows and the secure child each one owns; the EM mark and the lightning as the Outfit Window page has them; the EM mark's tooltip (the true stored state and the click hint) and its one-click save or remove (`NS.EM.SetStored`) |
| `modules/SlotEnables.lua` | `NS.SlotEnables`: the 18 slot checkboxes over the character sheet while an outfit is selected, in the host strata with an accent edge, lifted over Blizzard's equipment flyout while it is open on a sheet slot (smoke round 3 E2); none in test mode or with `window.slotBoxes` off |
| `modules/OutfitMenu.lua` | `NS.OutfitMenu`: the outfit context menu, as one cascading tree (keep-open radio and toggle rows, act-and-close rows); *Save in equipment manager* (On and Off) below *Rename...*, through `NS.EM.SetStored`, every row following the outfit to its record after a store (`NS.EM.Current`); in test mode a sample's browse-only copy, every data row disabled |
| `modules/UIDialogs.lua` | `NS.Dialogs`: the dialogs' shared chrome and controls; `Show`, `Hide` and `IsOpen` through the fader (a dialog fades in and out; `IsOpen` is false from the start of a fade-out) |
| `modules/Dialog_Outfit.lua` | `NS.OutfitDialog`: the new-outfit and rename dialog |
| `modules/Dialog_Trigger.lua` | `NS.TriggerDialog`: the trigger chooser and its settings |
| `modules/Dialog_TriggerFields.lua` | `NS.TriggerFields`: the trigger parameter editors, nine field types |
| `modules/Dialog_Rebuild.lua` | `NS.RebuildDialog`: the multi-stat rebuild dialog |
| `modules/Dialog_Progress.lua` | `NS.ProgressDialog`: the optimizer's progress window |
| `modules/Bar.lua` | `NS.Bar`: the outfit bar: the show decision (`Bar.ShouldShow`, with the reason when it says no), the render, the position and its saved corner, alpha (`Bar.RestingAlpha`) and fades (the hover fade, and the show and hide fade through the fader with that resting alpha), the coalesced rebuild, and closing the menu it opened when it hides; the Collapsed grouping's one row, and test mode's session place just left of the alone window (`st.testPlace`); a 1.25 base scale under Master scale (`Bar.BASE_SCALE`); folded (`bar.folded`, MIN-OR) it draws no rows, keeps its width and, at a bottom corner, its band where it was (`st.foldShift`), and saves the expanded bar's place |
| `modules/Bar_Layout.lua` | `NS.Bar.Layout`: the bar's geometry as pure functions (icons per line, padding, spacing, icon size, grow direction, label lines; folded, the band's height at the expanded width, `expandedHeight`) |
| `modules/Bar_Chrome.lua` | The bar's Ka0s window look (extends `NS.Bar`): the Shell chrome or the player's plate, the header on the title band with its title and its marks (lock, minimize, settings, close: `NS.HeaderButtons`), the fold to the band (`NS.MakeFold`, `Bar.Folded`, `Bar.SetFoldFace`; `bar.folded` in the profile, MIN-OR), the drag strip, the test strip docked under the band (the title says test mode without the library), the category labels (none while Collapsed, `Bar.Collapsed`); *Show border* reaches the chrome through `S.Shell`'s `noBorder` as `S.BarBorder` answers it (a skin's real bar border style wins while *Use the skin's border* is on, skinning-§6) |
| `modules/Bar_Buttons.lua` | The outfit bar's pooled buttons: icon (game icon art's border cropped by the library, `NS.SetIcon` at 0.08 a side, a glyph drawn whole, so the only edge is the one *Show border* governs), border (the skin's window icon outline or the player's), worn highlight (the mark on a mouse-off overlay over the edges, every child on a named `LAYERS.LEVEL` rung), clicks and drops |
| `modules/Broker.lua` | `NS.Broker`: the `OutfitterRebornOutfits` LibDataBroker data source, the old addon's outfit switcher (a second object beside the launcher; [ARCHITECTURE.md](ARCHITECTURE.md#documented-deviations)): its outfit menu on hover, the sheet with the window on a left-click through a secure click over the display (`OutfitterRebornBrokerClick`), the settings on a right-click |
| `modules/QuickSlots.lua` | `NS.QuickSlots`: the equipment flyout hooks (the list sorted and worn items left out; no slot click hook and no Blizzard flyout function called, #4; the slot click's flyout is `QuickSlots_Click.lua`'s armed arrow, which it installs and disarms); while the paper doll shows (Forever smoke feedback S7), every slot's arrow and every flyout turned outward (Retail: the left column's drawer and a horizontal flyout level with its slot; Forever: by F-UI's own rules); the drawer gated by `window.drawer`; the flyout's rim tinted in the skin's `win.border` while the window holds it, Blizzard's color restored when it lets go (`QS.TintSync`, the deviation `DEV-SKIN-FLYOUT-TINT`) |
| `modules/QuickSlots_Sort.lua` | The flyout's upgrade-track sort (extends `NS.QuickSlots`) |
| `modules/QuickSlots_Ammo.lua` | WoW Forever's ammo picker: the carried ammo listed and equipped out of combat through `NS.Moves.EquipStack` (the drop the change engine wears an outfit's ammo with), opened by the ammo slot's arrow and empty-slot click (extends `NS.QuickSlots`) |
| `modules/QuickSlots_Click.lua` | A slot click opens its flyout (OR-CF): while the pointer is over a filled sheet slot out of combat, the slot's own Blizzard arrow is armed (hit rect stretched over the slot, raised over it on WoW Forever, mouse clicks and motion propagated), so the one hardware click reaches the arrow's and the slot's Blizzard handlers; disarmed on leave, the pick-up, a modifier, an equipment or lock change, combat start, the drawer, the sheet's hide and the stand-down, never with a setter in lockdown (`NS.SecureQueue`). No Blizzard flyout function is called (extends `NS.QuickSlots`) |
| `modules/Preview.lua` | `NS.Preview`: test mode, the sample outfits on the bar and the window, and its held states `full` and `empty` (`Preview.Hold`) |
| `modules/Api.lua` | The public API, `NS.API.v1`, published as `OutfitterReborn.API.v1` ([ARCHITECTURE.md](ARCHITECTURE.md#public-api)) |
| `modules/Diagnostics.lua` | This addon's sections of `/or diagnostics` (debug-logging-§14) |

## settings/

| File | Job |
|---|---|
| `settings/Schema.lua` | The settings rows, the one write seam, the page filter and the forward to `NS.OutfitSchema` (LibKa0s-Schema) |
| `settings/Slash.lua` | `NS.COMMANDS` (36 verbs as measured on 2026-11-06, `bar` among them), the LibKa0s-Slash descriptor and the macro-conditional wrapper ([slash-dispatch.md](slash-dispatch.md)) |
| `settings/OptionsSetup.lua` | The LibKa0s-Options descriptor (`NS.Helpers`), the tabbed-page helper and the global reset popup |
| `settings/General.lua` | The General page (Master controls, Behavior, Window (the fade's three rows and Tool window scale, `general.*`, from `H.FadeRows`), Skin, Keybindings) and the landing page spec, `NS.LANDING` |
| `settings/OutfitBar.lua` | The Outfit Bar page, `bar` (tabs General, Layout, Icons, Labels, Frame), registered between General and Profiles; `NS.EncodeBarPosition` |
| `settings/OutfitWindow.lua` | The Outfit Window page, `window` (tabs Character sheet, with its Outfit window and Item flyouts subsections, and List; smoke round 3 E11), registered between Outfit Bar and Profiles; `NS.WINDOW_PAGE` |
| `settings/Profiles.lua` | The Profiles sub-page, registered last, under a line saying outfits are per character |

## locales/

| File | Job |
|---|---|
| `locales/enUS.lua` | `NS.L`, the canonical locale with the key-is-the-string fallback |
| `locales/enUS_Triggers.lua` | enUS topic file: the native triggers' strings, filling `NS.L` |
| `locales/enUS_Window.lua` | enUS topic file: the window, menus, dialogs, bar, tooltips and test mode, filling `NS.L` |
| `locales/deDE.lua`, `frFR.lua`, `zhCN.lua`, `zhTW.lua`, `koKR.lua`, `ruRU.lua` | The six overlays, each gated on its own `GetLocale()` first and generated by `tools/rekey-locales.lua` from the fork's translations |

## Per-client features

The addon serves Retail and WoW Forever from one codebase (clients-§1; the roster's Clients value is
`Retail · Forever`). The client is asked in one place: `core/ClientSetup.lua` reads `NS.CLIENT` once at
load from `NS.Compat.ClientKey()` (`LibKa0s-Compat-1.0`, clients-§3; without the library it answers
Retail) and publishes `NS.PerClient(pair)` and `NS.ForClientRows(list)`, which the `defaults/` files and
the modules call at **file scope** (clients-§5). Feature code never asks which client it runs on. A
Retail-only feature is declared `clients = { "retail" }` and never built on Forever: no descriptor,
picker entry, schema row or setting (clients-§4), so it is absent, never hidden. The owner's rulings
D1 to D10 and the probes behind each value are in
[`superpowers/specs/2026-11-08-forever-port-design.md`](superpowers/specs/2026-11-08-forever-port-design.md);
a value an open probe has still to confirm is marked `-- PROBE Pn` at its site, has a smoke row in
`smoke-tests.md` sections 14 to 18, and has an entry on the probe sheet,
[`forever-probes.md`](forever-probes.md). Every seeded game id (aura, form, NPC, difficulty, map, skill
line, pet, item and icon ids) is re-validated per client against that client's own wago.tools build
by `tools/seeds/seeds.py` (clients-§10), under the contract in [`validate-seeds.md`](validate-seeds.md).

| Feature | Retail | WoW Forever | Picked in |
|---|---|---|---|
| Equipment slots (D2) | the 18 slots | the same 18 plus `RangedSlot` (18) after the two hands; ranged, thrown and relic invtypes go there | `defaults/Items.lua` (`ID.SLOT_NAMES`), `modules/SlotEnables.lua` |
| Ammo slot (D1, #1) | — | `AmmoSlot` (0) last in the slot table, a stack slot (`ID.STACK_SLOTS`): opt-in per outfit (`O.AmmoByDefault`: on for a hunter or a ranged weapon that fires ammo; the new-outfit dialog's *Include worn ammo* check), worn through `NS.Moves.EquipStack` and never emptied; left out of the Equipment Manager mirror (P11), the optimizer, the bank moves and Odds 'n Ends. The slot's arrow and empty-slot click open the addon's own ammo picker, since Blizzard's flyout lists no ammo | `defaults/Items.lua`, `modules/Equip_Changes.lua`, `modules/Equip.lua`, `modules/Equip_Moves.lua`, `modules/Outfits.lua`, `modules/Dialog_Outfit.lua`, `modules/QuickSlots_Ammo.lua` |
| Stats (D9) | Haste, Versatility, Mastery | spell damage, healing, attack power, MP5, hit, defense (PROBE P14) | `modules/ItemStats.lua` (`STAT_KEYS`) |
| PvP zones (D3) | every battleground, arena and brawl row | the generic battleground row, AV, AB, WSG (PROBE P17); no brawls | `defaults/Zones.lua` (`Z.rows`, `Z.BRAWL_MAP_IDS`) |
| Instance difficulty (D7) | Retail's groups | open world, normal dungeon (PROBE P17), 20-player raid 148, 242 and 255 (the last two Hyjal Summit's) and 40-player raid 9 (PROBE P18) | `defaults/TriggerData.lua` (`DIFFICULTY_GROUPS`, `DIFFICULTY_ORDER`) |
| Retail-only triggers (D5, D6, OR-3) | the four content quests, Pet Battle, Tree of Life, *Chosen Specializations* (`TALENT_TREE`) | absent; Quest Turn-in and Cooking's core stay. `TALENT_TREE` means nothing with one class-wide spec (forever-quirks-§6) | `defaults/Triggers.lua` (`clients`), `modules/Triggers.lua` (`Finalize`) |
| Forever-only trigger (OR-3) | absent: Retail has no five-second rule and no Spirit | *Spirit Regeneration* (`SPIRIT_REGEN`) and its state | `defaults/Triggers.lua` (`clients = FOREVER`), `modules/States.lua` (`S.STATES`) |
| Trigger picker categories (OR-3) | General, Activities, PvP, Questing, the class, Specialization (the spec rows and *Chosen Specializations*) | General, Activities (Quest Turn-in, Questing's only row there), PvP, the class (its one spec row too) | `defaults/Triggers.lua` (`CATEGORY_ORDER`, each row's `category`), `modules/Triggers.lua` (`T.SPEC_CATEGORY`) |
| Stored triggers that left the client (OR-3) | an outfit on `SPIRIT_REGEN` loses it once, with a chat line | an outfit on `TALENT_TREE` loses it once, with a chat line | `defaults/Triggers.lua` (`C.MOVED`), `modules/Outfits_Schema.lua` (`NS.MigrateOutfitTriggers`), `core/Database.lua` step 3 |
| Retail-only params | arena, Vashj'ir, Find Fish, Cooking's fire pets | absent | `defaults/Triggers.lua`, `modules/Triggers.lua` (`buildParams`) |
| The Tree of Life state | `FORM_TREE` | absent | `defaults/TriggerData.lua`, `modules/States.lua` |
| Shadowmeld (P4) | 58984 | 20580 | `defaults/TriggerData.lua` |
| Spell ranks (D10, ruled 2026-12-14) | one id per form or aura | every rank matches: Prowl 6783 and 9913, Stealth 1785 to 1787 and Dire Bear Form 9634 are Forever-only keys beside rank 1 | `defaults/TriggerData.lua` (`AURA_SPELL_STATE`, `FORM_SPELL_STATE`) |
| Titan's Grip | spec 2 grips | never | `modules/PlayerState.lua` (`TITANS_GRIP_SPEC`) |
| `TARGET` names | `Name-Realm` | `First Surname` (regional names) | `Compat.UnitCharacterName` |
| Bank containers | the character tabs (`CharacterBankTab_1..6`, 6 to 11); the warband tabs are not scanned (O19) | the character tabs (`CharacterBankTab_1..9`, 6 to 14); the keyring is not scanned, and there is no warband bank | LibKa0s-Compat `ContainerGroups().bank`, through `Compat.BankBagIDs` |
| Sheet button (D8) | the sidebar tab row (stock, EllesmereUI, Chonky), shown with the paper doll | the last button of `CharacterFrame.ModeTabs`, a `LargeSideTabButtonTemplate` CheckButton outside Blizzard's mode switching (PROBE P27), at the strip's scale, below the last tab or right of it on Chonky's skinned row, in Chonky's skin there; shown on every CharacterFrame tab (Forever smoke feedback S1, S4) | `modules/Sheet.lua` (`Sheet.ButtonAnchor`), `modules/Dock.lua` |
| Window under the side strip (S5) | none | widened by the strip's reach, its contents moved right of it, when the strip runs down the window's left edge; the footer's hairline still spans the whole window and only *New outfit* on it moves (FB-OR-02) | `modules/Sheet.lua` (`Sheet.StripInset`), `modules/Window.lua` (`Win.SetLeftInset`) |
| Flyout drawer (D4, S7) | the left column's arrows moved and mirrored, flyouts re-anchored to the slot | every arrow re-anchored and turned outward by F-UI's own rules, the flyout anchored by F-UI's formula for the outward direction, flush on a slot whose `BorderFrame` is hidden (S3) | `modules/QuickSlots.lua` (`FOREVER_DRAWER`) |
| Default skin | Ka0s Default | WoW Forever | `core/SkinSetup.lua` (`Skin:DefaultSkin()`) |

Both clients take the modern APIs first: `C_PaperDollInfo.GetInventorySlotInfo` and
`C_ChatInfo.PerformEmote`, with the bare globals behind them, and the host strata read passes the
secret guard. The suite runs under both kit profiles (`docs/testing.md`).

## Not shipped

`.pkgmeta` keeps these out of the zip a player downloads; nothing in the TOC loads them.

| Path | Job |
|---|---|
| `tests/run.lua` | The runner: the load list, the lifecycle kick and the suite list, on the vendored kit |
| `tests/wow_mock.lua` | The WoW API mock, extending the kit's base mock, and `T.fake` (design §12, the fake rule: a stand-in restored when the case ends) |
| `tests/mock_gear.lua` | The domain mock's gear half: worn items, bags, the bank, the cursor and item info, moving items for real |
| `tests/mock_gear_sets.lua` | `C_EquipmentSet` over the gear half: sets that follow their items and wear for real |
| `tests/mock_world.lua` | The domain mock's world half: instance, restriction, auras, class and spec, protected frames, hooks, the character sheet and tooltips |
| `tests/fixtures/items.lua` | The item fixtures the gear half answers from, in the 12.x link shape |
| `tests/fixtures/inventories.lua` | The named gear scenarios `M.__gear:load` places |
| `tests/unit_load.lua` | A unit instance: the whole load and login with the resume walk emptied, for a suite that drives one module's `Resume` itself |
| `tests/spy.lua` | A recorder over a REAL module's members: the call is recorded, then made (it replaced the fakes once their modules landed, P4.27) |
| `tests/dock_scene.lua` | The shared scene of every suite that builds the outfit window (`test_dock`, `test_rows_secure`, `test_window_render`, `test_preview` and the rest that load it) |
| `tests/bar_scene.lua` | The shared scene and helpers of every suite that builds the outfit bar (`test_bar`, `test_bar_look`, `test_bar_fold` and the rest that load it) |
| `tests/dialog_scene.lua` | The shared scene of every suite that opens a dialog or the outfit menu (`test_outfit_menu`, `test_dialogs`, `test_trigger_dialog` and the rest that load it) |
| `tests/test_*.lua` | The local suites ([testing.md](testing.md)) |
| `tests/skin_surfaces.lua` | The skin-switch suite's painted surfaces (skinning-§1) |
| `tests/prose_waivers.lua` | What the US-English gate must not correct here, per file and per word |
| `tests/perf.lua` | The offline perf scenarios, outside the gate |
| `tests/perf_scenes.lua` | The drivers of the eleven bracketed paths, shared by `tests/perf.lua` and `test_perf_harness` |
| `tests/fixtures/legacy/` | Legacy behavior captured from the fork at `7ea3dc3` by `tools/legacy_capture.lua`; generated, never hand-edited |
| `tests/_kit/` | The LibKa0s test kit, vendored byte-identical; never edited |
| `tools/legacy_capture.lua` | Writes `tests/fixtures/legacy/` from a worktree of the fork |
| `tools/gen-zones.lua` | Diffs a wago.tools Map.db2 export against `defaults/Zones.lua` (added, removed, wrong kind); edits nothing |
| `tools/rekey-locales.lua` | Writes the six locale overlays from the legacy translations (`--check` compares without writing) |
| `tools/seeds/seeds.py` | Re-validates the seed ids in `defaults/` against one pinned wago.tools build per client: flags, candidates, rulings, bundle, apply ([validate-seeds.md](validate-seeds.md)) |
| `tools/seeds/test_seeds.py` | The seed tool's offline tests (`python3 -m pytest -q tools/seeds`) |
| `tools/seeds/fixtures/` | The tiny DB2 CSVs those tests read |
| `tools/seeds/rulings_*.json` | The seed rulings per client, written only by `seeds.py rule` |
| `tools/seeds/.gitignore` | Keeps the per-build download cache (`.cache/`) and `__pycache__/` out of git |
| `media/logos/*.png`, `media/logos/*.jpg`, `media/screenshots/` | Source art and screenshots |
| `docs/` | This doc set |
