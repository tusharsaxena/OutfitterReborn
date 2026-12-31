local _, NS = ...
-- modules/Bank.lua — NS.Bank: deposit, withdraw and the missing-items report (design §5.13; INV §3.7;
-- Outfitter.lua:6912-7068, 7718-7747 at 7ea3dc3).
--
-- Every move refuses while stood down, unless the bank frame is open (NS.Inventory.BankOpen), and in
-- combat; it runs inside one equipment bracket (NS.Equip.Batch) and ends with
-- NS.Outfits.Changed(id, "bank"). The moves are NS.Changes.ForMoves lists carried out by
-- NS.Equip.Execute: a deposit into the bank's empty slots with the "bankFull" line, a withdraw into
-- the carried bags' with "withdrawFull". A deposit clears the window's selection first, so the items
-- it puts away are not recorded into the selected outfit (INV §3.7).
--
-- THE OTHERS. Deposit-others claims this outfit's items in the pass first, so an item it shares with
-- another outfit stays; one item two others share moves once. Withdraw-others is implemented (the
-- legacy one called an undefined ExecuteEquipmentChangeList2 and passed an undefined cache; INV §3.7
-- Fix): every other outfit's banked items come to the bags.
--
-- The warband bank is not scanned (O19; docs/known-limitations.md).
--
-- CALLS (at call time, no nil guard; design §12): NS.Inventory.BankOpen/IsBankBag/Cache/Missing,
-- NS.Outfits, NS.Stack.Select, NS.Equip.Batch/Execute, NS.Changes.ForMoves, NS.Moves and
-- NS.PlayerState.InCombat.

local Bank = {}
NS.Bank = Bank

local L = NS.L
local ID = NS.ItemData

--- Whether the bank frame is open.
--- @return boolean
function Bank.IsOpen()
    return NS.Inventory.BankOpen()
end

-- The refusal line for a move now and the debug line's word for it, or nil.
local function refusal()
    local down = NS.StoodDownRefusal()
    if down then return down, "stood down" end
    if not NS.Inventory.BankOpen() then return L["The bank must be open"], "the bank is closed" end
    if NS.PlayerState.InCombat() then return L["Bank items can't be moved in combat."], "combat" end
    return nil
end

local function inBank(info) return info.loc ~= nil and NS.Inventory.IsBankBag(info.loc.bag) end
local function notInBank(info) return not inBank(info) end
local function never() return false end

