-- tests/test_dock_forever.lua — modules/Dock.lua's sheet button on WoW Forever (ruling D8, OR-F5):
-- one more tab of the outer side-tab strip, made from LargeSideTabButtonTemplate when the client has
-- it. Split from tests/test_dock.lua (the file budget). Every case runs on the forever kit profile only.
-- The last case presses the window key from test mode's alone window (docs/test-sim/2026-12-14 TS-3).

local T = _G.OUTFITTERREBORN_TEST
local FOREVER = dofile("tests/_kit/mock_client.lua").current() == "forever"
local FOREVER_ONLY = "pins WoW Forever's sheet button (ruling D8); runs on the forever kit profile"
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse
local scene = dofile(T.root .. "/tests/dock_scene.lua")(T)

-- The last SetPoint the sheet button was given.
local function buttonPoint(M)
    local pts = M.OutfitterRebornSheetButton.__pts
    return pts[#pts]
end

-- ── WoW Forever's sheet button: the outer side-tab strip (ruling D8, OR-F5) ─────────────────────
test("dock (Forever): the button sits below the last mode tab in the strip's look", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local _, M = scene()
    M.__world:openCharacter()
    local button = M.OutfitterRebornSheetButton
    local p = buttonPoint(M)
    assertEqual(p[1], "TOPLEFT"); assertEqual(p[2], M.CharacterFrameModeTab6); assertEqual(p[3], "BOTTOMLEFT")
    assertEqual(button:GetParent(), M.CharacterFrame); assertTrue(button:IsShown())
    -- red under: Retail's hand-built sidebar art on Forever's strip.
    for _, key in ipairs({ "TabBg", "Hider", "Highlight", "label" }) do
        assertFalse(button[key]:IsShown(), key .. " shows on the side tab")
    end
    assertTrue(button.icon:IsShown(), "no template Icon, so the button's own icon draws")
    assertEqual(button.icon:GetTexture(), 132724)
end)

test("dock (Forever): with the client's template the button is a LargeSideTabButtonTemplate CheckButton", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local _, M = scene({ mutate = function(M)
        M.C_XMLUtil = { GetTemplateInfo = function(name)
            if name == "LargeSideTabButtonTemplate" then return { type = "CheckButton" } end
        end }
    end })
    local button = M.OutfitterRebornSheetButton
    -- red under: a plain Button with no template (Retail's), or the template on a Button.
    assertEqual(button.__frameType, "CheckButton"); assertEqual(button.__template, "LargeSideTabButtonTemplate")
    M.__world:openCharacter()
    button:__fire("OnClick")
    assertTrue(button:GetChecked(), "the click opened the window and the tab is checked")
    button:__fire("OnClick")
    assertFalse(button:GetChecked(), "the second click closed it")
end)

-- A scene whose client has LargeSideTabButtonTemplate with the template's own regions
-- (SharedUIPanelTemplates.xml:1008): an Icon with no size, and SidePanelTabButtonMixin's
-- SetFillToInterior. `filled` records the last SetFillToInterior.
local function templateScene()
    local state = {}
    local NS, M = scene({ mutate = function(M)
        M.C_XMLUtil = { GetTemplateInfo = function(name)
            if name == "LargeSideTabButtonTemplate" then return { type = "Frame" } end
        end }
        local create = M.CreateFrame
        M.CreateFrame = function(kind, name, parent, template, ...)
            local f = create(kind, name, parent, template, ...)
            if template == "LargeSideTabButtonTemplate" then
                rawset(f, "Icon", f:CreateTexture(nil, "ARTWORK"))
                rawset(f, "SetFillToInterior", function(_, on) state.filled = on end)
            end
            return f
        end
    end })
    return NS, M, state
end

-- True when a texture draws its whole file (coords 0..1 on both axes).
local function drawnWhole(tex)
    local l, t, _, b, r = tex:GetTexCoord()
    return math.abs(l) < 1e-9 and math.abs(t) < 1e-9 and math.abs(r - 1) < 1e-9 and math.abs(b - 1) < 1e-9
end

test("dock (Forever): the template's unsized Icon takes the outfit icon, filled as the mode tabs fill theirs", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local _, M, state = templateScene()
    M.__world:openCharacter()
    local button = M.OutfitterRebornSheetButton
    assertEqual(button.Icon:GetTexture(), 132724, "the template's Icon wears the outfit icon")
    -- Deviation DEV-SIDE-TAB-ICON-WHOLE (owner call C2, 2026-12-22, Ka0sAddonsCommonTasks
    -- docs/2026-12-22-IR_FOLLOWUPS): the side tab draws its icon whole like the Blizzard tabs beside it,
    -- an exemption to skinning-§11's 0.08 crop.
    -- red under: NS.SetIcon, the 0.08 crop of 75dc254.
    assertTrue(drawnWhole(button.Icon), "the template's Icon is cropped; the side tab draws it whole")
    -- red under: SetTexture alone on the template's unsized Icon (it draws nothing in the client).
    assertTrue(state.filled, "the Icon was sized through SetFillToInterior")
    assertFalse(button.icon:IsShown(), "the button's own icon stays hidden behind the template's")
end)

test("dock (Forever): a default icon write keeps the side tab's template Icon whole (owner call C2)", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local NS, M = templateScene()
    M.__world:openCharacter()
    local button = M.OutfitterRebornSheetButton
    assertTrue(NS.SetByPath("outfits.defaultIcon", 135349))
    M.OutfitterRebornDockDriver:__fire("OnUpdate", 0.05)
    assertEqual(button.Icon:GetTexture(), 135349, "the write did not reach the template's Icon")
    -- DEV-SIDE-TAB-ICON-WHOLE. red under: paintDefaultIcon's NS.SetIcon (the repaint crops it 0.08).
    assertTrue(drawnWhole(button.Icon), "the repaint cropped the side tab's icon")
end)

test("dock (Forever): without a template Icon the side tab's own icon draws whole (owner call C2)", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local _, M = scene()
    M.__world:openCharacter()
    local button = M.OutfitterRebornSheetButton
    assertTrue(button.icon:IsShown(), "no template Icon, so the button's own icon draws")
    -- DEV-SIDE-TAB-ICON-WHOLE. red under: buildLooks' NS.CropIcon left on the fallback (the Retail tab's 0.08).
    assertTrue(drawnWhole(button.icon), "the side tab's fallback icon is cropped")
end)

-- ── Forever smoke feedback S4 and S1 ─────────────────────────────────────────────────────────────
test("dock (Forever): the button stays on the other tabs and goes with CharacterFrame (S4)", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local _, M = scene()
    M.__world:openCharacter()
    local button = M.OutfitterRebornSheetButton
    M.PaperDollFrame:Hide(); M.PaperDollFrame:__fire("OnHide")       -- the Reputation tab
    -- red under: Retail's rule on Forever (the doll's OnHide hides the button).
    assertTrue(button:IsShown(), "the button left with the paper doll")
    M.__world:closeCharacter()
    assertFalse(button:IsShown(), "CharacterFrame's hide keeps the button up")
end)

