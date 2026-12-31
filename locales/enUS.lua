local _, NS = ...
-- locales/enUS.lua — the canonical locale: NS.L with the key-is-the-string fallback (localization).

-- Keys ARE the English source string. A missing key answers itself, so a string can ship before this
-- file lists it; listing it here is still owed, because it is what a translator copies.
--
-- Never pass this table as a LibKa0s descriptor's `L`: the fallback answers EVERY key, which shadows
-- the library's own strings (the "L trap" the library documents).
local L = setmetatable({}, { __index = function(_, k) return k end })
NS.L = L

-- Identity
L["Ka0s Outfitter Reborn"] = "Ka0s Outfitter Reborn"

-- Skin seam (core/SkinSetup.lua)
L["Reload your interface (/reload) to finish changing the skin."] = "Reload your interface (/reload) to finish changing the skin."

-- Stand-down (core/LifecycleSetup.lua)
L["Not available during a performance capture."] = "Not available during a performance capture."

-- Debug console, library-absent arm (core/DebugLogSetup.lua)
L["Debug console"] = "Debug console"
L["Debug logging is on."] = "Debug logging is on."
L["Debug logging is off."] = "Debug logging is off."
L["%s is unavailable: the LibKa0s library did not load."] = "%s is unavailable: the LibKa0s library did not load."

-- Launcher and key bindings (core/LauncherSetup.lua)
L["Toggle outfit window"] = "Toggle outfit window"
L["Shows or hides the outfit window, as the launcher's Show window entry does."] = "Shows or hides the outfit window, as the launcher's Show window entry does."
L["Current outfit: %s"] = "Current outfit: %s"

-- Slash (settings/Slash.lua)
L["Show this help"] = "Show this help"
L["Open the settings panel"] = "Open the settings panel"
L["Choose a skin: open the skin picker"] = "Choose a skin: open the skin picker"
L["Turn the addon on"] = "Turn the addon on"
L["Turn the addon off without unloading it"] = "Turn the addon off without unloading it"
L["List every setting"] = "List every setting"
L["Read one setting: /or get path"] = "Read one setting: /or get path"
L["Write one setting: /or set path value"] = "Write one setting: /or set path value"
L["Reset one setting: /or reset path"] = "Reset one setting: /or reset path"
L["Reset every setting (asks first)"] = "Reset every setting (asks first)"
L["Debug console; on/off set logging, diagnostics writes the report"] = "Debug console; on/off set logging, diagnostics writes the report"
L["Write the diagnostics report to the debug console"] = "Write the diagnostics report to the debug console"
L["Performance capture; try /or perf help"] = "Performance capture; try /or perf help"
L["Print the addon version"] = "Print the addon version"
L["%s version %s"] = "%s version %s"
L["%s commands (reduced: the LibKa0s library is missing)"] = "%s commands (reduced: the LibKa0s library is missing)"
L["%s = %s"] = "%s = %s"

-- The global reset (settings/OptionsSetup.lua)
L["Reset this profile to the addon's defaults? Everything you have configured or added in it is discarded — your other profiles are not affected."] = "Reset this profile to the addon's defaults? Everything you have configured or added in it is discarded — your other profiles are not affected."
L["Yes"] = "Yes"
L["No"] = "No"
L["All settings reset to defaults."] = "All settings reset to defaults."

-- Landing page and General (settings/General.lua)
L["Slash Commands"] = "Slash Commands"
L["Credits"] = "Credits"
L["Originally created by John Stephen (mundocani). Maintained by aDd1kTeD2Ka0s, with thanks to Nulian and every earlier maintainer, tester and translator."] = "Originally created by John Stephen (mundocani). Maintained by aDd1kTeD2Ka0s, with thanks to Nulian and every earlier maintainer, tester and translator."
L["General"] = "General"
L["Restore every General setting on this profile to its default: Master controls, Behavior, Window and the skin."] = "Restore every General setting on this profile to its default: Master controls, Behavior, Window and the skin."
L["Applies to the outfit bar. The outfit window has its own scale on Outfit Window > Character sheet."] = "Applies to the outfit bar. The outfit window has its own scale on Outfit Window > Character sheet."
L["Locks the outfit bar."] = "Locks the outfit bar."
L["Moves the outfit bar back to its starting place."] = "Moves the outfit bar back to its starting place."

