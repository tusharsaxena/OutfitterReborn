local _, NS = ...
-- defaults/PreviewOutfits.lua — the test-mode placeholder outfits (design §8; smoke round 2 design
-- G7): seven sample outfits in two rows, read by modules/Preview.lua's Source (the bar) and by
-- modules/Window_ListModel.lua (the window), never by the store.
--
-- The fileID icons are shipped default trigger icons, so the release Currency check covers them on
-- both clients (docs/validate-seeds.md, the trigger rows' `icon`). Two samples carry none and resolve
-- through NS.OutfitIcon like a real outfit: Test Outfit 3, keyed as a seeded spec outfit, draws the
-- first specialization's icon (on WoW Forever the class-wide spec has no icon, so it draws the
-- default, as a real spec outfit does there: docs/test-sim/2026-12-09 TS-6), and Test Outfit 5 the
-- default 132724. Test Outfit 7's is a glyph from the vendored icon set in a color (`iconColor`),
-- through NS.Icon; with the library absent it is nil and the sample draws the default.
-- The display fields show one row feature each, and Test Outfit 6, like a real outfit with its
-- trigger switched off, two: `worn` (the window's worn box and the bar's worn highlight, TS-1), and,
-- on the window only, `em` (the Equipment Manager mark) and `status` (the name's color and, for
-- "disabled", the *(Disabled)* suffix; "banked" TS-3). Two samples carry a real `trigger` record,
-- read on the live path (docs/test-sim/2026-12-14 TS-1): the window's lightning by the live rule
-- (shown with an id, dimmed by `disabled` or Switch outfits automatically off) and the browse-only
-- outfit menu's Automation rows. Test Outfit 2's QUEST_TURNIN files under Questing on Retail and
-- Activities on WoW Forever (the OR-3 regroup); Test Outfit 6's FISHING is a trigger with settings,
-- switched off. Both ids exist on both clients. Each record is stamped `placeholder = true` (every write path in modules/Bar_Buttons.lua
-- and modules/Window_Rows.lua checks it first) and `id = "preview:<n>"`, which NS.Outfits.Get never
-- resolves (C28), on the first Rows() read.
--
-- THE HELD STATES (docs/test-sim/2026-12-30 TS-1, TS-2). `/or test full` and `/or test empty` hold
-- the views the default set does not reach. `full` is the seven samples with eleven more: twenty list
-- entries in a window of 14 rows, so the scroll bar shows; two rows of 8 and 10 on the bar; and Test
-- Outfit 8's name longer than its row. The added samples reuse the icons above, or draw the default,
-- so they name no new game content. `empty` is the two categories with no outfit in them.

local L = NS.L

local rows = {
    { categoryID = "Complete", outfits = {
        { name = L["Test Outfit 1"], icon = 132276, worn = true },
        { name = L["Test Outfit 2"], icon = 1376041, trigger = { id = "QUEST_TURNIN" } },
        { name = L["Test Outfit 3"], builtin = "SPEC_1" },
    } },
    { categoryID = "Accessory", outfits = {
        { name = L["Test Outfit 4"], icon = 132261, em = true },
        { name = L["Test Outfit 5"], status = "missing" },
        { name = L["Test Outfit 6"], icon = 136245, trigger = { id = "FISHING", disabled = true }, status = "disabled" },
        { name = L["Test Outfit 7"], icon = NS.Icon("ph:t-shirt"), iconColor = "33ccff", status = "banked" },
    } },
}

-- What `full` adds to each category, after its default samples; numbered on from Test Outfit 7.
local MORE = {
    Complete = {
        { name = L["Test Outfit %d, with a name longer than its row is wide"]:format(8), icon = 132261 },
        { icon = 132276 }, { icon = 136245 }, {}, { icon = 1376041 },
    },
    Accessory = { { icon = 136245 }, {}, { icon = 132276 }, { icon = 1376041 }, { icon = 132261 }, {} },
}

local emptyRows = { { categoryID = "Complete", outfits = {} }, { categoryID = "Accessory", outfits = {} } }
local stamped = 0   -- the samples numbered so far
local fullRows      -- built from `rows` and MORE the first time `full` is held

--- Stamp a record: the placeholder flag and its `preview:<n>` id, numbered across the default rows and
--- then across what `full` adds, so a sample keeps its id in every state.
local function stamp(rec)
    stamped = stamped + 1
    rec.placeholder, rec.id = true, "preview:" .. stamped
    rec.name = rec.name or L["Test Outfit %d"]:format(stamped)
    return rec
end

local function defaultRows()
    if stamped == 0 then
        for _, row in ipairs(rows) do
            for _, rec in ipairs(row.outfits) do stamp(rec) end
        end
    end
    return rows
end

local function buildFull()
    local out = {}
    for i, row in ipairs(defaultRows()) do
        out[i] = { categoryID = row.categoryID, outfits = {} }
        for j, rec in ipairs(row.outfits) do out[i].outfits[j] = rec end
        for _, rec in ipairs(MORE[row.categoryID]) do out[i].outfits[#out[i].outfits + 1] = stamp(rec) end
    end
    return out
end

NS.PreviewOutfits = { rows = rows }

--- The sample rows, in the shape the bar's sources answer: { { categoryID, outfits = { rec, ... } } }.
--- @param state string|nil  the held state, "full" or "empty" (NS.Preview.state); nil the default set
--- @return table[]
function NS.PreviewOutfits.Rows(state)
    if state == "empty" then return emptyRows end
    if state ~= "full" then return defaultRows() end
    fullRows = fullRows or buildFull()
    return fullRows
end

--- The sample record with id `id` (`preview:<n>`), or nil: the outfit menu's browse-only source
--- (smoke round 3 E4), whatever state is held. The record is the display copy; nothing writes to it.
--- @param id string
--- @return table|nil
function NS.PreviewOutfits.Get(id)
    for _, row in ipairs(fullRows or defaultRows()) do
        for _, rec in ipairs(row.outfits) do
            if rec.id == id then return rec end
        end
    end
    return nil
end
