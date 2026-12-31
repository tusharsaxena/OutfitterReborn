# Outfitter Reborn: debug coverage, coverage and counts, 2026-12-31, third check

## Each flow against the output

| Flow | Trace | Report | Not covered |
|---|---|---|---|
| F1 | `[Init]`, `[Trigger]` | `identity`, `state` | nothing |
| F2 | `[Stack]` | `worn`, `outfits` | nothing |
| F3 | `[Equip]` | `equip` | nothing |
| F4 | `[Trigger]` | `outfits`, `bindings` | nothing |
| F5 | `[States]`, `[Zone]` | `state`, `zone` | nothing |
| F6 | `[Outfit]`, `[Set]` for an outfit's options | `outfits` | nothing |
| F7 | `[Stack]` | `worn` | nothing |
| F8 | `[EM]` | `outfits` | nothing |
| F9 | `[Dock]`, `[TIMING]` | `state`, `timing` | nothing |
| F10 | `[Bar]` | `state` | nothing |
| F11 | `[Set]` | `settings` | nothing |
| F12 | `[Set]` | `identity` | nothing |
| F13 | `[Opt]`, `[TIMING]` | `timing` | nothing |
| F14 | `[Lifecycle]`, `[Queue]`, `[Stack]` for keys | `identity`, `state` | nothing |
| F15 | `[Bank]` | none | nothing; a move is over at once, so it has no state to report |
| F16 | `[Pet]`, `[Trigger]`, `[Dock]` for ammo | none | nothing |
| F17 | `[Test]`, `[Cmd]`, `[Stack]` for a wrong name; `[Set]` for the scale that moves the bar | `state` | nothing |
| F18 | `[Skin]` | `settings` | left out on purpose, `docs/debug.md` |
| F19 | `[Outfit]` | none | nothing; a refusal leaves no state to report |
| F20 | `[Pet]`, `[Dock]` | none | nothing |

Safety: values reach the console through its secret-safe path. The few names put into a line's text first go through
`NS.SafeToString`, and only while logging is on. No line holds a BattleTag or message text.

## Bug reports tried

The same eight as before. The addon's five issues on GitHub are closed and none is new. The CurseForge journal holds no
comment on this addon.