-- Profiles (settings/Profiles.lua)
L["Profiles"] = "Profiles"
L["Profiles hold settings only. Outfits belong to each character and are not changed by switching, copying or resetting a profile."] = "Profiles hold settings only. Outfits belong to each character and are not changed by switching, copying or resetting a profile."

-- The Skin tab's rows (settings/General.lua)
L["Skin source"] = "Skin source"
L["Where this addon's look comes from: the Ka0s skin chosen below, or EllesmereUI."] = "Where this addon's look comes from: the Ka0s skin chosen below, or EllesmereUI."
L["Skin"] = "Skin"
L["The Ka0s skin this addon wears. Changes every window and panel right away."] = "The Ka0s skin this addon wears. Changes every window and panel right away."
L["Ignore settings panel"] = "Ignore settings panel"
L["Keep this addon's settings panel in the game's own look. Its windows still wear the skin."] = "Keep this addon's settings panel in the game's own look. Its windows still wear the skin."
L["Ignore fonts"] = "Ignore fonts"
L["Keep every font in this addon as the game draws it. The skin still colors the text."] = "Keep every font in this addon as the game draws it. The skin still colors the text."
L["Font"] = "Font"
L["The font this addon's text uses, over the skin's own. Empty keeps the skin's."] = "The font this addon's text uses, over the skin's own. Empty keeps the skin's."
L["Texture"] = "Texture"
L["The texture this addon's bars use, over the skin's own. Empty keeps the skin's."] = "The texture this addon's bars use, over the skin's own. Empty keeps the skin's."
L["Font outline"] = "Font outline"
L["Where the skin outlines this addon's text: all of it, its HUD text only, or nowhere."] = "Where the skin outlines this addon's text: all of it, its HUD text only, or nowhere."
L["Skin picker seen"] = "Skin picker seen"
L["Whether the first-run skin picker was closed on this profile."] = "Whether the first-run skin picker was closed on this profile."

-- ---------------------------------------------------------------------------------------------------
-- P4 key blocks (design §12). Each task appends its keys directly under its own marker line, and
-- nowhere else in this file; the blank line after each block is the unchanged line that lets two
-- parallel tasks' additions merge cleanly. A key two tasks both add fails test_locale's duplicate
-- gate, and the wave merge keeps one copy. A key goes in the file of its first reader in TOC load
-- order (localization-§6): a string that a module and a settings page both read stays here.
-- Strings the window, menus, dialogs, bar, tooltips and test mode alone read go in
-- locales/enUS_Window.lua; trigger names, descriptions, parameter labels, categories and zone
-- strings go in locales/enUS_Triggers.lua.

-- P4.3 keys (defaults/Items.lua: the four slot labels no GlobalString carries)
L["First finger"] = "First finger"
L["Second finger"] = "Second finger"
L["First trinket"] = "First trinket"
L["Second trinket"] = "Second trinket"

-- P4.4 keys (modules/PlayerState.lua, modules/ItemInfo.lua)
L["Not a readable item link."] = "Not a readable item link."

-- P4.5 keys (modules/Inventory.lua, modules/Inventory_Lists.lua)
L["^Use:.*for (%d+) sec"] = "^Use:.*for (%d+) sec"
L["^Use:.*Lasts (%d+) sec"] = "^Use:.*Lasts (%d+) sec"

