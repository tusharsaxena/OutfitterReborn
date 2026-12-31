local _, NS = ...
-- modules/Bar_Chrome.lua — the outfit bar's window look (smoke round 2 design G6, D8): the Ka0s
-- window chrome, the header on its title band, the background and border the player can pick, the
-- test strip under the band, and the category labels. Extends NS.Bar (modules/Bar.lua), which calls Bar.BuildChrome once
-- and Bar.PaintChrome on every render.
--
-- TWO SIBLING LAYERS, never one repainted. `bar.chrome` wears NS.ApplySkin's Shell, exactly a Ka0s
-- window (its background, edge and title band), and shows while `bar.bgFromSkin` is on. `bar.plate`
-- is the host's own backdrop, the Background color (or the class color) under the Border block's
-- edge, and shows while it is off. S.Shell records and replays its paint on every skin switch, so a
-- player color painted onto the Shell frame would be overwritten: the two layers switch on
-- visibility instead, one of them always shown (DpsRace's race HUD is the model:
-- DpsRace@2e27c30 modules/Hud.lua:446-475; smoke round 3 E6 removed Show background). The Border
-- block's Show border reaches both, the plate's edge and the chrome's (through S.Shell's `noBorder`),
-- as S.BarBorder answers it: the player's while *Use the skin's border* is off or the skin's bar style
-- is None, and the skin's edge, drawn whatever the switch says, under a real style (skinning-§6;
-- smoke round 3 E7).
--
-- THE HEADER stands on the chrome's title band: LibKa0s's S.Band, laid by Shell at the skin's inset
-- and `title.height` (flush and 25 px under EllesmereUI, NS.SkinBandGeometry), or a host holder 1 px
-- in when the library is absent (DpsRace modules/Style.lua:559-575 bandOf). The title,
-- L["Outfits"], is LEFT; the marks are RIGHT, W.HeaderButtons' strip (NS.HeaderButtons; AD-86-OR,
-- LibKa0s#86, standalone-windows' *Title-bar controls*), left to right extras · minimize · settings ·
-- close: the lock (the Master `locked` row, through the one seam, its art closed or open by state), the
-- minimize mark (below), the settings mark (the bar's settings page) and the close (NS.MakeCloseButton
-- through Bar.Close, which writes `bar.shown = false`, or in test mode dismisses the bar for that test
-- session). Each is an
-- 18 px mark with 12 px art, 6 px from the band's right edge and 6 apart, laid by S.Header from the
-- strip's offsets (or by hand on the host band): icon.tint at rest, text.link under the pointer, the
-- X close.hot, each with its tooltip above it in gtip.title (the lock's keeps its second line,
-- through NS.ShowTitleTip). The drag strip covers the band left of the marks: it moves the
-- bar unless locked, saves the place on release, and a right click opens the bar's settings page;
-- its tooltip is placed and colored the same way (NS.ShowTitleTip).
-- The separate drag handle above the bar is retired.
--
-- THE FOLD (MIN-OR; ruling D8 of Ka0sAddonsCommonTasks docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md,
-- standalone-windows' *The minimize mark*). The stock minimize mark (`spec.minimize`) and one W.Fold
-- (NS.MakeFold) fold the bar to its band, Bar.HeaderHeight with the test strip under it while one shows.
-- The state is `bar.folded`, a profile row written through the seam like the lock, so a profile without
-- it comes up expanded. The fold sets no height (`resize = false`): its onFold re-lays the bar through
-- Bar_Layout (Bar.Refresh), which draws no rows while folded, keeps the expanded width, and keeps a bar
-- saved at a bottom corner from dropping its band (modules/Bar.lua). It never writes `bar.position`.
-- The bar's buttons are insecure, so it folds in combat (no `secure`), and it has no resize grip. The
-- marks are built once, so the fold keeps the mark's face on a click; a write from elsewhere (`/or set`,
-- a profile switch) turns it on the next draw, and only when it changed (Bar.SetFoldFace). Without the
-- library there is no Fold, no mark and no fold, whatever the profile says.
--
-- THE TEST STRIP hangs flush under the band, placed there by the library's docking (`dock = "title"`,
-- the band as its title bar; AD-88-OR, preview-mode's *Where the strip sits*), never anchored here,
-- and Bar.HeaderHeight adds TEST_STRIP.HEIGHT above the icons, only while a strip is drawn (the bar
-- lays out from config, so it reads the published constant rather than the strip's measured height). Without the library there is none:
-- the title then says test mode (Bar.SetTitle), as the window's does.
--
-- THE LABELS (one per category, over its row) are HUD text (skinning-§6): face, size, flags and
-- shadow through S.HudFont from the Labels tab's font block, the face through S.Resolve (so Ignore
-- fonts draws the stored pick, never the client's font), the size through S.HudFontSize and the
-- flags From skin by default (S.FontFlags inside S.HudFont); the color is the class color, else the
-- skin's HUD label color (S.HudLabelColor) while *Use the skin's color* is on, else the swatch. A
-- skin change re-renders the bar (modules/Bar.lua), which draws them again.
--
-- CALLS (at call time): NS.Skin (Shell through NS.ApplySkin, and again for Show border's `noBorder`, Band, Header, CloseButton, BarBorder,
-- Resolve, Color, HudFont, HudFontSize, HudLabelColor), NS.SkinBandGeometry, NS.ResolveColor, NS.HeaderButtons, NS.MakeTestStrip,
-- NS.MakeFold, NS.ShowTitleTip, NS.HideTitleTip, NS.SetByPath, NS.OpenOptionsPanel.

local Bar = NS.Bar

local L = NS.L
local LAYERS = NS.Constants.LAYERS

local CONTROL = NS.HEADER.SIZE                          -- W.HEADER's 18 px mark
local TITLE_H_FALLBACK = 30                             -- Ka0s Default's title.height
local WHITE = "Interface\\Buttons\\WHITE8X8"
local SOLID = "Solid"

Bar.CONTROL = CONTROL

local function num(v, fallback) return NS.Secrets.UnsecretNumber(v, fallback) end
local function setting(path) return NS.GetSetting(path) end
local function locked() return setting("locked") == true end

-- ── the band ──────────────────────────────────────────────────────────────────────────────────

--- Where the band stands now: its inset from the bar's top and its height. The library's rule while
--- it is loaded (NS.SkinBandGeometry), else the host holder's: 1 in and `title.height` high.
--- @return number inset, number height
function Bar.BandGeometry()
    if NS.SkinBandGeometry then return NS.SkinBandGeometry() end
    return 1, num(NS.Skin.Token("title.height"), TITLE_H_FALLBACK)
end

--- The height above the icons: the header band, and the test strip under it while it shows.
--- @param strip boolean|nil
--- @return number
function Bar.HeaderHeight(strip)
    local inset, h = Bar.BandGeometry()
    local top = inset + h
    if strip then top = top + NS.TEST_STRIP_HEIGHT end
    return top
end

--- The bar's title band: the library's (S.Band on the chrome), else the host's holder. Answers it and
--- whether it is the library's.
local function bandOf(f)
    local band = NS.Skin.Band(f.chrome)
    if band then return band, true end
    if not f.hostBand then
        local _, h = Bar.BandGeometry()
        local b = CreateFrame("Frame", nil, f)
        b:SetPoint("TOPLEFT", f, "TOPLEFT", 1, -1)
        b:SetPoint("TOPRIGHT", f, "TOPRIGHT", -1, -1)
        b:SetHeight(h)
        b:EnableMouse(false)
        f.hostBand = b
    end
    return f.hostBand, false
end

--- The band the header and the strip stand on, for the suites.
--- @return table|nil
function Bar.Band()
    local f = Bar.Frame()
    return f and (bandOf(f)) or nil
end

-- ── the controls ──────────────────────────────────────────────────────────────────────────────

--- Whether the bar is folded to its band: the profile's `bar.folded`, read only while the bar has a
--- fold (the library's), so a stored fold never strands a bar that has no mark to expand it.
--- @return boolean
function Bar.Folded()
    local f = Bar.Frame()
    return f ~= nil and f.fold ~= nil and setting("bar.folded") == true
end

--- The fold (see the header), once, before the marks: the body is the row frames, which
--- modules/Bar.lua's ensureFrame adds to `f.foldBody` as it makes them.
local function buildFold(f)
    f.foldBody = {}
    f.fold = NS.MakeFold(f, {
        resize = false,
        body = f.foldBody,
        get = function() return setting("bar.folded") == true end,
        set = function(_, down) NS.SetByPath("bar.folded", down) end,
        -- Every lay-out re-lays the bar: a write from elsewhere leaves the fold's own record behind.
        onFold = function() Bar.Refresh() end,
    })
end

--- The minimize mark's face for `folded`, turned only when it differs (the marks are not rebuilt).
--- @param folded boolean
function Bar.SetFoldFace(folded)
    local f = Bar.Frame()
    local mark = f and f.minimize
    if not (mark and type(mark.GetMinimized) == "function") then return end
    if mark:GetMinimized() ~= (folded == true) then mark:SetMinimized(folded == true) end
end

--- The marks (AD-86-OR, MIN-OR): lock · minimize · settings · close, made on `header` and laid on the
--- band by placeHeader. The lock carries its title as its `tip` (`__tip`, as every mark does) and keeps
--- its two-line tooltip, hooked over the strip's own one-line tip and hover paint. The minimize mark is
--- the library's, given the fold; none without it.
local function marks(f, header)
    local hb = NS.HeaderButtons(header, {
        frame = f, place = false,
        close = function() Bar.Close() end,
        settings = function() NS.OpenOptionsPanel("bar") end,
        settingsTip = L["Open settings"],
        minimize = f.fold and { fold = f.fold, tip = L["Minimize window"], expandTip = L["Expand window"] } or nil,
        extras = { { key = "lock", icon = locked() and "lock" or "unlock",
                     tip = L["Lock or unlock the outfit bar"],
                     onClick = function() NS.SetByPath("locked", not locked()) end } },
    })
    f.close, f.settingsButton, f.lock, f.minimize = hb.close, hb.settings, hb.extras.lock, hb.minimize
    if f.lock then
        f.lock:HookScript("OnEnter", function(self)
            NS.ShowTitleTip(self, L["Lock or unlock the outfit bar"],
                L["The same switch as Lock frame on the General page > Master controls."])
        end)
        f.lock:HookScript("OnLeave", function(self) NS.HideTitleTip(self) end)
    end
    -- Hooked, so each mark's own hover paint stays: the bar keeps full alpha under every mark.
    for _, b in ipairs({ f.close or false, f.settingsButton or false, f.lock or false, f.minimize or false }) do
        if b then
            b:HookScript("OnEnter", function() Bar.HoverIn() end)
            b:HookScript("OnLeave", function() Bar.HoverOut() end)
        end
    end
end

--- The drag strip: drag to move (refused while locked), right-click for the bar's settings.
local function dragStrip(f, parent)
    local d = CreateFrame("Frame", nil, parent)
    d:EnableMouse(true)
    d:RegisterForDrag("LeftButton")
    d:SetScript("OnDragStart", function() if not locked() then f:StartMoving() end end)
    d:SetScript("OnDragStop", function()
        f:StopMovingOrSizing()
        Bar.SavePosition()
    end)
    d:SetScript("OnMouseUp", function(_, button)
        if button == "RightButton" then NS.OpenOptionsPanel("bar") end
    end)
    d:SetScript("OnEnter", function(self)
        Bar.HoverIn()
        NS.ShowTitleTip(self, L["Outfit bar"], L["Drag to move. Right-click for bar settings."])
    end)
    d:SetScript("OnLeave", function(self)
        NS.HideTitleTip(self)
        Bar.HoverOut()
    end)
    return d
end

--- Lay the title, the marks and the drag strip on the band: S.Header while the library lays the
--- band (recorded, so a skin switch lays them again), else the same anchors set once by hand. The
--- marks' offsets are the strip's (`f.headerButtons.right`, outermost first); the drag strip stops
--- 2 px short of the innermost.
local function placeHeader(f)
    local band, fromLib = bandOf(f)
    local right, reach = {}, NS.HEADER.PAD
    for _, e in ipairs(f.headerButtons.right) do
        right[#right + 1] = { frame = e.frame, width = CONTROL, x = e.x }
        reach = e.x + CONTROL
        if not fromLib then
            e.frame:ClearAllPoints()
            e.frame:SetPoint("RIGHT", band, "RIGHT", -e.x, 0)
        end
    end
    reach = reach + 2
    f.drag:ClearAllPoints()
    f.drag:SetPoint("TOPLEFT", band, "TOPLEFT", 0, 0)
    f.drag:SetPoint("BOTTOMRIGHT", band, "BOTTOMRIGHT", -reach, 0)
    if fromLib then
        NS.Skin.Header(f.chrome, { title = f.title, align = "LEFT", right = right })
        return
    end
    f.title:ClearAllPoints()
    f.title:SetPoint("LEFT", band, "LEFT", 8, 0)
    f.title:SetPoint("RIGHT", f.drag, "RIGHT", -4, 0)
    f.title:SetJustifyH("LEFT")
end

-- ── build ─────────────────────────────────────────────────────────────────────────────────────

--- The chrome, the plate and the header on container `f`, once (modules/Bar.lua's ensureFrame).
--- @param f table the bar
function Bar.BuildChrome(f)
    local base = num(f:GetFrameLevel(), 0)
    f.chrome = CreateFrame("Frame", nil, f, "BackdropTemplate")
    f.chrome:SetAllPoints(f)
    f.plate = CreateFrame("Frame", nil, f, "BackdropTemplate")
    f.plate:SetAllPoints(f)
    f.plate:Hide()
    local header = CreateFrame("Frame", nil, f)
    header:SetAllPoints(f)
    header:SetFrameLevel(base + LAYERS.LEVEL.HANDLE)
    f.header = header
    f.title = header:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    f.title:SetText(L["Outfits"])
    -- Shell paints `frame.title` in the skin's title face and color.
    f.chrome.title = f.title
    NS.ApplySkin(f.chrome)
    buildFold(f)
    marks(f, header)
    f.drag = dragStrip(f, header)
    placeHeader(f)
    Bar.SetLockIcon(locked())
end

--- The lock control's art: closed while the Master lock is on.
--- @param on boolean
function Bar.SetLockIcon(on)
    local f = Bar.Frame()
    if not (f and f.lock and f.lock.icon) then return end
    f.lock.icon:SetTexture(NS.Icon(on and "lock" or "unlock"))
end

--- The test strip, built the first time test mode shows the bar, docked under the band by the
--- library (`dock = "title"`, the band as the title bar: AD-88-OR), which places it again whenever
--- the band shows, hides or changes size (a skin switch re-lays it). The bar never anchors it.
--- @return table|nil
function Bar.EnsureStrip()
    local f = Bar.Frame()
    if f.strip == nil then
        local strip = NS.MakeTestStrip(f, L["Test mode: sample outfits. Nothing is equipped or saved"],
            { dock = "title", titleBar = (bandOf(f)) })
        f.strip = strip or false
        if strip then strip:SetFrameLevel(num(f:GetFrameLevel(), 0) + LAYERS.LEVEL.MARKER) end
    end
    return f.strip or nil
end

--- The header's title: the test-mode word while `testWord` (test mode with no strip drawn, the
--- library absent: preview-mode's one marker per mode), else the bar's name.
--- @param testWord boolean
function Bar.SetTitle(testWord)
    local f = Bar.Frame()
    if f and f.title then f.title:SetText(testWord and L["Outfits (test mode)"] or L["Outfits"]) end
end

-- ── the labels ────────────────────────────────────────────────────────────────────────────────

local LABEL = "bar.labels."
local LABEL_LEADING = 4   -- the label line's height over its drawn size

--- Whether the bar draws its outfits as one group (the Layout tab's Grouping, smoke round 3 E9).
--- @return boolean
function Bar.Collapsed() return setting("bar.layout.mode") == "collapsed" end

--- Whether the category labels show: never while the bar is Collapsed.
--- @return boolean
function Bar.LabelsShown() return not Bar.Collapsed() and setting(LABEL .. "show") ~= false end

local function labelFromSkin() return setting(LABEL .. "fontFromSkin") ~= false end

local function labelSize()
    return NS.Skin.HudFontSize(setting(LABEL .. "fontSize"), labelFromSkin())
end

--- The label line's height (0 with the labels off), from the size the label draws at.
--- @return number
function Bar.LabelHeight()
    if not Bar.LabelsShown() then return 0 end
    return math.ceil(num(labelSize(), 11)) + LABEL_LEADING
end

--- The face's path through the seam (skinning-§6): S.Resolve answers the skin's `hud.font` while
--- the labels follow it, and the stored pick while they do not or while the owner ignores fonts. nil
--- (no answer, or a key LibSharedMedia does not hold) leaves S.HudFont its own fallback.
local function labelFace()
    local S = NS.Skin
    local key = S.Resolve("hud.font", setting(LABEL .. "font"), labelFromSkin())
    if type(key) ~= "string" or key == S.FROM_SKIN then return nil end
    local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
    return LSM and LSM.Fetch and LSM:Fetch("font", key, true) or nil
end

--- The label color: the class color, else the skin's HUD label color while it follows the skin,
--- else the swatch.
local function labelColor()
    local class = setting(LABEL .. "useClassColorFont") == true
    if not class and setting(LABEL .. "fontColorFromSkin") ~= false then
        local r, g, b, a = NS.Skin.HudLabelColor()
        if r ~= nil then return r, g, b, a or 1 end
    end
    return NS.ResolveColor(setting(LABEL .. "fontColor"), class)
end

--- Draw `text` on label `fs` in the Labels tab's look.
--- @param fs table a FontString
--- @param text string
function Bar.StyleLabel(fs, text)
    NS.Skin.HudFont(fs, {
        face = labelFace(), size = labelSize(), flags = setting(LABEL .. "fontFlags"),
        shadow = setting(LABEL .. "fontShadow") == true,
        shadowFromSkin = setting(LABEL .. "fontShadowFromSkin") ~= false,
    })
    fs:SetTextColor(labelColor())
    fs:SetText(text)
end

-- ── the background and the border ─────────────────────────────────────────────────────────────

do
    local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
    -- The flat edge, under AuraMaster's and Drop Watcher's name (the first registration wins).
    if LSM and LSM.Register then LSM:Register("border", SOLID, WHITE) end
end

--- A border style's texture: LibSharedMedia's, else the flat edge for Solid; nil for None.
--- @param style string|nil
--- @return string|nil
function Bar.BorderFile(style)
    if style == nil or style == "None" then return nil end
    local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
    local path = LSM and LSM.Fetch and LSM:Fetch("border", style, true)
    return path or WHITE
end

--- A border color as drawn: the class color, else the skin's `token` while `fromSkin`, else the
--- stored swatch (NS.ResolveColor's ladder with the skin's rung).
--- @return number r, number g, number b, number a
function Bar.EdgeColor(prefix, token)
    local stored = setting(prefix .. "borderColor")
    local class = setting(prefix .. "useClassColorBorder") == true
    if not class and setting(prefix .. "borderColorFromSkin") == true then
        local r, g, b, a = NS.Skin.Color(token)
        if r ~= nil then return r, g, b, a or 1 end
    end
    return NS.ResolveColor(stored, class)
end

--- The Border block under `prefix` through S.BarBorder (skinning-§6): while its companion is on, a
--- skin's real bar style wins (its style and thickness, show true, Show border not read), and a skin's
--- None hands back the player's three; with the companion off, the player's three. The stored switch
--- is never gated on ahead of the call (smoke round 3 E7, the owner's ruling: follow the standard).
--- @return string|nil style, boolean|nil show, number|nil size
local function barBorder(prefix)
    return NS.Skin.BarBorder(setting(prefix .. "borderStyle"),
        setting(prefix .. "borderShow") ~= false, setting(prefix .. "borderSize"),
        setting(prefix .. "borderStyleFromSkin") == true)
end

--- The Border block under `prefix` as the plate draws it: show, style and thickness.
--- @return boolean show, string|nil style, number size
local function frameBorder(prefix)
    local style, show, size = barBorder(prefix)
    return show ~= false and style ~= nil and style ~= "None", style, math.max(num(size, 1), 1)
end

--- The plate: the Background color (or the class color) under the Border block's edge.
local function paintPlate(plate)
    local show, style, size = frameBorder("bar.frame.")
    local edge = show and Bar.BorderFile(style) or nil
    local inset = edge and size or 0
    plate:SetBackdrop({ bgFile = WHITE, edgeFile = edge, edgeSize = edge and size or nil,
        insets = { left = inset, right = inset, top = inset, bottom = inset } })
    plate:SetBackdropColor(NS.ResolveColor(setting("bar.bgColor"), setting("bar.useClassColorBg") == true))
    if edge then plate:SetBackdropBorderColor(Bar.EdgeColor("bar.frame.", "bar.border")) end
end

--- The chrome's edge: the skin's window edge while S.BarBorder answers show (a skin's real bar style
--- with *Use the skin's border* on, else Show border), none otherwise (skinning-§6; smoke round 3 E7).
--- The answer moves with the skin, and PaintChrome runs on every skin switch. S.Shell records the opts
--- and replays them on a switch; it is called again only when the answer moves.
local function chromeBorder(f)
    local _, show = barBorder("bar.frame.")
    local noBorder = show == false
    if f.chromeNoBorder == noBorder then return end
    f.chromeNoBorder = noBorder
    NS.Skin.Shell(f.chrome, { noBorder = noBorder })
end

--- Show the one background layer the settings ask for and paint it: the plate's colors and edge, or
--- the chrome's edge on or off.
--- @param f table the bar
function Bar.PaintChrome(f)
    local skin = setting("bar.bgFromSkin") ~= false
    f.chrome:SetShown(skin)
    f.plate:SetShown(not skin)
    if skin then chromeBorder(f) else paintPlate(f.plate) end
end