test("dock (Forever): the button takes the strip's scale (S1)", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local scale
    local _, M = scene({ mutate = function(M)
        local create = M.CreateFrame
        M.CreateFrame = function(kind, name, ...)
            local f = create(kind, name, ...)
            if name == "OutfitterRebornSheetButton" then rawset(f, "SetScale", function(_, v) scale = v end) end
            return f
        end
    end })
    rawset(M.CharacterFrameModeTab6, "GetEffectiveScale", function() return 0.8 end)
    rawset(M.CharacterFrame, "GetEffectiveScale", function() return 1 end)
    M.__world:openCharacter()
    -- red under: placeButton without SetScale.
    assertEqual(scale, 0.8)
end)

test("dock (Forever): on Chonky's skinned strip the button wears its skin, not the template's (S1)", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local _, M = scene()
    rawset(M.CharacterFrameModeTab6, "CCS_BG", {
        IsShown = function() return true end, GetTexture = function() return "ccs-tab.tga" end,
        GetTexCoord = function() return 0, 0, 0, 1, 1, 0, 1, 1 end,
        GetVertexColor = function() return 0.3, 0.4, 0.5, 1 end,
    })
    M.__world:openCharacter()
    local button = M.OutfitterRebornSheetButton
    assertTrue(button.ccsBg ~= nil and button.ccsBg:IsShown(), "Chonky's fill")
    assertEqual(button.ccsBg:GetTexture(), "ccs-tab.tga", "the neighbor's file")
    assertTrue(button.ccsIcon:IsShown(), "the round icon")
    assertFalse(button.icon:IsShown(), "the plain icon is hidden")
    assertFalse(button.ccsGlow:IsShown(), "no glow with the window closed")
end)

