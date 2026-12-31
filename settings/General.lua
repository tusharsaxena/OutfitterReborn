local addonName, NS = ...
-- settings/General.lua — the General page (its first tab is `Master controls`, options-ui-§15, its last
-- `Keybindings`, options-ui-§20) and the landing page's spec, NS.LANDING (options-ui-§5).
--
-- The tabs, in order (design §4.2, settings rework 2026-12-09; Window, LibKa0s#98): Master controls,
-- Behavior, Window, Skin, Keybindings. A schema tab's place is its group's first appearance in
-- NS.Schema, so the Behavior rows register after the Master rows, then the Window rows, then the skin
-- rows. The Skin rows land here with the write seam they
-- need (core/SkinSetup.lua writes every half of a choice through NS.SetByPath). Every reaction calls
-- its module directly, resolved at CALL time (design §12: by P4.27 every module has landed).

local L = NS.L
local H = NS.Helpers
local D = NS.defaults.profile
local PAGE = "general"

-- ── The landing page ────────────────────────────────────────────────────────────────────────────
-- Logo, tagline, the command list and the credits line; the library draws them pool-safely
-- (options-ui-§19). The credits line replaces the old About panel; the full table is the README's.
NS.CREDITS_LINE = L["Originally created by John Stephen (mundocani). Maintained by aDd1kTeD2Ka0s, with thanks to Nulian and every earlier maintainer, tester and translator."]
NS.LANDING = {
    logo     = NS.Constants.LOGO,
    notes    = function() return NS.Meta("Notes") or "" end,
    sections = {
        { heading = L["Slash Commands"], rows = function() return NS.Slash:LandingRows() end },   -- from NS.COMMANDS
        { heading = L["Credits"], rows = function() return { NS.CREDITS_LINE } end },
    },
}

-- ── Master controls ─────────────────────────────────────────────────────────────────────────────
-- Composed from ONE declaration, the canonical rows in canonical order (options-ui-§15), nothing
-- omitted: the outfit bar is a real movable frame. Scale, opacity and the lock govern the bar only;
-- the docked window has a scale and an opacity of its own (settings/OutfitWindow.lua).
local DEBUG_CONSOLE_PATH = "state.debugConsole"
local TEST_MODE_PATH = "state.testMode"

local masterRows, masterTail = H.MasterControls({
    page                 = PAGE,
    addonName            = NS.BRAND,          -- the Enable row reads "Enable Ka0s Outfitter Reborn"
    debugConsolePath     = DEBUG_CONSOLE_PATH,
    minimapPath          = NS.MINIMAP_PATH,
    testModePath         = TEST_MODE_PATH,
    defaults             = {
        enabled    = D.enabled,
        visibility = D.visibility,
        scale      = D.scale,
        alpha      = D.alpha,
        locked     = D.locked,
    },
    notes                = {
        scale  = L["Applies to the outfit bar. The outfit window has its own scale on Outfit Window > Character sheet."],
        locked = L["Locks the outfit bar."],
    },
    resetPositionTooltip = L["Moves the outfit bar back to its starting place."],
    -- The bar's place is the `bar.position` row (settings/OutfitBar.lua); the reset applies that row's
    -- default through the one write seam.
    onResetPosition      = function() NS.ApplyDefault(NS.FindSchemaRow("bar.position")) end,
    onResetAll           = function() NS.ShowResetAll("settings") end,
})

-- Rows whose storage is not a profile path: the console (session), test mode (session) and the
-- minimap button, which NS.Launcher (core/LauncherSetup.lua) owns: the row says SHOWN while the
-- stored key, LibDBIcon's own `hide`, says hidden (launcher-§3). Both launcher arms, live and
-- library-absent, read and write that one key.
local ownStorage = {
    [NS.MINIMAP_PATH] = {
        get = function() return NS.Launcher:IsShown() end,
        set = function(shown) NS.Launcher:SetShown(shown and true or false) end,
    },
    [TEST_MODE_PATH] = {
        get = function() return NS.Preview.IsActive() == true end,
        set = function(on)
            if on then NS.Preview.Start() else NS.Preview.Stop() end
        end,
    },
}
do
    local console = NS.DebugLog:ConsoleCheckbox()
    ownStorage[DEBUG_CONSOLE_PATH] = { get = console.get, set = console.set }
end

-- Each composed row's reaction, attached here because the composer cannot know them.
local reactions = {
    enabled    = function(v) NS.ApplyEnabled(v) end,
    visibility = function() NS.OnVisibilityChanged() end,
    scale      = function() NS.Bar.ApplyScale() end,
    alpha      = function() NS.Bar.ApplyAlpha() end,
    locked     = function(v) NS.Bar.SetLocked(v) end,
}

for _, row in ipairs(masterRows) do
    row.onChange = reactions[row.path] or row.onChange
    local own = ownStorage[row.path]
    if own then row.get, row.set = own.get, own.set end
    -- The reset's session sweep turns the debug console off (design §3.6): the composer emits that row
    -- with no default, so S.ApplyDefault would skip it, and the host stamps one here. Test mode needs
    -- no stamp: its composed row declares default = false (OptionsComposeMaster minor 2, LibKa0s
    -- v1.130.0), which is how options-ui-§15's Reset all settings ends it.
    if row.path == DEBUG_CONSOLE_PATH and row.default == nil then
        row.default = false
    end
end
NS.RegisterSchemaRows(masterRows)

-- ── Behavior ── (design §4.2) the item tooltips, then how outfits change. Tooltips comes first so
-- the subsection closest to the tab's closing act, Outfit changes, is the last one above it
-- (options-ui-§7; settings rework 2026-12-09, P6). The character sheet's item flyout rows are on
-- Outfit Window > Character sheet (settings/OutfitWindow.lua).
local BEHAVIOR = L["Behavior"]
local TOOLTIPS = L["Tooltips"]
local CHANGES = L["Outfit changes"]

NS.RegisterSchemaRows({
    -- The tooltip hook bodies read both rows themselves with `~= false` (design §7.10).
    { path = "tooltip.usedBy", page = PAGE, group = BEHAVIOR, subgroup = TOOLTIPS, type = "bool",
      label = L["Show which outfits use an item"], default = D.tooltip.usedBy,
      tooltip = L["Adds a line to an item's tooltip naming every outfit that uses it. Default: on."],
      onChange = function() NS.Tooltips.Refresh() end },
    { path = "tooltip.compare", page = PAGE, group = BEHAVIOR, subgroup = TOOLTIPS, type = "bool",
      label = L["Compare items with your outfits"], default = D.tooltip.compare,
      tooltip = L["While you hold the item comparison key, shows the items your outfits wear in that slot beside an item's tooltip: up to five, of uncommon quality or better. Default: on."],
      onChange = function() NS.Compare.Refresh() end },
    -- No onChange: the trigger binder's SETTINGS_CHANGED handler is this row's one route, so the panel,
    -- `/or auto`, the key bindings and a profile change all reach SetActive the same way (design §6.9).
    { path = "auto.enabled", page = PAGE, group = BEHAVIOR, subgroup = CHANGES, type = "bool",
      label = L["Switch outfits automatically"], default = D.auto.enabled,
      tooltip = L["Lets outfits with a trigger equip and unequip themselves. Turning this off stops every trigger; outfits you wear by hand are unaffected. Default: on."] },
    { path = "equip.muteSounds", page = PAGE, group = BEHAVIOR, subgroup = CHANGES, type = "bool",
      label = L["Mute sounds while changing outfits"], default = D.equip.muteSounds,
      tooltip = L["Turns the game's sound effects off during an outfit change and back on after it. Default: on."] },
    { path = "equip.showErrors", page = PAGE, group = BEHAVIOR, subgroup = CHANGES, type = "bool",
      label = L["Show equip errors"], default = D.equip.showErrors,
      tooltip = L["Prints a line in chat when an item can't be equipped during an outfit change. Default: on."] },
    { path = "equip.announceKeys", page = PAGE, group = BEHAVIOR, subgroup = CHANGES, type = "bool",
      label = L["Announce outfits worn by key binding"], default = D.equip.announceKeys,
      tooltip = L["Shows 'Outfit equipped' on screen when a key binding wears or removes an outfit. Default: on."] },
})

--- Behavior's closing act (design §3.6): an act on the tab's whole subject, every outfit on the
--- character, so it is drawn after every subsection through `afterGroup` (NS.GENERAL_AFTER_GROUP),
--- under no heading, and its label names its whole object (options-ui-§7, an act on a tab with
--- subsections). It is not a row of Outfit changes. The popup asks first and refuses in combat or
--- while stood down.
local function afterBehavior(ctx)
    H.InlineButtonPair(ctx, {
        text    = L["Delete all outfits…"],
        tooltip = L["Deletes every outfit on this character and re-creates the built-in ones. Asks first. Your settings are not affected."],
        onClick = function() NS.Popups.ShowDeleteAll("settings") end,
    })
end

-- ── Window ── (LibKa0s#98; options-ui, *The Window tab*) the fade every window and the outfit bar
-- show and hide with: the library's three rows (Fade windows and displays, Fade-in duration (s),
-- Fade-out duration (s)) and its Tool window scale (LibKa0s#167), profile-scoped under `general`. Registered after Behavior and before the
-- skin rows, so the tab takes its place after Master controls and Behavior, before Skin and
-- Keybindings. No reaction: core/WidgetsSetup.lua registered the profile's table with the library,
-- which reads it at every show and hide; while the fade is off the composer disables both sliders. Tool window scale's
-- own onChange, the library's, resizes the library's open windows. Its tooltip names what TOOL_SCALE
-- lists (LibKa0s#179): the library windows this addon opens and no others, so an export window or a
-- simulator added here one day joins the list. masterScale because Master controls hold a Master scale row.
local WD = D.general
local TOOL_SCALE = {
    windows = { "debugConsole", "copy", "performance", "icon", "skinPicker" },
    masterScale = true,
}
local windowRows = H.FadeRows({ base = "general", page = PAGE, toolScale = TOOL_SCALE })
for _, row in ipairs(windowRows) do
    local key = row.path and row.path:match("^general%.(.+)$")
    if key and WD[key] ~= nil then row.default = WD[key] end
end
NS.RegisterSchemaRows(windowRows)

-- ── Skin ── (skinning-§2/§3, core/SkinSetup.lua) the skin this addon wears, per profile. The tab is
-- the library's O.AppearanceTab, which draws every row below itself (its choice grids, the Scope's
-- check boxes, the Font and texture dropdowns), so each row carries `skipRender`; they stay schema
-- rows so the defaults resolve, every reset reaches them, and `/or get|set skin.skin` validates
-- against `values`. Their group is the tab's key, so the tab takes the group's place in the strip:
-- after Master controls and Behavior, before Keybindings.
--
-- Each onChange applies ONLY its own half (core/SkinSetup.lua says why): the tab and another addon's
-- "Copy to every Ka0s addon" call Skin:SetChoice before they write, so the write is a no-op, and a
-- bare `/or set` still repaints.
local SKIN_TAB = H.AppearanceTab({ owner = addonName, get = NS.SkinChoice, set = NS.WriteSkinChoice })
local SKIN = SKIN_TAB.key
local SD = D.skin

--- A validator for a row whose value is one of `options`' values.
local function oneOf(options)
    return function(v)
        for _, o in ipairs(options) do if o.value == v then return true end end
        return false
    end
end

NS.RegisterSchemaRows({
    { path = "skin.source", page = PAGE, group = SKIN, type = "string", skipRender = true,
      label = L["Skin source"], default = SD.source, values = NS.SKIN_SOURCE_OPTIONS,
      validate = oneOf(NS.SKIN_SOURCE_OPTIONS),
      tooltip = L["Where this addon's look comes from: the Ka0s skin chosen below, or EllesmereUI."],
      onChange = function(v) NS.ApplySkinChoice(v, nil) end },
    { path = "skin.skin", page = PAGE, group = SKIN, type = "string", skipRender = true,
      label = L["Skin"], default = SD.skin, values = NS.SKIN_OPTIONS, validate = oneOf(NS.SKIN_OPTIONS),
      tooltip = L["The Ka0s skin this addon wears. Changes every window and panel right away."],
      onChange = function(v) NS.ApplySkinChoice(nil, v) end },
    -- The Scope's two exceptions (LibKa0s-Skin-1.0 minor 5).
    { path = "skin.ignorePanel", page = PAGE, group = SKIN, type = "bool", skipRender = true,
      label = L["Ignore settings panel"], default = SD.ignorePanel,
      tooltip = L["Keep this addon's settings panel in the game's own look. Its windows still wear the skin."],
      onChange = function(v) NS.ApplySkinIgnore(v, nil) end },
    { path = "skin.ignoreFonts", page = PAGE, group = SKIN, type = "bool", skipRender = true,
      label = L["Ignore fonts"], default = SD.ignoreFonts,
      tooltip = L["Keep every font in this addon as the game draws it. The skin still colors the text."],
      onChange = function(v) NS.ApplySkinIgnore(nil, v) end },
    -- The Font and texture overrides (LibKa0s-Skin-1.0 minor 6): free text, not a list of `values`,
    -- because a media pack may register its keys after this file loads and `/or set` takes any key;
    -- "" is the skin's own.
    { path = "skin.font", page = PAGE, group = SKIN, type = "string", skipRender = true,
      label = L["Font"], default = SD.font,
      tooltip = L["The font this addon's text uses, over the skin's own. Empty keeps the skin's."],
      onChange = function(v) NS.ApplySkinOverride(v, nil) end },
    { path = "skin.texture", page = PAGE, group = SKIN, type = "string", skipRender = true,
      label = L["Texture"], default = SD.texture,
      tooltip = L["The texture this addon's bars use, over the skin's own. Empty keeps the skin's."],
      onChange = function(v) NS.ApplySkinOverride(nil, v) end },
    -- The Font outline (LibKa0s-Skin-1.0 minor 9): where the skin outlines this addon's text. The
    -- library's three modes, in its order, so `/or set skin.outline` validates against them.
    { path = "skin.outline", page = PAGE, group = SKIN, type = "string", skipRender = true,
      label = L["Font outline"], default = SD.outline, values = NS.SKIN_OUTLINE_OPTIONS,
      validate = oneOf(NS.SKIN_OUTLINE_OPTIONS),
      tooltip = L["Where the skin outlines this addon's text: all of it, its HUD text only, or nowhere."],
      onChange = function(v) NS.ApplySkinOutline(v) end },
    -- The first-run skin picker's memory: set when the picker closes, so it shows once per profile.
    -- Drawn by nothing; a reset puts it back to false.
    { path = "skin.pickerSeen", page = PAGE, group = SKIN, type = "bool", skipRender = true,
      label = L["Skin picker seen"], default = SD.pickerSeen,
      tooltip = L["Whether the first-run skin picker was closed on this profile."] },
})

-- The tabs' closing hooks, keyed by group: the Master tail (its two resets) and Behavior's act.
NS.GENERAL_AFTER_GROUP = { [H.MASTER_GROUP] = masterTail, [BEHAVIOR] = afterBehavior }

-- ── The page ────────────────────────────────────────────────────────────────────────────────────
local function build(mainCategory)
    if not (Settings and Settings.RegisterCanvasLayoutSubcategory) then return nil end
    local ctx = H.CreatePanel("OutfitterRebornGeneralPanel", L["General"], {
        pageKey         = PAGE,
        defaultsButton  = true,
        -- A page reset (options-ui-§13). Defaults never reaches a key: the game keeps them, not the
        -- profile (options-ui-§20).
        defaultsTooltip = L["Restore every General setting on this profile to its default: Master controls, Behavior, Window and the skin."]
            .. " " .. H.KEYBINDS_UNCHANGED,
    })
    ctx.panel.defaultsOnClick = function() H.RestoreDefaults(PAGE, ctx) end
    -- Every page renders through the tabbed renderer (options-ui-§13). The Keybindings tab is a host
    -- tab the library draws from NS.BINDINGS (core/LauncherSetup.lua); with no `before` it is the
    -- strip's last, after every schema tab (options-ui-§20). Read here, at the page's first show.
    -- The Skin tab is keyed by its rows' group, so it takes that group's place, before Keybindings.
    local tabs = { SKIN_TAB, H.KeybindingsTab({ bindings = NS.BINDINGS or {} }) }
    H.SetRenderer(ctx, function(c)
        H.ClearScroll(c)
        H.RenderTabbedSchema(c, PAGE, NS.GENERAL_AFTER_GROUP, nil, { tabs = tabs })
    end)
    return Settings.RegisterCanvasLayoutSubcategory(mainCategory, ctx.panel, L["General"])
end

NS.RegisterOptionsPage(PAGE, L["General"], build)
