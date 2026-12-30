-- tests/test_database.lua — the store (§3.1, §3.5): the migration stamp survives AceDB's logout
-- strip, a raising step holds it, the profile and char walks reach entries nobody is logged in on,
-- nothing reads the legacy gOutfitter_* tables (R4), and both resolveRoot functions answer their arms.

local T = _G.OUTFITTERREBORN_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

-- AceDB-3.0's removeDefaults, which its logout handler runs over every section before the client
-- writes the file: a scalar equal to its default goes, a table emptied by that goes with it.
local function removeDefaults(dest, src)
    for k, v in pairs(src or {}) do
        if type(v) == "table" and type(dest[k]) == "table" then
            removeDefaults(dest[k], v)
            if next(dest[k]) == nil then dest[k] = nil end
        elseif dest[k] == v then
            dest[k] = nil
        end
    end
end

--- A fresh instance with the files loaded and nothing initialized, the SavedVariables seeded with
--- `sv` and the runner's step list replaced by `steps`. Answers the instance and a restore.
local function seeded(sv, steps)
    local inst = T.load{ init = false }
    _G.OutfitterRebornDB = sv
    local list = inst.NS.__migrationSteps
    local saved = {}
    for i, s in ipairs(list) do saved[i] = s end
    if steps then
        for i = #list, 1, -1 do list[i] = nil end
        for i, s in ipairs(steps) do list[i] = s end
    end
    local function restore()
        for i = #list, 1, -1 do list[i] = nil end
        for i, s in ipairs(saved) do list[i] = s end
    end
    return inst, restore
end

local function initialize(inst)
    inst.mocks.LibStub("AceAddon-3.0"):InitializeAddon(inst.NS)
end

test("database: the schemaVersion stamp survives the logout strip", function()
    local inst = T.load()
    local NS = inst.NS
    assertEqual(NS.db.global.schemaVersion, NS.SCHEMA_VERSION)
    assertTrue(NS.SCHEMA_VERSION ~= NS.defaults.global.schemaVersion,
        "the current version must differ from the default, or AceDB strips it")
    removeDefaults(NS.db.global, NS.defaults.global)
    assertEqual(NS.db.global.schemaVersion, NS.SCHEMA_VERSION)
end)

test("database: a raising step holds the stamp where the last good step left it", function()
    local inst, restore = seeded(nil, {
        { to = 1, run = function() end },
        { to = 2, run = function() error("step 2 raised") end },
    })
    local ok, err = pcall(initialize, inst)
    restore()
    assertFalse(ok, "the raise reaches the caller")
    assertTrue(tostring(err):find("step 2 raised", 1, true) ~= nil, tostring(err))
    assertEqual(inst.NS.db.global.schemaVersion, 1)
end)