-- ── Forever smoke feedback S5: the window widens under a side strip ────────────────────────────────
test("dock (Forever): a strip down the sheet's edge widens the window and moves its contents right (S5)", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local NS, M = scene()
    M.__sheets.place(M.CharacterFrame, 300, 500)
    for i = 1, 6 do
        rawset(M["CharacterFrameModeTab" .. i], "GetLeft", function() return 298 end)
        rawset(M["CharacterFrameModeTab" .. i], "GetRight", function() return 353 end)
    end
    M.__world:openCharacter()
    NS.Dock.Open()
    local win = M.OutfitterRebornWindow
    local p = win.__pts[#win.__pts]
    -- red under: moving the window clear of the strip instead of widening it (the owner's ruling).
    assertEqual(p[4], 300, "the window keeps its dock point")
    local inset = 353 - 300
    assertEqual(NS.Window.Size(), NS.Window.WIDTH + inset - 8, "the window is wider by the strip's reach, less its own padding")
    local list = M.OutfitterRebornWindowList
    local lp = list.__pts[#list.__pts]
    -- red under: the 2026-11-09 band (4 px margin plus the list's 8 px padding past the tabs, R2-2).
    assertEqual(lp[4], inset, "the rows start flush with the strip's edge")
    -- FB-OR-02 (owner O1, 2026-11-24): the footer (W.Footer) keeps the window's whole width, so its
    -- hairline runs edge to edge under the strip's reach, and New outfit alone moves by the shift: it
    -- still starts at the inset, where it stood before. red under: the footer re-anchored by the shift.
    local new, foot = M.OutfitterRebornNewOutfitButton, win.footer
    local fp
    for _, q in ipairs(foot.__pts) do if q[1] == "BOTTOMLEFT" then fp = q end end
    assertTrue(fp ~= nil and fp[2] == win, "the footer's left edge is not on the window")
    assertEqual(fp[4], 0, "the footer's hairline does not span the window")
    assertEqual(new.__pts[#new.__pts][4], inset, "New outfit moved from the inset")
    local tb = win.titleBar.__pts[#win.titleBar.__pts]
    assertTrue(tb[1] == "TOPLEFT" and tb[4] == 1 + inset - 8, "the title bar (the strip's dock) moves with the divider")
    -- The strip moves clear (a Chonky side panel opens): the follow narrows the window again.
    for i = 1, 6 do
        rawset(M["CharacterFrameModeTab" .. i], "GetLeft", function() return 900 end)
        rawset(M["CharacterFrameModeTab" .. i], "GetRight", function() return 955 end)
    end
    M.OutfitterRebornDockDriver:__fire("OnUpdate", 0.05)
    assertEqual(NS.Window.Size(), NS.Window.WIDTH)
    assertEqual(list.__pts[#list.__pts][4], 8)
end)

-- ── Forever smoke feedback 2 ─────────────────────────────────────────────────────────────────────
test("dock (Forever): a strip re-laid while the sheet is open places the button again (R2-1)", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local _, M = scene({ mutate = function(M)
        -- The strip's SetPoint, made hookable (tests/mock_world.lua hooks only modeled tables).
        for _, f in ipairs({ M.CharacterFrame.ModeTabs, M.CharacterFrameModeTab2, M.CharacterFrameModeTab6 }) do
            rawset(f, "SetPoint", function() end)
            M.__hookable[f] = true
        end
    end })
    M.__world:openCharacter()
    M.__fireTimers()
    local button = M.OutfitterRebornSheetButton
    local before = #button.__pts
    -- Chonky's "Skin Character Tabs" turned off: its revert moves the strip and the tabs.
    M.CharacterFrame.ModeTabs:SetPoint("TOPLEFT", M.CharacterFrame, "TOPRIGHT", 2, -2)
    M.CharacterFrameModeTab2:SetPoint("TOPLEFT", M.CharacterFrameModeTab1, "BOTTOMLEFT", 0, -4)
    M.__fireTimers()
    -- red under: no SetPoint post-hook on the strip (the button kept the old row's place and skin).
    assertEqual(#button.__pts, before + 1, "placed again once, on the next frame")
end)

test("dock (Forever): a stand-down between a strip re-lay and its next frame leaves the follow live (ORB-10)", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local NS, M = scene({ mutate = function(M)
        for _, f in ipairs({ M.CharacterFrame.ModeTabs, M.CharacterFrameModeTab2, M.CharacterFrameModeTab6 }) do
            rawset(f, "SetPoint", function() end)
            M.__hookable[f] = true
        end
    end })
    M.__world:openCharacter()
    M.__fireTimers()
    -- The re-lay schedules the next-frame placement; the stand-down cancels it before it runs.
    M.CharacterFrame.ModeTabs:SetPoint("TOPLEFT", M.CharacterFrame, "TOPRIGHT", 2, -2)
    NS.SetByPath("enabled", false)
    NS.SetByPath("enabled", true)
    M.__fireTimers()
    local button = M.OutfitterRebornSheetButton
    local before = #button.__pts
    M.CharacterFrame.ModeTabs:SetPoint("TOPLEFT", M.CharacterFrame, "TOPRIGHT", 4, -2)
    M.__fireTimers()
    -- red under: modules/Dock.lua Dock.Suspend without replacePending = false (the canceled timer
    -- never cleared it, so onStripMoved returned at its first guard for the session).
    assertEqual(#button.__pts, before + 1, "the strip's next re-lay placed the button again")
end)

-- The owner's report, 2026-11-09: a tainted CharacterFrame show raises on Forever's secret health.
test("dock (Forever): Open with the character sheet closed keeps the wish and says so, never opening it", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local NS, M = scene()
    M.__world:closeCharacter()
    local toggles = 0
    M.ToggleCharacter = function() toggles = toggles + 1 end
    M.__resetPrinted()
    assertFalse(NS.Dock.Open())
    -- red under: ToggleCharacter from addon code (CharacterFrame's OnShow then raises on secret health).
    assertEqual(toggles, 0)
    assertTrue(NS.Dock.wanted, "the wish is kept")
    assertTrue(table.concat(M.__printed(), "\n"):find("Open the character sheet", 1, true) ~= nil)
    M.ToggleCharacter = nil
    M.__world:openCharacter()
    assertTrue(NS.Dock.IsShown(), "the sheet's next show brings the window")
end)

-- ── OR#2: the Toggle outfit window key opens a closed sheet through a secure click ─────────────────
-- core/LauncherSetup.lua: on Forever OutfitterRebornToggleWindow is a SecureActionButtonTemplate
-- button whose action clicks CharacterMicroButton while the sheet is closed, cleared while it is open
-- or the addon is stood down, and kept in step out of lockdown only (the regen replay).

local function withMicro(M)
    M.CharacterMicroButton = M.CreateFrame("Button", "CharacterMicroButton", M.UIParent)
end

--- The client's run of a key press on the secure button: PreClick, the secure action (a "click" action
--- clicks its clickbutton, here the micro button's ToggleCharacter), PostClick.
local function pressKey(M)
    local key = M.OutfitterRebornToggleWindow
    key:__fire("PreClick", "LeftButton", true)
    if key:GetAttribute("type") == "click" and key:GetAttribute("clickbutton") == M.CharacterMicroButton then
        M.ToggleCharacter()
    end
    key:__fire("PostClick", "LeftButton", true)
end

test("dock (Forever): the window key's secure action follows the sheet, out of lockdown only (OR#2)", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local NS, M = scene({ mutate = withMicro })
    local key = M.OutfitterRebornToggleWindow
    M.__world:closeCharacter()
    -- red under: the plain button (no action), or one that never arms.
    assertEqual(key:GetAttribute("type"), "click", "the closed sheet arms the micro-button click")
    assertEqual(key:GetAttribute("clickbutton"), M.CharacterMicroButton)
    M.__world:openCharacter()
    -- red under: no OnShow hook (the key would click the micro button and close the open sheet).
    assertEqual(key:GetAttribute("type"), nil, "an open sheet clears the action")
    assertEqual(key:GetAttribute("clickbutton"), nil)
    -- In lockdown the attribute cannot change; combat's end replays the sheet's state.
    M.__world:setCombat(true)
    M.__world:closeCharacter()
    assertEqual(key:GetAttribute("type"), nil, "the write waited out lockdown")
    M.__world:setCombat(false)
    assertEqual(key:GetAttribute("type"), "click", "the regen replay armed it")
    -- Stood down, the secure click is inert; standing up arms it again.
    NS.SetByPath("enabled", false)
    assertEqual(key:GetAttribute("type"), nil, "a stood-down addon leaves the key inert")
    NS.SetByPath("enabled", true)
    assertEqual(key:GetAttribute("type"), "click")
end)

test("dock (Forever): the window key opens the closed sheet and the window, then closes both (OR#2)", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local NS, M = scene({ mutate = withMicro })
    M.__world:closeCharacter()
    NS.Dock.Close()
    M.__resetPrinted()
    pressKey(M)
    assertTrue(M.CharacterFrame:IsShown(), "the secure click opened the sheet")
    -- red under: the PostClick toggling the window shut again, or Dock.Open's hint.
    assertTrue(NS.Dock.IsShown(), "the press opened the window on the sheet")
    assertFalse(table.concat(M.__printed(), "\n"):find("Open the character sheet", 1, true) ~= nil,
        "the hint printed on a press that opened the sheet")
    pressKey(M)
    assertFalse(NS.Dock.IsShown(), "the second press closed the window")
    assertFalse(M.CharacterFrame:IsShown(), "and the sheet with it, as the launcher's Show window does")
    -- Stood down: the press opens nothing and says the refusal line.
    NS.SetByPath("enabled", false)
    M.__resetPrinted()
    pressKey(M)
    assertFalse(M.CharacterFrame:IsShown(), "a stood-down key opened the sheet")
    assertTrue(table.concat(M.__printed(), "\n"):find("is disabled", 1, true) ~= nil, "no refusal line")
    NS.SetByPath("enabled", true)
end)

test("dock (Forever): in test mode the window key opens the sheet and docks the alone window on it, still the samples; a second press closes both and test mode stays on (OR#2)", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    -- docs/test-sim/2026-12-14 TS-3 (F2): the press from test mode's alone window (the sheet closed,
    -- the window in the screen center). Additive: the code already behaves, so this pins it.
    -- red under: a PostClick that runs Dock.Toggle on the alone window (closing it) instead of opening it on the sheet the click opened
    local NS, M = scene({ mutate = withMicro })
    M.__sheets.place(M.UIParent, 1920, 1080)
    M.__sheets.place(M.CharacterFrame, 300, 500)
    M.__world:closeCharacter()
    NS.Dock.Close()
    assertTrue(NS.Preview.Start(), "test mode did not start")
    local w = M.OutfitterRebornWindow
    assertTrue(w:IsShown(), "test mode did not show the window alone")
    local x, top = NS.Dock.AloneSpot()
    local p = w.__pts[#w.__pts]
    assertTrue(p[2] == M.UIParent and p[4] == x and p[5] == top, "the window is not at its alone spot")
    M.__resetPrinted()
    pressKey(M)
    assertTrue(M.CharacterFrame:IsShown(), "the secure click did not open the sheet")
    assertTrue(NS.Dock.IsShown(), "the press closed the alone window")
    M.OutfitterRebornDockDriver:__fire("OnUpdate", 1)
    p = w.__pts[#w.__pts]
    assertFalse(p[4] == x and p[5] == top, "the window stayed at its alone spot")
    -- docked beside the sheet, at the corner the sheet answers (test_preview's open-sheet cases)
    assertEqual(p[4], 300); assertEqual(p[5], 500)
    local ids = {}
    for _, e in ipairs(NS.Window.entries) do
        if e.kind == "outfit" then ids[#ids + 1] = e.id end
    end
    assertEqual(table.concat(ids, ","), "preview:1,preview:2,preview:3,preview:4,preview:5,preview:6,preview:7",
        "the docked window does not list the samples")
    assertFalse(table.concat(M.__printed(), "\n"):find("Open the character sheet", 1, true) ~= nil,
        "the hint printed on a press that opened the sheet")
    pressKey(M)
    assertFalse(NS.Dock.IsShown(), "the second press left the window up")
    assertFalse(w:IsShown(), "the window went back to its alone spot")
    assertFalse(M.CharacterFrame:IsShown(), "the second press left the sheet open")
    assertTrue(NS.Preview.IsActive() == true, "the second press ended test mode")
    NS.Preview.Stop()
end)
