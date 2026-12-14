-- tests/test_ammo_outfits.lua — WoW Forever's ammo slot in outfits (ruling D1,
-- tusharsaxena/OutfitterReborn#1; the owner's ruling 2026-12-13: opt-in per outfit, on by default
-- for a hunter or a character whose ranged weapon fires ammo, a missing type through the missing-items
-- report).
--
-- THE CLIENT is tests/mock_gear.lua's Forever ammo slot: inventory id 0, a REFERENCE to a carried
-- type (ammo dropped on it stays in its bag, the slot names the type), as the owner's probes showed
-- it. A scenario's `ammo` names the worn type. The cases walk the slot table, the save (the dialog,
-- the seed, the slot checkbox), the plan (NS.Changes), the wear (NS.Equip through
-- NS.Moves.EquipStack, held in combat), and the slot's exclusions (the Equipment Manager mirror, the
-- optimizer, the bank moves, Odds 'n Ends). Retail has no ammo slot: there the cases pin that
-- nothing changed.

local T = _G.OUTFITTERREBORN_TEST
local FOREVER = dofile("tests/_kit/mock_client.lua").current() == "forever"
local FOREVER_ONLY = "WoW Forever's ammo slot; Retail has none"
local RETAIL_ONLY = "the Retail case: run under the plain kit profile"
local scene = dofile(T.root .. "/tests/dialog_scene.lua")(T)
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local DB = T.fixtures.items.db
local AMMO_SLOT = 0

-- A character with a ranged weapon (`ranged`, a fixture key or nil), worn ammo of type `ammo` (a
-- fixture key or nil) and, in the backpack, a stack each of low arrows (slot 1), high arrows (slot 2)
-- and bullets (slot 3).
local function archer(class, ranged, ammo)
    return {
        class = class, spec = 1, level = 60, faction = "Alliance",
        equipped = { HeadSlot = "head_plate", RangedSlot = ranged },
        ammo = ammo,
        bags = { [0] = { items = {
            [1] = { key = "ammo_arrow_low", count = 200 },
            [2] = { key = "ammo_arrow_high", count = 120 },
            [3] = { key = "ammo_bullet", count = 200 },
            [4] = "chest_hero",
        } } },
    }
end

local function world(class, ranged, ammo)
    local NS, M, ctl = scene({ scenario = archer(class, ranged, ammo) })
    return NS, M, ctl
end

-- The carried stack of a fixture key, as an outfit stores it.
local function carried(NS, M, key)
    local _, at = M.__gear:find(key)
    return NS.ItemInfo.Snapshot(NS.ItemInfo.FromBag(at.bag, at.slot))
end

local function wornAmmo(M) return M.GetInventoryItemID("player", AMMO_SLOT) end