test("database: a profile step walks every stored profile, active or not", function()
    local seen = {}
    local inst, restore = seeded({ profiles = { Default = {}, Raid = { marker = "raid" }, Alt = {} } }, {
        { to = 1, scope = "profile", run = function(_, profile)
            seen[#seen + 1] = profile.marker or "?"
            profile.walked = true
        end },
    })
    initialize(inst)
    restore()
    assertEqual(#seen, 3, "every profile, the never-activated ones included")
    local sv = _G.OutfitterRebornDB
    assertTrue(sv.profiles.Raid.walked == true and sv.profiles.Alt.walked == true)
    assertEqual(inst.NS.db.global.schemaVersion, 1)
end)

test("database: a char step walks every stored character, logged in or not", function()
    local seen = {}
    local inst, restore = seeded({ char = { ["Other - Realm"] = { nextID = 9 }, ["Third - Realm"] = {} } }, {
        { to = 1, scope = "char", run = function(_, char)
            seen[#seen + 1] = char
            char.walked = true
        end },
    })
    initialize(inst)
    restore()
    assertEqual(#seen, 3, "both stored characters and the one logged in")
    local sv = _G.OutfitterRebornDB
    assertTrue(sv.char["Other - Realm"].walked == true, "a character nobody is logged in on")
    assertEqual(sv.char["Other - Realm"].nextID, 9, "a stored value is never replaced")
end)

test("database: a step already stamped never runs again", function()
    local runs = 0
    local inst, restore = seeded({ global = { schemaVersion = 1 } }, {
        { to = 1, run = function() runs = runs + 1 end },
    })
    initialize(inst)
    restore()
    assertEqual(runs, 0)
end)

test("database: step 2 drops the retired window.foreverdb from every stored profile (ISF-OR-01)", function()
    local inst, restore = seeded({
        global = { schemaVersion = 1 },
        profiles = { Default = { window = { foreverdb = false, drawer = false } },
                     Alt = { window = { foreverdb = true } }, Bare = {} },
    })
    initialize(inst)
    restore()
    local sv = _G.OutfitterRebornDB
    -- red under: no step 2, or one that walks only the active profile.
    assertEqual(sv.profiles.Default.window.foreverdb, nil)
    assertEqual(sv.profiles.Alt.window.foreverdb, nil, "a profile nobody is on")
    assertEqual(sv.profiles.Default.window.drawer, false, "the rest of the window table is kept")
    assertEqual(sv.profiles.Bare.window, nil, "a profile with no window table gains none")
    assertEqual(inst.NS.db.global.schemaVersion, inst.NS.SCHEMA_VERSION)
end)

-- ── step 3 (OR-3): stored triggers that left this client ────────────────────────────────────────

local FOREVER = dofile("tests/_kit/mock_client.lua").current() == "forever"

local function triggerChar(id, name, tid)
    return { outfits = { [id] = { id = id, name = name, trigger = { id = tid },
                                  triggerParams = { [tid] = { spec2 = true } }, triggerState = { [tid] = { x = 1 } } } } }
end

test("database: step 3 removes a trigger that left this client, one line per outfit, every character", function()
    -- TALENT_TREE left WoW Forever (one class-wide spec), SPIRIT_REGEN left Retail (no five-second rule).
    local gone, kept = FOREVER and "TALENT_TREE" or "SPIRIT_REGEN", FOREVER and "SPIRIT_REGEN" or "TALENT_TREE"
    local inst, restore = seeded({
        global = { schemaVersion = 2 },
        char = { ["Other - Realm"] = triggerChar("o1", "Gone outfit", gone),
                 ["Third - Realm"] = triggerChar("o2", "Kept outfit", kept) },
    })
    initialize(inst)
    restore()
    local sv = _G.OutfitterRebornDB
    local o1, o2 = sv.char["Other - Realm"].outfits.o1, sv.char["Third - Realm"].outfits.o2
    -- red under: no step 3, or one that walks only the logged-in character.
    assertEqual(o1.trigger, nil, gone .. " is gone from a character nobody is logged in on")
    assertEqual(o1.triggerParams[gone], nil, "its params go with it")
    assertEqual(o1.triggerState[gone], nil, "and its saved state")
    assertEqual(o1.name, "Gone outfit", "the outfit itself stays")
    -- red under: a step that drops every trigger it cannot see (the other client's row is not this one's).
    assertEqual(o2.trigger.id, kept, kept .. " still works here and is kept")
    assertTrue(o2.triggerParams[kept].spec2, "with its params")
    local lines = {}
    for _, line in ipairs(inst.mocks.__printed()) do
        if line:find("does nothing on this client", 1, true) then lines[#lines + 1] = line end
    end
    -- red under: a removal with no chat line (a silent drop), or a line per character walked.
    assertEqual(#lines, 1, table.concat(lines, " | "))
    assertTrue(lines[1]:find("Gone outfit", 1, true) ~= nil, lines[1])
    assertEqual(inst.NS.db.global.schemaVersion, 3)
end)

test("database: step 3 leaves an outfit with no trigger, or one it does not list, alone", function()
    local plain = triggerChar("o1", "No trigger", "RESTING")
    plain.outfits.o1.trigger, plain.outfits.o1.triggerParams, plain.outfits.o1.triggerState = nil, nil, nil
    local inst, restore = seeded({
        global = { schemaVersion = 2 },
        char = { ["Other - Realm"] = plain,
                 ["Third - Realm"] = triggerChar("o2", "Unlisted", "RESTING") },
    })
    -- red under: `to = entry and entry[client]` reads false for an unlisted id, and false ~= nil
    -- sent a nil trigger to moveTrigger (the 2026-12-14 first-load error at Outfits_Schema.lua:147).
    initialize(inst)
    restore()
    local sv = _G.OutfitterRebornDB
    assertEqual(sv.char["Other - Realm"].outfits.o1.trigger, nil)
    assertEqual(sv.char["Other - Realm"].outfits.o1.name, "No trigger")
    assertEqual(sv.char["Third - Realm"].outfits.o2.trigger.id, "RESTING", "an unlisted id is kept")
    for _, line in ipairs(inst.mocks.__printed()) do
        assertFalse(line:find("does nothing on this client", 1, true) ~= nil, "nothing was removed: " .. line)
    end
    assertEqual(inst.NS.db.global.schemaVersion, 3)
end)

test("database: step 3 maps a renamed id to its new one, params and state included, with no line", function()
    local inst, restore = seeded({
        global = { schemaVersion = 2 },
        char = { ["Other - Realm"] = triggerChar("o1", "Renamed", "OLD_REST") },
    })
    inst.NS.TriggerCatalog.MOVED.OLD_REST = { retail = "RESTING", forever = "RESTING", name = "Old rest" }
    initialize(inst)
    restore()
    inst.NS.TriggerCatalog.MOVED.OLD_REST = nil
    local o1 = _G.OutfitterRebornDB.char["Other - Realm"].outfits.o1
    -- red under: moveTrigger dropping a mapped id instead of following it.
    assertEqual(o1.trigger.id, "RESTING")
    assertTrue(o1.triggerParams.RESTING.spec2, "the params follow the id")
    assertEqual(o1.triggerParams.OLD_REST, nil)
    assertEqual(o1.triggerState.RESTING.x, 1, "and the saved state")
    for _, line in ipairs(inst.mocks.__printed()) do
        assertFalse(line:find("does nothing on this client", 1, true) ~= nil, "a mapped id says nothing: " .. line)
    end
end)

test("database: a profile reset gives the defaults at the current shape, and keeps db.char", function()
    local inst = T.load()
    local NS = inst.NS
    NS.db.char.outfits.o1 = { id = "o1", name = "Kept" }
    NS.db.profile.auto.enabled = false
    NS.db:ResetProfile()
    assertEqual(NS.db.profile.auto.enabled, true)
    assertEqual(NS.db.char.outfits.o1.name, "Kept", "a profile reset never reaches the outfits (H7)")
    assertEqual(NS.db.global.schemaVersion, NS.SCHEMA_VERSION)
end)

test("database: nothing reads the legacy gOutfitter_* SavedVariables (R4)", function()
    for _, rel in ipairs(T.loadedAddonFiles) do
        local f = assert(io.open(T.root .. "/" .. rel, "r"))
        local text = f:read("*a")
        f:close()
        assertFalse(text:find("gOutfitter_", 1, true) ~= nil, rel .. " names a gOutfitter_ table")
    end
end)

test("database: the settings root answers global.* under db.global and the rest under db.profile", function()
    local NS = T.NS
    local root, first = NS.ResolveSettingsRoot({ "global", "minimap", "hide" })
    assertEqual(root, NS.db.global)
    assertEqual(first, 2)
    root, first = NS.ResolveSettingsRoot({ "auto", "enabled" })
    assertEqual(root, NS.db.profile)
    assertEqual(first, 1)
    -- It has no outfit arm: an `outfit.*` path lands in the profile, never in db.char.
    root = NS.ResolveSettingsRoot({ "outfit", "icon" }, "o1")
    assertEqual(root, NS.db.profile)
end)

test("database: the outfit root answers outfit.* and trigger.* for a known id", function()
    local inst = T.load()
    local NS = inst.NS
    local rec = { id = "o3", name = "Fishing" }
    NS.db.char.outfits.o3 = rec
    local root, first = NS.ResolveOutfitRoot({ "outfit", "icon" }, "o3")
    assertEqual(root, rec)
    assertEqual(first, 2)
    root, first = NS.ResolveOutfitRoot({ "trigger", "FISHING", "delay" }, "o3")
    assertEqual(type(rec.triggerParams), "table", "triggerParams is created on demand")
    assertEqual(root, rec.triggerParams)
    assertEqual(first, 2)
end)

test("database: the outfit root refuses a nil id, an unknown id and any other first segment", function()
    local inst = T.load()
    local NS = inst.NS
    NS.db.char.outfits.o1 = { id = "o1" }
    local root, why = NS.ResolveOutfitRoot({ "outfit", "icon" }, nil)
    assertEqual(root, nil)
    assertEqual(why, "no outfit")
    root, why = NS.ResolveOutfitRoot({ "outfit", "icon" }, "o99")
    assertEqual(root, nil)
    assertEqual(why, "no outfit")
    root = NS.ResolveOutfitRoot({ "auto", "enabled" }, "o1")
    assertEqual(root, nil)
end)

-- ── final (P4.6): the character store the outfit store writes ───────────────────────────────────

test("database: db.char starts in the §3.1 shape, and the outfit store's writes land in it", function()
    local inst = T.load()
    local NS = inst.NS
    local c = NS.db.char
    assertEqual(c.seeded, false)
    assertEqual(c.nextID, 1)
    assertEqual(next(c.outfits), nil)
    assertEqual(#c.order.Complete + #c.order.Accessory, 0)
    assertEqual(next(c.bindings), nil); assertEqual(#c.stack, 0); assertEqual(#c.recent, 0)
    assertEqual(c.emPreserved, nil)
    local id = NS.Outfits.Create("Kept", {})
    assertTrue(rawequal(NS.db.char.outfits[id], NS.Outfits.Get(id)), "the record is the store's own table")
    local root, first = NS.ResolveOutfitRoot({ "outfit", "icon" }, id)
    assertTrue(rawequal(root, NS.Outfits.Get(id))); assertEqual(first, 2)
    -- A profile callback never reaches it (H7): every one of the three, with a real outfit stored.
    -- red under: NS.OnProfileChanged resetting db.char (the outfit and nextID go with the profile).
    NS.db:SetProfile("Alt"); NS.db:CopyProfile("Default"); NS.db:ResetProfile()
    assertEqual(NS.Outfits.Get(id).name, "Kept")
    assertEqual(NS.db.char.nextID, 2)
end)

-- LibKa0s v1.151.0 (Options minor 44): the library keeps unsaved text of a settings text box in memory,
-- and a host forgets it, all of it, when its profile is changed, copied or reset.
test("database: a profile switch, copy and reset each drop the settings page's unsaved text", function()
    local NS = T.load().NS
    assertEqual(type(NS.Helpers.DropSaveDrafts), "function", "the library carries no DropSaveDrafts")
    local calls, given = 0, 0
    NS.Helpers.DropSaveDrafts = function(...) calls, given = calls + 1, given + select("#", ...) end
    -- red under: no DropSaveDrafts call in NS.OnProfileChanged (core/Database.lua).
    NS.db:SetProfile("Alt")
    assertEqual(calls, 1, "the switch")
    NS.db:CopyProfile("Default")
    assertEqual(calls, 2, "the copy")
    NS.db:ResetProfile()
    assertEqual(calls, 3, "the reset")
    assertEqual(given, 0, "called with rows: only their text would go")
end)
