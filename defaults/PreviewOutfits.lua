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

local stamped = false

--- Stamp every record once: the placeholder flag and its `preview:<n>` id, numbered across the rows.
local function stamp()
    local n = 0
    for _, row in ipairs(rows) do
        for _, rec in ipairs(row.outfits) do
            n = n + 1
            rec.placeholder, rec.id = true, "preview:" .. n
        end
    end
    stamped = true
end

NS.PreviewOutfits = { rows = rows }

--- The sample rows, in the shape the bar's sources answer: { { categoryID, outfits = { rec, ... } } }.
--- @return table[]
function NS.PreviewOutfits.Rows()
    if not stamped then stamp() end
    return rows
end

--- The sample record with id `id` (`preview:<n>`), or nil: the outfit menu's browse-only source
--- (smoke round 3 E4). The record is the display copy; nothing writes to it.
--- @param id string
--- @return table|nil
function NS.PreviewOutfits.Get(id)
    for _, row in ipairs(NS.PreviewOutfits.Rows()) do
        for _, rec in ipairs(row.outfits) do
            if rec.id == id then return rec end
        end
    end
    return nil
end