-- P4.6 keys (modules/Outfits.lua, modules/Outfits_Seed.lua, modules/Outfits_Schema.lua)
L["Normal"] = "Normal"
L["Birthday Suit"] = "Birthday Suit"
L["Druid: Caster Form"] = "Druid: Caster Form"
L["Druid: Bear Form"] = "Druid: Bear Form"
L["Druid: Cat Form"] = "Druid: Cat Form"
L["Druid: Travel Form"] = "Druid: Travel Form"
L["Druid: Moonkin Form"] = "Druid: Moonkin Form"
L["Druid: Tree of Life"] = "Druid: Tree of Life"
L["Druid: Prowl"] = "Druid: Prowl"
L["Rogue: Stealth"] = "Rogue: Stealth"
L["Shaman: Ghost Wolf"] = "Shaman: Ghost Wolf"
L["That name is already used"] = "That name is already used"
L["Outfits can't be deleted in combat."] = "Outfits can't be deleted in combat."
L["All outfits deleted. The built-in outfits were re-created."] = "All outfits deleted. The built-in outfits were re-created."
L["No Complete outfit is equipped."] = "No Complete outfit is equipped."
L["Updated the outfit '%s' to currently equipped items"] = "Updated the outfit '%s' to currently equipped items"

-- P4.7 keys (modules/Equip_Changes.lua, modules/Equip_Moves.lua)
L["Can't remove %s because all bags are full"] = "Can't remove %s because all bags are full"
L["Can't withdraw %s because all bags are full"] = "Can't withdraw %s because all bags are full"
L["Can't deposit %s because all bank bags are full"] = "Can't deposit %s because all bank bags are full"
L["Couldn't find an item named %s"] = "Couldn't find an item named %s"

-- P4.8 keys (modules/Equip.lua)
L["An equipment update failed (%s); the details are in the debug console"] = "An equipment update failed (%s); the details are in the debug console"
L["Can't put %s in the %s slot because it's already being used in another slot"] = "Can't put %s in the %s slot because it's already being used in another slot"
L["Can't find item %s for slot %s"] = "Can't find item %s for slot %s"
L["Equipment updates: depth %d, update wanted: %s"] = "Equipment updates: depth %d, update wanted: %s"
L["Next equipment update in %.1f s"] = "Next equipment update in %.1f s"
L["No equipment update scheduled"] = "No equipment update scheduled"
L["Last equipment error: %s, %d s ago"] = "Last equipment error: %s, %d s ago"
L["No equipment errors this session"] = "No equipment errors this session"
L["Equipment updates are STUCK (count %d) -- reload to clear"] = "Equipment updates are STUCK (count %d) -- reload to clear"

-- P4.9 keys (modules/OutfitStack.lua, modules/OutfitStack_Watch.lua)
L["Custom"] = "Custom"
L["None"] = "None"
L["Adding %s to %s outfit"] = "Adding %s to %s outfit"

-- P4.10 keys (modules/EquipmentManager.lua, modules/Bank.lua)
L["That name is too long for the Equipment Manager"] = "That name is too long for the Equipment Manager"
L["Saved outfit to Equipment Manager"] = "Saved outfit to Equipment Manager"
L["The bank must be open"] = "The bank must be open"
L["Bank items can't be moved in combat."] = "Bank items can't be moved in combat."
L["You must have your bank open to generate a missing items report"] = "You must have your bank open to generate a missing items report"
L["Missing items (an item used by several outfits is listed once per outfit)."] = "Missing items (an item used by several outfits is listed once per outfit)."
L["No items are missing"] = "No items are missing"

-- P4.11 keys (modules/ItemStats.lua, modules/ItemStats_Sources.lua)
L["Base stats"] = "Base stats"
L["Total stats"] = "Total stats"
L["Item level"] = "Item level"

-- P4.12 keys (modules/Optimize.lua, modules/Optimize_Genetic.lua)
L["Unknown stat ID: %s"] = "Unknown stat ID: %s"
L["Checked %s outfits in %s seconds (%s outfits per second)"] = "Checked %s outfits in %s seconds (%s outfits per second)"
L["Best outfit score: %s"] = "Best outfit score: %s"
L["Warning: None of your items have that attribute"] = "Warning: None of your items have that attribute"
L["Couldn't generate an outfit because no items with that stat were found"] = "Couldn't generate an outfit because no items with that stat were found"
L["The outfit optimizer failed (%s); the details are in the debug console"] = "The outfit optimizer failed (%s); the details are in the debug console"

