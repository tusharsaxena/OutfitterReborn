local _, NS = ...
-- settings/OutfitWindow.lua — the Outfit Window settings page, `window` (smoke round 3 E11), registered
-- between Outfit Bar and Profiles. Everything configurable about the docked outfit window and the
-- character-sheet surfaces it brings. Tabs: Character sheet, in two subsections (settings rework
-- 2026-12-09): Outfit window (the sheet's button, the slot check boxes, the gap between the sheet and
-- the window, the window's own scale and opacity) and Item flyouts (the flyout's sort and worn-item filter, the flyout arrows' drawer); and List (which
-- item sections the window lists, which marks an outfit row draws, and the default outfit icon).
--
-- NO SECOND SWITCHES (options-ui-§15). Each row is a state no other row holds. The Master controls
-- govern the outfit bar only (O14). The window's scale and opacity here are its own (settings review
-- 2026-12-30, D-1): Master scale and Master opacity never multiply them, so neither tooltip carries
-- that ending; it takes no lock, since it follows the character sheet. The two Item flyouts rows are two states of the character sheet's
-- flyout: `quickSlots.enabled` is its lists (and the Forever ammo slot's click), `window.drawer` its arrows and where it opens.
-- Both follow the paper doll whether or not the outfit window is open (Forever smoke S7,
-- modules/QuickSlots.lua), so neither takes a disabledIf. The list row's literal lives here, not
-- restamped in settings/General.lua, because a page's rows sort by declaration order: one declared in
-- an earlier file would sort ahead of every row here and split the Item flyouts run in two. The page
-- draws no color, so no FromSkin companion is owed (skinning-§6), and no font, border or bar block, so
-- nothing is composed (options-ui-§16).
--
-- One row carries an onChange: `quickSlots.enabled` calls NS.QuickSlots.SetEnabled (its hook bodies
-- read the row themselves, so a profile switch needs no call). The others carry none. The modules read
-- these paths when they draw, and each surface follows a write (SETTINGS_CHANGED for a `window.*` path)
-- and a profile switch (PROFILE_CHANGED) itself, so the panel, `/or set` and a reset all reach it the
-- same way: modules/Dock.lua (the sheet button, the drawer, the scale and opacity; the gap at the follow's next tick),
-- modules/SlotEnables.lua (the boxes) and modules/Window.lua (the list's sections and marks, redrawn on
-- the follow tick).
--
-- THE DEFAULT OUTFIT ICON (IC-OR) is `outfits.defaultIcon` (plural: an `outfit.<field>` path is an
-- outfit's own row on NS.OutfitSchema, design §3.5), a profile FileDataID read by
-- NS.DefaultOutfitIcon (modules/Outfits.lua) wherever C.DEFAULT_OUTFIT_ICON was read: the icon ladder's
-- last rung (the window's rows, the bar's buttons, a worn outfit's broker icon), the broker's idle icon
-- and the sheet button. The flow engine would draw a number row as a slider, so the row is
-- `skipRender` and the List tab closes with LibKa0s-Options-1.0's O.IconChooser (Options minor 39)
-- under the Outfit rows heading, on the outfit menu's own browser lease (NS.IconBrowser.DefaultOpener,
-- modules/IconBrowserSetup.lua): one browser, never a second. FileDataID-only: the sheet button and the
-- broker crop and draw it untinted as item art, so a glyph or a texture path is never written. Without
-- the library the Options stub's IconChooser draws nothing and `/or set outfits.defaultIcon` still
-- writes it.

local L = NS.L
local D = NS.defaults.profile.window
local DEFAULT_ICON_PATH = "outfits.defaultIcon"
local PAGE = "window"
local SHEET = L["Character sheet"]
local LIST = L["List"]

-- ── Character sheet ─────────────────────────────────────────────────────────────────────────────
-- Outfit window: the rows that matter only to a player who uses the docked window. Item flyouts: the
-- character sheet's item flyout, which works without the window. Each subsection's rows stay
-- contiguous, so each heading is drawn once.
local DOCKED = L["Outfit window"]
local FLYOUTS = L["Item flyouts"]

NS.RegisterSchemaRows({
    { path = "window.sheetButton", page = PAGE, group = SHEET, subgroup = DOCKED, type = "bool",
      label = L["Show the button on the character sheet"], default = D.sheetButton,
      tooltip = L["Shows the button beside the Equipment Manager tab that opens and closes the outfit window. With it off, open the window from the minimap button, a key binding or /or show. Default: on."] },
    { path = "window.slotBoxes", page = PAGE, group = SHEET, subgroup = DOCKED, type = "bool",
      label = L["Show slot check boxes"], default = D.slotBoxes,
      tooltip = L["While an outfit is selected in the window, puts a check box on each character-sheet slot to choose which slots the outfit sets. With it off, use the window's Slots: All and None buttons. Default: on."] },
    { path = "window.dockGap", page = PAGE, group = SHEET, subgroup = DOCKED, type = "number",
      min = 0, max = 40, step = 1,
      startsLine = true, label = L["Window spacing (px)"], default = D.dockGap,
      tooltip = L["Gap between the character sheet and the outfit window, in pixels. Default: 0 px."] },
    { path = "window.scale", page = PAGE, group = SHEET, subgroup = DOCKED, type = "number",
      min = 0.5, max = 2, step = 0.05, label = L["Outfit window scale"], default = D.scale,
      tooltip = L["Scales the outfit window beside the character sheet. Its dialogs keep their size. Default: 1.25."] },
    -- Never 0: an invisible window would still catch clicks.
    { path = "window.opacity", page = PAGE, group = SHEET, subgroup = DOCKED, type = "number", isPercent = true,
      min = 0.2, max = 1, step = 0.05, label = L["Outfit window opacity"], default = D.opacity,
      tooltip = L["Opacity of the outfit window. Default: 100%."] },
    { path = "quickSlots.enabled", page = PAGE, group = SHEET, subgroup = FLYOUTS, type = "bool",
      label = L["Sort the flyout, leave out worn items"],
      default = NS.defaults.profile.quickSlots.enabled,
      tooltip = L["When you open a character-sheet slot's flyout with its arrow, lists the items that fit it best first and leaves out the ones you already wear. On WoW Forever it also lets a click on the ammo slot open the ammo picker. The slot arrows are the next setting, and they work with this one off. Default: on."],
      -- The hook bodies read the row themselves, so a profile switch needs no call.
      onChange = function(v) NS.QuickSlots.SetEnabled(v) end },
    { path = "window.drawer", page = PAGE, group = SHEET, subgroup = FLYOUTS, type = "bool",
      label = L["Show flyout arrows and open outward"], default = D.drawer,
      tooltip = L["Shows the flyout arrow on every character-sheet slot and opens every flyout away from the character: the left column to the left, the right column to the right, the bottom row down. It works with or without the outfit window. With it off, the arrows and flyouts stay as the game draws them. Default: on."] },
})

-- ── List ───────────────────────────────────────────────────────────────────────────────────────
-- The item sections (modules/Inventory_Lists.lua's keys) and the outfit row's two marks
-- (modules/Window_Rows.lua). The outfit categories are always listed.
local SECTIONS = L["Item sections"]
local ROWS = L["Outfit rows"]

NS.RegisterSchemaRows({
    { path = "window.sections.unused", page = PAGE, group = LIST, subgroup = SECTIONS, type = "bool",
      label = L["Show Odds 'n ends"], default = D.sections.unused,
      tooltip = L["Lists the soulbound items none of your outfits uses, under the outfits. Default: on."] },
    { path = "window.sections.warbound", page = PAGE, group = LIST, subgroup = SECTIONS, type = "bool",
      label = L["Show Warbound until equipped"], default = D.sections.warbound,
      tooltip = L["Lists the warbound items that become soulbound once equipped, under the outfits. Default: on."] },
    { path = "window.sections.boe", page = PAGE, group = LIST, subgroup = SECTIONS, type = "bool",
      label = L["Show Unopened"], default = D.sections.boe,
      tooltip = L["Lists the items still in their original Binds on Equip state, under the outfits. Default: on."] },
    { path = "window.marks.em", page = PAGE, group = LIST, subgroup = ROWS, type = "bool",
      label = L["Show the Equipment Manager mark"], default = D.marks.em,
      tooltip = L["Shows the Equipment Manager's icon on each outfit row: full when the outfit is stored there, dimmed when it is not. Default: on."] },
    { path = "window.marks.trigger", page = PAGE, group = LIST, subgroup = ROWS, type = "bool",
      label = L["Show the automation mark"], default = D.marks.trigger,
      tooltip = L["Shows a lightning mark on each outfit that has a trigger, dimmed while the trigger or automatic outfit changes are off. Default: on."] },
})

-- ── The default outfit icon ── (IC-OR) closes the List tab, under the Outfit rows heading.
NS.RegisterSchemaRows({
    { path = DEFAULT_ICON_PATH, page = PAGE, group = LIST, subgroup = ROWS, type = "number", skipRender = true,
      label = L["Default outfit icon"], default = NS.defaults.profile.outfits.defaultIcon, validate = NS.Glyph.ValidFileId,
      tooltip = L["The icon an outfit with no icon of its own shows: on its row in the window, on the outfit bar and on the Outfits data broker. The character sheet's button shows it too. Default: a chest armor icon."] },
})

--- The List tab's closing act: the library's icon chooser row over `outfits.defaultIcon`.
local function afterList(ctx)
    local H = NS.Helpers
    if type(H.IconChooser) ~= "function" then return end
    local row = NS.FindSchemaRow(DEFAULT_ICON_PATH)
    H.IconChooser(ctx, {
        label      = L["Default outfit icon"],
        tooltip    = row.tooltip,
        get        = function() return NS.GetSetting(DEFAULT_ICON_PATH) end,
        -- The clear (icon nil) is the row's default, through the same seam as every reset.
        choose     = function(icon)
            if icon == nil then return NS.ApplyDefault(row) end
            return NS.SetByPath(DEFAULT_ICON_PATH, icon)
        end,
        default    = function() return row.default end,
        fileIdOnly = true,
        lease      = NS.IconBrowser.DefaultOpener(),
    })
end

-- ── The page ────────────────────────────────────────────────────────────────────────────────────
NS.WINDOW_PAGE = {
    key             = PAGE,
    title           = L["Outfit Window"],
    panelName       = "OutfitterRebornWindowPanel",
    defaultsTooltip = L["Restore every Outfit Window setting on this profile to its default: the sheet button, slot check boxes, the window's size and opacity, item flyouts, what the list shows and the default outfit icon."],
    afterGroup      = { [LIST] = afterList },
}

NS.RegisterTabbedPage(NS.WINDOW_PAGE)
