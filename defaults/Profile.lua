local _, NS = ...
-- defaults/Profile.lua — the AceDB defaults tree: the only place a default is hardcoded
-- (savedvariables-§2). Every schema row's `default` reads from here.

NS.defaults = {
    profile = {
        -- Master controls (options-ui-§15): they govern the outfit bar; the docked window has its own scale
        -- and opacity (`window`, below).
        enabled = true, visibility = "always", scale = 1.0, alpha = 1.0, locked = false,
        -- The General > Window tab (LibKa0s#98): every window and the outfit bar fade in and out, 0.2 s each.
        general    = {
            fade = true, fadeIn = 0.2, fadeOut = 0.2,
            toolScale = 1,   -- the scale of the library's own windows (Tool window scale)
        },
        -- Automatic outfit changes: the triggers bind while this is on.
        auto       = { enabled = true },
        equip      = { muteSounds = true, showErrors = true, announceKeys = true },
        tooltip    = { usedBy = true, compare = true },
        quickSlots = { enabled = true },
        -- The outfit bar (smoke round 2 design G6): 32 px icons 4 px apart, padding 8 from the edge
        -- (smoke round 3 E8); one line per category unless perLine wraps it; grow
        -- direction "auto" follows the saved corner. `folded`: the header's minimize mark folds the bar
        -- to its band (MIN-OR); stored like the lock, so a profile without it comes up expanded.
        bar        = { shown = false, folded = false, vertical = false, combatAlpha = 1.0,
                       layout = { mode = "grouped", perLine = 0, padding = 8, spacing = 4, growH = "auto", growV = "auto" },
                       icons  = { size = 32, borderShow = true, borderStyle = "Solid", borderSize = 1,
                                  borderColor = { r = 0, g = 0, b = 0, a = 1 }, useClassColorBorder = false,
                                  borderStyleFromSkin = true, borderColorFromSkin = true },
                       -- The worn outfit's highlight: mark | border | both | none.
                       worn   = { style = "both" },
                       -- Each category's label: the HUD font block, each part following the skin.
                       labels = { show = true, font = "Ka0s Prototype", fontSize = 11,
                                  fontColor = { r = 1, g = 0.82, b = 0, a = 1 }, useClassColorFont = false,
                                  fontFlags = "@skin", fontShadow = false, fontFromSkin = true,
                                  fontColorFromSkin = true, fontShadowFromSkin = true },
                       -- The window's colors: each follows the skin until its companion is off.
                       bgColor = { r = 0.06, g = 0.06, b = 0.08, a = 0.9 }, useClassColorBg = false,
                       bgFromSkin = true,
                       frame  = { borderShow = true, borderStyle = "Solid", borderSize = 1,
                                  borderColor = { r = 0, g = 0, b = 0, a = 1 }, useClassColorBorder = false,
                                  borderStyleFromSkin = true, borderColorFromSkin = true } },
        -- The docked outfit window and the sheet surfaces it brings (smoke round 3 E11): the sheet's
        -- button, the slot check boxes, the outward drawer, the dock's gap, the item sections and the
        -- row marks. Every switch on, gap 0: the window as it has always looked. `scale` and `opacity`
        -- are the window's own (settings review 2026-12-30, D-1): 1.25 is the scale it was fixed at.
        window     = { sheetButton = true, slotBoxes = true, drawer = true, dockGap = 0, scale = 1.25, opacity = 1.0,
                       sections = { unused = true, warbound = true, boe = true },
                       marks = { em = true, trigger = true } },
        -- The icon an outfit with none of its own draws, the broker's idle icon and the sheet
        -- button's (IC-OR): a FileDataID, Blizzard's chest-armor art until the player picks another.
        -- `outfits`, never `outfit`: an `outfit.<field>` path is an outfit's own row (design §3.5).
        outfits    = { defaultIcon = NS.Constants.DEFAULT_OUTFIT_ICON },
        -- Named non-setting state (architecture-§5): the bar's dragged place, each dialog's.
        windows    = { bar = { point = "TOPLEFT", x = 200, y = -200 }, dialogs = {} },
        skin       = { source = "ka0s", skin = NS.DEFAULT_SKIN or "ka0s", ignorePanel = true, ignoreFonts = false,
                       font = "", texture = "", outline = "hud", pickerSeen = false },
    },
    char = {
        seeded      = false,                              -- LoadPass has created the built-in outfits
        nextID      = 1,                                  -- outfit id counter, never reused; ids are "o<N>"
        outfits     = {},                                 -- [id] = OutfitRecord
        order       = { Complete = {}, Accessory = {} },  -- display order, arrays of ids
        bindings    = {},                                 -- [1..10] = outfit id; unique by construction
        stack       = {},                                 -- array of StackEntry, bottom -> top
        recent      = {},                                 -- Complete-outfit ids, most recent LAST
        emPreserved = nil,                                -- [lowerName] = OutfitRecord while the EM reports zero sets
        emIcons     = {},                                 -- [setID] = { icon = glyph path, color = "rrggbb"|nil }
    },
    -- `schemaVersion = 0` is never the current version, because AceDB strips a value equal to its default.
    global = { schemaVersion = 0, minimap = { hide = false }, skinNotice = {} },
}