-- P4.13 keys (modules/Companion.lua)

-- P4.23 keys (settings/General.lua rows, settings/OutfitBar.lua, settings/Schema.lua profile rows)
L["Behavior"] = "Behavior"
L["Outfit changes"] = "Outfit changes"
L["Switch outfits automatically"] = "Switch outfits automatically"
L["Lets outfits with a trigger equip and unequip themselves. Turning this off stops every trigger; outfits you wear by hand are unaffected. Default: on."] = "Lets outfits with a trigger equip and unequip themselves. Turning this off stops every trigger; outfits you wear by hand are unaffected. Default: on."
L["Mute sounds while changing outfits"] = "Mute sounds while changing outfits"
L["Turns the game's sound effects off during an outfit change and back on after it. Default: on."] = "Turns the game's sound effects off during an outfit change and back on after it. Default: on."
L["Show equip errors"] = "Show equip errors"
L["Prints a line in chat when an item can't be equipped during an outfit change. Default: on."] = "Prints a line in chat when an item can't be equipped during an outfit change. Default: on."
L["Announce outfits worn by key binding"] = "Announce outfits worn by key binding"
L["Shows 'Outfit equipped' on screen when a key binding wears or removes an outfit. Default: on."] = "Shows 'Outfit equipped' on screen when a key binding wears or removes an outfit. Default: on."
L["Tooltips"] = "Tooltips"
L["Show which outfits use an item"] = "Show which outfits use an item"
L["Adds a line to an item's tooltip naming every outfit that uses it. Default: on."] = "Adds a line to an item's tooltip naming every outfit that uses it. Default: on."
L["Compare items with your outfits"] = "Compare items with your outfits"
L["While you hold the item comparison key, shows the items your outfits wear in that slot beside an item's tooltip: up to five, of uncommon quality or better. Default: on."] = "While you hold the item comparison key, shows the items your outfits wear in that slot beside an item's tooltip: up to five, of uncommon quality or better. Default: on."
L["Delete all outfits…"] = "Delete all outfits…"
L["Deletes every outfit on this character and re-creates the built-in ones. Asks first. Your settings are not affected."] = "Deletes every outfit on this character and re-creates the built-in ones. Asks first. Your settings are not affected."
L["Show outfit bar"] = "Show outfit bar"
L["Shows a bar of outfit buttons you can click to wear or remove an outfit. Default: off."] = "Shows a bar of outfit buttons you can click to wear or remove an outfit. Default: off."
L["Vertical layout"] = "Vertical layout"
L["Draws each category as a column instead of a row. With Grouping at Collapsed, the single group is a column. Default: off."] = "Draws each category as a column instead of a row. With Grouping at Collapsed, the single group is a column. Default: off."
L["Opacity in combat (%)"] = "Opacity in combat (%)"
L["Opacity of the outfit bar in combat. To hide it in combat instead, set General visibility on the General page > Master controls. Default: 100%. Multiplied by Master opacity on the General page > Master controls."] = "Opacity of the outfit bar in combat. To hide it in combat instead, set General visibility on the General page > Master controls. Default: 100%. Multiplied by Master opacity on the General page > Master controls."
L["Layout"] = "Layout"
L["Icons"] = "Icons"
L["Automatic"] = "Automatic"
L["Right"] = "Right"
L["Left"] = "Left"
L["Down"] = "Down"
L["Up"] = "Up"
L["Maximum icons per line (0 = no limit)"] = "Maximum icons per line (0 = no limit)"
L["The most icons a row (or a column, in the vertical layout) holds before the next one starts. 0 keeps each group on one line. Default: 0."] = "The most icons a row (or a column, in the vertical layout) holds before the next one starts. 0 keeps each group on one line. Default: 0."
L["Grouping"] = "Grouping"
L["Grouped"] = "Grouped"
L["Collapsed"] = "Collapsed"
L["Grouped: one row of icons per category (one column in the vertical layout), each under its label. Collapsed: every outfit the bar shows in a single group with no labels, and the Labels tab's rows are hidden. Default: Grouped."] = "Grouped: one row of icons per category (one column in the vertical layout), each under its label. Collapsed: every outfit the bar shows in a single group with no labels, and the Labels tab's rows are hidden. Default: Grouped."
L["Horizontal growth direction"] = "Horizontal growth direction"
L["Which way the bar grows when it gets wider. Automatic grows away from the screen edge it is nearest. Default: Automatic."] = "Which way the bar grows when it gets wider. Automatic grows away from the screen edge it is nearest. Default: Automatic."
L["Vertical growth direction"] = "Vertical growth direction"
L["Which way the bar grows when it gets taller. Automatic grows away from the screen edge it is nearest. Default: Automatic."] = "Which way the bar grows when it gets taller. Automatic grows away from the screen edge it is nearest. Default: Automatic."
L["Padding (px)"] = "Padding (px)"
L["Space between the icons and the bar's edge, in pixels. Default: 8 px."] = "Space between the icons and the bar's edge, in pixels. Default: 8 px."
L["Spacing (px)"] = "Spacing (px)"
L["Gap between two icons, and between two rows or columns, in pixels. Default: 4 px."] = "Gap between two icons, and between two rows or columns, in pixels. Default: 4 px."
L["Size and highlight"] = "Size and highlight"
L["Icon size (px)"] = "Icon size (px)"
L["The width and height of each outfit icon, in pixels. Default: 32 px."] = "The width and height of each outfit icon, in pixels. Default: 32 px."
L["Frame"] = "Frame"
L["Background"] = "Background"
L["Border"] = "Border"
L["Background color"] = "Background color"
L["Use the skin's background"] = "Use the skin's background"
L["Draw the bar as a window of the skin: its background, border and header band. While this is on the Background color rows and the border's style, thickness and color are not read; Show border still hides the edge, except under a skin whose own border style Use the skin's border follows. Default: on."] = "Draw the bar as a window of the skin: its background, border and header band. While this is on the Background color rows and the border's style, thickness and color are not read; Show border still hides the edge, except under a skin whose own border style Use the skin's border follows. Default: on."
L["Draw a border around the bar. While Use the skin's border is on under a skin with a border style of its own, the border is the skin's, so this switch is dimmed and not read; under a skin with no border style it stays yours, and turning Use the skin's border off makes it yours in every skin. Default: on."] = "Draw a border around the bar. While Use the skin's border is on under a skin with a border style of its own, the border is the skin's, so this switch is dimmed and not read; under a skin with no border style it stays yours, and turning Use the skin's border off makes it yours in every skin. Default: on."
L["Use the skin's color"] = "Use the skin's color"
L["Draw this border in the skin's color. The Border color swatch is not read while this is on, and Use class color comes first. Default: on."] = "Draw this border in the skin's color. The Border color swatch is not read while this is on, and Use class color comes first. Default: on."
L["Lock or unlock the outfit bar"] = "Lock or unlock the outfit bar"
L["The same switch as Lock frame on the General page > Master controls."] = "The same switch as Lock frame on the General page > Master controls."
L["Reset position"] = "Reset position"
L["Labels"] = "Labels"
L["Show category labels"] = "Show category labels"
L["Category labels are drawn only while Grouping is Grouped (Outfit Bar > Layout)."] = "Category labels are drawn only while Grouping is Grouped (Outfit Bar > Layout)."
L["Names each row of the bar: Complete outfits, Accessories. Default: on."] = "Names each row of the bar: Complete outfits, Accessories. Default: on."
L["Draw the labels in the skin's HUD label color. The Font color swatch is not read while this is on, and Use class color comes first. Default: on. Needs Show category labels."] = "Draw the labels in the skin's HUD label color. The Font color swatch is not read while this is on, and Use class color comes first. Default: on. Needs Show category labels."
L["Use the skin's shadow"] = "Use the skin's shadow"
L["Draw the labels with the skin's shadow. Font shadow is not read while this is on. Default: on. Needs Show category labels."] = "Draw the labels with the skin's shadow. Font shadow is not read while this is on. Default: on. Needs Show category labels."
L["Corner mark"] = "Corner mark"
L["Mark and border"] = "Mark and border"
L["Worn outfit highlight"] = "Worn outfit highlight"
L["How the bar marks an outfit you are wearing: a check mark in its corner, a border in the skin's highlight color, both, or nothing. Default: Mark and border."] = "How the bar marks an outfit you are wearing: a check mark in its corner, a border in the skin's highlight color, both, or nothing. Default: Mark and border."
L["Outfit bar: /or bar show, hide or toggle"] = "Outfit bar: /or bar show, hide or toggle"
L["%s bar takes show, hide or toggle"] = "%s bar takes show, hide or toggle"
L["%s test takes full or empty, or no word"] = "%s test takes full or empty, or no word"
L["Outfit bar hidden for this test session"] = "Outfit bar hidden for this test session"
L["Outfit bar shown for this test session"] = "Outfit bar shown for this test session"
L["Toggle outfit bar"] = "Toggle outfit bar"
L["Shows or hides the outfit bar, as /or bar toggle does."] = "Shows or hides the outfit bar, as /or bar toggle does."
L["Outfit bar position"] = "Outfit bar position"
L["The outfit bar's screen corner and offset, as POINT X Y (for example TOPLEFT 200 -200)."] = "The outfit bar's screen corner and offset, as POINT X Y (for example TOPLEFT 200 -200)."
L["Outfit bar minimized"] = "Outfit bar minimized"
L["The outfit bar shows only its Outfits band. The minimize mark on the band switches it."] = "The outfit bar shows only its Outfits band. The minimize mark on the band switches it."
L["Minimize window"] = "Minimize window"
L["Expand window"] = "Expand window"
L["Outfit Bar"] = "Outfit Bar"
L["Restore every Outfit Bar setting on this profile to its default: whether it shows, its place, layout, icons, labels and frame."] = "Restore every Outfit Bar setting on this profile to its default: whether it shows, its place, layout, icons, labels and frame."

