# Outfitter Reborn: debug coverage, coverage and counts, 2026-12-30

## Each flow against the output

| Flow | Trace | Report | Not covered |
|---|---|---|---|
| F1 | `[Init]` | `identity`, `state` | upgrades, repairs, added outfits, the wait for combat (DC-10) |
| F2 | none | none | everything (DC-3, DC-18) |
| F3 | caught errors only | `equip` | what held it, what changed, what was not found (DC-2) |
| F4 | `[Trigger]` when it acts | `bindings` | every reason for doing nothing (DC-4) |
| F5 | none | `zone` | every change (DC-13), active states (DC-18) |
| F6 | `[Set]` for an outfit's options | a count | everything else (DC-5) |
| F7 | none | none | everything (DC-6) |
| F8 | none | none | everything (DC-7) |
| F9 | `[TIMING]` on opening | `timing` | why it is hidden or refused (DC-8) |
| F10 | `[Set]` for its switch | none | why it is hidden (DC-9) |
| F11 | `[Set]` | `settings` | the report's values are wrong (DC-12) |
| F12 | `[Set]`, raw event names | `identity` | a deletion (DC-11) |
| F13 | `[Opt]` start, `[TIMING]` | `timing` | the end (DC-16) |
| F14 | `[Lifecycle]` | `identity` | held work (DC-14), keys (DC-3) |
| F15 | none | none | everything (DC-15) |
| F16 | `[Pet]`, `[Trigger]` | none | ammo refused in combat (DC-17) |
| F17 | `[Test]`, `[Cmd]` | `state` | two refusals (DC-17) |
| F18 | `[Skin]` | none | left out, proposed as on purpose (DC-21) |

Safety: values reach the console through its secret-safe path, and `modules/States.lua` reads buffs through the shared
secret helpers before anything is compared. No line holds a BattleTag or message text. Four places do work for a line
while logging is off (DC-1).

## Bug reports tried

The repository has one bug on its list, closed (#4). The CurseForge journal holds no comments for this addon. The
other reports are the ones its flows make likely.

| Report | From the log and the report today |
|---|---|
| "The weapon flyout is blocked in combat" (#4, closed) | No. The blocked click is the game's own message. Neither output says what the addon holds for combat (DC-14). |
| "My riding outfit did not go on" | No. The trigger's line is missing or, if there, nothing says whether the gear followed (DC-2, DC-4, DC-13). |
| "It went on but one item did not change" | No. A missing item is in chat only (DC-2). |
| "My outfit changed by itself" | No (DC-6). |
| "An outfit disappeared" | No. A set deleted in Blizzard's window leaves no line (DC-5, DC-7). |
| "The window or the bar is gone" | Half. A changed setting shows; a hide by combat or visibility does not (DC-8, DC-9). |
| "The addon does nothing" | Yes. `[Lifecycle]` and the report's `identity` say it is off and why. |

## The counts

Made headless, with the suite's fakes, by the script below. They are not counts from the game.

|  | Retail | WoW Forever |
|---|---|---|
| Lines in a normal session (steps 1 to 3) | 58 | 58 |
| Of those, for 23 actions on outfits and gear (steps 2a to 2w) | 14 | 14 |
| Lines in a steady state of 100 passes: standing still, buff changes, zone texts and bags, fights | 0 | 0 |
| The same with a *Falling* outfit, through one long fall | 100 | 100 |
| The same with a *Has Buff* outfit already on | 100 | 100 |
| The same with a *Spellcast* outfit off, casting other spells | 100 | 100 |
| A pet waiting 100 seconds for combat to end | 100 | 100 |
| Lines in the report, sample data | 114, of 1200 allowed | 114 |
| The same, with the settings read as they should be (DC-12) | 41 | 41 |
| Lines in the report, turned off | 114 | 114 |
| Lines written with logging off | 0 | 0 |
| Text the addon makes for a debug line with logging off | 6 `tostring`, 1 `table.concat` | the same |

Six of the 23 action steps wrote the 14 lines; an outfit worn, taken off, made, deleted, saved to the Equipment
Manager and moved to the bank wrote none. The script checked that the weapon did change hands. Test mode, which the
skin picker also turns on for a new profile, was played apart: 4 lines.

The seven calls are five from `modules/Preview.lua:68` and two from `modules/Optimize_Genetic.lua:342` (DC-1). They
were found by recording where each `tostring`, `string.format` and `table.concat` came from. The script prints every
such place; the others there are chat, labels, item keys or the settings check. `modules/States.lua:147` and the login
loop in `modules/Triggers.lua:123` were read in the code. The library's timer and its on and off lines build text the
same way (`03_FIX_LIST.md`, For LibKa0s).

**Not measured:** a drag, the item menus, the feign death and Spirit Regen triggers, and ammo in combat. Those were
read in the code. In game, Blizzard's own order of events can differ.

The gate with this bundle in place: 1798 passed, 0 failed, 83 skipped on Retail; 1825 passed, 0 failed, 56 skipped
on WoW Forever; luacheck 0 warnings, 0 errors; the seed tool 17 passed.

## The measuring script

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
