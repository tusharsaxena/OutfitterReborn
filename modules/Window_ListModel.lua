local _, NS = ...
-- modules/Window_ListModel.lua — NS.WindowListModel: what the outfit list shows, in order (design §7.3,
-- INV §7.2). PURE: it builds entries and draws nothing, so modules/Window.lua renders it and
-- tests/test_list_model.lua reads it without a frame.
--
-- THE ORDER. The outfit categories (O.Categories: Complete, then Accessory), each header always
-- shown and its outfits sorted by name, nil names last, the EM copy first on a tie
-- (Outfitter.CompareOutfitNames, Outfitter.lua:3075). Then the item sections Inventory answers
-- (Odds 'n ends, Warbound until equipped, Unopened), each already sorted by
-- NS.Inventory.CompareItems and left out when empty or when the Outfit Window page turned it off
-- (`window.sections.<key>`, smoke round 3 E11). A collapsed category keeps its header.
--
-- AN ENTRY is { kind, id, depth } plus, per kind: a category's `label`, `desc` and `collapsed`; an
-- outfit's `status` (read through the status cache); an item's `item` (the info).
--
-- TEST MODE (smoke round 2 design G7). While NS.Preview is on, the list is the sample outfits of
-- defaults/PreviewOutfits.lua under their category headers, in the file's order, each entry marked
-- `placeholder` and carrying its record (`rec`; NS.Outfits.Get never resolves a `preview:` id) and the
-- sample's display `status`. No item section is listed: an item row arms its secure child with a
-- real bag slot (modules/Window_Rows.lua), which a sample list must never do.
--
-- THE CACHES (PL-R-OutfitterReborn F3, performance-§13). The window's builds and the Outfits broker's
-- hover read three things only an outfit or an inventory change moves: each outfit's status, each
-- category's sorted ids and the item sections. LM keeps them, and modules/Window.lua's bus receivers
-- drop them through LM.Invalidate: "status" the statuses; "inventory" the statuses and the sections;
-- "outfits" all three. A fold, a reopen or test mode's stop then rebuilds the entries from the
-- cached parts with no bag walk and no sort. Sections holding an item whose info was not settled yet
-- (no level, or no settled binding) are read again at the next rebuild once the inventory cache has
-- been flushed since they were built (GET_ITEM_INFO_RECEIVED: LM.Stale), so a late level or binding
-- still reaches the list. Item data arriving marks nothing by itself: GET_ITEM_INFO_RECEIVED fires
-- for every item the client caches anywhere, and a window rebuild on each would cost more than the
-- old wait for the next change.
-- LM.Build reads the caches only when asked (`cached`); with no flag it builds everything afresh,
-- as tests/test_list_model.lua reads it. A cached build also leaves each outfit's status unread
-- (`statusPending`): the window reads it for the rows it binds (LM.BindStatus), so a rebuild after an
-- inventory change reads 14 statuses, not one per outfit.
--
-- CALLS (at call time; design §12): NS.Outfits.Categories/Ids/Get/Status, NS.Inventory.ItemSections/
-- Flushes, NS.Preview.IsActive, NS.PreviewOutfits.Rows, NS.GetSetting.

local LM = {}
NS.WindowListModel = LM

local L = NS.L

-- Each header's label and its hover description (cCompleteOutfits .. cWarboundCategoryDescription).
-- The item sections are keyed by Inventory's section key; its labelKey is the same enUS text.
local LABEL = {
    Complete = L["Complete outfits"],
    Accessory = L["Accessories"],
    unused = L["Odds 'n ends"],
    warbound = L["Warbound until equipped"],
    boe = L["Unopened"],
}
local DESC = {
    Complete = L["Complete outfits have all slots specified. Wearing one takes every other outfit off."],
    Accessory = L["Accessory outfits have some, but not all, slots specified. You can wear as many as you like at once."],
    unused = L["Odds 'n ends lists the soulbound items none of your outfits uses."],
    warbound = L["Warbound until equipped lists the warbound items that become soulbound once equipped."],
    boe = L["Unopened lists the items still in their original Binds on Equip state."],
}
LM.LABEL, LM.DESC = LABEL, DESC

--- The outfit list's order: by name, a nil name last, then the EM copy first, then by id.
--- @param a table { id, name, em }
--- @param b table
--- @return boolean
function LM.CompareOutfits(a, b)
    if a.name ~= b.name then
        if a.name == nil then return false end
        if b.name == nil then return true end
        return a.name < b.name
    end
    if a.em ~= b.em then return a.em end
    return a.id < b.id
end

--- One category's outfit ids in display order.
--- @param category string
--- @return string[]
function LM.SortedIds(category)
    local O = NS.Outfits
    local keyed = {}
    for _, id in ipairs(O.Ids(category)) do
        local rec = O.Get(id)
        local name = rec and rec.name
        keyed[#keyed + 1] = { id = id, name = type(name) == "string" and name or nil, em = rec ~= nil and rec.kind == "em" }
    end
    table.sort(keyed, LM.CompareOutfits)
    local out = {}
    for i, k in ipairs(keyed) do out[i] = k.id end
    return out
end

-- ── the caches ────────────────────────────────────────────────────────────────────────────────

local cache = { status = {}, sorted = {}, sections = nil, flushes = nil, unsettled = false }

local function wipe(t) for k in pairs(t) do t[k] = nil end end

--- Drop what a change moved: "status" the outfit statuses, "inventory" the statuses and the item
--- sections, "outfits" the statuses, the sections and every category's sorted ids.
--- @param kind string
function LM.Invalidate(kind)
    wipe(cache.status)
    if kind == "inventory" or kind == "outfits" then cache.sections = nil end
    if kind == "outfits" then wipe(cache.sorted) end
end

--- The shared status cache (id -> status, false for none), the window's and the broker's.
--- @return table
function LM.StatusCache() return cache.status end

--- One category's sorted outfit ids, kept until an outfit change (LM.Invalidate("outfits")).
--- @param category string
--- @return string[]
function LM.CachedSortedIds(category)
    local ids = cache.sorted[category]
    if not ids then
        ids = LM.SortedIds(category)
        cache.sorted[category] = ids
    end
    return ids
end

local function anyUnsettled(sections)
    for _, section in ipairs(sections) do
        for _, item in ipairs(section.items) do
            if item.level == nil or item.bind == nil then return true end
        end
    end
    return false
end

--- Whether the kept sections may be out of date: they hold an unsettled item and the inventory cache
--- has been flushed since they were built (item data arrived). LM.CachedSections reads them again.
--- @return boolean
function LM.Stale()
    return cache.sections ~= nil and cache.unsettled and cache.flushes ~= NS.Inventory.Flushes()
end

--- The item sections (NS.Inventory.ItemSections), kept until an inventory or outfit change.
--- @return table[]
function LM.CachedSections()
    if LM.Stale() then cache.sections = nil end
    if not cache.sections then
        cache.flushes = NS.Inventory.Flushes()
        cache.sections = NS.Inventory.ItemSections()
        cache.unsettled = anyUnsettled(cache.sections)
    end
    return cache.sections
end

--- O.Status through `statusCache` (id -> status, false for none; not the inventory cache); the
--- window passes LM.StatusCache(), which LM.Invalidate wipes.
--- @param id string
--- @param statusCache table
--- @return string|nil
function LM.Status(id, statusCache)
    local s = statusCache[id]
    if s == nil then
        s = NS.Outfits.Status(id) or false
        statusCache[id] = s
    end
    return s or nil
end

--- Fill a cached build's outfit entry's status before its row is bound (THE CACHES).
--- @param entry table|nil
--- @param statusCache table
function LM.BindStatus(entry, statusCache)
    if entry and entry.statusPending then
        entry.status = LM.Status(entry.id, statusCache)
        entry.statusPending = nil
    end
end

local function header(out, id, collapsed, labelKey)
    out[#out + 1] = {
        kind = "category", id = id, depth = 0,
        label = LABEL[id] or (labelKey and L[labelKey]) or tostring(id),
        desc = DESC[id],
        collapsed = collapsed[id] == true or nil,
    }
    return collapsed[id] ~= true
end

-- Test mode's list: the samples under their headers, and nothing else.
local function sampleEntries(collapsed)
    local out = {}
    for _, row in ipairs(NS.PreviewOutfits.Rows(NS.Preview.state)) do
        if header(out, row.categoryID, collapsed) then
            for _, rec in ipairs(row.outfits) do
                out[#out + 1] = { kind = "outfit", id = rec.id, depth = 1, rec = rec, placeholder = true,
                                  status = rec.status }
            end
        end
    end
    return out
end

-- One category's outfit rows. From THE CACHES a row's status is read when it is bound
-- (statusPending, LM.BindStatus); otherwise it is read now.
local function outfitEntries(out, ids, statusCache, cached)
    for _, id in ipairs(ids) do
        if cached then
            out[#out + 1] = { kind = "outfit", id = id, depth = 1, statusPending = true }
        else
            out[#out + 1] = { kind = "outfit", id = id, depth = 1, status = LM.Status(id, statusCache) }
        end
    end
end

-- One item section's rows.
local function itemEntries(out, section)
    for i, item in ipairs(section.items) do
        out[#out + 1] = { kind = "item", id = section.key .. ":" .. i, depth = 1, item = item }
    end
end

--- The list's entries, top to bottom.
--- @param collapsed table|nil  category id -> true (session only)
--- @param statusCache table|nil  id -> status (LM.Status)
--- @param cached boolean|nil  read the sorted ids and the item sections from THE CACHES
--- @return table[]
function LM.Build(collapsed, statusCache, cached)
    collapsed, statusCache = collapsed or {}, statusCache or {}
    if NS.Preview.IsActive() then return sampleEntries(collapsed) end
    local sortedIds = cached and LM.CachedSortedIds or LM.SortedIds
    local sections = cached and LM.CachedSections() or NS.Inventory.ItemSections()
    local out = {}
    for _, cat in ipairs(NS.Outfits.Categories()) do
        if header(out, cat, collapsed) then
            outfitEntries(out, sortedIds(cat), statusCache, cached)
        end
    end
    for _, section in ipairs(sections) do
        if NS.GetSetting("window.sections." .. section.key) ~= false
            and header(out, section.key, collapsed, section.labelKey) then
            itemEntries(out, section)
        end
    end
    return out
end