-- The Outfit Window page (settings/OutfitWindow.lua, smoke round 3 E11)
L["Outfit Window"] = "Outfit Window"
L["Restore every Outfit Window setting on this profile to its default: the sheet button, slot check boxes, the window's size and opacity, item flyouts, what the list shows and the default outfit icon."] = "Restore every Outfit Window setting on this profile to its default: the sheet button, slot check boxes, the window's size and opacity, item flyouts, what the list shows and the default outfit icon."
L["Character sheet"] = "Character sheet"
L["Outfit window"] = "Outfit window"
L["List"] = "List"
L["Item sections"] = "Item sections"
L["Outfit rows"] = "Outfit rows"
L["Show the button on the character sheet"] = "Show the button on the character sheet"
L["Shows the button beside the Equipment Manager tab that opens and closes the outfit window. With it off, open the window from the minimap button, a key binding or /or show. Default: on."] = "Shows the button beside the Equipment Manager tab that opens and closes the outfit window. With it off, open the window from the minimap button, a key binding or /or show. Default: on."
L["Show slot check boxes"] = "Show slot check boxes"
L["While an outfit is selected in the window, puts a check box on each character-sheet slot to choose which slots the outfit sets. With it off, use the window's Slots: All and None buttons. Default: on."] = "While an outfit is selected in the window, puts a check box on each character-sheet slot to choose which slots the outfit sets. With it off, use the window's Slots: All and None buttons. Default: on."
L["Window spacing (px)"] = "Window spacing (px)"
L["Gap between the character sheet and the outfit window, in pixels. Default: 0 px."] = "Gap between the character sheet and the outfit window, in pixels. Default: 0 px."
L["Outfit window scale"] = "Outfit window scale"
L["Scales the outfit window beside the character sheet. Its dialogs keep their size. Default: 1.25."] = "Scales the outfit window beside the character sheet. Its dialogs keep their size. Default: 1.25."
L["Outfit window opacity"] = "Outfit window opacity"
L["Opacity of the outfit window. Default: 100%."] = "Opacity of the outfit window. Default: 100%."
L["Item flyouts"] = "Item flyouts"
L["Sort the flyout, leave out worn items"] = "Sort the flyout, leave out worn items"
L["When you open a character-sheet slot's flyout with its arrow, lists the items that fit it best first and leaves out the ones you already wear. On WoW Forever it also lets a click on the ammo slot open the ammo picker. The slot arrows are the next setting, and they work with this one off. Default: on."] = "When you open a character-sheet slot's flyout with its arrow, lists the items that fit it best first and leaves out the ones you already wear. On WoW Forever it also lets a click on the ammo slot open the ammo picker. The slot arrows are the next setting, and they work with this one off. Default: on."
L["Show flyout arrows and open outward"] = "Show flyout arrows and open outward"
L["Shows the flyout arrow on every character-sheet slot and opens every flyout away from the character: the left column to the left, the right column to the right, the bottom row down. It works with or without the outfit window. With it off, the arrows and flyouts stay as the game draws them. Default: on."] = "Shows the flyout arrow on every character-sheet slot and opens every flyout away from the character: the left column to the left, the right column to the right, the bottom row down. It works with or without the outfit window. With it off, the arrows and flyouts stay as the game draws them. Default: on."
L["Show Odds 'n ends"] = "Show Odds 'n ends"
L["Lists the soulbound items none of your outfits uses, under the outfits. Default: on."] = "Lists the soulbound items none of your outfits uses, under the outfits. Default: on."
L["Show Warbound until equipped"] = "Show Warbound until equipped"
L["Lists the warbound items that become soulbound once equipped, under the outfits. Default: on."] = "Lists the warbound items that become soulbound once equipped, under the outfits. Default: on."
L["Show Unopened"] = "Show Unopened"
L["Lists the items still in their original Binds on Equip state, under the outfits. Default: on."] = "Lists the items still in their original Binds on Equip state, under the outfits. Default: on."
L["Show the Equipment Manager mark"] = "Show the Equipment Manager mark"
L["Shows the Equipment Manager's icon on each outfit row: full when the outfit is stored there, dimmed when it is not. Default: on."] = "Shows the Equipment Manager's icon on each outfit row: full when the outfit is stored there, dimmed when it is not. Default: on."
L["Show the automation mark"] = "Show the automation mark"
L["Shows a lightning mark on each outfit that has a trigger, dimmed while the trigger or automatic outfit changes are off. Default: on."] = "Shows a lightning mark on each outfit that has a trigger, dimmed while the trigger or automatic outfit changes are off. Default: on."
L["Default outfit icon"] = "Default outfit icon"
L["The icon an outfit with no icon of its own shows: on its row in the window, on the outfit bar and on the Outfits data broker. The character sheet's button shows it too. Default: a chest armor icon."] = "The icon an outfit with no icon of its own shows: on its row in the window, on the outfit bar and on the Outfits data broker. The character sheet's button shows it too. Default: a chest armor icon."