-- Every outfit but `id`, in display order.
local function others(id)
    local O, out = NS.Outfits, {}
    for _, category in ipairs(O.Categories()) do
        for _, other in ipairs(O.Ids(category)) do
            if other ~= id then out[#out + 1] = O.Get(other) end
        end
    end
    return out
end

local function append(into, list)
    for _, c in ipairs(list) do into[#into + 1] = c end
end

-- Move them; answers how many moves were asked for and how many more than the free slots that was.
local function execute(changes, toBank)
    local slots = toBank and NS.Moves.EmptyBankSlots() or NS.Moves.EmptyBagSlots()
    local over = math.max(0, #changes - #slots)
    NS.Equip.Execute(changes, slots, toBank and "bankFull" or "withdrawFull")
    return #changes, over
end

-- Refuse or run `body(rec)` inside one bracket, then announce the edit. A body that raised (Batch
-- surfaced it) answers false and announces nothing (ORB-11). `what` names the move in the one debug
-- line each request writes; `body` answers execute's two counts.
local function run(id, what, body)
    local rec = NS.Outfits.Get(id)
    local why, word = refusal()
    if why then
        NS.Debug("Bank", "%s '%s': refused (%s)", what, rec and rec.name, word)
        return false, why
    end
    if not rec then return false end
    local moves, over = 0, 0
    if not NS.Equip.Batch(function() moves, over = body(rec) end) then
        NS.Debug("Bank", "%s '%s': failed", what, rec.name)
        return false
    end
    NS.Debug("Bank", over > 0 and "%s '%s': %s to move, %s without a free slot" or "%s '%s': %s to move",
        what, rec.name, moves, over)
    NS.Outfits.Changed(id, "bank")
    return true
end

-- ── deposit ───────────────────────────────────────────────────────────────────────────────────

-- Take out of `items` what `other` uses in the same slot or its alternate (the legacy SubtractOutfit
-- with alternate slots, Outfitter.lua:4381).
local function subtract(items, other, cache)
    local theirs = NS.Outfits.Items(other)
    for slot, item in pairs(items) do
        local alt = ID.FULL_ALT_SLOT[slot]
        if cache:Same(item, theirs[slot]) or (alt ~= nil and cache:Same(item, theirs[alt])) then
            items[slot] = nil
        end
    end
end

-- Unique: subtract the items of every other outfit that has nothing banked.
local function subtractShared(rec, items, cache)
    for _, other in ipairs(others(rec.id)) do
        local _, banked = NS.Inventory.Missing(other)
        if #banked == 0 then subtract(items, other, cache) end
    end
end

--- Put the outfit's items that are not in the bank into it. `uniqueOnly` keeps the items another
--- outfit with nothing banked also uses (INV §3.7).
--- @param id string
--- @param uniqueOnly boolean|nil
--- @return boolean ok, string|nil why
function Bank.Deposit(id, uniqueOnly)
    return run(id, uniqueOnly and "deposit unique" or "deposit", function(rec)
        NS.Stack.Select(nil)
        local cache = NS.Inventory.Cache()
        local items = {}
        for slot, item in pairs(NS.Outfits.Items(rec)) do items[slot] = item end
        if uniqueOnly then subtractShared(rec, items, cache) end
        return execute((NS.Changes.ForMoves(items, cache, notInBank)), true)
    end)
end

-- The moves of every other outfit's items `filter` keeps; with `claimKept`, the outfit's own items
-- are claimed in the pass first, so none of them moves.
local function othersMoves(rec, filter, claimKept)
    local cache, pass = NS.Inventory.Cache(), nil
    if claimKept then
        local _
        _, pass = NS.Changes.ForMoves(NS.Outfits.Items(rec), cache, never)
    end
    local all = {}
    for _, other in ipairs(others(rec.id)) do
        local changes
        changes, pass = NS.Changes.ForMoves(NS.Outfits.Items(other), cache, filter, pass)
        append(all, changes)
    end
    return all
end

--- Put every other outfit's items in the bank, except the ones this outfit uses.
--- @param id string
--- @return boolean ok, string|nil why
function Bank.DepositOthers(id)
    return run(id, "deposit others for", function(rec)
        NS.Stack.Select(nil)
        return execute(othersMoves(rec, notInBank, true), true)
    end)
end

-- ── withdraw ──────────────────────────────────────────────────────────────────────────────────

--- Bring the outfit's banked items to the bags.
--- @param id string
--- @return boolean ok, string|nil why
function Bank.Withdraw(id)
    return run(id, "withdraw", function(rec)
        return execute((NS.Changes.ForMoves(NS.Outfits.Items(rec), NS.Inventory.Cache(), inBank)), false)
    end)
end

--- Bring every other outfit's banked items to the bags (INV §3.7 Fix).
--- @param id string
--- @return boolean ok, string|nil why
function Bank.WithdrawOthers(id)
    return run(id, "withdraw others for", function(rec)
        return execute(othersMoves(rec, inBank, false), false)
    end)
end

-- ── the missing-items report ──────────────────────────────────────────────────────────────────

local function itemLine(item)
    return item.link or item.name or ("item:" .. tostring(item.id))
end

--- The /or missing report (Outfitter.lua:7718-7747): the intro and one line per missing item of every
--- outfit (an item two outfits miss is listed twice, as the intro says), or the none-missing line.
--- Nil and the refusal line while the bank is closed: a banked item would read as missing.
--- @return string[]|nil lines
--- @return string|nil why
--- @return boolean|nil none  true when nothing is missing (the caller routes on it, not on the text)
function Bank.MissingReport()
    if not NS.Inventory.BankOpen() then
        return nil, L["You must have your bank open to generate a missing items report"]
    end
    local lines = {}
    local O = NS.Outfits
    for _, category in ipairs(O.Categories()) do
        for _, id in ipairs(O.Ids(category)) do
            for _, item in ipairs((NS.Inventory.Missing(O.Get(id)))) do
                if #lines == 0 then
                    lines[1] = L["Missing items (an item used by several outfits is listed once per outfit)."]
                end
                lines[#lines + 1] = itemLine(item)
            end
        end
    end
    if #lines == 0 then return { L["No items are missing"] }, nil, true end
    return lines
end
