-- tests/test_window_settings.lua — the Outfit Window settings page (smoke round 3 E11,
-- settings/OutfitWindow.lua; its Character sheet subsections and the item flyout's sort row
-- from the settings rework 2026-12-09) and what each of its rows reaches: the sheet button, the slot
-- check boxes and the outward drawer (modules/Dock.lua, modules/SlotEnables.lua, modules/QuickSlots.lua), the dock's
-- gap from the sheet, the item sections (modules/Window_ListModel.lua) and the outfit row's two marks
-- (modules/Window_Rows.lua). Each row follows a write through the seam and a profile switch, which
-- writes no row.

local T = _G.OUTFITTERREBORN_TEST
local FOREVER = dofile("tests/_kit/mock_client.lua").current() == "forever"
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local scene = dofile(T.root .. "/tests/dock_scene.lua")(T)

local PATHS = { "window.sheetButton", "window.slotBoxes", "window.drawer", "window.dockGap",
                "window.sections.unused", "window.sections.warbound", "window.sections.boe",
                "window.marks.em", "window.marks.trigger" }

-- The scene with the sheet laid out at (right 300, top 500) and the window open on it.
local function opened(opts)
    local NS, M, fakes = scene(opts)
    M.__sheets.place(M.CharacterFrame, 300, 500)
    M.__world:openCharacter()
    NS.Dock.Open()
    return NS, M, fakes, M.OutfitterRebornWindow
end

local function tick(M) M.OutfitterRebornDockDriver:__fire("OnUpdate", 0.05) end

-- The x of a region's latest LEFT point: the client replaces a point set again, the paint recorder
-- (tests/_kit/mock_paint.lua) appends it.
local function leftX(region)
    local pts = region.__points
    for i = #pts, 1, -1 do
        if pts[i][1] == "LEFT" then return pts[i][4] end
    end
    return nil
end

-- The first row showing an entry of `kind`.
local function rowOf(NS, kind)
    for _, row in ipairs(NS.WindowRows.rows) do
        if row.entry and row.entry.kind == kind then return row end
    end
    return nil
end

-- ── the page ──────────────────────────────────────────────────────────────────────────────────