-- P4.24 keys (modules/Commands.lua, settings/Slash.lua verbs, core/LauncherSetup.lua bindings)
L["Show the outfit window on the character sheet"] = "Show the outfit window on the character sheet"
L["Hide the outfit window"] = "Hide the outfit window"
L["Wear an outfit (default: the current Complete outfit)"] = "Wear an outfit (default: the current Complete outfit)"
L["Take an outfit off"] = "Take an outfit off"
L["Wear an outfit, or take it off if it is worn"] = "Wear an outfit, or take it off if it is worn"
L["Update an outfit to the items you have equipped"] = "Update an outfit to the items you have equipped"
L["Put an outfit's items in the bank (bank must be open)"] = "Put an outfit's items in the bank (bank must be open)"
L["Put in the bank only the items no other outfit uses"] = "Put in the bank only the items no other outfit uses"
L["Put every other outfit's items in the bank"] = "Put every other outfit's items in the bank"
L["Take an outfit's items out of the bank"] = "Take an outfit's items out of the bank"
L["Take every other outfit's items out of the bank"] = "Take every other outfit's items out of the bank"
L["List the outfit items you no longer have (bank must be open)"] = "List the outfit items you no longer have (bank must be open)"
L["Move one equipped item to your bags"] = "Move one equipped item to your bags"
L["Re-apply the title of the outfit you are wearing"] = "Re-apply the title of the outfit you are wearing"
L["Automatic outfit changes: /or auto on, off, or no word to see the state"] = "Automatic outfit changes: /or auto on, off, or no word to see the state"
L["Show what Outfitter knows about where you are"] = "Show what Outfitter knows about where you are"
L["Print an item link's fields"] = "Print an item link's fields"
L["Sample outfits on the outfit bar and window: /or test, or /or test full or empty for a full or an empty list"] = "Sample outfits on the outfit bar and window: /or test, or /or test full or empty for a full or an empty list"
L["Lock the outfit bar in place"] = "Lock the outfit bar in place"
L["Unlock the outfit bar to move it"] = "Unlock the outfit bar to move it"
L["Delete every outfit on this character (asks first)"] = "Delete every outfit on this character (asks first)"
L["%s auto takes on or off"] = "%s auto takes on or off"
L["Couldn't find an outfit named %s."] = "Couldn't find an outfit named %s."
L["No outfit is bound to key %d."] = "No outfit is bound to key %d."
L["%s equipped"] = "%s equipped"
L["%s unequipped"] = "%s unequipped"
L["Wear outfit %d"] = "Wear outfit %d"
L["Wears the outfit you gave key %d in its menu. A Complete outfit is put on again; any other is taken off if it is worn."] = "Wears the outfit you gave key %d in its menu. A Complete outfit is put on again; any other is taken off if it is worn."
L["Turn on automatic outfit changes"] = "Turn on automatic outfit changes"
L["Lets outfits with a trigger equip themselves again, as /or auto on does."] = "Lets outfits with a trigger equip themselves again, as /or auto on does."
L["Turn off automatic outfit changes"] = "Turn off automatic outfit changes"
L["Stops every trigger, as /or auto off does. Outfits you wear by hand are unaffected."] = "Stops every trigger, as /or auto off does. Outfits you wear by hand are unaffected."
L["Update outfit to equipped items"] = "Update outfit to equipped items"
L["Saves what you are wearing into the current Complete outfit, as /or update does."] = "Saves what you are wearing into the current Complete outfit, as /or update does."

-- P4.26 keys (modules/Diagnostics.lua)

-- P4.27 keys (core/OutfitterReborn.lua: the legacy-addon warning, design §4.7)
L["The old Outfitter addon is also loaded. Disable it: both change your gear."] = "The old Outfitter addon is also loaded. Disable it: both change your gear."

-- P4.29 keys (settings/General.lua: the landing credits)

-- Sheet and window feedback plan Task 3.8 keys (modules/Broker.lua: the Outfits data source)
L["Outfits"] = "Outfits"
L["Open outfit window"] = "Open outfit window"
L["Automatic changes"] = "Automatic changes"
L["Left-click: outfit window"] = "Left-click: outfit window"
L["Right-click: settings"] = "Right-click: settings"
L["Open the character sheet to see the outfit window."] = "Open the character sheet to see the outfit window."