-- The equip calls recorded since `from`, as "Name(args)" joined by spaces.
local function callsSince(M, from)
    local out = {}
    for i = from + 1, #M.__equipCalls do
        local c = M.__equipCalls[i]
        local args = {}
        for j = 2, #c do args[#args + 1] = tostring(c[j]) end
        out[#out + 1] = c[1] .. "(" .. table.concat(args, ",") .. ")"
    end
    return table.concat(out, " ")
end

-- ── the slot table and the cache ──────────────────────────────────────────────────────────────

test("ammo outfits: the worn ammo is the cache's AmmoSlot, and the carried stacks are cached gear", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local NS = world("HUNTER", "bow_ranged", "ammo_arrow_low")
    local cache = NS.Inventory.Cache()
    -- red under: an ID.SLOT_NAMES without AmmoSlot (the worn scan never reads the slot).
    assertEqual(cache.worn.AmmoSlot and cache.worn.AmmoSlot.id, DB.ammo_arrow_low.id, "the worn type")
    -- red under: an INVTYPE_TO_SLOT without INVTYPE_AMMO (the bag scan admits no ammo).
    assertEqual(#cache:FindAll({ id = DB.ammo_arrow_high.id }, true), 1, "the high arrows' stack")
    assertEqual(NS.Compat.InventorySlotID("AmmoSlot"), AMMO_SLOT)
end)

-- ── the plan ──────────────────────────────────────────────────────────────────────────────────

test("ammo outfits: an outfit's ammo plans one change, its type's carried stack onto slot 0", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local NS, M = world("HUNTER", "bow_ranged", "ammo_arrow_low")
    local changes = NS.Changes.Build({ AmmoSlot = carried(NS, M, "ammo_arrow_high") }, NS.Inventory.Cache())
    assertEqual(#changes, 1, "one change")
    assertEqual(changes[1].slot, "AmmoSlot")
    assertEqual(changes[1].slotID, AMMO_SLOT)
    assertEqual(changes[1].to.bag, 0); assertEqual(changes[1].to.slot, 2)
    -- The worn type already: nothing to do.
    local same = NS.Changes.Build({ AmmoSlot = carried(NS, M, "ammo_arrow_low") }, NS.Inventory.Cache())
    assertEqual(#same, 0, "the worn type plans nothing")
end)

test("ammo outfits: an empty marker in the ammo slot plans nothing (the slot cannot be emptied)", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local NS = world("HUNTER", "bow_ranged", "ammo_arrow_low")
    -- red under: no STACK_SLOTS guard in addSlot (a ToEmpty change for slot 0, which moves the stack
    -- and leaves the slot naming it: the owner's second probe).
    assertEqual(#NS.Changes.Build({ AmmoSlot = { id = 0 } }, NS.Inventory.Cache()), 0)
end)

test("ammo outfits: the bank lists move gear, never an outfit's ammo stack", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local NS, M = world("HUNTER", "bow_ranged", "ammo_arrow_low")
    local moves = NS.Changes.ForMoves({ AmmoSlot = carried(NS, M, "ammo_arrow_high"),
                                        ChestSlot = carried(NS, M, "chest_hero") }, NS.Inventory.Cache())
    -- red under: ForMoves walking the stack slot (a deposit would bank one stack of the arrows).
    assertEqual(#moves, 1, "the chest only")
    assertEqual(moves[1].info.id, DB.chest_hero.id)
end)

-- ── the wear ──────────────────────────────────────────────────────────────────────────────────

test("ammo outfits: wearing an outfit with arrows drops their stack on slot 0; the stack stays in its bag", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local NS, M = world("HUNTER", "bow_ranged", "ammo_bullet")
    local id = NS.Outfits.Create("Arrows", { AmmoSlot = carried(NS, M, "ammo_arrow_high") })
    local from = #M.__equipCalls
    NS.Stack.Wear(id, { now = true })
    assertEqual(wornAmmo(M), DB.ammo_arrow_high.id, "the arrows are worn")
    -- red under: the plain equip path (EquipCursorItem(0)), or an unequip of the bullets first.
    assertEqual(callsSince(M, from), "ClearCursor() PickupContainerItem(0,2) PickupInventoryItem(0) ClearCursor() "
        .. "ClearCursor()", "the stack drop, the cursor cleared")
    assertFalse(M.CursorHasItem(), "nothing left on the cursor")
    assertEqual(M.__gear:bagItem(0, 2).def.id, DB.ammo_arrow_high.id, "the stack stays in its bag")
end)

test("ammo outfits: an outfit wearing no ammo leaves the worn ammo alone", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local NS, M = world("HUNTER", "bow_ranged", "ammo_bullet")
    local id = NS.Outfits.Create("Hat", { HeadSlot = { id = 0 } })
    NS.Stack.Wear(id, { now = true })
    assertEqual(wornAmmo(M), DB.ammo_bullet.id, "the bullets stay")
end)

test("ammo outfits: a wear asked for in combat touches no ammo, and wears it once combat ends", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local NS, M = world("HUNTER", "bow_ranged", "ammo_bullet")
    local id = NS.Outfits.Create("Arrows", { AmmoSlot = carried(NS, M, "ammo_arrow_low") })
    M.__world:setCombat(true)
    local from = #M.__equipCalls
    NS.Stack.Wear(id, { now = true })
    -- red under: a stack drop in combat (the cursor write the client blocks, FLY-TAINT-01's class).
    assertEqual(callsSince(M, from), "", "no cursor call in combat")
    assertEqual(wornAmmo(M), DB.ammo_bullet.id)
    -- The update stays wanted, and the regen's batch asks again: the scheduled update is run here.
    assertTrue(NS.Equip.Pending(), "the wear is held, not dropped")
    M.__world:setCombat(false)
    M.__now = M.__now + 2
    assertNil(NS.Equip.Update(), "no gate holds it after combat")
    assertEqual(wornAmmo(M), DB.ammo_arrow_low.id, "worn after combat")
end)

test("ammo outfits: the ammo picker equips through the same stack drop", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local NS, M = world("HUNTER", "bow_ranged", "ammo_arrow_low")
    local drops = 0
    local equip = NS.Moves.EquipStack
    NS.Moves.EquipStack = function(...) drops = drops + 1; return equip(...) end
    local high
    for _, e in ipairs(NS.QuickSlots.Ammo.List()) do
        if e.itemID == DB.ammo_arrow_high.id then high = e end
    end
    assertTrue(NS.QuickSlots.Ammo.Equip(high))
    NS.Moves.EquipStack = equip
    -- red under: the picker keeping a cursor path of its own.
    assertEqual(drops, 1, "one shared stack drop")
    assertEqual(wornAmmo(M), DB.ammo_arrow_high.id)
end)

-- ── the save ──────────────────────────────────────────────────────────────────────────────────

test("ammo outfits: ammo is on by default for a hunter and for a ranged weapon that fires it", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    assertTrue((world("HUNTER", nil, nil)).Outfits.AmmoByDefault(), "a hunter, bare-handed")
    assertTrue((world("WARRIOR", "bow_ranged", nil)).Outfits.AmmoByDefault(), "a warrior with a bow")
    assertTrue((world("ROGUE", "gun_ranged", nil)).Outfits.AmmoByDefault(), "a rogue with a gun")
    -- red under: a default on for every class (the ruling makes ammo opt-in).
    assertFalse((world("WARRIOR", nil, nil)).Outfits.AmmoByDefault(), "a warrior with no ranged weapon")
    assertFalse((world("MAGE", nil, nil)).Outfits.AmmoByDefault(), "a mage")
end)

test("ammo outfits: on Retail there is no ammo slot and no ammo default", function()
    if FOREVER then T.skip(RETAIL_ONLY) end
    local NS = world("HUNTER", nil, nil)
    assertNil(NS.ItemData.SLOT_ORDER.AmmoSlot)
    assertNil(next(NS.ItemData.STACK_SLOTS), "no stack slot")
    assertFalse(NS.Outfits.AmmoByDefault())
    NS.OutfitDialog.OpenNew()
    assertNil(NS.OutfitDialog.Frame().ammo, "no ammo check")
end)

-- The new-outfit dialog, opened and built from Current items under `name`; `ammo` (nil leaves the
-- default) sets its check first. Answers the new outfit's record.
local function newCurrent(NS, name, ammo)
    NS.OutfitDialog.OpenNew()
    local f = NS.OutfitDialog.Frame()
    if ammo ~= nil then
        f.ammo:SetChecked(ammo)
        f.ammo:__fire("OnClick")
    end
    f.name:SetText(name)
    assertTrue(NS.OutfitDialog.Done(), "Done")
    return NS.Outfits.Get(NS.Outfits.FindByName(name))
end

test("ammo outfits: the new-outfit dialog's ammo check opens checked for a hunter and saves the worn type", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local NS = world("HUNTER", "bow_ranged", "ammo_arrow_low")
    NS.OutfitDialog.OpenNew()
    local f = NS.OutfitDialog.Frame()
    assertTrue(f.ammo ~= nil, "the check is there on Forever")
    -- red under: an AmmoByDefault ignored at open (the check left as the last dialog had it).
    assertTrue(f.ammo:GetChecked(), "checked for a hunter")
    local rec = newCurrent(NS, "Hunting")
    assertEqual(rec.items.AmmoSlot and rec.items.AmmoSlot.id, DB.ammo_arrow_low.id, "the worn arrows saved")
    -- Unchecked: the outfit holds no ammo slot at all (opt-in).
    local plain = newCurrent(NS, "Plain", false)
    assertNil(plain.items.AmmoSlot, "no ammo when unchecked")
    assertTrue(plain.items.HeadSlot ~= nil, "the gear still saved")
end)

test("ammo outfits: the check opens unchecked for a mage, and Empty and Best for ignore it", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local NS = world("MAGE", nil, "ammo_arrow_low")
    NS.OutfitDialog.OpenNew()
    local f = NS.OutfitDialog.Frame()
    assertFalse(f.ammo:GetChecked(), "unchecked for a mage")
    assertNil(newCurrent(NS, "Robes").items.AmmoSlot, "a mage's outfit holds no ammo by default")
    NS.OutfitDialog.OpenNew()
    f.ammo:SetChecked(true); f.ammo:__fire("OnClick")
    NS.OutfitDialog.SetBuild("empty")
    f.name:SetText("Nothing")
    assertTrue(NS.OutfitDialog.Done())
    assertNil(next(NS.Outfits.Get(NS.Outfits.FindByName("Nothing")).items), "Empty is empty")
end)

test("ammo outfits: the seeded Normal holds a hunter's ammo; Birthday Suit never holds the slot", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local NS = world("HUNTER", "bow_ranged", "ammo_arrow_low")
    if not NS.db.char.seeded then NS.Outfits.LoadPass() end
    local normal, naked
    for _, rec in pairs(NS.db.char.outfits) do
        if rec.builtin == "NORMAL" then normal = rec end
        if rec.builtin == "NAKED" then naked = rec end
    end
    assertTrue(normal ~= nil and naked ~= nil, "both seeded")
    assertEqual(normal.items.AmmoSlot and normal.items.AmmoSlot.id, DB.ammo_arrow_low.id, "Normal's ammo")
    -- red under: nakedItems' empty marker kept (an outfit asking for an ammo slot no client call empties).
    assertNil(naked.items.AmmoSlot, "Birthday Suit leaves the ammo slot out")
    assertEqual(NS.Outfits.Categorize(naked), "Complete", "still Complete without the ammo slot")
end)

test("ammo outfits: an outfit without the ammo slot is still Complete (the slot is opt-in)", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local NS = world("HUNTER", "bow_ranged", "ammo_arrow_low")
    local items = {}
    for _, slot in ipairs(NS.ItemData.SLOT_NAMES) do items[slot] = { id = 0 } end
    items.AmmoSlot = nil
    -- red under: an UNEQUIP_EXEMPT without AmmoSlot (every Forever outfit without ammo turns Accessory).
    assertEqual(NS.Outfits.Get(NS.Outfits.Create("Full", items)).category, "Complete")
end)

test("ammo outfits: an optimizer rebuild keeps the outfit's own ammo", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local NS, M = world("HUNTER", "bow_ranged", "ammo_arrow_low")
    local id = NS.Outfits.Create("Stats", { AmmoSlot = carried(NS, M, "ammo_arrow_high") })
    assertTrue(NS.Outfits.SetItems(id, { HeadSlot = { id = 0 } }))
    -- red under: SetItems replacing the items wholesale (the optimizer never fills the ammo slot).
    assertEqual(NS.Outfits.Get(id).items.AmmoSlot.id, DB.ammo_arrow_high.id)
end)

-- ── the reports and the exclusions ────────────────────────────────────────────────────────────

test("ammo outfits: a type no bag carries is in the missing-items report", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local NS, M = world("HUNTER", "bow_ranged", "ammo_arrow_low")
    local bullets = carried(NS, M, "ammo_bullet")
    bullets.id = 990778                       -- invented: no fixture carries it
    local id = NS.Outfits.Create("Rare", { AmmoSlot = bullets })
    local missing = NS.Inventory.Missing(NS.Outfits.Get(id))
    assertEqual(#missing, 1, "the ammo is missing")
    assertEqual(missing[1].id, 990778)
end)

test("ammo outfits: Odds 'n Ends lists no ammo stack", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local NS = world("HUNTER", "bow_ranged", "ammo_arrow_low")
    for _, info in ipairs(NS.Inventory.Unused()) do
        -- red under: no stack-slot filter in Inv.Unused (every carried ammo type listed as unused).
        assertTrue(info.slot ~= "AmmoSlot", "ammo listed: " .. tostring(info.name))
    end
end)

test("ammo outfits: the Equipment Manager mirror never sets or clears the ammo slot (probe P11)", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local NS = world("HUNTER", "bow_ranged", "ammo_arrow_low")
    local saves = 0
    local save = NS.Compat.EMSaveSet
    NS.Compat.EMSaveSet = function(...) saves = saves + 1; return save(...) end
    local rec = { id = "o99", kind = "em", setID = 1 }
    assertFalse(NS.EM.SetItem(rec, "AmmoSlot"), "SetItem refused")
    assertFalse(NS.EM.ClearSlot(rec, "AmmoSlot"), "ClearSlot refused")
    NS.Compat.EMSaveSet = save
    assertEqual(saves, 0, "no set saved")
end)

-- ── no empty marker in the ammo slot (OR-REV) ─────────────────────────────────────────────────
--
-- The slot cannot be emptied while its type is carried, so an outfit never stores an empty marker
-- there (O.TrimStackSlots' rule). A checkbox, the footer's All and the Watch would otherwise store one
-- when no ammo is worn or the last stack is shot away: the box would then read "?" for good.

test("ammo outfits: the ammo box with no ammo worn records nothing, and All leaves the slot out", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local NS, M = world("HUNTER", "bow_ranged", nil)
    local id = NS.Outfits.Create("Box", { HeadSlot = { id = 0 } })
    NS.Outfits.SetSlotEnabled(id, "AmmoSlot", true)
    -- red under: setSlot storing wornRecord's empty marker in a stack slot.
    assertNil(NS.Outfits.Get(id).items.AmmoSlot, "an empty marker stored in the ammo slot")
    NS.Outfits.SetAllSlotsEnabled(id, true)
    assertNil(NS.Outfits.Get(id).items.AmmoSlot, "All stored an empty ammo marker")
    assertTrue(NS.Outfits.Get(id).items.ChestSlot ~= nil, "All still set the other slots")
    -- An outfit that holds arrows keeps them through All with none worn.
    local held = NS.Outfits.Create("Held", { AmmoSlot = carried(NS, M, "ammo_arrow_high") })
    NS.Outfits.SetAllSlotsEnabled(held, true)
    assertEqual(NS.Outfits.Get(held).items.AmmoSlot.id, DB.ammo_arrow_high.id, "All dropped the outfit's ammo")
end)

test("ammo outfits: the last arrows shot away make no temporary outfit and record nothing", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local NS, M = world("HUNTER", "bow_ranged", "ammo_arrow_low")
    local id = NS.Outfits.Create("Arrows", { AmmoSlot = carried(NS, M, "ammo_arrow_low") })
    NS.Stack.Wear(id, { now = true })
    local depth = #NS.db.char.stack
    M.__gear.ammo = nil                      -- the slot reads empty: no stack of the type is left
    M.__fire("PLAYER_EQUIPMENT_CHANGED", AMMO_SLOT, false)
    M.__fireTimers()
    NS.Equip.Batch(NS.Stack.OnInventoryChanged)
    -- red under: a Watch diff that treats an emptied stack slot as a hand swap.
    assertEqual(#NS.db.char.stack, depth, "a temporary outfit for the spent ammo")
    assertEqual(NS.Outfits.Get(id).items.AmmoSlot.id, DB.ammo_arrow_low.id, "the outfit keeps its ammo")
end)
