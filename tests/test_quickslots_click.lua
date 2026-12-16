-- tests/test_quickslots_click.lua — modules/QuickSlots_Click.lua: a left-click that picks an item up
-- from its sheet slot also opens the slot's flyout, through the slot's own ARMED arrow (OR-CF, the
-- owner's request 2026-12-16/17).
--
-- THE CLIENT STAND-IN. The engine half cannot run here: one hardware click reaching both the arrow's
-- and the slot's Blizzard OnClick through SetPropagateMouseClicks is the client's (the owner's probes
-- P2, P3 and P5, WoW Forever 2026-12-17; smoke §46). What these cases pin is the addon's half: WHEN a
-- slot is armed, WHAT is written (the arrow's hit-rect insets from the live edges, its level on
-- WoW Forever, the two propagation flags), that every disarm writes the saved values back exactly,
-- and that no setter runs in combat lockdown (probe P4: SetPropagateMouseClicks in lockdown raised
-- ADDON_ACTION_BLOCKED). Each arrow is a recorder with Blizzard's geometry for its client:
--   * Retail: a child of the slot, 16 x 32, `LEFT` -> slot `RIGHT` (-8, 0), one level above it
--     (wow-ui-source live, Blizzard_UIPanels_Game/Mainline/PaperDollFrame.lua:1743);
--   * WoW Forever: 20 x 43, 5 px off the slot, at the slot's level - 3
--     (Camelot/PaperDollFrame.lua:1919-1923, :1976-1989).

local T = _G.OUTFITTERREBORN_TEST
local FOREVER = dofile("tests/_kit/mock_client.lua").current() == "forever"
local FOREVER_ONLY = "WoW Forever's ammo slot; Retail has none"
local unitLoad = dofile(T.root .. "/tests/unit_load.lua")(T)
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local SLOT_LEVEL = 6
-- The slot's rect: 37 px at (100, 463)-(137, 500).
local SLOT = { l = 100, r = 137, t = 500, b = 463 }
-- The arrow's rect and level for the client, and the insets that stretch it over the slot.
local ARROW = FOREVER and { l = 142, r = 162, t = 503, b = 460, level = SLOT_LEVEL - 3 }
                     or { l = 129, r = 145, t = 497.5, b = 465.5, level = SLOT_LEVEL + 1 }
local WANT_INSETS = FOREVER and { -42, 0, 0, 0 } or { -29, 0, -2.5, -2.5 }
local SAVED_INSETS = { 1, -2, 0, 3 }      -- not zero, so a restore of zeros would show
local BLOCKED = { n = 0 }                 -- SetPropagateMouseClicks calls in lockdown (probe P4's block)

-- A slot button given plain edges and a level.
local function placeSlot(b)
    for k, m in pairs({ l = "GetLeft", r = "GetRight", t = "GetTop", b = "GetBottom" }) do
        rawset(b, m, function() return SLOT[k] end)
    end
    rawset(b, "GetFrameLevel", function() return SLOT_LEVEL end)
    rawset(b, "IsMouseOver", function(self) return rawget(self, "__over") == true end)
end

-- The slot's arrow: a recorder of every setter, in order (`writes`), with its state readable back.
local function makeArrow(M, b)
    local a = M.CreateFrame("Button", nil, b)
    a:Show()
    local st = { insets = { unpack(SAVED_INSETS) }, level = ARROW.level, clicks = false, motion = false }
    rawset(a, "__st", st)
    rawset(a, "writes", {})
    local function log(...) local w = rawget(a, "writes"); w[#w + 1] = { ... } end
    for k, m in pairs({ l = "GetLeft", r = "GetRight", t = "GetTop", b = "GetBottom" }) do
        rawset(a, m, function() return ARROW[k] end)
    end
    rawset(a, "GetHitRectInsets", function() return unpack(st.insets) end)
    rawset(a, "SetHitRectInsets", function(_, l, r, t, bo) log("insets", l, r, t, bo); st.insets = { l, r, t, bo } end)
    rawset(a, "GetFrameLevel", function() return st.level end)
    rawset(a, "SetFrameLevel", function(_, n) log("level", n); st.level = n end)
    rawset(a, "GetPropagateMouseClicks", function() return st.clicks end)
    rawset(a, "GetPropagateMouseMotion", function() return st.motion end)
    rawset(a, "SetPropagateMouseClicks", function(_, v)
        if M.InCombatLockdown() then BLOCKED.n = BLOCKED.n + 1 end
        log("clicks", v); st.clicks = v
    end)
    rawset(a, "SetPropagateMouseMotion", function(_, v) log("motion", v); st.motion = v end)
    b.popoutButton = a
    return a
end

-- An instance with the geared scenario, Blizzard's flyout frame (hidden), the head and chest slots
-- placed with recorded arrows, the doll on screen, and QuickSlots stood up.
local function clickInstance(opts)
    opts = opts or {}
    BLOCKED.n = 0
    local inst = unitLoad({ mutate = function(M)
        M.__gear:load("geared")
        local flyout = M.CreateFrame("Frame", "EquipmentFlyoutFrame", M.UIParent)
        flyout:Hide()
        M.__mods = false
        M.IsModifierKeyDown = function() return M.__mods end
        M.__itemLocked = {}
        M.IsInventoryItemLocked = function(id) return M.__itemLocked[id] == true end
        for _, name in ipairs({ "HeadSlot", "ChestSlot" }) do
            local b = M.__slotButtons[name]
            placeSlot(b)
            makeArrow(M, b)
        end
        if opts.mutate then opts.mutate(M) end
    end })
    local NS, M = inst.NS, inst.mocks
    local state = { doll = true }
    NS.Dock.DollVisible = function() return state.doll end
    NS.Dock.IsVisible = function() return false end
    NS.QuickSlots.Resume()
    NS.QuickSlots.DrawerSync()   -- the drawer out, as the doll's OnShow puts it
    return NS, M, state
end

local function head(M) return M.__slotButtons.HeadSlot end
local function arrowOf(b) return b.popoutButton end
local function writes(b) return #rawget(arrowOf(b), "writes") end

local function assertArmed(b, msg)
    local st = rawget(arrowOf(b), "__st")
    assertEqual(table.concat(st.insets, ","), table.concat(WANT_INSETS, ","), (msg or "") .. ": the hit rect")
    assertEqual(st.level, FOREVER and SLOT_LEVEL + 1 or ARROW.level, (msg or "") .. ": the level")
    assertTrue(st.clicks, (msg or "") .. ": clicks propagate")
    assertTrue(st.motion, (msg or "") .. ": motion propagates")
end

local function assertRestored(b, msg)
    local st = rawget(arrowOf(b), "__st")
    assertEqual(table.concat(st.insets, ","), table.concat(SAVED_INSETS, ","), (msg or "") .. ": the hit rect")
    assertEqual(st.level, ARROW.level, (msg or "") .. ": the level")
    assertFalse(st.clicks, (msg or "") .. ": clicks")
    assertFalse(st.motion, (msg or "") .. ": motion")
end

local function enter(b) b:__fire("OnEnter") end
local function leave(b) b:__fire("OnLeave") end

local function registered(M, event)
    local n = 0
    for _, r in ipairs(M.__registrations()) do if r.event == event then n = n + 1 end end
    return n
end

-- ── arming ──────────────────────────────────────────────────────────────────────────────────

test("slot click: hovering a filled slot arms its arrow over the slot, raised only where it sits below", function()
    -- red under: arm() not run from the slot's OnEnter, the insets taken off the arrow alone, or the
    -- raise skipped on Forever (F-UI's arrow sits at the slot's level - 3).
    local NS, M = clickInstance()
    enter(head(M))
    assertEqual(NS.QuickSlots.Click.Armed(), head(M))
    assertArmed(head(M), "armed")
    local raised = false
    for _, w in ipairs(rawget(arrowOf(head(M)), "writes")) do if w[1] == "level" then raised = true end end
    assertEqual(raised, FOREVER, "Retail's arrow is above its slot already; its level is not written")
end)

test("slot click: leaving the slot writes every saved value back exactly", function()
    local NS, M = clickInstance()
    enter(head(M))
    leave(head(M))
    assertNil(NS.QuickSlots.Click.Armed())
    assertRestored(head(M), "left")
end)

test("slot click: an OnLeave with the pointer still inside the slot keeps the arm (a focus change)", function()
    -- red under: leave() dropping its pointerOver guard: the arm would flicker as the arrow takes focus.
    local NS, M = clickInstance()
    enter(head(M))
    rawset(head(M), "__over", true)
    leave(head(M))
    assertEqual(NS.QuickSlots.Click.Armed(), head(M))
    rawset(head(M), "__over", false)
    arrowOf(head(M)):__fire("OnLeave")
    assertNil(NS.QuickSlots.Click.Armed(), "the armed arrow's own OnLeave off the slot disarms")
    assertRestored(head(M), "arrow left")
end)

test("slot click: arming is idempotent and one slot at a time", function()
    local NS, M = clickInstance()
    local chest = M.__slotButtons.ChestSlot
    enter(head(M))
    local n = writes(head(M))
    enter(head(M))
    assertEqual(writes(head(M)), n, "a second OnEnter wrote again")
    enter(chest)
    assertEqual(NS.QuickSlots.Click.Armed(), chest)
    assertRestored(head(M), "the first slot")
    assertArmed(chest, "the second slot")
end)

-- Each refusal: the world set up, then a hover; no setter may run.
local REFUSALS = {
    { "stood down", function(NS) assertTrue(NS.SetByPath("enabled", false)) end },
    { "combat lockdown", function(_, M) M.__lockdown = true end },
    { "in combat before lockdown", function(_, M) M.__inCombat = true end },
    { "the paper doll hidden", function(_, _, state) state.doll = false end },
    { "an empty slot", function(_, M) M.__gear:load({ equipped = {} }) end },
    { "a locked item", function(_, M) M.__itemLocked[1] = true end },
    { "an item on the cursor", function(_, M) M.PickupInventoryItem(5) end },
    { "a modifier down", function(_, M) M.__mods = true end },
    { "the arrow hidden", function(_, M) arrowOf(head(M)):Hide() end },
    { "the flyout already open", function(_, M) M.EquipmentFlyoutFrame:Show() end },
    { "no propagation setters", function(_, M) rawset(arrowOf(head(M)), "SetPropagateMouseClicks", false) end },
    { "an edge that is not a number", function(_, M) rawset(arrowOf(head(M)), "GetLeft", function() return nil end) end },
}

for _, row in ipairs(REFUSALS) do
    test("slot click: no arm with " .. row[1], function()
        local NS, M, state = clickInstance()
        row[2](NS, M, state)
        enter(head(M))
        assertNil(NS.QuickSlots.Click.Armed(), row[1] .. " armed the slot")
        assertEqual(writes(head(M)), 0, row[1] .. " wrote to the arrow")
    end)
end

test("slot click: the ammo slot is never armed (its arrow is the ammo picker's)", function()
    if not FOREVER then T.skip(FOREVER_ONLY) end
    local NS, M = clickInstance({ mutate = function(M)
        M.CharacterAmmoSlot = M.CreateFrame("Button", "CharacterAmmoSlot", M.PaperDollItemsFrame)
        rawset(M.CharacterAmmoSlot, "GetID", function() return 0 end)
    end })
    local ammo = M.CharacterAmmoSlot
    placeSlot(ammo)
    local pop = rawget(ammo, "popoutButton")
    pop:Show()
    enter(ammo)
    assertNil(NS.QuickSlots.Click.Armed())
    assertNil(NS.QuickSlots.Click.Armable(ammo))
end)

-- ── the disarm triggers ─────────────────────────────────────────────────────────────────────

local TRIGGERS = {
    { "CURSOR_CHANGED (the pick-up)", function(_, M) M.PickupInventoryItem(1); M.__fire("CURSOR_CHANGED") end },
    { "MODIFIER_STATE_CHANGED", function(_, M) M.__mods = true; M.__fire("MODIFIER_STATE_CHANGED") end },
    { "PLAYER_EQUIPMENT_CHANGED (the slot emptied)", function(_, M)
        M.__gear:load({ equipped = {} }); M.__fire("PLAYER_EQUIPMENT_CHANGED", 1) end },
    { "ITEM_LOCK_CHANGED", function(_, M) M.__itemLocked[1] = true; M.__fire("ITEM_LOCK_CHANGED", 1) end },
    { "PLAYER_REGEN_DISABLED (before lockdown)", function(_, M) M.__fire("PLAYER_REGEN_DISABLED") end },
    { "the flyout showing (on the next frame)", function(_, M)
        M.EquipmentFlyoutFrame:Show(); M.EquipmentFlyoutFrame:__fire("OnShow"); M.__fireTimers() end },
    { "the paper doll hiding", function(_, M) M.PaperDollFrame:__fire("OnHide") end },
    { "the character frame hiding", function(_, M) M.CharacterFrame:__fire("OnHide") end },
    { "the drawer hiding the arrows", function(NS, _, state) state.doll = false; NS.QuickSlots.DrawerSync() end },
    { "the stand-down", function(NS) assertTrue(NS.SetByPath("enabled", false)) end },
}

for _, row in ipairs(TRIGGERS) do
    test("slot click: " .. row[1] .. " disarms and writes the saved values back", function()
        local NS, M, state = clickInstance()
        enter(head(M))
        assertEqual(NS.QuickSlots.Click.Armed(), head(M), "not armed; the trigger proves nothing")
        row[2](NS, M, state)
        assertNil(NS.QuickSlots.Click.Armed(), row[1] .. " left the slot armed")
        assertRestored(head(M), row[1])
    end)
end

test("slot click: the flyout's OnShow writes nothing in the same frame (it runs inside the arrow's click)", function()
    -- red under: onFlyoutToggle calling Click.Refresh directly: a setter written inside the arrow's
    -- OnClick could stop the click reaching the slot beneath.
    local _, M = clickInstance()
    enter(head(M))
    local n = writes(head(M))
    M.EquipmentFlyoutFrame:Show()
    M.EquipmentFlyoutFrame:__fire("OnShow")
    assertEqual(writes(head(M)), n)
end)

test("slot click: the hovered slot arms again once a modifier is released or the flyout closes", function()
    local NS, M = clickInstance()
    enter(head(M))
    M.__mods = true; M.__fire("MODIFIER_STATE_CHANGED")
    assertNil(NS.QuickSlots.Click.Armed())
    M.__mods = false; M.__fire("MODIFIER_STATE_CHANGED")
    assertEqual(NS.QuickSlots.Click.Armed(), head(M), "the release did not re-arm")
    M.EquipmentFlyoutFrame:Show(); M.EquipmentFlyoutFrame:__fire("OnShow"); M.__fireTimers()
    assertNil(NS.QuickSlots.Click.Armed())
    M.EquipmentFlyoutFrame:Hide(); M.EquipmentFlyoutFrame:__fire("OnHide"); M.__fireTimers()
    assertEqual(NS.QuickSlots.Click.Armed(), head(M), "the flyout's close did not re-arm")
    assertArmed(head(M), "re-armed")
end)

-- ── lockdown ────────────────────────────────────────────────────────────────────────────────

test("slot click: a disarm in lockdown calls no setter and finishes when lockdown lifts", function()
    -- red under: Click.Disarm writing straight through, not NS.SecureQueue (probe P4: the setter is
    -- blocked in lockdown and the client names this addon).
    local NS, M = clickInstance()
    enter(head(M))
    local n = writes(head(M))
    M.__lockdown = true
    leave(head(M))
    M.PaperDollFrame:__fire("OnHide")
    assertEqual(writes(head(M)), n, "a setter ran in lockdown")
    assertEqual(BLOCKED.n, 0, "a setter ran in lockdown")
    assertEqual(NS.QuickSlots.Click.Armed(), head(M), "the arm is still in place until lockdown lifts")
    M.__world:setCombat(false)
    assertNil(NS.QuickSlots.Click.Armed())
    assertRestored(head(M), "after lockdown")
    assertEqual(BLOCKED.n, 0, "a setter ran in lockdown")
end)

test("slot click: combat starting already in lockdown leaves the arm for the fight, then puts it back", function()
    -- The documented worst case: PLAYER_REGEN_DISABLED inside lockdown writes nothing.
    local NS, M = clickInstance()
    enter(head(M))
    local n = writes(head(M))
    M.__world:setCombat(true)
    assertEqual(writes(head(M)), n, "a setter ran in lockdown")
    enter(M.__slotButtons.ChestSlot)
    assertEqual(writes(M.__slotButtons.ChestSlot), 0, "a slot armed in combat")
    M.__world:setCombat(false)
    assertTrue(NS.QuickSlots.Click.Armed() ~= head(M), "the fight's arm outlived it")
    assertRestored(head(M), "after the fight")
    assertEqual(BLOCKED.n, 0, "a setter ran in lockdown")
end)

test("slot click: PLAYER_REGEN_DISABLED before lockdown disarms at once and nothing arms until regen", function()
    local NS, M = clickInstance()
    enter(head(M))
    M.__fire("PLAYER_REGEN_DISABLED")
    assertRestored(head(M), "at combat start")
    M.__fire("CURSOR_CHANGED")
    assertNil(NS.QuickSlots.Click.Armed(), "an event in the fight re-armed")
    M.__fire("PLAYER_REGEN_ENABLED")
    assertEqual(NS.QuickSlots.Click.Armed(), head(M), "the still-hovered slot arms again after combat")
end)

-- ── events and the stand-down ───────────────────────────────────────────────────────────────

test("slot click: the events are held only while a slot is hovered or armed", function()
    -- red under: listen() registering at Install, or never dropping them.
    local NS, M = clickInstance()
    assertEqual(registered(M, "CURSOR_CHANGED"), 0, "idle")
    enter(head(M))
    assertEqual(registered(M, "CURSOR_CHANGED"), 1, "hovered")
    assertEqual(registered(M, "MODIFIER_STATE_CHANGED"), 1, "hovered")
    leave(head(M))
    assertEqual(registered(M, "CURSOR_CHANGED"), 0, "left")
    enter(head(M))
    assertTrue(NS.SetByPath("enabled", false))
    assertEqual(registered(M, "CURSOR_CHANGED"), 0, "stood down")
    enter(head(M))
    assertNil(NS.QuickSlots.Click.Armed(), "a hover while stood down armed")
    assertEqual(registered(M, "CURSOR_CHANGED"), 0, "a hover while stood down registered")
end)

test("slot click: a stand-down in lockdown leaves the setters alone and restores at regen", function()
    local NS, M = clickInstance()
    enter(head(M))
    local n = writes(head(M))
    M.__lockdown = true
    assertTrue(NS.SetByPath("enabled", false))
    assertEqual(writes(head(M)), n, "a setter ran in lockdown")
    M.__world:setCombat(false)
    assertRestored(head(M), "after the stand-down's regen")
    assertEqual(BLOCKED.n, 0, "a setter ran in lockdown")
end)

-- ── nothing of Blizzard's flyout is called or written ──────────────────────────────────────

test("slot click: the module calls no flyout function, clicks nothing and writes no flyout field", function()
    -- The #4 ruling (modules/QuickSlots.lua's header): the click reaches Blizzard's handlers from the
    -- engine, never from this file. Comments may name them.
    local f = assert(io.open(T.root .. "/modules/QuickSlots_Click.lua", "rb"))
    local code = f:read("*a")
    f:close()
    code = code:gsub("%-%-%[(=*)%[.-%]%1%]", ""):gsub("%-%-[^\n]*", "")
    for _, bad in ipairs({ "EquipmentFlyout_", "EquipmentFlyoutPopoutButton_", ":Click%(", "flyoutLocked",
                           "%.location", "%.button%s*=", "SetModifiedClick", "SetAttribute", "securecall" }) do
        assertNil(code:find(bad), "modules/QuickSlots_Click.lua names " .. bad)
    end
end)
