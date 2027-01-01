-- tests/test_debug_coverage.lua — what the debug log says, flow by flow (the owner's rulings of
-- 2026-12-31 on docs/debug-coverage/2026-12-30/, DC-1 to DC-20, and on 2026-12-31-2/, both rows). Each case drives the real modules on a
-- whole login and reads the console's own buffer, so a line is checked as a player would send it: the
-- tag, the names, the reason. The two last cases hold the other half of the contract: a steady state
-- writes nothing, and with logging off nothing is written and no text is put together.

local T = _G.OUTFITTERREBORN_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

local FOREVER = dofile("tests/_kit/mock_client.lua").current() == "forever"
local ITEMS = dofile(T.root .. "/tests/fixtures/items.lua").db

-- ── the scene ─────────────────────────────────────────────────────────────────────────────────

-- A logged-in character in its gear; logging on unless `quiet`. `s.said()` answers the lines written
-- since the last call, "[Tag] text" each, the clock left out.
local function scene(quiet, prepare)
    local inst = T.load({ mutate = function(M)
        M.__gear:load("geared")
        if prepare then prepare(M) end
    end })
    local NS, M = inst.NS, inst.mocks
    local s = { NS = NS, M = M, W = M.__world, G = M.__gear, D = NS.DebugLog, O = NS.Outfits, St = NS.Stack }
    local read = 0
    function s.settle(step)
        for _ = 1, 4 do
            M.__now = M.__now + (step or 2)
            s.G:deliver()
            if M.__fireTimers() == 0 then break end
        end
        s.G:deliver()
    end
    function s.said()
        local out, buf = {}, s.D.buffer
        for i = read + 1, #buf do
            local line = tostring(buf[i]):gsub("^.-| ", "", 1)
            if not line:find("^%[TIMING%]") then out[#out + 1] = line end
        end
        read = #buf
        return out
    end
    function s.outfit(name, key, slot, opts)
        return s.O.Create(name, { [slot] = NS.ItemInfo.Snapshot(NS.ItemInfo.FromLink(ITEMS[key].link)) }, opts)
    end
    M.__now = 100
    M.__fire("PLAYER_ENTERING_WORLD")
    s.settle()
    if not quiet then
        s.D:SetEnabled(true)
        s.settle()
    end
    return s
end

local function has(lines, want)
    for _, l in ipairs(lines) do if l == want then return true end end
    return false
end

local function wants(lines, want)
    assertTrue(has(lines, want), ("no line %q in: %s"):format(want, table.concat(lines, " / ")))
end

local function none(lines, part)
    for _, l in ipairs(lines) do
        assertTrue(l:find(part, 1, true) == nil, ("an unwanted line with %q: %s"):format(part, l))
    end
end

-- ── wearing and the swap (DC-2, DC-3) ─────────────────────────────────────────────────────────

test("debug: a wear and a removal say who asked, and the update what changed", function()
    local s = scene()
    local tank = s.outfit("Tank", "greatsword", "MainHandSlot")
    s.said()
    s.St.Wear(tank, { now = true, hw = true }); s.settle()
    local lines = s.said()
    -- red under: traceWear dropped from wearBody (modules/OutfitStack.lua).
    wants(lines, "[Stack] wear 'Tank' (by hand), now on top")
    -- red under: traceUpdate dropped from E.Update (modules/Equip.lua).
    wants(lines, "[Equip] 2 changes: SecondaryHandSlot, MainHandSlot")
    s.St.Wear(tank, { now = true, hw = true }); s.settle()
    wants(s.said(), "[Stack] wear 'Tank' (by hand), already worn")
    s.St.Remove(tank, { now = true }); s.settle()
    wants(s.said(), "[Stack] remove 'Tank' (by the addon)")
end)

test("debug: a trigger that asks again for the outfit on top writes nothing", function()
    local s = scene()
    local tank = s.outfit("Tank", "greatsword", "MainHandSlot")
    s.St.Wear(tank, { byTrigger = true }); s.settle()
    wants(s.said(), "[Stack] wear 'Tank' (by its trigger), now on top")
    s.St.Wear(tank, { byTrigger = true }); s.settle()
    -- red under: `wasTop and opts.byTrigger` dropped from traceWear.
    assertEqual(#s.said(), 0, "a repeat is not news")
end)

test("debug: an item that is not there is named with its slot, once per state", function()
    local s = scene()
    local id = s.O.Create("Lost", { HeadSlot = { id = 999999, name = "Lost Helm", link = "item:999999" } })
    s.said()
    s.St.Wear(id, { now = true, hw = true }); s.settle()
    -- red under: showError back to E.ShowEquipError in E.Update.
    wants(s.said(), "[Equip] nothing to change; not found: Lost Helm (HeadSlot)")
    s.NS.Equip.Touch(); s.NS.Equip.Request(); s.settle()
    none(s.said(), "Lost Helm")
end)

test("debug: a swap held by combat or death says so once, and runs after", function()
    local s = scene()
    local tank = s.outfit("Tank", "greatsword", "MainHandSlot")
    s.W:setCombat(true)
    s.St.Wear(tank, { now = true, hw = true })
    for _ = 1, 5 do s.settle() end
    local lines, held = s.said(), 0
    for _, l in ipairs(lines) do if l == "[Equip] waiting: combat" then held = held + 1 end end
    -- red under: gate() without its DebugChanged, or with a plain NS.Debug.
    assertEqual(held, 1, table.concat(lines, " / "))
    s.W:setCombat(false); s.settle()
    lines = s.said()
    wants(lines, "[States] combat off")
    wants(lines, "[Equip] 2 changes: SecondaryHandSlot, MainHandSlot")
    s.W:setUnit("player", { dead = true }); s.M.__fire("PLAYER_DEAD")
    s.St.Remove(tank, { now = true }); s.settle()
    lines = s.said()
    wants(lines, "[States] dead on")
    wants(lines, "[Equip] waiting: dead")
end)

test("debug: a wear key names itself, its ignored repeat and a key with no outfit", function()
    local s = scene()
    local tank = s.outfit("Tank", "greatsword", "MainHandSlot")
    s.O.SetBinding(tank, 1)
    wants(s.said(), "[Outfit] 'Tank': key 1")
    s.St.WearBound(1); s.St.WearBound(1); s.St.WearBound(2)
    local lines = s.said()
    -- red under: `key = n` dropped from WearBound's options.
    wants(lines, "[Stack] wear 'Tank' (key 1), now on top")
    wants(lines, "[Stack] key 1: repeat ignored")
    wants(lines, "[Stack] key 2: no outfit")
end)

test("debug: with no Complete outfit left, the one put back on is named once", function()
    local s = scene()
    local id = s.O.FindByName("Birthday Suit")
    s.St.Wear(id, { hw = true })
    s.said()
    s.St.Remove(id, { hw = true })
    local lines = s.said()
    -- red under: wearFallbackComplete's line dropped; or its `fallback` option (two lines for one wear).
    local n = 0
    for _, l in ipairs(lines) do
        if l:find("no outfit worn is Complete", 1, true) then n = n + 1 end
    end
    assertEqual(n, 1, table.concat(lines, " / "))
    none(lines, "[Stack] wear")
end)

test("debug: gear changed by hand names the slots and where they went", function()
    local s = scene()
    s.said()
    s.M.C_Container.PickupContainerItem(0, 1); s.M.EquipCursorItem(16); s.G:deliver(); s.settle()
    local lines = s.said()
    -- red under: absorb without traceTemp (modules/OutfitStack_Watch.lua).
    local found
    for _, l in ipairs(lines) do
        found = found or (l:find("^%[Stack%] worn by hand: MainHandSlot") and l:find("kept as a temporary outfit", 1, true))
    end
    assertTrue(found ~= nil, table.concat(lines, " / "))
end)

test("debug: gear changed by hand with an outfit selected names the outfit it was saved into", function()
    local s = scene()
    local id = s.O.Create("Gear", { ChestSlot = s.NS.ItemInfo.Snapshot(s.NS.ItemInfo.FromSlot("ChestSlot")),
                                    MainHandSlot = { id = 4242, name = "Lost Blade" } })
    s.NS.Dock.IsShown = function() return true end
    s.St.Select(id)
    s.said()
    s.M.C_Container.UseContainerItem(0, 5); s.NS.Inventory.Sync()
    wants(s.said(), "[Stack] worn by hand: ChestSlot, saved into 'Gear'")
    s.M.C_Container.PickupContainerItem(0, 1); s.M.EquipCursorItem(16); s.NS.Inventory.Sync()
    local found
    for _, l in ipairs(s.said()) do
        found = found or l:find("^%[Stack%] worn by hand: MainHandSlot.*, not saved into 'Gear'")
    end
    -- red under: recordInto answering nothing (the slot left alone would read as saved).
    assertTrue(found ~= nil, "the slot left alone is not named")
end)

-- ── the triggers (DC-4, DC-19) ────────────────────────────────────────────────────────────────

local function mount(s, on) s.W:setFlag("IsMounted", on); s.settle() end

test("debug: a trigger's line names the outfit, and says why it did nothing", function()
    local s = scene()
    local ride = s.outfit("Riding", "greatsword", "MainHandSlot", { trigger = "RIDING" })
    s.O.Get(ride).triggerParams = { RIDING = { disableInstance = true } }
    s.NS.TriggerBinder.Bind(ride)
    s.said()
    mount(s, true)
    local lines = s.said()
    wants(lines, "[States] MOUNTED on")
    -- red under: the outfit's id back in the line for its name.
    wants(lines, "[Trigger] RIDING 'Riding': equip")
    wants(lines, "[Stack] wear 'Riding' (by its trigger), now on top")
    mount(s, false); s.said()
    s.W:setInstance({ name = "Deadmines", type = "party", instanceID = 36 }); s.M.__fire("ZONE_CHANGED_NEW_AREA")
    mount(s, true)
    -- red under: G.Any without `ctx.why` (modules/Triggers_Families.lua).
    wants(s.said(), "[Trigger] RIDING 'Riding': nothing (in a dungeon or raid)")
end)

test("debug: a trigger switched off in combat says so", function()
    local s = scene()
    local ride = s.outfit("Riding", "greatsword", "MainHandSlot", { trigger = "RIDING" })
    s.O.Get(ride).trigger.combatDisabled = true
    s.W:setCombat(true)
    s.said()
    s.NS.States.Set("MOUNTED", true)
    -- red under: Gate answering false alone.
    wants(s.said(), "[Trigger] RIDING 'Riding': nothing (off in combat)")
end)

test("debug: the triggers set up are counted, with those off and those unavailable", function()
    local s = scene()
    local a = s.outfit("Off", "greatsword", "MainHandSlot", { trigger = "RIDING" })
    s.outfit("Old", "greatsword", "MainHandSlot", { trigger = "NO_SUCH_TRIGGER" })
    s.said()
    s.NS.SetByPath("outfit.trigger.disabled", true, a); s.settle()
    -- red under: flushDirty calling B.Bind instead of bindOne.
    wants(s.said(), "[Trigger] RIDING 'Off': not set up (off)")
    s.NS.TriggerBinder.UnbindAll(); s.NS.TriggerBinder.BindAll()
    local line
    for _, l in ipairs(s.said()) do line = l:match("^%[Trigger%] %d+ set up, 1 off, 1 unavailable") or line end
    -- red under: the summary dropped from BindAll.
    assertTrue(line ~= nil, "no summary with one off and one unavailable")
end)

test("debug: a trigger that faults is named with its error", function()
    local s = scene()
    s.outfit("Riding", "greatsword", "MainHandSlot", { trigger = "RIDING" })
    s.NS.Triggers.Get("RIDING").condition = function() error("boom") end
    s.said()
    pcall(s.NS.States.Set, "MOUNTED", true)
    local found
    for _, l in ipairs(s.said()) do found = found or l:find("^%[Trigger%] RIDING 'Riding' failed: .*boom") end
    -- red under: Fault without its line.
    assertTrue(found ~= nil)
end)

-- ── outfits and the Equipment Manager (DC-5, DC-7) ────────────────────────────────────────────

test("debug: an outfit made, renamed, edited and deleted is one line each, and no edit is none", function()
    local s = scene()
    s.said()
    local O = s.O
    local id = s.outfit("Tank", "greatsword", "MainHandSlot")
    wants(s.said(), ("[Outfit] created 'Tank' (%s, Accessory)"):format(id))
    O.Rename(id, "Tanking"); O.SetSlotEnabled(id, "HeadSlot", true); O.ClearSlot(id, "HeadSlot")
    local lines = s.said()
    -- red under: the lines dropped from O.Rename and traceSlot.
    wants(lines, "[Outfit] renamed 'Tank' to 'Tanking'")
    wants(lines, "[Outfit] 'Tanking': HeadSlot on")
    wants(lines, "[Outfit] 'Tanking': HeadSlot off")
    O.ClearSlot(id, "HeadSlot"); O.Rename(id, "Tanking"); O.SetBinding(id, nil)
    -- red under: traceSlot without its comparison.
    assertEqual(#s.said(), 0, "an edit that changes nothing writes nothing")
    O.Delete(id)
    wants(s.said(), ("[Outfit] deleted 'Tanking' (%s)"):format(id))
    O.DeleteAll()
    lines = s.said()
    wants(lines, "[Init] built-in outfits added: 5")
    none(lines, "[Outfit] created")
end)

test("debug: an Equipment Manager sync names what it added and removed, and is silent otherwise", function()
    local s = scene()
    s.said()
    s.G:addSet({ name = "Raid", items = {} }); s.M.__fire("EQUIPMENT_SETS_CHANGED"); s.settle()
    local lines = s.said()
    -- red under: traceSync dropped from EM.Sync.
    wants(lines, "[EM] 1 set: added 'Raid'")
    none(lines, "[Outfit]")
    s.NS.EM.Sync(); s.NS.EM.Sync()
    assertEqual(#s.said(), 0, "a sync that changed nothing writes nothing")
    for id, set in pairs(s.G.sets) do if set.name == "Raid" then s.G.sets[id] = nil end end
    s.G:addSet({ name = "Other", items = {} }); s.M.__fire("EQUIPMENT_SETS_CHANGED"); s.settle()
    wants(s.said(), "[EM] 1 set: added 'Other', removed 'Raid'")
end)

test("debug: a set kept because the game lists none is one line, however often it asks", function()
    local s = scene()
    s.G:addSet({ name = "Raid", items = {} }); s.M.__fire("EQUIPMENT_SETS_CHANGED"); s.settle()
    s.said()
    for id in pairs(s.G.sets) do s.G.sets[id] = nil end
    s.NS.EM.Sync(); s.NS.EM.Sync()
    local lines = s.said()
    assertEqual(#lines, 1, table.concat(lines, " / "))
    wants(lines, "[EM] no sets seen: the outfits of the known ones are kept")
end)

test("debug: an outfit saved as a set, taken out again, and one that could not be", function()
    local s = scene()
    local id = s.O.Create("Hero", { ChestSlot = s.NS.ItemInfo.Snapshot(s.NS.ItemInfo.FromBag(0, 5)) })
    s.said()
    s.NS.EM.SetStored(id, true)
    -- The fakes run every waiting timer at once: the ten-second one is not to run before the swap.
    s.NS.EM.__state.storeTimer.cancelled = true
    s.settle(); s.settle()
    local em = s.NS.EM.Current(id)
    -- red under: EM.StoreOnServer without its line; or its Create and Delete not `quiet`.
    local lines = s.said()
    wants(lines, ("[EM] saved 'Hero' as a set (%s is now %s)"):format(id, em))
    none(lines, "[Outfit]")
    s.NS.EM.SetStored(em, false)
    wants(s.said(), ("[EM] took 'Hero' out of the Equipment Manager (%s is now %s)"):format(em, s.NS.EM.Current(em)))
    s.G:addSet({ name = "Taken", items = {} })
    s.NS.EM.SetStored(s.O.Create("Taken", {}), true)
    wants(s.said(), "[EM] 'Taken' not saved as a set: a set has that name")
    local gone = s.O.Create("Gone", { HeadSlot = { id = 999999, name = "Lost Helm", link = "item:999999" } })
    s.NS.EM.SetStored(gone, true)
    for _ = 1, 4 do s.settle(4) end
    lines = s.said()
    wants(lines, "[EM] gave up saving 'Gone': not worn in 10 s")
end)

-- ── the windows (DC-8, DC-9, DC-17) ───────────────────────────────────────────────────────────

test("debug: the bar says whether it is up and why not, once per change", function()
    local s = scene()
    s.said()
    s.NS.SetByPath("bar.shown", true); s.settle()
    wants(s.said(), "[Bar] shown")
    s.NS.SetByPath("visibility", "outOfCombat")
    s.W:setCombat(true); s.settle()
    -- red under: Bar.ShouldShow without its reason.
    wants(s.said(), "[Bar] hidden (visibility: outOfCombat)")
    s.W:setCombat(false); s.settle(); s.said()
    for _ = 1, 5 do s.NS.Bar.Refresh() end
    -- red under: traceState writing through NS.Debug.
    assertEqual(#s.said(), 0, "a redraw is not news")
    s.NS.SetByPath("bar.shown", false); s.settle()
    wants(s.said(), "[Bar] hidden (switched off)")
end)

test("debug: the outfit window says whether it is up and why not", function()
    local s = scene()
    s.W:openCharacter()
    s.said()
    s.NS.Dock.Open(); s.settle()
    wants(s.said(), "[Dock] shown")
    s.W:setCombat(true); s.settle(0.1)
    -- red under: onRegenDisabled without traceState.
    wants(s.said(), "[Dock] hidden (combat)")
    s.W:setCombat(false); s.settle(); s.said()
    s.NS.Dock.Close(); s.settle()
    wants(s.said(), "[Dock] hidden (closed)")
end)

test("debug: a refusal in combat and a wrong outfit name are in the log", function()
    local s = scene()
    s.W:setCombat(true); s.said()
    s.NS.Preview.Start("switch")
    -- red under: Preview.Start printing its refusal and nothing more.
    wants(s.said(), "[Test] refused (combat)")
    s.NS.Slash.Route("wear Nobody")
    wants(s.said(), "[Stack] no outfit named 'Nobody'")
end)

-- ── login, profiles, states, zones (DC-10, DC-11, DC-13) ──────────────────────────────────────

test("debug: what login did is written when logging is turned on", function()
    local s = scene()
    local lines = s.said()
    -- red under: `say` in modules/Outfits_Seed.lua writing through NS.Debug (dropped while logging is off).
    wants(lines, "[Init] built-in outfits added: 5")
    local summary
    for _, l in ipairs(lines) do summary = summary or l:match("^%[Trigger%] %d+ set up") end
    assertTrue(summary ~= nil, "the login's trigger count")
    none(lines, "data upgraded")
end)

test("debug: a data upgrade, a repair and the old Outfitter are named once logging is on", function()
    local inst = T.load({ init = false })
    _G.OutfitterRebornDB = { global = { schemaVersion = 1 } }
    local NS, D = inst.NS, inst.NS.DebugLog
    NS:InitDB()
    NS:RunMigrations()
    NS.db.char.stack = { { id = "o77" } }
    NS.Outfits.LoadPass()
    D:SetEnabled(true)
    -- red under: the upgrade line dropped from the migration runner (core/Database.lua).
    assertTrue(D:FindLine(("[Init] data upgraded 1 -> %d"):format(NS.SCHEMA_VERSION)) ~= nil, D:CopyText())
    assertTrue(D:FindLine("[Init] repaired: references to lost outfits dropped: 1") ~= nil, D:CopyText())
    local s = scene(false, function(M) M.__loadedAddOns.Outfitter = true end)
    wants(s.said(), "[Init] the old Outfitter is loaded")
end)

test("debug: a login in combat says the outfits wait, then what they did", function()
    local s = scene(false, function(M) M.__world:setCombat(true) end)
    wants(s.said(), "[Init] waiting for combat to end before the outfits load")
end)

test("debug: every profile event is a line in words, a deletion included", function()
    local deleted   -- the kit's AceDB does not fire OnProfileDeleted: the case keeps the handler and calls it
    local s = scene(false, function(M)
        local ace = M.LibStub("AceDB-3.0")
        local new = ace.New
        ace.New = function(...)
            local db = new(...)
            local register = db.RegisterCallback
            db.RegisterCallback = function(target, event, fn)
                if event == "OnProfileDeleted" then deleted = fn end
                return register(target, event, fn)
            end
            return db
        end
    end)
    s.said()
    s.NS.db:SetProfile("Alt")
    wants(s.said(), "[Set] switched to profile 'Alt'")
    s.NS.db:CopyProfile("Default")
    wants(s.said(), "[Set] copied profile 'Default'")
    s.NS.db:ResetProfile()
    -- red under: the raw event name back in the line.
    wants(s.said(), "[Set] reset profile 'Alt'")
    assertTrue(deleted ~= nil, "OnProfileDeleted has a handler")
    s.said()
    deleted("OnProfileDeleted", s.NS.db, "Alt")
    wants(s.said(), "[Set] deleted profile 'Alt'")
end)

test("debug: a move is one zone line with what it set, and an unreadable aura one line", function()
    local s = scene()
    s.said()
    s.W:setInstance({ name = "Warsong Gulch", type = "pvp", instanceID = 2106, zone = "Warsong Gulch" })
    s.M.__fire("ZONE_CHANGED_NEW_AREA"); s.settle()
    local lines = s.said()
    -- red under: traceZone dropped from modules/States_Zone.lua, or zoneState from States.Set.
    wants(lines, "[Zone] Warsong Gulch (pvp, map 2106): PVP_BATTLEGROUND, BG_WSG")
    none(lines, "[States] PVP_BATTLEGROUND")
    if not s.W.setRestricted then return end
    s.W:setRestricted(true)
    for _ = 1, 3 do s.M.__fire("UNIT_AURA", "player"); s.settle() end
    lines = s.said()
    assertEqual(#lines, 1, table.concat(lines, " / "))
    wants(lines, "[States] buffs can't be read now")
end)

-- ── the queue, the bank, the optimizer, the pet (DC-14, DC-15, DC-16, DC-20) ──────────────────

test("debug: work held for combat is named once, and counted when it is done", function()
    local s = scene()
    s.W:setCombat(true); s.said()
    local ran = 0
    s.NS.SecureQueue.Run("case.key", function() ran = ran + 1 end)
    s.NS.SecureQueue.Run("case.key", function() ran = ran + 1 end)
    local lines, held = s.said(), 0
    for _, l in ipairs(lines) do if l == "[Queue] held for combat: case.key" then held = held + 1 end end
    -- red under: the line outside `if waiting[key] == nil`.
    assertEqual(held, 1, table.concat(lines, " / "))
    assertTrue(has(s.NS.SecureQueue.Waiting(), "case.key"), "Waiting() lists it")
    s.W:setCombat(false); s.settle()
    assertEqual(ran, 1)
    local done
    for _, l in ipairs(s.said()) do done = done or l:match("^%[Queue%] done after combat: %d+$") end
    assertTrue(done ~= nil, "the flush is a line")
end)

test("debug: a bank move says how much, or why it was refused", function()
    local s = scene()
    local id = s.outfit("Tank", "greatsword", "MainHandSlot")
    s.said()
    assertFalse((s.NS.Bank.Deposit(id)))
    -- red under: run() returning the refusal and writing nothing.
    wants(s.said(), "[Bank] deposit 'Tank': refused (the bank is closed)")
    s.G:openBank(); s.settle(); s.said()
    s.NS.Bank.Deposit(id); s.settle()
    local found
    for _, l in ipairs(s.said()) do found = found or l:match("^%[Bank%] deposit 'Tank': %d+ to move") end
    assertTrue(found ~= nil, "a deposit is a line")
end)

test("debug: an optimize search says how it ended", function()
    local s = scene()
    local id = s.outfit("Tank", "greatsword", "MainHandSlot")
    s.said()
    s.NS.Optimize.Rebuild(id, { { stat = "STA" } }); s.settle()
    local found
    for _, l in ipairs(s.said()) do found = found or l:match("^%[Opt%] 'Tank' %(.-%): %d+ items$") end
    -- red under: deliver without traceEnd (modules/Optimize.lua).
    assertTrue(found ~= nil, "the result is a line")
    s.NS.Optimize.Rebuild(id, { { stat = "NOSUCH" } })
    wants(s.said(), "[Opt] 'Tank': refused (Unknown stat ID: NOSUCH)")
    s.NS.Optimize.Rebuild(id, { { stat = "STA" }, { stat = "STR" } }); s.NS.Optimize.Cancel(); s.settle()
    for _, l in ipairs(s.said()) do found = l:match(": canceled$") or found end
    assertEqual(found, ": canceled")
end)

test("debug: a pet that waits for combat to end is one line, not one a second", function()
    local s = scene()
    s.W:setCombat(true); s.said()
    s.NS.Companion.DismissByGUID("BattlePet-0-000001")
    for _ = 1, 20 do s.M.__now = s.M.__now + 1; s.M.__fireTimers() end
    local n = 0
    for _, l in ipairs(s.said()) do if l:find("blocked (", 1, true) then n = n + 1 end end
    -- red under: reconcile writing its blocked line through NS.Debug.
    assertEqual(n, 1)
end)

-- ── refusals the player is shown (2026-12-31-2, DC-1 and DC-2) ────────────────────────────────

-- Runs `act` with logging on, and again with it off, when it may write nothing. Answers the first
-- run's lines, "[Tag] text" each.
local function onThenOff(NS, act)
    local D, out = NS.DebugLog, {}
    D:SetEnabled(true)
    local from = #D.buffer
    act()
    for i = from + 1, #D.buffer do out[#out + 1] = tostring(D.buffer[i]):gsub("^.-| ", "", 1) end
    D:SetEnabled(false)
    from = #D.buffer
    act()
    assertEqual(#D.buffer, from, "a line written with logging off")
    return out
end

test("debug: an outfit the dialog refuses to make or rename is a line with its reason", function()
    local NS = dofile(T.root .. "/tests/dialog_scene.lua")(T)()
    local OD, O = NS.OutfitDialog, NS.Outfits
    local tank = O.Create("Tank", {})
    O.Create("Healer", {})
    local function press() assertFalse(OD.Done()) end
    OD.OpenNew(); OD.Frame().name:SetText("Healer")
    -- red under: traceRefused dropped from OD.Done (modules/Dialog_Outfit.lua).
    assertEqual(table.concat(onThenOff(NS, press), "/"), "[Outfit] new 'Healer': refused (That name is already used)")
    OD.Frame().name:SetText("Levels"); OD.SetBuild("stat"); OD.SetStat("GONE")
    assertEqual(table.concat(onThenOff(NS, press), "/"), "[Outfit] new 'Levels': refused (Unknown stat ID: GONE)")
    OD.OpenRename(tank); OD.Frame().name:SetText("Healer")
    -- red under: traceRefused without its rename form.
    assertEqual(table.concat(onThenOff(NS, press), "/"),
        "[Outfit] rename 'Tank' to 'Healer': refused (That name is already used)")
end)

test("debug: an item dropped on the bar that can make no outfit is a line with its reason", function()
    local s = scene(true)
    local link
    s.M.IsAltKeyDown = function() return false end
    s.M.GetCursorInfo = function() return "item", 6948, link end
    local function drop() s.NS.Bar.Drop({ outfit = {} }) end
    link = "|cffffffff|Hitem:6948::::::::::::|h[Hearthstone]|h|r"
    -- red under: dropItem printing its reason and nothing more (modules/Bar_Buttons.lua).
    assertEqual(table.concat(onThenOff(s.NS, drop), "/"), "[Outfit] item drop: refused (not equippable)")
    link = nil
    assertEqual(table.concat(onThenOff(s.NS, drop), "/"), "[Outfit] item drop: refused (no item information)")
end)

test("debug: a companion pet that is not there is named with its outfit, once per wear", function()
    local s = scene(true)
    local id = s.outfit("Pet", "greatsword", "MainHandSlot", { trigger = "COMPANION" })
    local function choose(guid)
        s.O.Get(id).triggerParams = { COMPANION = { pet = guid } }
        s.NS.TriggerBinder.Bind(id)
    end
    local function wear()
        s.St.Wear(id, { now = true, hw = true }); s.settle()
        s.St.Remove(id, { now = true }); s.settle()
    end
    local function petLines()
        local out = {}
        for _, l in ipairs(onThenOff(s.NS, wear)) do
            if l:find("^%[Pet%]") then out[#out + 1] = l end
        end
        return table.concat(out, "/")
    end
    choose("BattlePet-0-0000000000FF")
    -- red under: summonPet printing its reason and nothing more (modules/Triggers_CondQuest.lua).
    assertEqual(petLines(), "[Pet] not summoned for 'Pet': no such pet in the journal")
    choose("")
    -- red under: petRefusal without its empty case.
    assertEqual(petLines(), "[Pet] not summoned for 'Pet': no pet chosen")
end)

test("debug: the ammo slot with nothing to list says so", function()
    if not FOREVER then T.skip("WoW Forever's ammo slot; Retail has none") end
    local s = scene(true, function(M)
        M.CharacterAmmoSlot = M.CreateFrame("Button", "CharacterAmmoSlot", M.PaperDollItemsFrame)
        rawset(M.CharacterAmmoSlot, "GetID", function() return 0 end)
    end)
    -- red under: Ammo.Open printing its reason and nothing more (modules/QuickSlots_Ammo.lua).
    assertEqual(table.concat(onThenOff(s.NS, s.NS.QuickSlots.Ammo.Open), "/"), "[Dock] ammo refused (none to list)")
end)

-- ── the report (DC-12, DC-18) ─────────────────────────────────────────────────────────────────

local function report(s)
    local out = {}
    for i, l in ipairs(s.D:BuildDiagnostics().lines) do
        out[i] = type(l) == "table" and tostring(l.msg or l.text or l[2]) or tostring(l)
    end
    return out
end

test("debug: the report lists each setting off its default, with its value", function()
    local s = scene()
    s.NS.SetByPath("scale", 1.2)
    local n
    for _, l in ipairs(report(s)) do
        if l:find("scale = 1.2 (1)", 1, true) then n = "scale" end
        -- red under: `get` handed NS.GetSetting itself; the library calls it with the ROW.
        assertTrue(l:find("bar.shown = ", 1, true) == nil, "a setting at its default is listed: " .. l)
    end
    assertEqual(n, "scale")
end)

test("debug: the report lists the worn outfits, every outfit, the windows and what waits", function()
    local s = scene()
    local tank = s.outfit("Tank", "greatsword", "MainHandSlot", { trigger = "RIDING" })
    s.O.SetBinding(tank, 3)
    s.outfit("Lost", "greatsword", "MainHandSlot")
    s.St.Wear(tank, { hw = true })
    s.W:setCombat(true)
    s.NS.SecureQueue.Run("case.key", function() end)
    s.NS.States.Set("MOUNTED", true)
    local text = table.concat(report(s), "\n")
    for _, want in ipairs({ "'Tank' (" .. tank .. ")", "outfit " .. tank .. " 'Tank' Accessory, trigger RIDING on",
                            "key 3", "states on:", "MOUNTED", "window: hidden (closed)", "bar: hidden (switched off)",
                            "case.key" }) do
        assertTrue(text:find(want, 1, true) ~= nil, "the report lacks " .. want .. "\n" .. text)
    end
    s.W:setCombat(false); s.settle()
    s.NS.SetByPath("enabled", false)
    text = table.concat(report(s), "\n")
    -- red under: the zone section reading ZoneInfo alone while stood down.
    assertTrue(text:find("The addon is stood down: zones are not followed", 1, true) ~= nil, text)
    assertTrue(text:find("No zone outfits apply here", 1, true) == nil, "nobody read the zone")
    assertTrue(text:find("window: hidden (stood down)", 1, true) ~= nil, text)
end)

test("debug: the report stops listing outfits at forty and says how many are left", function()
    local s = scene()
    for i = 1, 45 do s.O.Create("Many " .. i, {}) end
    local n, more = 0, nil
    for _, l in ipairs(report(s)) do
        if l:find("^outfit o%d+") then n = n + 1 end
        more = more or l:match("(%d+) more outfits not listed")
    end
    -- red under: MAX_OUTFITS not read by outfitList.
    assertEqual(n, 40)
    assertEqual(more, "10", "45 made here and the 5 built in, less 40")
end)

-- ── quiet, and free when off (§4, §9) ─────────────────────────────────────────────────────────

test("debug: a steady state writes nothing", function()
    local s = scene()
    s.outfit("Falling", "greatsword", "MainHandSlot", { trigger = "FALLING" })
    s.settle(); s.W:setFlag("IsFalling", true); s.settle()
    s.said()
    for _ = 1, 60 do
        s.M.__fire("UNIT_AURA", "player"); s.M.__fire("ZONE_CHANGED"); s.M.__fire("BAG_UPDATE_DELAYED")
        s.M.__now = s.M.__now + 0.5
        s.M.__fireTimers()
    end
    local lines = s.said()
    -- red under: Dispatch writing its line for every tick of a fall.
    assertEqual(#lines, 0, table.concat(lines, " / "))
end)

-- The functions that put a debug line's text together.
local BUILDERS = { missedText = true, slotText = true, quoted = true, activeZones = true }

test("debug: with logging off nothing is written and no text is built", function()
    local s = scene(true)
    local built = {}
    local hook, mask, count = debug.gethook()
    debug.sethook(function()
        local name = debug.getinfo(2, "n").name
        if name and BUILDERS[name] then built[#built + 1] = name end
    end, "c")
    local ok, err = pcall(function()
        local tank = s.outfit("Tank", "greatsword", "MainHandSlot")
        local lost = s.O.Create("Lost", { HeadSlot = { id = 999999, name = "Lost Helm", link = "item:999999" } })
        s.St.Wear(tank, { now = true, hw = true }); s.settle()
        s.St.Wear(lost, { now = true, hw = true }); s.settle()
        s.W:setInstance({ name = "Warsong Gulch", type = "pvp", instanceID = 2106 })
        s.M.__fire("ZONE_CHANGED_NEW_AREA"); s.settle()
        s.G:addSet({ name = "Raid", items = {} }); s.M.__fire("EQUIPMENT_SETS_CHANGED"); s.settle()
        s.M.C_Container.PickupContainerItem(0, 1); s.M.EquipCursorItem(16); s.G:deliver(); s.settle()
    end)
    debug.sethook(hook, mask, count)
    assertTrue(ok, tostring(err))
    assertEqual(#s.D.buffer, 0, "lines written with logging off")
    -- red under: traceRecorded, traceZone, traceSync or traceUpdate without its NS.State.debug check.
    assertEqual(#built, 0, "text built with logging off: " .. table.concat(built, ", "))
end)