| Report | From the log and the report today |
|---|---|
| "The weapon flyout is blocked in combat" (#4, closed) | Partly, as far as an addon can. The blocked click is the game's own message. The report now lists what the addon holds for combat, and `[Queue]` says when it was held and done. |
| "My riding outfit did not go on" | Yes. `[States]`, `[Trigger]` with the reason for doing nothing, `[Stack]` and `[Equip]` follow one another. |
| "It went on but one item did not change" | Yes. `[Equip]` names the item and the slot. |
| "My outfit changed by itself" | Yes. `[Stack]` says who asked, or that gear was changed by hand. |
| "An outfit disappeared" | Yes. `[Outfit]` or `[EM]` names it. |
| "The window or the bar is gone" | Yes. `[Dock]`, `[Bar]` and the report's `state` give the reason. |
| "I pressed Done and no outfit was made" | Yes. `[Outfit] new '...': refused (...)` gives the reason. |
| "The addon does nothing" | Yes. `[Lifecycle]` and `identity` say it is off and why; `[Trigger]` says when automatic changes are off. |

## The counts

Made headless, with the suite's fakes, by the first script below. They are not counts from the game. Every count is the
same as in the two earlier checks of 2026-12-31: the new lines come only with a refusal, and the session has none of those.

|  | Retail | WoW Forever | Retail, 2026-12-30 |
|---|---|---|---|
| Lines in a normal session (steps 1 to 3) | 171 | 171 | 58 |
| Of those, for 23 actions on outfits and gear (steps 2a to 2w) | 96 | 96 | 14 |
| Lines in a steady state of 100 passes: standing still, buff changes, zone texts and bags | 0 | 0 | 0 |
| 100 fights with nothing to equip | 200 | 200 | 0 |
| The same 100 passes with a *Falling* outfit, through one long fall | 0 | 0 | 100 |
| With a *Has Buff* outfit already on | 0 | 0 | 100 |
| With a *Spellcast* outfit off, casting other spells | 1 | 1 | 100 |
| A pet waiting 100 seconds for combat to end | 0, after 1 when it starts | the same | 100 |
| Lines in the report, sample data | 55, of 1200 allowed | 55 | 114 |
| Lines in the report, turned off | 54 | 54 | 114 |
| Lines written with logging off | 0 | 0 | 0 |
| Text the addon makes for a debug line with logging off | none | none | 7 calls |

Every one of the 23 action steps writes at least one line. A fight writes two, `combat on` and `combat off`: the owner
ruled that each state change is a line (DC-13), and each is a real change. The lines held from login until logging turns
on are put together by the library when they are held, once each (the three `string.format` calls at
`libs/LibKa0s/DebugLogGates.lua:141`). That is how the library's held form works.

The script prints every place that calls `tostring`, `string.format` or `table.concat` with logging off. The addon's own
are chat, labels, item keys or the settings check. The library's timer still builds its text first
(`03_FIX_LIST.md`, For LibKa0s).

**Not measured:** a drag, the item menus, the feign death and Spirit Regen triggers, and ammo in combat. Those were
read in the code. The suite's stand-in for the profile library does not report a deletion, so the script writes that one
line itself, and `tests/test_debug_coverage.lua` calls the real handler. The fakes run every waiting timer at once, so
step 2t shows a save that gives up; the suite covers the save that works. In game, Blizzard's own order of events can
differ.

**The refusals built since the second check**, played by the second script. With logging off it wrote nothing, and the
text made in those four files was chat text and the dialog's own, none of it for a debug line.

| Step | Lines before | Lines now |
|---|---|---|
| A new outfit with a name in use | 0 | 1, `[Outfit] new 'Healer': refused (That name is already used)` |
| A new outfit for an unknown stat | 0 | 1, `[Outfit] new 'Levels': refused (Unknown stat ID: GONE)` |
| An outfit renamed to a name in use | 0 | 1, `[Outfit] rename 'Tank' to 'Healer': refused (That name is already used)` |
| An item that cannot make an outfit dropped on the bar | 0 | 1, `[Outfit] item drop: refused (not equippable)` |
| An item with no information dropped on the bar | 0 | 1, `[Outfit] item drop: refused (no item information)` |
| The ammo slot with no ammo, WoW Forever | 0 | 1, `[Dock] ammo refused (none to list)` |
| An outfit worn whose companion pet is not in the journal | 2 | 3, with `[Pet] not summoned for 'Pet': no such pet in the journal` |
| 100 seconds with that outfit on | not played | 0 |

The *before* figures for the unknown stat, the rename and the item with no information were read in the code, which had
no debug line there. The others are what the new cases of `tests/test_debug_coverage.lua`, or the second check, got. That
check's own script did not show it for the dialog. Its stand-in for the name box did not keep the text, so that step
made an outfit instead of refusing one. The script below has a name box that does.

The gate with this bundle in place: 1853 passed, 0 failed, 84 skipped on Retail; 1881 passed, 0 failed, 56 skipped on WoW Forever;
luacheck 0 warnings, 0 errors; 31 performance budgets on Retail and 33 on WoW Forever, 0 over; no function above CCN 15;
the seed tool 17 passed.

## The measuring scripts

Save it outside the repository and run it from the addon's root:
`~/.claude/dev-copilot/bin/ka0s-bounded lua <file>`. `DUMP=1` prints every line, and `KA0S_KIT_CLIENT=forever` plays
WoW Forever.

```lua
-- Run from the addon's root: ka0s-bounded lua measure.lua. Counts come from the suite's fakes.
-- DUMP=1 prints every line. KA0S_KIT_CLIENT=forever plays WoW Forever.
local realFormat, realConcat, realTostring = string.format, table.concat, tostring
local sites, counting = {}, false
local SKIP_LIB = { "DebugLog", "LibKa0s/Slash.lua", "LibKa0s/Lifecycle.lua", "LibKa0s/Launcher.lua" }
local function callSite()
    for lvl = 4, 10 do
        local i = debug.getinfo(lvl, "Sl")
        if not i then return nil end
        local s = i.short_src
        if s:find("^%.?/?core/") or s:find("^%.?/?modules/") or s:find("^%.?/?settings/") then
            return (s:gsub("^%./", "")) .. ":" .. i.currentline
        end
        for _, l in ipairs(SKIP_LIB) do if s:find(l, 1, true) then return s .. ":" .. i.currentline end end
    end
end
local function note(what)
    if not counting then return end
    counting = false
    local where = callSite()
    if where then sites[what .. "  " .. where] = (sites[what .. "  " .. where] or 0) + 1 end
    counting = true
end
string.format = function(...) note("format"); return realFormat(...) end
table.concat = function(...) note("concat"); return realConcat(...) end
_G.tostring = function(...) note("tostring"); return realTostring(...) end

-- tests/run.lua's own loader, with the run itself left out.
local realDofile = dofile
dofile = function(p)
    local r = realDofile(p)
    if p:find("_kit/framework.lua", 1, true) then r.run = function() end end
    return r
end
realDofile("tests/run.lua")
dofile = realDofile
local T = _G.OUTFITTERREBORN_TEST
local FOREVER = os.getenv("KA0S_KIT_CLIENT") == "forever"
local ITEMS = realDofile("tests/fixtures/items.lua").db
local installPaint = realDofile("tests/_kit/mock_paint.lua")

local function session(logging, dump)
    local inst = T.load({ mutate = function(M) installPaint(M); M.__gear:load("geared") end })
    local NS, M = inst.NS, inst.mocks
    local W, G, D, O, St = M.__world, M.__gear, NS.DebugLog, NS.Outfits, NS.Stack
    local last, rows = 0, {}
    local function mark(name)
        local n = #D.buffer
        rows[#rows + 1] = { name, n - last }
        if dump then
            print("--- " .. name .. " (" .. (n - last) .. ")")
            for i = last + 1, n do print(D.buffer[i]) end
        end
        last = n
    end
    local function settle(s)
        for _ = 1, 4 do
            M.__now = M.__now + (s or 2)
            G:deliver()
            if M.__fireTimers() == 0 then break end
        end
        G:deliver()
    end
    local function snap(key) return NS.ItemInfo.Snapshot(NS.ItemInfo.FromLink(ITEMS[key].link)) end
    local function slash(line) NS.Slash.Route(line) end
    local function outfit(name, key, slot, trigger, params)
        local id = O.Create(name, { [slot] = snap(key) }, { trigger = trigger })
        if params then O.Get(id).triggerParams = { [trigger] = params }; NS.TriggerBinder.Bind(id) end
        return id
    end

    M.__now = 100
    M.__fire("PLAYER_ENTERING_WORLD"); settle()
    if logging then slash("/or debug on"); D:SetEnabled(true) end
    mark("1 login, then debug on")

    local tank = outfit("Tank", "greatsword", "MainHandSlot")
    local gone = O.Create("Lost Helm", { HeadSlot = { id = 999999, name = "Lost Helm", link = "item:999999" } })
    mark("2a two outfits created")
    St.Wear(tank, { now = true, hw = true }); settle()
    if dump then local i = G:equipped("MainHandSlot"); print("main hand after 2b", i and i.key) end
    mark("2b an outfit worn by hand")
    St.Wear(tank, { now = true, hw = true }); settle()
    mark("2c the same outfit worn again: nothing to do")
    St.Remove(tank, { now = true, hw = true }); settle()
    mark("2d it is taken off")
    St.Wear(gone, { now = true, hw = true }); settle(); St.Remove(gone, { now = true }); settle()
    mark("2e an outfit whose item is gone")
    W:setCombat(true); St.Wear(tank, { now = true, hw = true }); settle(); W:setCombat(false); settle()
    mark("2f worn in combat, done when combat ends")
    W:setUnit("player", { dead = true }); M.__fire("PLAYER_DEAD"); St.Remove(tank, { now = true }); settle()
    W:setUnit("player", { dead = false }); M.__fire("PLAYER_ALIVE"); settle()
    mark("2g taken off while dead, done when alive")
    O.SetBinding(tank, 1); NS.WearBoundOutfit(1); NS.WearBoundOutfit(1); settle(); NS.WearBoundOutfit(2); settle()
    St.Remove(tank, { now = true }); settle()
    mark("2h a key press, its fast repeat, a key with no outfit")
    slash("wear Nobody"); slash("wear Tank"); settle(); slash("unwear Tank"); settle()
    mark("2i /or wear with a wrong name, then a right one")

    local ride = outfit("Riding", "greatsword", "MainHandSlot", "RIDING", { disableInstance = true })
    mark("2j an outfit with a trigger created")
    W:setFlag("IsMounted", true); settle(); W:setFlag("IsMounted", false); settle()
    mark("2k mounted, dismounted: the trigger wears and removes")
    W:setInstance({ name = "Deadmines", type = "party", instanceID = 36 }); M.__fire("ZONE_CHANGED_NEW_AREA")
    W:setFlag("IsMounted", true); settle(); W:setFlag("IsMounted", false); settle()
    W:setInstance(nil); M.__fire("ZONE_CHANGED_NEW_AREA"); settle()
    mark("2l mounted in a dungeon: the trigger's own option says no")
    NS.SetByPath("outfit.trigger.disabled", true, ride); settle()
    W:setFlag("IsMounted", true); settle(); W:setFlag("IsMounted", false); settle()
    NS.SetByPath("outfit.trigger.disabled", false, ride); settle()
    mark("2m the trigger turned off, mounted, turned on")
    slash("auto off"); W:setFlag("IsMounted", true); settle(); W:setFlag("IsMounted", false); settle(); slash("auto on"); settle()
    mark("2n automatic changes off, mounted, on")
    local bg = outfit("PvP", "greatsword", "MainHandSlot", "PVP_BATTLEGROUND")
    W:setInstance({ name = "Warsong Gulch", type = "pvp", instanceID = 2106, zone = "Warsong Gulch" })
    M.__fire("ZONE_CHANGED_NEW_AREA"); settle()
    W:setInstance(nil); M.__fire("ZONE_CHANGED_NEW_AREA"); settle()
    mark("2o into a battleground and out")
    W:setRestricted(true); M.__fire("UNIT_AURA", "player"); settle(); W:setRestricted(false)
    mark("2p an aura scan the client refuses")

    M.C_Container.PickupContainerItem(0, 1); M.EquipCursorItem(16); G:deliver(); settle()
    mark("2q a weapon changed by hand, window closed")
    O.Rename(tank, "Tanking"); O.SetSlotEnabled(tank, "HeadSlot", true); O.ClearSlot(tank, "HeadSlot")
    O.SetToCurrent(tank); settle()
    mark("2r an outfit renamed, a slot on and off, updated to the worn gear")
    O.Delete(gone); O.Delete(bg); settle()
    mark("2s two outfits deleted")
    NS.EM.SetStored(tank, true); settle(); settle()
    local em = NS.EM.Current(tank)
    NS.EM.SetStored(em, false); settle()
    mark("2t an outfit saved to the Equipment Manager, and taken out")
    G:addSet({ name = "Blizzard set", items = {} }); M.__fire("EQUIPMENT_SETS_CHANGED"); settle()
    for id, set in pairs(G.sets) do if set.name == "Blizzard set" then G.sets[id] = nil end end
    G:addSet({ name = "Other set", items = {} }); M.__fire("EQUIPMENT_SETS_CHANGED"); settle()
    mark("2u a set made in the Blizzard window, then replaced by another")
    NS.Optimize.Rebuild(ride, { { stat = "STA" } }); settle()
    NS.Optimize.Rebuild(ride, { { stat = "NOSUCH" } }); settle()
    NS.Optimize.Rebuild(ride, { { stat = "STA" }, { stat = "STR" } }); NS.Optimize.Cancel(); settle()
    mark("2v an outfit rebuilt for a stat, an unknown stat, a search canceled")
    slash("deposit Riding"); G:openBank(); settle(); slash("deposit Riding"); settle(); slash("withdraw Riding"); settle(); G:closeBank(); settle()
    mark("2w deposit with the bank closed, then open, then withdraw")

    if not FOREVER then W:openCharacter() end
    if FOREVER and W.openCharacter then W:openCharacter() end
    slash("show"); settle(0.1)
    mark("3a outfit window opened")
    W:setCombat(true); slash("show"); slash("show"); settle(0.1); W:setCombat(false); settle(0.1)
    slash("hide"); W:closeCharacter(); settle(0.1)
    mark("3b opened in combat twice, combat ends, closed")
    slash("config"); slash("debug"); slash("debug")
    mark("3c settings and console opened")
    slash("bar show"); settle(0.1); W:setCombat(true)
    NS.SetByPath("visibility", "outOfCombat"); settle(0.1); W:setCombat(false); settle(0.1)
    slash("bar hide"); settle(0.1); NS.SetByPath("visibility", "always")
    mark("3d the bar shown, hidden by combat, back, hidden")
    NS.SetByPath("scale", 1.2); settle(0.1)
    mark("3e one setting changed")
    slash("disable"); NS.WearBoundOutfit(1); slash("enable"); settle()
    mark("3f turned off, a key, turned on")
    NS.db:SetProfile("Alt"); NS.db:CopyProfile("Default"); NS.db:ResetProfile(); NS.db:SetProfile("Default")
    mark("3g profile switched, copied, reset, switched back (the skin picker opens test mode)")
    if NS.State.testMode then slash("test") end; settle(0.1); mark("(test mode off)")
    if NS.db.DeleteProfile then NS.db:DeleteProfile("Alt") end; settle()
    NS.Debug("Set", "deleted profile '%s'", "Alt")   -- the kit's AceDB does not fire OnProfileDeleted
    mark("3h profile deleted")
    O.DeleteAll(); settle()
    mark("3i all outfits deleted")
    local total = #D.buffer

    -- steady state: 100 passes, nothing changing
    local function polls() M.__now = M.__now + 0.5; M.__fireTimers() end
    for _ = 1, 100 do polls() end
    mark("4a 100 polls (mounted, swimming), standing still")
    for _ = 1, 100 do M.__fire("UNIT_AURA", "player"); polls() end
    mark("4b 100 aura changes")
    for _ = 1, 100 do M.__fire("ZONE_CHANGED"); M.__fire("BAG_UPDATE", 0); M.__fire("BAG_UPDATE_DELAYED"); polls() end
    mark("4c 100 zone texts and bag updates")
    for _ = 1, 100 do W:setCombat(true); polls(); W:setCombat(false); polls() end
    mark("4d 100 fights with nothing to equip")
    local fall = outfit("Falling", "greatsword", "MainHandSlot", "FALLING")
    settle(); W:setFlag("IsFalling", true); polls(); polls(); mark("(falling begins)")
    for _ = 1, 100 do polls() end
    mark("4e 100 ticks of one long fall")
    W:setFlag("IsFalling", false); settle(); O.Delete(fall); settle(); mark("(landed)")
    local buff = outfit("Buffed", "greatsword", "MainHandSlot", "HAS_BUFF", { spellIDs = { 1459 } })
    W:setAuras("player", "HELPFUL", { { spellId = 1459, icon = 1, name = "Arcane Intellect" } })
    M.__fire("UNIT_AURA", "player"); settle(); mark("(buff gained)")
    for _ = 1, 100 do M.__fire("UNIT_AURA", "player"); polls() end
    mark("4f 100 aura changes with a Has Buff outfit on")
    W:setAuras("player", "HELPFUL", {}); M.__fire("UNIT_AURA", "player"); settle(); O.Delete(buff); settle(); mark("(buff gone)")
    local cast = outfit("Cast", "greatsword", "MainHandSlot", "SPELLCAST", { spellIDs = { 7 } })
    settle(); mark("(spell outfit made)")
    for _ = 1, 100 do M.__fire("UNIT_SPELLCAST_START", "player", "g", 8); polls() end
    mark("4g 100 casts of another spell with a Spellcast outfit off")
    M.__fire("UNIT_SPELLCAST_STOP", "player", "g", 8); settle(); O.Delete(cast); settle(); mark("(spell outfit gone)")
    W:setCombat(true); NS.Companion.DismissByGUID("BattlePet-0-000001"); mark("(pet dismissed in combat)")
    for _ = 1, 100 do M.__now = M.__now + 1; M.__fireTimers() end
    mark("4h 100 s of a pet waiting for combat to end")
    W:setCombat(false); settle()
    mark("(combat ends)")
    slash("test"); settle(0.1); slash("test"); settle(0.1)
    W:setCombat(true); slash("test"); W:setCombat(false); settle(0.1)
    mark("5 test mode on, off, refused in combat (apart)")
    return NS, rows, total, M
end

local NS, rows, total = session(true, os.getenv("DUMP"))
print("== logging on")
for _, r in ipairs(rows) do print(realFormat("%4d  %s", r[2], r[1])) end
print("steps 1 to 3", total)

local function report(what)
    local r = NS.DebugLog:BuildDiagnostics()
    print("== report, " .. what .. ": " .. #r.lines .. " lines, capped=" .. realTostring(r.capped)
        .. ", cap " .. realTostring(LibStub and LibStub("LibKa0s-DebugLog-1.0").DIAG_MAX_LINES or "?"))
    if os.getenv("DUMP") then
        for _, l in ipairs(r.lines) do
            print(type(l) == "table" and (realTostring(l.tag or l[1]) .. " | " .. realTostring(l.msg or l.text or l[2])) or l)
        end
    end
end
report("a character with outfits")
do
    local plain = NS.GetSetting
    NS.GetSetting = function(p, i) return plain(type(p) == "table" and p.path or p, i) end
    report("the same, the settings read by path")
    NS.GetSetting = plain
end
NS.Slash.Route("disable"); report("stood down")

counting = true
local NS2 = session(false)
counting = false
print("== logging off: buffer " .. #NS2.DebugLog.buffer)
if os.getenv("DUMP") then for _, l in ipairs(NS2.DebugLog.buffer) do print(l) end end
local keys = {}
for k in pairs(sites) do keys[#keys + 1] = k end
table.sort(keys)
for _, k in ipairs(keys) do print(sites[k], k) end
```

**The second script:**

```lua
-- Run from the addon's root: ka0s-bounded lua measure.lua. Counts come from the suite's fakes.
-- DUMP=1 prints every line. KA0S_KIT_CLIENT=forever plays WoW Forever.
local realFormat, realConcat, realTostring = string.format, table.concat, tostring
local sites, counting = {}, false
local SKIP_LIB = { "DebugLog", "LibKa0s/Slash.lua", "LibKa0s/Lifecycle.lua", "LibKa0s/Launcher.lua" }
local function callSite()
    for lvl = 4, 10 do
        local i = debug.getinfo(lvl, "Sl")
        if not i then return nil end
        local s = i.short_src
        if s:find("^%.?/?core/") or s:find("^%.?/?modules/") or s:find("^%.?/?settings/") then
            return (s:gsub("^%./", "")) .. ":" .. i.currentline
        end
        for _, l in ipairs(SKIP_LIB) do if s:find(l, 1, true) then return s .. ":" .. i.currentline end end
    end
end
local function note(what)
    if not counting then return end
    counting = false
    local where = callSite()
    if where then sites[what .. "  " .. where] = (sites[what .. "  " .. where] or 0) + 1 end
    counting = true
end
string.format = function(...) note("format"); return realFormat(...) end
table.concat = function(...) note("concat"); return realConcat(...) end
_G.tostring = function(...) note("tostring"); return realTostring(...) end

-- tests/run.lua's own loader, with the run itself left out.
local realDofile = dofile
dofile = function(p)
    local r = realDofile(p)
    if p:find("_kit/framework.lua", 1, true) then r.run = function() end end
    return r
end
realDofile("tests/run.lua")
dofile = realDofile
local T = _G.OUTFITTERREBORN_TEST
local FOREVER = os.getenv("KA0S_KIT_CLIENT") == "forever"
local ITEMS = realDofile("tests/fixtures/items.lua").db
local installPaint = realDofile("tests/_kit/mock_paint.lua")

local function session(logging, dump)
    local inst = T.load({ mutate = function(M)
        installPaint(M); M.__gear:load("geared")
        local make = M.CreateFrame              -- an edit box that keeps its text
        M.CreateFrame = function(kind, ...)
            local f = make(kind, ...)
            if kind == "EditBox" then
                rawset(f, "SetText", function(self, v) rawset(self, "__text", v) end)
                rawset(f, "GetText", function(self) return rawget(self, "__text") or "" end)
            end
            return f
        end
        M.CharacterAmmoSlot = M.CreateFrame("Button", "CharacterAmmoSlot", M.PaperDollItemsFrame)
        rawset(M.CharacterAmmoSlot, "GetID", function() return 0 end)
    end })
    local NS, M = inst.NS, inst.mocks
    local W, G, D, O, St = M.__world, M.__gear, NS.DebugLog, NS.Outfits, NS.Stack
    local last, rows = 0, {}
    local function mark(name)
        local n = #D.buffer
        rows[#rows + 1] = { name, n - last }
        if dump then
            print("--- " .. name .. " (" .. (n - last) .. ")")
            for i = last + 1, n do print(D.buffer[i]) end
        end
        last = n
    end
    local function settle(s)
        for _ = 1, 4 do
            M.__now = M.__now + (s or 2)
            G:deliver()
            if M.__fireTimers() == 0 then break end
        end
        G:deliver()
    end
    local function snap(key) return NS.ItemInfo.Snapshot(NS.ItemInfo.FromLink(ITEMS[key].link)) end
    local function slash(line) NS.Slash.Route(line) end
    local function outfit(name, key, slot, trigger, params)
        local id = O.Create(name, { [slot] = snap(key) }, { trigger = trigger })
        if params then O.Get(id).triggerParams = { [trigger] = params }; NS.TriggerBinder.Bind(id) end
        return id
    end

    M.__now = 100
    M.__fire("PLAYER_ENTERING_WORLD"); settle()
    if logging then slash("/or debug on"); D:SetEnabled(true) end
    local tank = O.Create("Tank", {}); O.Create("Healer", {}); settle(); mark("setup")
    local OD = NS.OutfitDialog
    OD.OpenNew(); OD.Frame().name:SetText("Healer"); OD.Done(); mark("new outfit, a name in use")
    OD.Frame().name:SetText("Levels"); OD.SetBuild("stat"); OD.SetStat("GONE"); OD.Done(); mark("new outfit for an unknown stat")
    OD.Close(); OD.OpenRename(tank); OD.Frame().name:SetText("Healer"); OD.Done(); mark("renamed to a name in use")
    OD.Close()
    M.IsAltKeyDown = function() return false end
    M.GetCursorInfo = function() return "item", 6948, "|cffffffff|Hitem:6948::::::::::::|h[Hearthstone]|h|r" end
    NS.Bar.Drop({ outfit = {} }); mark("an item that cannot make an outfit dropped on the bar")
    M.GetCursorInfo = function() return "item", 6948, nil end
    NS.Bar.Drop({ outfit = {} }); mark("an item with no information dropped on the bar")
    M.GetCursorInfo = function() end
    if FOREVER then NS.QuickSlots.Ammo.Open(); mark("the ammo slot with no ammo") end
    local pet = outfit("Pet", "greatsword", "MainHandSlot", "COMPANION", { pet = "BattlePet-0-gone" }); settle(); mark("pet outfit made")
    St.Wear(pet, { now = true, hw = true }); settle(); mark("worn, its pet is not in the journal")
    for _ = 1, 100 do M.__fire("UNIT_AURA", "player"); M.__fire("BAG_UPDATE_DELAYED"); M.__now = M.__now + 1; M.__fireTimers() end
    mark("100 seconds with it on")
    return NS
end
session(true, true)
counting = true
local off = session(false)
counting = false
print("logging off: buffer " .. #off.DebugLog.buffer)
for k, n in pairs(sites) do
    if k:find("Dialog_Outfit") or k:find("Bar_Buttons") or k:find("CondQuest") or k:find("QuickSlots_Ammo") then print(n, k) end
end
```
