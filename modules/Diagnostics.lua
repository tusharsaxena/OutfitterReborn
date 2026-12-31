local _, NS = ...
-- modules/Diagnostics.lua — this addon's sections of `/or diagnostics` (debug-logging-§14); the library
-- writes the markers, the identity header, the per-section pcall and the cap. The zone and equip
-- sections are the two halves of `/or zone` (NS.States.ZoneInfo, NS.Equip.Diagnostic with its STUCK
-- tripwire, INV §16 quirk 4); bindings lists the trigger bindings switched off for the session.
--
-- CALLS (at call time, no nil guard; design §12): NS.States, NS.Equip, NS.TriggerBinder, NS.Outfits,
-- NS.Stack.Selected, NS.Inventory.Missing, NS.Dock.State, NS.Bar.ShouldShow, NS.SecureQueue.Waiting.

NS.Diagnostics = NS.Diagnostics or {}

--- Every outfit of this character, and those with a trigger. Walked over db.char.outfits.
local function outfitCounts()
    local outfits = NS.db and NS.db.char and NS.db.char.outfits
    local n, m = 0, 0
    if type(outfits) == "table" then
        for _, outfit in pairs(outfits) do
            n = n + 1
            local trigger = type(outfit) == "table" and outfit.trigger or nil
            if type(trigger) == "table" and trigger.id then m = m + 1 end
        end
    end
    return n, m
end

