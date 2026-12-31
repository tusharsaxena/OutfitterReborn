-- tests/test_settings.lua — the settings panel: page registration and order, the General tabs, the
-- composed Master controls, the global reset's wording, the H21 comment and the landing page (design
-- §4.2). P3 C12 pinned the scaffold; P4.23 adds the Behavior and Tooltips tabs, the Outfit Bar page and
-- the final order General → Outfit Bar → Profiles (design §9.3). The settings rework 2026-12-09 folds
-- Tooltips into Behavior as its first subsection and moves Worn outfit highlight to Icons; the strip
-- cases pin each page's tabs and subsection runs.
--
-- The flyout and tooltip reactions reach modules that have landed (QuickSlots, Tooltips, Compare);
-- the Delete all act reaches NS.Popups, which lands in P4.21, so it runs against a recorded fake
-- (design §12, the fake rule), as each reaction does here so the call is what the case asserts.

local T = _G.OUTFITTERREBORN_TEST
local spy = dofile(T.root .. "/tests/spy.lua")
local NS = T.NS
local test, assertEqual, assertTrue, assertNil = T.test, T.assertEqual, T.assertTrue, T.assertNil

local function readFile(rel)
    local f = assert(io.open(T.root .. "/" .. rel, "rb"))
    local s = f:read("*a")
    f:close()
    return (s:gsub("\r", ""))
end