test("window settings: the page holds the window's rows on two tabs, each with a tooltip", function()
    local NS = T.NS
    local out = {}
    for _, r in ipairs(NS.SchemaForPage("window")) do
        out[#out + 1] = r.path .. "=" .. r.group .. (r.subgroup and ("/" .. r.subgroup) or "")
    end
    -- red under: the List rows registered ahead of the Character sheet rows.
    assertEqual(table.concat(out, ","), "window.sheetButton=Character sheet/Outfit window,"
        .. "window.slotBoxes=Character sheet/Outfit window,window.dockGap=Character sheet/Outfit window,"
        .. "window.scale=Character sheet/Outfit window,window.opacity=Character sheet/Outfit window,"
        .. "quickSlots.enabled=Character sheet/Item flyouts,window.drawer=Character sheet/Item flyouts,"
        .. "window.sections.unused=List/Item sections,window.sections.warbound=List/Item sections,"
        .. "window.sections.boe=List/Item sections,window.marks.em=List/Outfit rows,"
        .. "window.marks.trigger=List/Outfit rows,outfits.defaultIcon=List/Outfit rows")
    for _, path in ipairs(PATHS) do
        local row = NS.FindSchemaRow(path)
        assertEqual(type(row.tooltip), "string", path .. " has no tooltip")
        assertTrue(#row.tooltip > 0, path .. " has an empty tooltip")
        assertNil(row.onChange, path .. ": each surface follows the bus, not an onChange")
    end
    -- Every switch on and no gap: the window as it has always looked.
    for _, path in ipairs(PATHS) do
        local want = path == "window.dockGap" and 0 or true
        assertEqual(NS.FindSchemaRow(path).default, want, path)
        assertEqual(NS.GetSetting(path), want, path)
    end
    local gap = NS.FindSchemaRow("window.dockGap")
    assertTrue(gap.min == 0 and gap.max == 40 and gap.step == 1, "the gap's range")
    assertEqual(gap.label, "Window spacing (px)")
    assertEqual(NS.WINDOW_PAGE.key, "window")
    assertEqual(NS.WINDOW_PAGE.title, "Outfit Window")
    assertEqual(NS.WINDOW_PAGE.panelName, "OutfitterRebornWindowPanel")
    assertEqual(NS.WINDOW_PAGE.defaultsTooltip,
        "Restore every Outfit Window setting on this profile to its default: the sheet button, slot check boxes, the window's size and opacity, item flyouts, what the list shows and the default outfit icon.")
end)

test("window settings: Character sheet draws Outfit window, then Item flyouts with both flyout switches", function()
    -- The settings rework 2026-12-09 (D1): the flyout's sort row joins its arrows' row, so one
    -- surface's two switches sit on one page, each subsection heading drawn once.
    local NS = T.NS
    local runs, lastGroup, lastSub = {}, nil, nil
    for _, r in ipairs(NS.SchemaForPage("window")) do
        if r.group ~= lastGroup then runs[#runs + 1] = "|" .. r.group; lastGroup, lastSub = r.group, nil end
        if r.subgroup and r.subgroup ~= lastSub then runs[#runs + 1] = r.subgroup; lastSub = r.subgroup end
    end
    -- red under: quickSlots.enabled restamped in settings/General.lua instead of moved here (it would sort
    -- ahead of every row on the page and split Item flyouts in two).
    assertEqual(table.concat(runs, ","), "|Character sheet,Outfit window,Item flyouts,|List,Item sections,Outfit rows")
    local qs = NS.FindSchemaRow("quickSlots.enabled")
    assertEqual(qs.page, "window")
    assertEqual(qs.label, "Sort the flyout, leave out worn items")
    assertEqual(NS.FindSchemaRow("window.drawer").label, "Show flyout arrows and open outward")
    -- options-ui-§35's budget (settings review 2026-12-30, D-6).
    -- red under: any label over 40 characters on this page.
    for _, r in ipairs(NS.SchemaForPage("window")) do
        assertTrue(#r.label <= 40, r.path .. ": a label over 40 characters")
    end
    assertEqual(type(qs.onChange), "function", "the sort row still reacts through NS.QuickSlots.SetEnabled")
    assertNil(qs.disabledIf, "the two flyout switches are independent")
    assertNil(NS.FindSchemaRow("window.drawer").disabledIf, "the arrows work with the sort row off")
end)

test("window settings: the page's Defaults puts every row back", function()
    local inst = T.load()
    local NS = inst.NS
    for _, path in ipairs(PATHS) do
        assertTrue(NS.SetByPath(path, path == "window.dockGap" and 12 or false), path)
    end
    for _, row in ipairs(NS.SchemaForPage("window")) do NS.ApplyDefault(row) end
    for _, path in ipairs(PATHS) do
        assertEqual(NS.GetSetting(path), path == "window.dockGap" and 0 or true, path)
    end
end)

-- ── the window's scale and opacity (settings review 2026-12-30, D-1) ─────────────────────────────

test("window settings: Outfit window scale and opacity start at today's look and keep their bounds", function()
    local NS = T.load().NS
    local scale, opacity = NS.FindSchemaRow("window.scale"), NS.FindSchemaRow("window.opacity")
    -- red under: any default but the 1.25 and the solid window the code drew before the rows.
    assertEqual(scale.default, 1.25); assertEqual(NS.GetSetting("window.scale"), 1.25)
    assertEqual(opacity.default, 1); assertEqual(NS.GetSetting("window.opacity"), 1)
    assertEqual(scale.label, "Outfit window scale"); assertEqual(opacity.label, "Outfit window opacity")
    assertTrue(scale.min == 0.5 and scale.max == 2 and scale.step == 0.05, "the scale's range")
    assertTrue(opacity.min == 0.2 and opacity.max == 1 and opacity.step == 0.05 and opacity.isPercent == true,
        "the opacity's range")
    -- red under: a row without its bounds (`/or set` would store what the slider cannot show).
    NS.Slash:OnSlash("set window.scale 5")
    NS.Slash:OnSlash("set window.opacity 0")
    assertTrue(NS.GetSetting("window.scale") <= 2, "a scale past the slider's end was stored")
    assertTrue(NS.GetSetting("window.opacity") >= 0.2, "an invisible window was stored")
    NS.Slash:OnSlash("set window.scale 1.5")
    assertEqual(NS.GetSetting("window.scale"), 1.5)
end)

-- The window's own scale and alpha as last written, and how often the scale was.
local function lookScene(opts)
    opts = opts or {}
    opts.realScale = true
    local seen = { scales = 0 }
    opts.mutate = function(M)
        local create = M.CreateFrame
        M.CreateFrame = function(kind, name, ...)
            local f = create(kind, name, ...)
            if name == "OutfitterRebornWindow" then
                local setAlpha = f.SetAlpha
                rawset(f, "SetScale", function(_, v) seen.scale, seen.scales = v, seen.scales + 1 end)
                rawset(f, "SetAlpha", function(self, a) seen.alpha = a; return setAlpha(self, a) end)
            end
            return f
        end
    end
    local NS, M, _, win = opened(opts)
    return NS, M, win, seen
end

test("window settings: Outfit window scale resizes the window at once and places it again", function()
    local NS, M, win, seen = lookScene()
    assertEqual(seen.scale, 1.25)
    local before = #win.__pts
    NS.SetByPath("window.scale", 2)
    -- red under: no window.scale in modules/Dock.lua's settings receiver.
    assertEqual(seen.scale, 2)
    -- red under: a scale written with no Attach (the corner's offsets are divided by the scale).
    assertTrue(#win.__pts > before, "the window was not placed again")
    -- A profile switch writes no row.
    NS.db:SetProfile("Alt")
    assertEqual(seen.scale, 1.25)
    NS.SetByPath("window.scale", 0.5)
    assertEqual(seen.scale, 0.5)
    -- The alone test window centers by the scale it wears.
    M.__sheets.place(M.UIParent, 1000, 800)
    local x = NS.Dock.AloneSpot()
    assertEqual(x, (1000 - NS.Window.Size() * 0.5) / 2)
end)

test("window settings: a scale changed in combat waits for the end of it", function()
    local NS, M, _, seen = lookScene()
    M.__fire("PLAYER_REGEN_DISABLED")
    M.__lockdown = true
    local writes = seen.scales
    NS.SetByPath("window.scale", 1.5)
    -- red under: applyWindowLook without its lockdown check (the window holds secure buttons).
    assertEqual(seen.scales, writes, "the window was scaled in lockdown")
    M.__lockdown = false
    M.__fire("PLAYER_REGEN_ENABLED")
    -- red under: Dock.Refresh with no ApplyScale.
    assertEqual(seen.scale, 1.5)
end)

test("window settings: Outfit window opacity reaches the window, and its fade-in ends there", function()
    local NS, M, win, seen = lookScene()
    assertEqual(seen.alpha, 1)
    NS.SetByPath("window.opacity", 0.4)
    -- red under: no ApplyOpacity on the write.
    assertEqual(seen.alpha, 0.4)
    NS.Dock.Close()
    NS.Dock.Open()
    assertTrue(win:IsShown())
    -- red under: the dock's fader without `alpha` (the fade-in would end at the solid window).
    local W = M.LibStub("LibKa0s-Widgets-1.0")
    W.FadeFinish()
    assertEqual(seen.alpha, 0.4)
    assertEqual(W.FaderOf(win):RestingAlpha(), 0.4)
end)

-- ── the sheet button ──────────────────────────────────────────────────────────────────────────

test("window settings: Show the button on the character sheet hides and shows the sheet button in place", function()
    local NS, M = scene()
    local button = M.OutfitterRebornSheetButton
    M.__world:openCharacter()
    assertTrue(button:IsShown())
    NS.SetByPath("window.sheetButton", false)
    -- red under: no window.* receiver in modules/Dock.lua.
    assertFalse(button:IsShown(), "the button stayed up with its row off")
    -- red under: placeButton's unconditional Show.
    M.PaperDollFrame:Hide(); M.PaperDollFrame:__fire("OnHide")
    M.PaperDollFrame:Show(); M.PaperDollFrame:__fire("OnShow")
    assertFalse(button:IsShown(), "the sheet's next show brought the button back")
    NS.SetByPath("window.sheetButton", true)
    assertTrue(button:IsShown())
    -- Off the button's host the switch shows nothing: the paper doll on Retail, CharacterFrame on
    -- Forever, whose button stays on every tab (Forever smoke feedback S4).
    if FOREVER then M.__world:closeCharacter() else M.PaperDollFrame:Hide(); M.PaperDollFrame:__fire("OnHide") end
    NS.SetByPath("window.sheetButton", false)
    NS.SetByPath("window.sheetButton", true)
    assertFalse(button:IsShown(), "the switch showed the button off the paper doll")
end)

test("window settings: a profile switch carries the sheet button's row", function()
    local NS, M = scene()
    local button = M.OutfitterRebornSheetButton
    M.__world:openCharacter()
    NS.db:SetProfile("Alt")
    NS.SetByPath("window.sheetButton", false)
    NS.db:SetProfile("Default")
    assertTrue(button:IsShown())
    NS.db:SetProfile("Alt")
    -- red under: no PROFILE_CHANGED receiver in modules/Dock.lua (a switch writes no row).
    assertFalse(button:IsShown(), "the button kept the old profile's state")
    NS.db:SetProfile("Default")
end)

test("window settings: the window still opens without the button", function()
    local NS, M = scene()
    NS.SetByPath("window.sheetButton", false)
    M.__world:openCharacter()
    assertTrue(NS.Dock.Open())
    assertFalse(M.OutfitterRebornSheetButton:IsShown())
end)

-- ── the slot check boxes ──────────────────────────────────────────────────────────────────────

local function selected()
    local NS, M = opened()
    local head = NS.ItemInfo.Snapshot(NS.ItemInfo.FromSlot("HeadSlot"))
    local id = NS.Outfits.Create("Hero", { HeadSlot = head })
    NS.Stack.Select(id)
    return NS, M, id
end

test("window settings: Show slot check boxes hides and shows the boxes for the selection", function()
    local NS, M, id = selected()
    local frame = M.OutfitterRebornSlotEnables
    assertTrue(frame:IsShown())
    NS.SetByPath("window.slotBoxes", false)
    -- red under: no window.slotBoxes receiver in modules/SlotEnables.lua.
    assertFalse(frame:IsShown(), "the boxes stayed up with their row off")
    -- red under: SlotEnables.Show without the row's gate.
    NS.Stack.Select(nil); NS.Stack.Select(id)
    assertFalse(frame:IsShown(), "a new selection showed the boxes")
    NS.SetByPath("window.slotBoxes", true)
    assertTrue(frame:IsShown(), "the row back on did not show them for the selection")
    -- A profile switch writes no row.
    NS.db:SetProfile("Alt")
    NS.SetByPath("window.slotBoxes", false)
    NS.db:SetProfile("Default")
    assertTrue(frame:IsShown())
    NS.db:SetProfile("Alt")
    -- red under: no PROFILE_CHANGED receiver in modules/SlotEnables.lua.
    assertFalse(frame:IsShown(), "the boxes kept the old profile's state")
    NS.db:SetProfile("Default")
end)

-- ── the drawer ────────────────────────────────────────────────────────────────────────────────

-- A popout arrow on every slot button, hidden as Blizzard's template is (EquipmentFlyout.xml:26-37).
local function withArrows(M)
    for name, b in pairs(M.__slotButtons) do
        local popout = M.CreateFrame("Button", nil, b)
        popout:Hide()
        b.verticalFlyout = (name == "MainHandSlot" or name == "SecondaryHandSlot") or nil
        b.popoutButton = popout
    end
end

local function arrowsShown(M)
    local n = 0
    for _, b in pairs(M.__slotButtons) do
        if b.popoutButton:IsShown() then n = n + 1 end
    end
    return n
end

test("window settings: Show the flyout arrows turns the drawer off and on with the window open", function()
    local NS, M = scene({ mutate = withArrows })
    NS.QuickSlots.Resume()
    M.__sheets.place(M.CharacterFrame, 300, 500)
    M.__world:openCharacter()
    NS.Dock.Open()
    local total = 0
    for _ in pairs(M.__slotButtons) do total = total + 1 end
    assertEqual(arrowsShown(M), total, "the open window shows every arrow")
    NS.SetByPath("window.drawer", false)
    -- red under: drawerWanted without the row (modules/QuickSlots.lua), or no Dock receiver to sync.
    assertEqual(arrowsShown(M), 0, "the arrows stayed out with the row off")
    -- Retail's drawer moved the left column's arrow out; WoW Forever's moves none (ruling D4, OR-F5).
    local pts = M.__slotButtons.HeadSlot.popoutButton.__pts
    if not FOREVER then assertEqual(pts[#pts][1], "LEFT", "the left column's arrow is back at Blizzard's anchor") end
    NS.SetByPath("window.drawer", true)
    assertEqual(arrowsShown(M), total)
    -- Off, a fresh open leaves Blizzard's arrows alone.
    NS.SetByPath("window.drawer", false)
    NS.Dock.Close(); NS.Dock.Open()
    assertEqual(arrowsShown(M), 0, "the window's show brought the drawer out with its row off")
end)

-- ── the dock's gap ────────────────────────────────────────────────────────────────────────────

test("window settings: the gap moves the docked window right of the sheet, on the follow's next tick", function()
    local NS, M, _, win = opened()
    local p = win.__pts[#win.__pts]
    assertEqual(p[4], 300); assertEqual(p[5], 500)
    NS.SetByPath("window.dockGap", 12)
    tick(M)
    p = win.__pts[#win.__pts]
    -- red under: corner() without the gap (modules/Dock.lua).
    assertEqual(p[4], 312, "the window did not move by the gap")
    assertEqual(p[5], 500, "the gap moved the window's top")
    -- In the sheet's units: on a sheet at 0.8 the gap is 0.8 of its pixels too.
    rawset(M.CharacterFrame, "GetEffectiveScale", function() return 0.8 end)
    NS.SetByPath("window.dockGap", 20)
    tick(M)
    p = win.__pts[#win.__pts]
    assertEqual(p[4], 320 * 0.8)
    NS.SetByPath("window.dockGap", 0)
    tick(M)
    p = win.__pts[#win.__pts]
    assertEqual(p[4], 300 * 0.8)
end)

test("window settings: the alone test window takes no gap", function()
    local NS, M = scene()
    M.__sheets.place(M.UIParent, 1920, 1080)
    NS.SetByPath("window.dockGap", 20)
    NS.Preview.Start()
    local x = NS.Dock.AloneSpot()
    assertTrue(type(x) == "number", "the alone spot needs UIParent's rect")
    local win = M.OutfitterRebornWindow
    local p = win.__pts[#win.__pts]
    assertEqual(p[2], M.UIParent)
    -- red under: the gap added to the alone spot as well as the sheet's corner.
    assertEqual(p[4], x, "the gap moved the alone test window")
    NS.Preview.Stop()
end)

-- ── the list ──────────────────────────────────────────────────────────────────────────────────

-- The list model over a fake store: one outfit and the three item sections.
local function model()
    local NS = T.load().NS
    T.fake(NS, "Outfits", {
        Categories = function() return { "Complete" } end,
        Ids = function() return { "o1" } end,
        Get = function() return { name = "Hat", kind = "native" } end,
        Status = function() return "normal" end,
    })
    T.fake(NS, "Inventory", { ItemSections = function()
        return {
            { key = "unused", labelKey = "Odds 'n ends", items = { { name = "Ring" } } },
            { key = "warbound", labelKey = "Warbound until equipped", items = { { name = "Cloak" } } },
            { key = "boe", labelKey = "Unopened", items = { { name = "Belt" } } },
        }
    end })
    return NS
end

local function categories(entries)
    local out = {}
    for _, e in ipairs(entries) do
        if e.kind == "category" then out[#out + 1] = e.id end
    end
    return table.concat(out, ",")
end

test("window settings: each item section's row keeps it in the list or leaves it out", function()
    local NS = model()
    local LM = NS.WindowListModel
    assertEqual(categories(LM.Build({}, {})), "Complete,unused,warbound,boe")
    NS.SetByPath("window.sections.warbound", false)
    -- red under: Build listing every section Inventory answers.
    assertEqual(categories(LM.Build({}, {})), "Complete,unused,boe")
    NS.SetByPath("window.sections.unused", false)
    NS.SetByPath("window.sections.boe", false)
    assertEqual(categories(LM.Build({}, {})), "Complete", "the outfit categories always stay")
    NS.SetByPath("window.sections.unused", true)
    assertEqual(categories(LM.Build({}, {})), "Complete,unused")
end)

test("window settings: a section's row redraws the open window", function()
    local NS, M = opened()
    local function listed(key)
        for _, e in ipairs(NS.Window.entries) do
            if e.kind == "category" and e.id == key then return true end
        end
        return false
    end
    assertTrue(listed("unused"), "the geared scene lists Odds 'n ends")
    NS.SetByPath("window.sections.unused", false)
    tick(M)
    -- red under: Window's SETTINGS_CHANGED receiver marking only auto.enabled dirty.
    assertFalse(listed("unused"), "the open window kept the section")
end)

test("window settings: the outfit row's marks follow their rows, the name taking the EM mark's place", function()
    local NS, M = opened()
    local id = NS.Outfits.Create("Hero", { HeadSlot = { id = 0 } })
    NS.Outfits.Get(id).trigger = { id = "IN_DUNGEON" }
    NS.Window.MarkDirty(true); NS.Window.Render()
    local row = rowOf(NS, "outfit")
    assertTrue(row.em:IsShown()); assertTrue(row.trig:IsShown())
    assertEqual(leftX(row.name), 68)
    NS.SetByPath("window.marks.em", false)
    NS.SetByPath("window.marks.trigger", false)
    tick(M)
    row = rowOf(NS, "outfit")
    -- red under: RENDER.outfit showing the EM mark and the lightning whatever their rows say.
    assertFalse(row.em:IsShown(), "the EM mark stayed with its row off")
    assertFalse(row.trig:IsShown(), "the lightning stayed with its row off")
    assertEqual(leftX(row.name), 50, "the name did not move into the EM mark's place")
    NS.SetByPath("window.marks.em", true)
    NS.SetByPath("window.marks.trigger", true)
    tick(M)
    row = rowOf(NS, "outfit")
    assertTrue(row.em:IsShown()); assertTrue(row.trig:IsShown())
    assertEqual(leftX(row.name), 68)
end)

-- ── the default outfit icon (IC-OR) ─────────────────────────────────────────────────────────────
-- The icon an outfit with none of its own draws (NS.OutfitIcon's last rung), the broker's idle icon
-- and the sheet button's icon: one value, drawn on every surface.

local DEFAULT_ICON = 132724

-- The broker's object (modules/Broker.lua), or nil without LibDataBroker.
local function brokerObject(M)
    local LDB = M.LibStub("LibDataBroker-1.1", true)
    return LDB and LDB:GetDataObjectByName("OutfitterRebornOutfits") or nil
end

-- The sheet button's drawn icon: the template's on a Forever side tab that has one, else its own.
local function sheetIcon(M)
    local button = M.OutfitterRebornSheetButton
    local own = rawget(button, "Icon")
    if type(own) == "table" and own.GetTexture then return own:GetTexture() end
    return button.icon:GetTexture()
end

-- An outfit with no icon of its own and nothing for Outfitter to choose: two items, no trigger.
local function plainOutfit(NS)
    return NS.Outfits.Create("Plain", { HeadSlot = { id = 0 }, FeetSlot = { id = 0 } })
end

local function rowFor(NS, id)
    for _, row in ipairs(NS.WindowRows.rows) do
        if row.entry and row.entry.kind == "outfit" and row.entry.id == id then return row end
    end
    return nil
end

test("default icon: with nothing chosen every surface draws 132724", function()
    local NS, M = opened()
    local id = plainOutfit(NS)
    NS.Window.MarkDirty(true); NS.Window.Render()
    assertEqual((NS.OutfitIcon(NS.Outfits.Get(id))), DEFAULT_ICON, "the icon ladder's last rung")
    assertEqual(rowFor(NS, id).outfitArt:GetTexture(), DEFAULT_ICON, "the window row's art")
    assertEqual(sheetIcon(M), DEFAULT_ICON, "the sheet button")
    local obj = brokerObject(M)
    if obj then assertEqual(obj.icon, DEFAULT_ICON, "the broker's idle icon") end
end)

test("default icon: outfits.defaultIcon is a List row under Outfit rows, a FileDataID defaulting to 132724", function()
    local NS = T.NS
    local row = NS.FindSchemaRow("outfits.defaultIcon")
    -- red under: no row (the default a constant no setting reaches).
    assertTrue(row ~= nil, "no outfits.defaultIcon row")
    assertEqual(row.page, "window")
    assertEqual(row.group, "List"); assertEqual(row.subgroup, "Outfit rows")
    assertEqual(row.type, "number")
    assertEqual(row.default, DEFAULT_ICON)
    assertEqual(NS.defaults.profile.outfits.defaultIcon, NS.Constants.DEFAULT_OUTFIT_ICON)
    assertEqual(row.label, "Default outfit icon")
    assertTrue(type(row.tooltip) == "string" and #row.tooltip > 0, "no tooltip")
    -- The chooser draws it: the flow engine would draw a number row as a slider.
    assertEqual(row.skipRender, true)
    assertNil(row.onChange, "each surface follows the bus, not an onChange")
    assertEqual(NS.GetSetting("outfits.defaultIcon"), DEFAULT_ICON)
    -- red under: a row that takes anything (a glyph path, a fraction, a negative).
    for _, bad in ipairs({ 0, -5, 1.5, "Interface\\Icons\\INV_Chest_Cloth_17", true, 1 / 0 }) do
        assertFalse(row.validate(bad), "accepted " .. tostring(bad))
    end
    assertTrue(row.validate(135349))
end)

test("default icon: a write reaches the row, the window, the sheet button and the broker; an own icon wins", function()
    local NS, M = opened()
    local id = plainOutfit(NS)
    local own = NS.Outfits.Create("Own", { HeadSlot = { id = 0 }, FeetSlot = { id = 0 } })
    NS.SetByPath("outfit.icon", 134401, own)
    NS.Window.MarkDirty(true); NS.Window.Render()
    assertTrue(NS.SetByPath("outfits.defaultIcon", 135349))
    tick(M)
    -- red under: NS.OutfitIcon returning the constant.
    assertEqual((NS.OutfitIcon(NS.Outfits.Get(id))), 135349)
    assertEqual((NS.OutfitIcon(nil)), 135349, "no record draws the chosen default")
    assertEqual((NS.OutfitIcon(NS.Outfits.Get(own))), 134401, "an outfit's own icon is not the default")
    -- red under: Window's SETTINGS_CHANGED receiver not marking the list for this path.
    assertEqual(rowFor(NS, id).outfitArt:GetTexture(), 135349, "the open window kept the old art")
    -- red under: the sheet button's icon set once, at build.
    assertEqual(sheetIcon(M), 135349, "the sheet button kept the old icon")
    local obj = brokerObject(M)
    -- red under: the broker's idle icon reading the constant, or no receiver for the path.
    if obj then assertEqual(obj.icon, 135349, "the broker kept the old idle icon") end
    assertFalse(NS.SetByPath("outfits.defaultIcon", 0), "the seam took an unusable icon")
    assertEqual(NS.GetSetting("outfits.defaultIcon"), 135349)
end)

test("default icon: a write while stood down is on the sheet button after the stand-up", function()
    local NS, M = opened()
    local button = M.OutfitterRebornSheetButton
    NS.SetByPath("enabled", false)
    -- The settings receivers are down with the stand-down, so this write paints nothing now.
    assertTrue(NS.SetByPath("outfits.defaultIcon", 135349))
    NS.SetByPath("enabled", true)
    -- red under: Dock.Resume without paintDefaultIcon() (the Retail tab's and Chonky's icon).
    assertEqual(button.icon:GetTexture(), 135349, "the stand-up kept the old default icon")
    if button.ccsIcon then assertEqual(button.ccsIcon:GetTexture(), 135349) end
    assertEqual(sheetIcon(M), 135349, "the drawn icon is not the default")
end)

test("default icon: a profile switch carries it, the page's Defaults puts it back, a bad stored value draws 132724", function()
    local NS, M = opened()
    NS.db:SetProfile("Alt")
    NS.SetByPath("outfits.defaultIcon", 135349)
    NS.db:SetProfile("Default")
    -- red under: no PROFILE_CHANGED repaint on the sheet button or the broker (a switch writes no row).
    assertEqual(sheetIcon(M), DEFAULT_ICON)
    NS.db:SetProfile("Alt")
    assertEqual(sheetIcon(M), 135349, "the sheet button kept the old profile's icon")
    local obj = brokerObject(M)
    if obj then assertEqual(obj.icon, 135349, "the broker kept the old profile's icon") end
    for _, row in ipairs(NS.SchemaForPage("window")) do NS.ApplyDefault(row) end
    assertEqual(NS.GetSetting("outfits.defaultIcon"), DEFAULT_ICON, "Defaults left the pick")
    assertEqual(sheetIcon(M), DEFAULT_ICON)
    -- A value hand-edited into the saved variables never reaches a texture.
    NS.db.profile.outfits.defaultIcon = "junk"
    assertEqual(NS.DefaultOutfitIcon(), DEFAULT_ICON)
    NS.db.profile.outfits.defaultIcon = nil
    NS.db:SetProfile("Default")
end)

-- The List tab's closing hook, run with H.IconChooser recorded: the spec it was handed.
local function chooserSpec(NS)
    local H = NS.Helpers
    local hook = NS.WINDOW_PAGE.afterGroup and NS.WINDOW_PAGE.afterGroup["List"]
    assertEqual(type(hook), "function", "nothing drawn after the List rows")
    local real, seen = H.IconChooser, {}
    H.IconChooser = function(ctx, spec, parent) seen[#seen + 1] = { ctx = ctx, spec = spec, parent = parent } end
    local ok, err = pcall(hook, { refreshers = {} })
    H.IconChooser = real
    assertTrue(ok, tostring(err))
    assertEqual(#seen, 1, "one chooser row")
    return seen[1].spec, seen[1]
end

test("default icon: the List tab closes with the library's icon chooser, FileDataID-only, on the shared lease", function()
    local NS = scene()
    local spec, call = chooserSpec(NS)
    -- One wide row of the page, under the Outfit rows heading (no parent).
    assertNil(call.parent)
    assertEqual(spec.label, "Default outfit icon")
    assertEqual(spec.fileIdOnly, true, "a glyph or a path would reach the sheet button's crop")
    -- red under: the instance's own lease (a second browser) instead of IconBrowserSetup's.
    assertEqual(spec.lease, NS.IconBrowser.DefaultOpener())
    assertTrue(type(spec.lease) == "table" and type(spec.lease.Open) == "function")
    local default = type(spec.default) == "function" and spec.default() or spec.default
    assertEqual(default, DEFAULT_ICON)
    assertEqual((spec.get()), DEFAULT_ICON)
    spec.choose(135349)
    assertEqual(NS.GetSetting("outfits.defaultIcon"), 135349)
    -- The row's clear: back to the default.
    spec.choose(nil, nil)
    assertEqual(NS.GetSetting("outfits.defaultIcon"), DEFAULT_ICON)
end)

test("default icon: the drawn row opens the shared browser on the pick, and Choose and the clear write the setting", function()
    local NS, M = scene()
    local H = NS.Helpers
    local spec = chooserSpec(NS)
    local h = H.IconChooser({ refreshers = {} }, spec, H.AceGUI:Create("SimpleGroup"))
    assertEqual(h.texture, DEFAULT_ICON, "the preview")
    assertNil(h.reason, "the row is live")
    -- A stale outfit from the outfit menu's Change icon... must not fill Recommended.
    assertTrue(NS.IconBrowser.Open(NS.Outfits.Create("Stale", { HeadSlot = { id = 0 } })))
    NS.IconBrowser.Close("test")
    assertTrue(h.Open(), "the row did not open the browser")
    local b = NS.IconBrowser.Browser()
    assertTrue(b:IsOpen())
    local st = b:State()
    assertEqual(st.tab, "recommended")
    assertEqual(st.selected, DEFAULT_ICON, "the browser opened off the pick")
    local rec
    for _, t in ipairs(b.tabs) do if t.key == "recommended" then rec = t end end
    local icons = rec.list("all")
    -- red under: Recommended keyed on the last outfit opened (its wildcard and items).
    assertEqual(icons[1], DEFAULT_ICON, "the default leads Recommended")
    assertEqual(rec.name(DEFAULT_ICON), "Default outfit icon")
    for _, v in ipairs(icons) do assertTrue(v ~= 134400, "the wildcard is an outfit's choice, not a default") end
    b:Select(135349)
    assertTrue(b:Choose())
    assertEqual(NS.GetSetting("outfits.defaultIcon"), 135349)
    assertEqual(h.texture, 135349, "the preview repainted")
    -- A glyph is never written (FileDataID-only). OptionsIconChooser 2 hands the row's fileIdOnly to
    -- the lease in its Open request (LIB-ORB-17), so the shared browser is FileDataID-only for this
    -- request: Choose refuses the glyph itself, says why in its reason, and stays open.
    assertTrue(h.Open())
    b:Select(assert(NS.Icon("ph:sword")))
    local before = #M.__printed()
    local ok, why = b:Choose()
    assertFalse(ok, "a glyph was chosen")
    assertEqual(why, "notFileId")
    assertTrue(b:IsOpen(), "the refusal closed the browser")
    -- red under: the row's fileIdOnly = true and its validate (NS.Glyph.ValidFileId, ORB-16) removed
    -- together; each alone holds the setting, fileIdOnly pinned by the chooser-spec case above,
    -- validate by the row's FileDataID case.
    assertEqual(NS.GetSetting("outfits.defaultIcon"), 135349, "a glyph became the default")
    assertEqual(#M.__printed() - before, 0, "the library's refusal prints nothing")
    b:Cancel()
    assertTrue(h.Clear())
    assertEqual(NS.GetSetting("outfits.defaultIcon"), DEFAULT_ICON)
    -- Stood down, the shared lease refuses the row as it refuses the outfit menu.
    NS.IconBrowser.Suspend()
    assertFalse(h.Open(), "the row opened while stood down")
    NS.IconBrowser.Resume()
end)

test("default icon: the default opener asks for a FileDataID-only browser, with no Glyphs tab (ORB-17)", function()
    local NS = scene()
    local opener = NS.IconBrowser.DefaultOpener()
    local picked
    -- A request that does not say fileIdOnly itself: the opener says it (IconBrowser minor 4).
    assertTrue(opener:Open({ icon = DEFAULT_ICON, onChoose = function(v) picked = v end }))
    local b = NS.IconBrowser.Browser()
    assertTrue(b:IsOpen())
    -- red under: modules/IconBrowserSetup.lua defaultOpener.Open handing the request on without fileIdOnly
    assertEqual(b:State().fileIdOnly, true, "the request was not FileDataID-only")
    assertNil(b.byKey.glyphs, "the Glyphs tab was offered")
    assertNil(b.byKey.markers, "the Markers tab was offered")
    b:Select(assert(NS.Icon("ph:sword")))
    local ok, why = b:Choose()
    assertFalse(ok, "a glyph was chosen")
    assertEqual(why, "notFileId")
    assertNil(picked, "the opener's onChoose saw a glyph")
    b:Cancel()
    -- The outfit menu's Change icon... still opens the same lease with every tab.
    assertTrue(NS.IconBrowser.Open(NS.Outfits.Create("Hat", { HeadSlot = { id = 0 } })))
    assertEqual(b:State().fileIdOnly, false, "the outfit menu's request inherited fileIdOnly")
    assertTrue(b.byKey.glyphs ~= nil, "the outfit menu lost its Glyphs tab")
    NS.IconBrowser.Close("test")
end)

test("default icon: hiding the outfit window leaves the chooser's browser open, and still closes the outfit menu's (ORB-9)", function()
    local NS = opened()
    local H = NS.Helpers
    local h = H.IconChooser({ refreshers = {} }, chooserSpec(NS), H.AceGUI:Create("SimpleGroup"))
    local b = NS.IconBrowser.Browser()
    assertTrue(h.Open(), "the row did not open the browser")
    NS.Dock.Close()
    -- red under: modules/IconBrowserSetup.lua IconBrowser.Close canceling with no outfit open
    -- (the window's OnHide took a browser the Settings chooser opened).
    assertTrue(b:IsOpen(), "hiding the outfit window closed the chooser's browser")
    b:Cancel()
    NS.Dock.Open()
    assertTrue(NS.IconBrowser.Open(NS.Outfits.Create("Hat", { HeadSlot = { id = 0 } })))
    NS.Dock.Close()
    assertFalse(b:IsOpen(), "hiding the outfit window left the outfit menu's browser open")
end)
