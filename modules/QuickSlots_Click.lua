local _, NS = ...
-- modules/QuickSlots_Click.lua — NS.QuickSlots.Click: a left-click that picks an item up from its
-- slot on the character sheet also opens that slot's equipment flyout (OR-CF, the owner's request
-- 2026-12-16/17: always on, out of combat only, Retail and WoW Forever). Extends NS.QuickSlots, as
-- modules/QuickSlots_Sort.lua and modules/QuickSlots_Ammo.lua do.
--
-- THE ARMED ARROW. No Blizzard flyout function is called here, nothing is clicked from code, and no
-- field of Blizzard's flyout or its buttons is written (the #4 ruling, modules/QuickSlots.lua's
-- header; tests/test_removed_apis.lua and tests/test_quickslots_click.lua hold it). While the
-- pointer is over a filled sheet slot, out of combat, the slot's own Blizzard arrow
-- (`slot.popoutButton`) is ARMED: its hit rect is widened over the slot (SetHitRectInsets, computed
-- from the arrow's and the slot's live edges), it is raised one level above the slot where it sits
-- below it (WoW Forever: F-UI sets it to the slot's level - 3, Camelot/PaperDollFrame.lua:1919-1923),
-- and it passes mouse clicks and motion on to the frame beneath (SetPropagateMouseClicks /
-- SetPropagateMouseMotion). One hardware click then reaches both of Blizzard's handlers: the
-- arrow's OnClick opens and locks the flyout, and the slot's OnClick picks the item up. Both run
-- from the engine's dispatch, untainted, so `flyoutLocked`, `flyout.button`, `button.id` and
-- `button.location` are written by Blizzard's own code exactly as after a click on the arrow (the
-- owner's probe P5: issecurevariable true for each). These are C-side properties of two unprotected
-- frames; they carry no Lua taint. Drag, right-click (use) and shift-click (link) are unchanged
-- (probe P3): the arrow is registered for the left button only, and a modifier disarms.
--
-- WHEN A SLOT IS ARMED (armable): standing up (the latch); not in combat (Compat.InCombatLockdown,
-- UnitAffectingCombat and the PLAYER_REGEN_DISABLED mark); the paper doll on screen; the slot is one
-- of the sheet's slots, not the ammo slot (Forever's arrow there is this addon's own, and its click
-- is the ammo picker's); it holds an item that is not locked; the cursor is empty; no modifier key is
-- down; its arrow is shown (the drawer, on by default, or the Equipment Manager pane shows them) and
-- has the propagation setters (a client without them never arms) and is the arrow whose OnLeave was
-- hooked at Install; Blizzard's flyout is not open; this file has its event target (AceEvent and
-- AceTimer); and both frames answer plain edges and levels. The level is restored as the offset from
-- the slot's level it had, so a CharacterFrame raised while armed leaves the arrow where it belongs.
-- One slot at a time: arming another disarms the first.
--
-- DISARMED (every saved value written back exactly) when the pointer leaves the slot (its OnLeave,
-- or the armed arrow's OnLeave off the slot), on CURSOR_CHANGED (the pick-up itself),
-- MODIFIER_STATE_CHANGED, PLAYER_EQUIPMENT_CHANGED, ITEM_LOCK_CHANGED and PLAYER_REGEN_DISABLED
-- (which fires before lockdown), when the drawer re-anchors, shows or hides the arrows
-- (modules/QuickSlots.lua), when the paper doll or CharacterFrame hides, and at the stand-down. The
-- flyout's own OnShow and OnHide re-check on the NEXT frame: the OnShow runs inside the arrow's
-- OnClick, and a setter written there could stop the click reaching the slot beneath. A re-check
-- arms the hovered slot again once every condition holds (a modifier released, the flyout closed).
--
-- NEVER A SETTER IN LOCKDOWN (the owner's probe P4: SetPropagateMouseClicks in combat lockdown
-- raised ADDON_ACTION_BLOCKED on the arrow). Every disarm goes through NS.SecureQueue
-- (`quickslots.click`): out of lockdown it writes at once, in lockdown it writes nothing and waits
-- for PLAYER_REGEN_ENABLED. PLAYER_REGEN_DISABLED disarms before lockdown begins, so the only slip is
-- a slot armed when lockdown is already up at that event: it stays armed for that fight, and a click
-- on it opens the flyout through Blizzard's own secure handlers, never a blocked action.
--
-- EVENTS ONLY WHILE NEEDED: the six events are registered while a slot is hovered or armed (or a
-- combat started under one), on this file's own target, and dropped otherwise and at the stand-down,
-- so an idle or stood-down addon holds none. The hooks (HookScript OnEnter / OnLeave on the sheet's
-- slots and OnLeave on their arrows; OnShow / OnHide on EquipmentFlyoutFrame, PaperDollFrame and
-- CharacterFrame) are installed once and read the latch first.
--
-- CLIENT READS beyond the shared luacheck globals go through `_G` by name at call time:
-- CursorHasItem, GetCursorInfo, IsModifierKeyDown, IsInventoryItemLocked, UnitAffectingCombat,
-- EquipmentFlyoutFrame, PaperDollFrame and CharacterFrame. Item IDs and lockdown go through NS.Compat.

local QS = NS.QuickSlots
local Click = {}
QS.Click = Click

local Compat, Secrets = NS.Compat, NS.Secrets

local KEY = "quickslots.click"            -- the disarm's NS.SecureQueue key
local AMMO_SLOT = 0                       -- INVSLOT_AMMO
local EVENTS = { "CURSOR_CHANGED", "MODIFIER_STATE_CHANGED", "PLAYER_EQUIPMENT_CHANGED", "ITEM_LOCK_CHANGED",
                 "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED" }

local installed = false
local slots = {}          -- the hooked sheet slots -> the arrow whose OnLeave was hooked (or true)
local hovered = nil       -- the slot under the pointer: its OnEnter, no OnLeave since
local armed = nil         -- { slot, arrow, insets, level, raised, clicks, motion } while armed
local pending = false     -- a disarm waits on NS.SecureQueue for lockdown to lift
local fighting = false    -- between PLAYER_REGEN_DISABLED and PLAYER_REGEN_ENABLED
local listening = false
local recheckDue = false
local target              -- the AceEvent + AceTimer target, built at Install

local function locked() return Compat.InCombatLockdown() end

-- A client predicate by name, called with `...`: true only for a plain true answer.
local function clientTrue(name, ...)
    local fn = _G[name]
    return type(fn) == "function" and Secrets.PlainTruth(fn(...)) == true
end

-- A frame method's answer as a plain number, or nil.
local function number(frame, method)
    local fn = frame[method]
    if type(fn) ~= "function" then return nil end
    return Secrets.PlainNumber(fn(frame))
end

-- ── the conditions ──────────────────────────────────────────────────────────────────────────

local function inCombat()
    return fighting or locked() or clientTrue("UnitAffectingCombat", "player")
end

-- The cursor holds nothing: no item, and nothing else GetCursorInfo names.
local function cursorEmpty()
    if clientTrue("CursorHasItem") then return false end
    local fn = _G.GetCursorInfo
    if type(fn) ~= "function" then return true end
    local kind = fn()
    if Compat.IsSecret(kind) then return false end
    return kind == nil
end

-- Blizzard's flyout is on screen (on any slot or host).
local function flyoutOpen()
    local flyout = _G.EquipmentFlyoutFrame
    if type(flyout) ~= "table" or type(flyout.IsShown) ~= "function" then return false end
    return Secrets.PlainTruth(flyout:IsShown()) == true
end

-- The slot's inventory id when it holds an unlocked item, else nil (and never the ammo slot).
local function filledSlot(slot)
    local id = number(slot, "GetID")
    if not id or id == AMMO_SLOT then return nil end
    if not Compat.InventoryItemID(id) or clientTrue("IsInventoryItemLocked", id) then return nil end
    return id
end

-- The slot's arrow when it is shown and can be armed (the propagation setters exist), else nil.
local function armableArrow(slot)
    local arrow = slots[slot] and slot.popoutButton
    -- Only the arrow whose OnLeave was hooked at Install: a later replacement has no leave hook.
    if type(arrow) ~= "table" or slots[slot] ~= arrow then return nil end
    for _, m in ipairs({ "SetPropagateMouseClicks", "SetPropagateMouseMotion", "SetHitRectInsets", "SetFrameLevel",
                         "IsShown" }) do
        if type(arrow[m]) ~= "function" then return nil end
    end
    if Secrets.PlainTruth(arrow:IsShown()) ~= true then return nil end
    return arrow
end

-- The world around the slot allows arming: standing up, out of combat, the doll up, the cursor empty,
-- no modifier, the flyout closed.
local function worldReady()
    if NS.IsStoodDown() or inCombat() then return false end
    if NS.Dock.DollVisible() ~= true then return false end
    if not cursorEmpty() or clientTrue("IsModifierKeyDown") then return false end
    return not flyoutOpen()
end

--- Whether `slot` may be armed now (every condition of the header's list), and its arrow.
--- @param slot table a sheet slot button
--- @return table|nil arrow
function Click.Armable(slot)
    -- No event target (AceEvent or AceTimer missing): nothing would ever see the pick-up, so never arm.
    if not target or not slot or not worldReady() or not filledSlot(slot) then return nil end
    return armableArrow(slot)
end

-- ── arm and disarm ──────────────────────────────────────────────────────────────────────────

-- The four hit-rect insets that stretch the arrow's hit box over the union of the arrow and the slot
-- (negative insets grow it), from both frames' live edges; nil when an edge is not a plain number.
local function unionInsets(arrow, slot)
    local e = {}
    for _, f in ipairs({ arrow, slot }) do
        for _, m in ipairs({ "GetLeft", "GetRight", "GetTop", "GetBottom" }) do
            local v = number(f, m)
            if v == nil then return nil end
            e[#e + 1] = v
        end
    end
    local aL, aR, aT, aB, sL, sR, sT, sB = unpack(e)
    return { math.min(aL, sL) - aL, aR - math.max(aR, sR), aT - math.max(aT, sT), math.min(aB, sB) - aB }
end

-- The arrow's hit-rect insets as they are, four plain numbers (0 where the client answers none).
local function savedInsets(arrow)
    if type(arrow.GetHitRectInsets) ~= "function" then return { 0, 0, 0, 0 } end
    local out = { arrow:GetHitRectInsets() }
    for i = 1, 4 do out[i] = Secrets.UnsecretNumber(out[i], 0) end
    return out
end

-- A propagation getter's answer, plain; false (the client's default) without the getter.
local function savedFlag(arrow, getter)
    if type(arrow[getter]) ~= "function" then return false end
    return Secrets.PlainTruth(arrow[getter](arrow)) == true
end

-- Write every saved value back, exactly, and forget the arm. Runs only through NS.SecureQueue, so
-- never in lockdown.
local function restore()
    local a = armed
    armed, pending = nil, false
    if not a then return end
    a.arrow:SetHitRectInsets(a.insets[1], a.insets[2], a.insets[3], a.insets[4])
    -- As an offset from the slot's level now: a raise of CharacterFrame while armed (bags clicked
    -- above it) shifts every descendant, so the saved absolute level would leave the arrow too low.
    if a.raised then
        local now = number(a.slot, "GetFrameLevel")
        a.arrow:SetFrameLevel(now and math.max(0, now - (a.slotLevel - a.level)) or a.level)
    end
    a.arrow:SetPropagateMouseClicks(a.clicks)
    a.arrow:SetPropagateMouseMotion(a.motion)
end

--- Disarm the armed slot, if any: at once out of lockdown; in lockdown no setter is called and the
--- disarm waits on NS.SecureQueue for PLAYER_REGEN_ENABLED. A pending disarm is filed again on every
--- call (Run replaces by key, and restore is idempotent): the stand-down clears the queue before the
--- modules' Suspend, so Click.Suspend's call puts it back, and the queue's own PLAYER_REGEN_ENABLED
--- drains it even with this file's events dropped.
function Click.Disarm()
    if not armed then return end
    pending = not NS.SecureQueue.Run(KEY, restore)
end

-- Arm `slot` with `arrow` (Click.Armable's): save, then set the hit rect, the level and propagation.
local function arm(slot, arrow)
    local insets = unionInsets(arrow, slot)
    local level, slotLevel = number(arrow, "GetFrameLevel"), number(slot, "GetFrameLevel")
    if not insets or not level or not slotLevel or locked() then return end
    armed = { slot = slot, arrow = arrow, insets = savedInsets(arrow), level = level, slotLevel = slotLevel,
              raised = level <= slotLevel,
              clicks = savedFlag(arrow, "GetPropagateMouseClicks"), motion = savedFlag(arrow, "GetPropagateMouseMotion") }
    arrow:SetHitRectInsets(insets[1], insets[2], insets[3], insets[4])
    if armed.raised then arrow:SetFrameLevel(slotLevel + 1) end
    arrow:SetPropagateMouseClicks(true)
    arrow:SetPropagateMouseMotion(true)
end

--- The armed slot, or nil (a pending disarm still counts: the arrow is still armed).
--- @return table|nil
function Click.Armed()
    return armed and armed.slot or nil
end

-- ── the events ──────────────────────────────────────────────────────────────────────────────

local onEvent

-- The six events while a slot is hovered or armed, or a fight began under one; none otherwise.
local function listen()
    local want = hovered ~= nil or armed ~= nil or fighting
    if not target or want == listening then return end
    listening = want
    if want then
        for _, event in ipairs(EVENTS) do NS.SafeRegisterEvent(target, event, onEvent, NS.rejectedEvents) end
    else
        target:UnregisterAllEvents()
    end
end

--- Bring the arm in line with the pointer and the conditions: a slot that no longer qualifies (or is
--- no longer hovered) is disarmed, and the hovered slot is armed when it qualifies.
function Click.Refresh()
    if armed and not pending and (armed.slot ~= hovered or not Click.Armable(armed.slot)) then Click.Disarm() end
    if hovered and not armed then
        local arrow = Click.Armable(hovered)
        if arrow then arm(hovered, arrow) end
    end
    listen()
end

-- The forced disarms: the setters go back, then the hovered slot may arm again from scratch.
local function disarmAndRefresh()
    Click.Disarm()
    Click.Refresh()
end

local HANDLERS = {
    CURSOR_CHANGED = disarmAndRefresh,
    MODIFIER_STATE_CHANGED = disarmAndRefresh,
    PLAYER_EQUIPMENT_CHANGED = disarmAndRefresh,
    ITEM_LOCK_CHANGED = disarmAndRefresh,
    PLAYER_REGEN_DISABLED = function()
        fighting = true
        Click.Disarm()
        listen()
    end,
    PLAYER_REGEN_ENABLED = function()
        fighting = false
        -- The queued disarm runs now if the queue's own regen has not run it yet.
        if pending then pending = not NS.SecureQueue.Run(KEY, restore) end
        Click.Refresh()
    end,
}

onEvent = function(event)
    if NS.IsStoodDown() then return end
    local fn = HANDLERS[event]
    if fn then fn() end
end

-- ── the hooks ───────────────────────────────────────────────────────────────────────────────

-- Whether the pointer is still inside `slot`'s own rect (an OnLeave from a focus change, not a move).
local function pointerOver(slot)
    return type(slot.IsMouseOver) == "function" and Secrets.PlainTruth(slot:IsMouseOver()) == true
end

local function onSlotEnter(slot)
    if NS.IsStoodDown() then return end
    hovered = slot
    Click.Refresh()
end

local function leave(slot)
    if NS.IsStoodDown() or pointerOver(slot) then return end
    if hovered == slot then hovered = nil end
    Click.Refresh()
end

local function onSlotLeave(slot) leave(slot) end

-- The armed arrow's OnLeave: the pointer left the stretched hit box, so it left the slot too.
local function onArrowLeave(arrow)
    if armed and armed.arrow == arrow then leave(armed.slot) end
end

-- The flyout's OnShow and OnHide: re-check on the next frame, never inside the arrow's OnClick.
local function recheck()
    recheckDue = false
    if not NS.IsStoodDown() then Click.Refresh() end
end

local function onFlyoutToggle()
    if NS.IsStoodDown() or recheckDue or not target or not (hovered or armed) then return end
    recheckDue = true
    target:ScheduleTimer(recheck, 0)
end

-- The paper doll or the character frame hid: nothing is hovered, the arm goes.
local function onSheetHide()
    if NS.IsStoodDown() then return end
    hovered = nil
    Click.Disarm()
    listen()
end

local function hook(frame, script, fn)
    if type(frame) == "table" and type(frame.HookScript) == "function" then frame:HookScript(script, fn) end
end

--- Install the hooks, once: OnEnter / OnLeave on every sheet slot but the ammo slot, OnLeave on their
--- arrows, OnShow / OnHide on the flyout, and OnHide on the paper doll and the character frame.
--- @param sheetSlots table slot button -> slot name (modules/QuickSlots.lua's slotOf)
function Click.Install(sheetSlots)
    if installed then return end
    installed = true
    local AceEvent, AceTimer = LibStub("AceEvent-3.0", true), LibStub("AceTimer-3.0", true)
    if AceEvent and AceTimer then target = AceTimer:Embed(AceEvent:Embed({})) end
    for slot, name in pairs(sheetSlots) do
        if name ~= "AmmoSlot" then
            local arrow = rawget(slot, "popoutButton")
            local hookable = type(arrow) == "table" and type(arrow.HookScript) == "function"
            slots[slot] = hookable and arrow or true
            hook(slot, "OnEnter", onSlotEnter)
            hook(slot, "OnLeave", onSlotLeave)
            hook(arrow, "OnLeave", onArrowLeave)
        end
    end
    hook(_G.EquipmentFlyoutFrame, "OnShow", onFlyoutToggle)
    hook(_G.EquipmentFlyoutFrame, "OnHide", onFlyoutToggle)
    hook(_G.PaperDollFrame, "OnHide", onSheetHide)
    hook(_G.CharacterFrame, "OnHide", onSheetHide)
end

--- The stand-down (from QS.Suspend): the arm goes (queued past lockdown), nothing is hovered, and the
--- events and the next-frame re-check are dropped.
function Click.Suspend()
    hovered, fighting, recheckDue = nil, false, false
    Click.Disarm()
    if target then
        target:CancelAllTimers()
        target:UnregisterAllEvents()
    end
    listening = false
end