--- The keys of a set, sorted, so the report reads the same from run to run.
local function sortedKeys(set)
    local keys = {}
    for k in pairs(set or {}) do keys[#keys + 1] = k end
    table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
    return keys
end

--- Each line of `lines` as one report line.
local function addLines(out, tag, lines)
    for _, line in ipairs(lines or {}) do out:add(tag, "%s", line) end
end

--- The faulted bindings ("outfitId:triggerId" and the error that switched each off), then the trigger
--- ids no descriptor answers.
local function bindings(out)
    local B = NS.TriggerBinder
    local keys = sortedKeys(B.faulted)
    if #keys == 0 then
        out:add("Diag", "faulted bindings -")
    else
        out:add("Diag", "faulted bindings: %s", #keys)
        for _, key in ipairs(keys) do out:add("Diag", "faulted %s: %s", key, B.faulted[key]) end
    end
    out:list("Diag", "unavailable triggers", sortedKeys(B.unavailable))
end

-- One stack entry: an outfit by name and id, or a temporary one by the slots it holds.
local function wornEntry(out, i, entry)
    if entry.temp then
        return out:joined("Diag", ("worn %d. temporary outfit:"):format(i), sortedKeys(entry.temp))
    end
    local rec = NS.Outfits.Get(entry.id)
    out:add("Diag", "worn %s. '%s' (%s)%s", i, rec and rec.name or "?", entry.id, entry.layer and " on its own layer" or "")
end

--- The worn outfits, bottom to top, and the window's selection.
local function worn(out)
    local stack = NS.db.char.stack or {}
    if #stack == 0 then out:add("Diag", "worn -") end
    for i, entry in ipairs(stack) do wornEntry(out, i, entry) end
    local sel = NS.Outfits.Get(NS.Stack.Selected())
    out:add("Diag", "selected=%s", sel and sel.name or "none")
end

local MAX_OUTFITS = 40   -- the report's per-list limit (debug-logging-§14)

-- How many of a native outfit's items are not to be found: not read while stood down, nor for an
-- Equipment Manager outfit, whose read would write its record.
local function missingText(rec)
    if rec.kind == "em" then return "in the Equipment Manager" end
    if NS.IsStoodDown() then return "missing not read" end
    return ("missing=%d"):format(#(NS.Inventory.Missing(rec)))
end

local function triggerText(rec)
    local tr = rec.trigger
    if type(tr) ~= "table" or not tr.id then return "none" end
    return tostring(tr.id) .. (tr.disabled and " off" or tr.combatDisabled and " on, not in combat" or " on")
end

--- Every outfit: its name and id, its trigger and whether that is on, what is missing, its key.
local function outfitList(out)
    local O, n = NS.Outfits, 0
    for _, category in ipairs(O.Categories()) do
        for id, rec in O.Each(category) do
            n = n + 1
            if n <= MAX_OUTFITS then
                out:add("Diag", "outfit %s '%s' %s, trigger %s, %s, key %s", id, rec.name, category, triggerText(rec),
                    missingText(rec), O.BindingOf(id) or "none")
            end
        end
    end
    if n == 0 then out:add("Diag", "outfits -") end
    if n > MAX_OUTFITS then out:add("Diag", "%s more outfits not listed", n - MAX_OUTFITS) end
end

-- The live state: what is on, whether the window and the bar are up and why not, what waits for combat.
local function live(out)
    if NS.IsStoodDown() then
        out:add("Diag", "states: the addon is stood down")
    else
        out:joined("Diag", "states on:", NS.States.ActiveIds())
    end
    out:add("Diag", "window: %s", NS.Dock.State())
    local shown, why, detail = NS.Bar.ShouldShow()
    if shown then
        out:add("Diag", "bar: shown")
    else
        out:add("Diag", "bar: hidden (%s%s)", why, detail or "")
    end
    out:joined("Diag", "held for combat:", NS.SecureQueue.Waiting())
end

--- Where the player is; while stood down no zone is followed, so the zone outfits are not known.
local function zone(out)
    local lines = NS.States.ZoneInfo()
    if NS.IsStoodDown() then lines = { lines[1], "The addon is stood down: zones are not followed" } end
    addLines(out, "Zone", lines)
end

--- Read state, never act: no hold, no event, no timer, safe in combat. `out:add` formats %s-only and
--- runs every argument through safeToString, so pass RAW values.
function NS.Diagnostics.Sections()
    local LC = NS.lifecycle
    return {
        { "identity", function(out)
            local db = NS.db
            out:add("Diag", "schema stored=%s code=%s", db and db.global.schemaVersion, NS.SCHEMA_VERSION)
            out:add("Diag", "profile=%s", db and db:GetCurrentProfile())
            out:add("Diag", "enabled=%s stoodDown=%s", NS.GetSetting("enabled"), LC and LC:IsDown())
            out:joined("Diag", "holds", LC and LC:Holds() or {})
        end },
        { "settings", function(out)
            -- The library hands `get` the ROW; NS.GetSetting takes its path (DC-12).
            out:nonDefaults(NS.Schema.AllRows(), function(row) return NS.GetSetting(row.path) end,
                function(row) return row.default end, nil, { always = { "enabled" } })
        end },
        { "state", function(out)
            local n, m = outfitCounts()
            out:add("Diag", "outfits=%s with triggers=%s", n, m)
            -- The old addon beside this one (design §4.7, warn only): both change gear.
            out:add("Diag", "legacy Outfitter loaded=%s", NS.State.legacyLoaded == true)
            out:add("Diag", "testMode=%s", NS.State.testMode == true)
            live(out)
        end },
        { "worn", worn },
        { "outfits", outfitList },
        { "zone", zone },
        { "equip", function(out) addLines(out, "Equip", NS.Equip.Diagnostic()) end },
        { "bindings", bindings },
        { "rejected", function(out)
            out:list("Diag", "rejected events", NS.rejectedEvents or {})
            out:list("Diag", "binder rejected events", NS.TriggerBinder.rejected)
        end },
        -- The timed opens and transitions this session (NS.OpenTimer; DebugLogTiming 1), and the
        -- large-data line performance-§14 asks of every addon: this one loads none.
        { "timing", function(out)
            out:add("Diag", "large data loads: none")
            local D = NS.DebugLog
            if D and D.TimingSection then D.TimingSection(out) end
        end },
    }
end