test("settings: the parent category registers eagerly and every page body renders quietly", function()
    local inst = T.load()
    local M = inst.mocks
    assertTrue(M.__mainPanel ~= nil, "the parent category registered at OnInitialize")
    for _, name in ipairs({ "General", "Outfit Bar", "Outfit Window", "Profiles" }) do
        assertTrue(M.__subcategories[name] ~= nil, name .. " is not registered")
    end
    M.__resetPrinted()
    M.__mainPanel:__fire("OnShow")
    M.__subcategories["General"]:__fire("OnShow")
    M.__subcategories["Outfit Bar"]:__fire("OnShow")
    M.__subcategories["Outfit Window"]:__fire("OnShow")
    M.__subcategories["Profiles"]:__fire("OnShow")
    assertEqual(#M.__printed(), 0, "a render printed: " .. tostring(M.__printed()[1]))
end)

test("settings: the pages register General first, then Outfit Bar, Outfit Window, and Profiles last", function()
    local inst = T.load()
    local order = {}
    for _, ctx in ipairs(inst.NS.Helpers.__pages()) do order[#order + 1] = ctx.pageKey or ctx.key end
    -- red under: settings\OutfitBar.lua or settings\OutfitWindow.lua listed after settings\Profiles.lua
    -- in the TOC.
    assertEqual(table.concat(order, ","), "general,bar,window,profiles")
end)

test("settings: General's tabs are Master controls, Behavior, Window, Skin, then Keybindings last", function()
    -- options-ui-§13/§20: the schema tabs in first-appearance order, the host Keybindings tab last.
    -- The skin rows' group is the library's Skin tab's key ("Appearance"), so the tab takes its place.
    local seen, tabs = {}, {}
    for _, r in ipairs(NS.SchemaForPage("general")) do
        if not seen[r.group] then seen[r.group] = true; tabs[#tabs + 1] = r.group end
    end
    -- red under: the Behavior rows registered after the skin rows, or a Tooltips group of its own; the
    -- Window tab (FF-2, LibKa0s#98) after Skin, or missing.
    assertEqual(table.concat(tabs, "|"), NS.Helpers.MASTER_GROUP .. "|Behavior|Window|Appearance",
        "Keybindings is a host tab, not a schema one")
    local tab = NS.Helpers.KeybindingsTab({ bindings = {} })
    assertEqual(tab.key, "Keybindings")
    assertEqual(tab.before, nil, "with no `before` it is the strip's last")
end)

test("settings: Master controls is composed by the library, with the bar's notes", function()
    -- anti-patterns #68: the canonical block from H.MasterControls, never hand-built.
    local scale = NS.FindSchemaRow("scale")
    assertTrue(scale.tooltip:find("Applies to the outfit bar. The outfit window has its own scale on Outfit Window > Character sheet.", 1, true) ~= nil,
        "the scale note: " .. tostring(scale.tooltip))
    local locked = NS.FindSchemaRow("locked")
    assertTrue(locked.tooltip:find("Locks the outfit bar.", 1, true) ~= nil, "the lock note")
    assertEqual(NS.FindSchemaRow("alpha").default, NS.defaults.profile.alpha, "Master opacity is not omitted")
    assertEqual(NS.FindSchemaRow("state.debugConsole").sessionOnly, true)
end)

test("settings: the composer's Test mode row declares default = false, so Reset all ends test mode", function()
    -- OptionsComposeMaster minor 2 (LibKa0s v1.130.0, G-11): the row as composed, before
    -- settings/General.lua binds it. red under: minor 1 (no default; S.ApplyDefault restores nothing).
    local rows = NS.Helpers.MasterControls({ page = "general", addonName = NS.BRAND, testModePath = "state.testMode",
        onResetPosition = function() end, onResetAll = function() end })
    local found
    for _, r in ipairs(rows) do if r.path == "state.testMode" then found = r end end
    assertTrue(found ~= nil, "no Test mode row")
    assertEqual(found.default, false)
    assertEqual(found.sessionOnly, true)
    assertEqual(NS.FindSchemaRow("state.testMode").default, false, "the registered row")
end)

-- ── Behavior (design §4.2, settings rework 2026-12-09) ─────────────────────────────────────────

--- A page's strip as the renderer draws it: each tab (its group) in order, with its subsection runs in
--- brackets. A subgroup that comes back after another is listed twice, as its heading would be drawn.
local function strip(page)
    local tabs, lastSub = {}, nil
    for _, r in ipairs(NS.SchemaForPage(page)) do
        local tab = tabs[#tabs]
        if not tab or tab.group ~= r.group then
            tab = { group = r.group, runs = {} }
            tabs[#tabs + 1] = tab
            lastSub = nil
        end
        if r.subgroup and r.subgroup ~= lastSub then tab.runs[#tab.runs + 1] = r.subgroup; lastSub = r.subgroup end
    end
    local out = {}
    for _, t in ipairs(tabs) do
        out[#out + 1] = t.group .. (#t.runs > 0 and ("[" .. table.concat(t.runs, ",") .. "]") or "")
    end
    return table.concat(out, "|")
end

--- The `path=subgroup` list of one General tab, in panel order.
local function tabRows(group)
    local out = {}
    for _, r in ipairs(NS.SchemaForPage("general")) do
        if r.group == group then out[#out + 1] = r.path .. "=" .. tostring(r.subgroup) end
    end
    return table.concat(out, ",")
end

test("settings: Behavior holds the item tooltips, then the outfit changes", function()
    -- red under: quickSlots.enabled left on General (it is Outfit Window > Character sheet > Item flyouts).
    assertEqual(tabRows("Behavior"), "tooltip.usedBy=Tooltips,tooltip.compare=Tooltips,"
        .. "auto.enabled=Outfit changes,equip.muteSounds=Outfit changes,"
        .. "equip.showErrors=Outfit changes,equip.announceKeys=Outfit changes")
    assertEqual(NS.FindSchemaRow("tooltip.usedBy").label, "Show which outfits use an item")
    assertEqual(NS.FindSchemaRow("tooltip.compare").label, "Compare items with your outfits")
    assertEqual(NS.FindSchemaRow("auto.enabled").label, "Switch outfits automatically")
    assertEqual(NS.FindSchemaRow("equip.muteSounds").label, "Mute sounds while changing outfits")
    assertEqual(NS.FindSchemaRow("equip.showErrors").label, "Show equip errors")
    assertEqual(NS.FindSchemaRow("equip.announceKeys").label, "Announce outfits worn by key binding")
    -- options-ui-§35: a label is 40 characters at most, and §32: a tooltip says what really happens
    -- (settings review 2026-12-30, D-3).
    -- red under: the two 41-character labels, or the old tooltips.
    for _, path in ipairs({ "equip.muteSounds", "equip.announceKeys" }) do
        assertTrue(#NS.FindSchemaRow(path).label <= 40, path .. ": a label over 40 characters")
    end
    assertEqual(NS.FindSchemaRow("equip.muteSounds").tooltip,
        "Turns the game's sound effects off during an outfit change and back on after it. Default: on.")
    assertTrue(NS.FindSchemaRow("tooltip.compare").tooltip:find("While you hold the item comparison key", 1, true) == 1,
        "the compare tooltip leaves out the key")
    assertTrue(NS.FindSchemaRow("auto.enabled").tooltip:find("Turning this off stops every trigger", 1, true) ~= nil)
    -- The binder's SETTINGS_CHANGED handler is auto.enabled's one route (design §6.9).
    -- red under: an onChange on the auto.enabled row.
    assertNil(NS.FindSchemaRow("auto.enabled").onChange, "auto.enabled takes no onChange")
end)

test("settings: General's strip draws Behavior's Tooltips before Outfit changes, each heading once", function()
    -- options-ui-§7: the Delete all act follows the tab's last row, so Outfit changes must come last
    -- for the act to read under the outfit subject, not under the item tooltips (rework P6).
    -- red under: the tooltip rows declared after the Outfit changes rows in settings/General.lua.
    assertEqual(strip("general"), NS.Helpers.MASTER_GROUP .. "|Behavior[Tooltips,Outfit changes]|Window|Appearance")
end)

test("settings: the flyout and tooltip rows react through their modules", function()
    local inst = T.load()
    local NSi = inst.NS
    local qs = T.fake(NSi, "QuickSlots", { SetEnabled = true })
    local tips = T.fake(NSi, "Tooltips", { Refresh = true })
    local cmp = T.fake(NSi, "Compare", { Refresh = true })
    assertTrue(NSi.SetByPath("quickSlots.enabled", false))
    assertTrue(NSi.SetByPath("tooltip.usedBy", false))
    assertTrue(NSi.SetByPath("tooltip.compare", false))
    -- red under: the quickSlots.enabled row without its onChange.
    assertEqual(qs.__count("SetEnabled"), 1)
    assertEqual(qs.__calls[1][2], false, "SetEnabled takes the new value")
    -- red under: either tooltip row without its onChange.
    assertEqual(tips.__count("Refresh"), 1)
    assertEqual(cmp.__count("Refresh"), 1)
    assertEqual(NSi.db.profile.tooltip.compare, false)
end)

test("settings: Delete all outfits closes Behavior with no heading and asks through the popup", function()
    -- options-ui-§7: an act at a tab's end is appended through afterGroup, under no heading of its
    -- own. The hook fires after the group's last row, so the button is the tab's last control.
    local after = NS.GENERAL_AFTER_GROUP
    assertEqual(type(after["Behavior"]), "function")
    assertEqual(type(after[NS.Helpers.MASTER_GROUP]), "function", "the Master tail is still hooked")
    local H = NS.Helpers
    local pairs_, sections = {}, 0
    local savedPair, savedSection = H.InlineButtonPair, H.Section
    H.InlineButtonPair = function(_, left, right) pairs_[#pairs_ + 1] = { left, right } end
    H.Section = function() sections = sections + 1 end
    local ok, err = pcall(after["Behavior"], {})
    H.InlineButtonPair, H.Section = savedPair, savedSection
    assertTrue(ok, tostring(err))
    assertEqual(#pairs_, 1)
    -- red under: the act drawn under a Section heading.
    assertEqual(sections, 0, "the act carries no heading")
    local btn = pairs_[1][1]
    assertEqual(btn.text, "Delete all outfits\226\128\166")
    assertNil(pairs_[1][2], "one button, alone on its line")
    spy(NS, "Popups", { "ShowDeleteAll" }, function(popups)
        btn.onClick()
        -- red under: an onClick that calls NS.Outfits.DeleteAll directly, unconfirmed.
        assertEqual(popups.__count("ShowDeleteAll"), 1)
    end)
    T.mocks.StaticPopup_Hide("OUTFITTERREBORN_DELETE_ALL")
end)

test("settings: every drawn row's tooltip says its real default, before its fixed endings", function()
    -- options-ui-§32 (settings review 2026-12-30, D-7). The library adds the sentence to a row it
    -- composes; this addon types its own. Its words come from the row's default, so they are the measure.
    local inst = T.load()
    local lib, typed = inst.mocks.LibStub("LibKa0s-Options-1.0"), 0
    for _, page in ipairs({ "general", "bar", "window" }) do
        for _, r in ipairs(inst.NS.SchemaForPage(page)) do
            local icon = r.path == "outfits.defaultIcon"   -- drawn by the List tab's icon chooser
            if r.tooltip and r.type ~= "color" and (icon or not r.skipRender) then
                -- An icon's number means nothing to a player.
                local want = icon and "Default: a chest armor icon." or lib.__defaultSentence(r)
                local body = lib.__withDefault(r, r.tooltip)
                -- red under: a tooltip with no default, or one that does not match defaults/Profile.lua.
                local at, stop = body:find(want, 1, true)
                assertTrue(at ~= nil, r.path .. " does not say " .. want)
                assertNil(body:find("Default: ", stop, true), r.path .. " says it twice")
                if r.tooltip:find("Default: ", 1, true) then
                    typed = typed + 1
                    local rest = body:sub(stop + 1)
                    -- red under: the sentence typed after a "Needs ..." or "Multiplied by ..." ending.
                    assertTrue(rest == "" or rest:find("^ Needs ") ~= nil or rest:find("^ Multiplied by ") ~= nil,
                        r.path .. ": text after the default: " .. rest)
                end
            end
        end
    end
    -- The review's 35 rows and D-1's two.
    assertEqual(typed, 37)
end)

-- ── Outfit Bar (design §4.2) ──────────────────────────────────────────────────────────────────

test("settings: the Outfit Bar page's tabs and rows, the position and folded rows never drawn", function()
    local out = {}
    for _, r in ipairs(NS.SchemaForPage("bar")) do out[#out + 1] = (r.path or "(" .. r.type .. ")") .. "=" .. r.group end
    -- red under: a layout row registered on the General tab
    assertEqual(table.concat(out, ","), "bar.shown=General,"
        .. "bar.combatAlpha=General,bar.position=General,bar.folded=General,"
        .. "bar.layout.mode=Layout,bar.vertical=Layout,bar.layout.perLine=Layout,bar.layout.growH=Layout,bar.layout.growV=Layout,"
        .. "bar.layout.padding=Layout,bar.layout.spacing=Layout,"
        .. "bar.icons.size=Icons,bar.worn.style=Icons,bar.icons.borderShow=Icons,bar.icons.borderStyle=Icons,bar.icons.borderSize=Icons,"
        .. "bar.icons.borderColor=Icons,bar.icons.useClassColorBorder=Icons,bar.icons.borderStyleFromSkin=Icons,"
        .. "bar.icons.borderColorFromSkin=Icons,"
        .. "(note)=Labels,bar.labels.show=Labels,bar.labels.font=Labels,bar.labels.fontSize=Labels,bar.labels.fontColor=Labels,"
        .. "bar.labels.useClassColorFont=Labels,bar.labels.fontFlags=Labels,bar.labels.fontShadow=Labels,"
        .. "bar.labels.fontFromSkin=Labels,bar.labels.fontColorFromSkin=Labels,bar.labels.fontShadowFromSkin=Labels,"
        .. "bar.bgColor=Frame,bar.useClassColorBg=Frame,bar.bgFromSkin=Frame,"
        .. "bar.frame.borderShow=Frame,bar.frame.borderStyle=Frame,bar.frame.borderSize=Frame,"
        .. "bar.frame.borderColor=Frame,bar.frame.useClassColorBorder=Frame,bar.frame.borderStyleFromSkin=Frame,"
        .. "bar.frame.borderColorFromSkin=Frame")
    -- skinning-§6: every color's companion, default on, in the row and in the defaults tree.
    for _, path in ipairs({ "bar.bgFromSkin", "bar.frame.borderStyleFromSkin", "bar.frame.borderColorFromSkin",
                            "bar.icons.borderStyleFromSkin", "bar.icons.borderColorFromSkin",
                            "bar.labels.fontFromSkin", "bar.labels.fontColorFromSkin", "bar.labels.fontShadowFromSkin" }) do
        assertEqual(NS.FindSchemaRow(path).default, true, path .. " row default")
        assertEqual(NS.GetSetting(path), true, path)
    end
    -- options-ui-§21: the composed rows carry the library's words, the companions after them ours.
    assertEqual(NS.FindSchemaRow("bar.frame.borderStyle").composed, true)
    assertEqual(NS.FindSchemaRow("bar.bgColor").composed, true)
    assertNil(NS.FindSchemaRow("bar.bgFromSkin").composed)
    assertNil(NS.FindSchemaRow("bar.frame.borderColorFromSkin").composed)
    assertEqual(NS.FindSchemaRow("bar.bgFromSkin").label, "Use the skin's background")
    local worn = NS.FindSchemaRow("bar.worn.style")
    assertEqual(worn.label, "Worn outfit highlight")
    assertTrue(worn.values.mark and worn.values.border and worn.values.both and worn.values.none, "the four styles")
    -- The label font block: From skin flags, its rows dimmed while the labels are off, never the swatch.
    assertEqual(NS.FindSchemaRow("bar.labels.fontFlags").default, "@skin")
    NS.db.profile.bar.labels.show = false
    assertTrue(NS.FindSchemaRow("bar.labels.fontSize").disabledIf(), "the size dims with the labels off")
    assertTrue(NS.FindSchemaRow("bar.labels.font").disabledIf(), "the face dims with the labels off")
    assertNil(NS.FindSchemaRow("bar.labels.fontColor").disabledIf, "the swatch is never grayed")
    NS.db.profile.bar.labels.show = true
    assertTrue(NS.FindSchemaRow("bar.labels.font").disabledIf(), "the face dims under Use the skin's font")
    NS.db.profile.bar.labels.fontFromSkin = false
    assertTrue(not NS.FindSchemaRow("bar.labels.font").disabledIf(), "the face is live with both off")
    NS.db.profile.bar.labels.fontFromSkin = true
    local function range(path, lo, hi, step)
        local r = NS.FindSchemaRow(path)
        assertTrue(r.min == lo and r.max == hi and r.step == step, path .. " range")
    end
    range("bar.layout.perLine", 0, 20, 1)
    range("bar.layout.padding", 0, 20, 1)
    range("bar.layout.spacing", 0, 20, 1)
    range("bar.icons.size", 16, 64, 1)
    assertEqual(NS.FindSchemaRow("bar.layout.perLine").label, "Maximum icons per line (0 = no limit)")
    for _, path in ipairs({ "bar.layout.growH", "bar.layout.growV" }) do
        local values = NS.FindSchemaRow(path).values
        assertEqual(values.auto, "Automatic", path)
    end
    assertEqual(NS.FindSchemaRow("bar.layout.growH").values.left, "Left")
    assertEqual(NS.FindSchemaRow("bar.layout.growV").values.up, "Up")
    assertEqual(NS.FindSchemaRow("bar.shown").label, "Show outfit bar")
    -- options-ui-§33's names, and a tooltip true in both groupings (settings review 2026-12-30, D-5).
    -- red under: "Grow horizontally"/"Grow vertically", or "One column per category."
    assertEqual(NS.FindSchemaRow("bar.layout.growH").label, "Horizontal growth direction")
    assertEqual(NS.FindSchemaRow("bar.layout.growV").label, "Vertical growth direction")
    assertEqual(NS.FindSchemaRow("bar.vertical").tooltip, "Draws each category as a column instead of a row. "
        .. "With Grouping at Collapsed, the single group is a column. Default: off.")
    local ca = NS.FindSchemaRow("bar.combatAlpha")
    assertEqual(ca.label, "Opacity in combat (%)")
    -- options-ui-§15: no "hide in combat" of the bar's own; the row points at General visibility.
    -- red under: a tooltip that does not end with the Multiplied-by sentence (options-ui-§21).
    assertEqual(ca.tooltip, "Opacity of the outfit bar in combat. To hide it in combat instead, set General visibility on the General page > Master controls. Default: 100%. Multiplied by Master opacity on the General page > Master controls.")
    assertTrue(ca.min == 0 and ca.max == 1 and ca.step == 0.05 and ca.isPercent == true, "the 0..1 percent slider")
    -- red under: the position row without skipRender (the panel would draw a text box for it).
    assertEqual(NS.FindSchemaRow("bar.position").skipRender, true)
    assertEqual(NS.FindSchemaRow("bar.position").label, "Outfit bar position")
    assertEqual(NS.BAR_PAGE.key, "bar")
    assertEqual(NS.BAR_PAGE.title, "Outfit Bar")
    assertEqual(NS.BAR_PAGE.panelName, "OutfitterRebornBarPanel")
    assertEqual(NS.BAR_PAGE.defaultsTooltip,
        "Restore every Outfit Bar setting on this profile to its default: whether it shows, its place, layout, icons, labels and frame.")
end)

test("settings: the Outfit Bar page's strip puts Worn outfit highlight under Icons > Size and highlight", function()
    -- options-ui-§7: the one-row Size subsection merged; the highlight changes each icon's look
    -- (modules/Bar_Buttons.lua), so it sits with the icons, not on General (rework P4, P5).
    -- red under: bar.worn.style left on General, or declared after the Border block.
    -- options-ui-§13: the first tab holds the bar's own switch, so it is General (settings review
    -- 2026-12-30, D-4).
    assertEqual(strip("bar"), "General|Layout|Icons[Size and highlight,Border]|Labels[Font]|Frame[Background,Border]")
    assertEqual(NS.FindSchemaRow("bar.worn.style").subgroup, "Size and highlight")
    assertEqual(NS.FindSchemaRow("bar.icons.size").subgroup, "Size and highlight")
end)

test("settings: the Outfit Bar page's Reset position writes the Master button's path, bar.position's default", function()
    local inst = T.load()
    local NS2 = inst.NS
    local hook = NS2.BAR_PAGE.afterGroup and NS2.BAR_PAGE.afterGroup["General"]
    assertTrue(type(hook) == "function", "a button after the General tab's rows")
    local spec
    local real = NS2.Helpers.InlineButtonPair
    NS2.Helpers.InlineButtonPair = function(_, a) spec = a end
    hook({})
    NS2.Helpers.InlineButtonPair = real
    assertEqual(spec.text, "Reset position")
    NS2.db.profile.windows.bar = { point = "BOTTOMRIGHT", x = -5, y = 5 }
    spec.onClick()
    -- red under: a page button with a position of its own (options-ui-§15's second switch)
    assertEqual(NS2.GetSetting("bar.position"), "TOPLEFT 200 -200")
end)

test("settings: the global reset confirms with options-ui-§12's one wording, verbatim", function()
    local inst = T.load()
    local d = inst.mocks.StaticPopupDialogs.OUTFITTERREBORN_RESET_ALL
    assertEqual(d.text, "Reset this profile to the addon's defaults? Everything you have configured or added in it "
        .. "is discarded \226\128\148 your other profiles are not affected.")
    assertEqual(d.button1, "Yes")
    assertEqual(d.button2, "No")
    assertTrue(d.timeout == 0 and d.whileDead == true and d.hideOnEscape == true)
end)

test("settings: accepting the reset restores the profile and says so", function()
    local inst = T.load()
    local NSi, M = inst.NS, inst.mocks
    NSi.SetByPath("visibility", "never")
    M.__resetPrinted()
    M.StaticPopupDialogs.OUTFITTERREBORN_RESET_ALL.OnAccept()
    assertEqual(NSi.GetSetting("visibility"), "always")
    local said = false
    for _, line in ipairs(M.__printed()) do
        if line:find("All settings reset to defaults.", 1, true) then said = true end
    end
    assertTrue(said, "the reset printed no line")
end)

test("settings: the H21 comment records why options are not split into LoadOnDemand", function()
    local text = readFile("settings/OptionsSetup.lua")
    assertTrue(text:find("Options stay in-addon: four subcategories, below options-ui-§4's five-subpanel threshold (DpsRace\n-- precedent).", 1, true) ~= nil,
        "the H21 comment is missing from settings/OptionsSetup.lua")
end)

test("settings: the landing page has the logo, one row per verb and the credits line", function()
    local L = NS.LANDING
    assertEqual(L.logo, NS.Constants.LOGO)
    assertEqual(L.sections[1].heading, "Slash Commands")
    assertEqual(#L.sections[1].rows(), #NS.COMMANDS)
    assertEqual(L.sections[2].rows()[1], "Originally created by John Stephen (mundocani). Maintained by "
        .. "aDd1kTeD2Ka0s, with thanks to Nulian and every earlier maintainer, tester and translator.")
    assertTrue(L.notes():find("equipment changes", 1, true) ~= nil, "the notes are the TOC's")
end)

test("settings: the Profiles page says outfits are per character, above AceDBOptions' controls", function()
    local inst = T.load()
    local M = inst.mocks
    M.__subcategories["Profiles"]:__fire("OnShow")
    local dialog = M.LibStub("AceConfigDialog-3.0")
    assertEqual(dialog.__lastOpen and dialog.__lastOpen.name, "OutfitterReborn-Profiles")
    local tbl = M.LibStub("AceConfig-3.0").__registered["OutfitterReborn-Profiles"]
    local note = tbl and tbl.args.outfitsNote
    assertTrue(note ~= nil, "no note row on the Profiles table")
    assertEqual(note.type, "description")
    assertEqual(note.order, 0, "the note leads the page")
    assertEqual(note.name, "Profiles hold settings only. Outfits belong to each character and are not changed "
        .. "by switching, copying or resetting a profile.")
end)

test("settings: the outfits note stays off AceDBOptions' shared table and every other addon's page", function()
    local inst = T.load()
    local M = inst.mocks
    M.__subcategories["Profiles"]:__fire("OnShow")
    local lib = M.LibStub("AceDBOptions-3.0")
    local other = lib:GetOptionsTable({})
    -- red under: the note written into the args table AceDBOptions hands every addon
    assertNil(other.args.outfitsNote, "the note leaked onto another addon's Profiles page")
    assertTrue(other.args.desc ~= nil, "the other addon keeps the library's own rows")
    lib:GetOptionsTable(inst.NS.db)
    local own = M.LibStub("AceConfig-3.0").__registered["OutfitterReborn-Profiles"]
    -- red under: the library's cached table registered, whose args the next GetOptionsTable puts back
    assertTrue(own.args.outfitsNote ~= nil, "this addon keeps its note")
    assertTrue(own.args.desc ~= nil, "above the library's own rows")
end)

test("settings: library absent, the addon still loads and the reset still lands", function()
    local inst = T.load{ libFiles = {} }
    local NSi = inst.NS
    assertTrue(NSi.SetByPath("enabled", false))
    NSi.Helpers.RestoreAllDefaults()
    assertEqual(NSi.GetSetting("enabled"), true, "the degraded reset restored the profile")
end)

test("settings: every Labels font row says it needs Show category labels", function()
    -- options-ui-§21 *Dependent rows*: the composer's `needs` (OptionsCompose minor 22, LibKa0s
    -- v1.130.0) on the FontGroup, the same tail on its two hand-written companions. red under: no
    -- `needs`, or an `extra` row left without the tail.
    local tail, n = " Needs " .. NS.L["Show category labels"] .. ".", 0
    for _, r in ipairs(NS.SchemaForPage("bar")) do
        if type(r.path) == "string" and r.path:find("^bar%.labels%.") and r.path ~= "bar.labels.show" then
            n = n + 1
            local tip = tostring(r.tooltip)
            assertEqual(tip:sub(-#tail), tail, r.path .. ": " .. tip)
        end
    end
    assertTrue(n >= 6, "the Labels font rows: " .. n)
end)

-- LibKa0s#168 (v1.148.0): a composed row's tooltip says its default, worked out at the hover. The
-- library adds nothing to words that already hold "Default: ", so this addon's own must not.
test("settings: a composed row's tooltip says its default once", function()
    -- red under: a default typed into a composed row's words, or a schema that rebuilds rows without defaultAfter
    local inst = T.load()
    local H, m = inst.NS.Helpers, inst.mocks
    local ctx = H.CreatePanel("ORDefaultLinePanel", "Default line", {})
    local function hover(path)
        local w = H.RenderField(ctx, inst.NS.FindSchemaRow(path), m.LibStub("AceGUI-3.0"):Create("SimpleGroup"), 0.5)
        local tip, said = m.GameTooltip, nil
        local saved = rawget(tip, "AddLine")
        rawset(tip, "AddLine", function(_, text) said = said or text end)
        w:__fire("OnEnter")
        rawset(tip, "AddLine", saved)
        return tostring(said)
    end
    for path, want in pairs({
        ["scale"] = "Default: 1.",
        ["bar.labels.fontSize"] = "Default: 11.",
        ["general.fadeIn"] = "Default: 0.2 seconds.",
        ["general.toolScale"] = "Default: 1.",
    }) do
        local said = hover(path)
        local _, n = said:gsub("Default: ", "")
        assertEqual(n, 1, path .. ": " .. said)
        assertTrue(said:find(want, 1, true) ~= nil, path .. ": " .. said)
    end
end)
