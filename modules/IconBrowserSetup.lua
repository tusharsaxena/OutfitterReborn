local addonName, NS = ...
-- modules/IconBrowserSetup.lua — the LibKa0s-IconBrowser-1.0 lease (sheet and window feedback design
-- G5, G6), the ONE seam the major is reached through (design §2.1). Two surfaces:
--
--   NS.Glyph        the stored shape of an outfit's glyph icon, for the icon model (NS.OutfitIcon, the
--                   `outfit.icon` and `outfit.iconColor` rows, NS.Outfits.SetIcon)
--   NS.IconBrowser  the outfit menu's Change icon...: the library's browser, held by an `IB.Lease`
--                   (LibKa0s docs/api/IconBrowser/version-1.3.3-docs.md, RV124A-OR), built on the
--                   first ask
--
-- A GLYPH is a LibKa0s catalog icon's texture path (white on transparent, so it takes a tint), and its
-- color six lowercase hex digits, or none. A glyph with no color draws the skin's `icon.tint`, read at
-- each draw; a picked color is the player's and draws as picked (owner U-22, 2026-11-20; skinning-§9:
-- only an icon's tint follows the skin). A game icon is a fileID number and takes no color.
--
-- THE BROWSER. What is this addon's is the spec handed to the library:
--
--     title    NS.BRAND
--     layers   MODAL (a modal, so the strata over it stays free for AceGUI's pullouts and the color
--              picker, frame-layering-§1) in the band UIParent + ICON_BROWSER, over the outfit dialogs;
--              POPUP for the Wowhead link window (core/Constants.lua LAYERS)
--     tabs     Recommended (the wildcard "Outfitter chooses", the outfit's item icons, every trigger's
--              icon) and Equipped and bags (the inventory cache's items), each named and searched by
--              the item or trigger name, ahead of the library's Game icons and Glyphs
--     hide     Markers: raid markers are not outfit icons
--     print    NS.Print (the combat refusal's gray line); inCombat NS.Compat.InCombatLockdown
--
-- Open(id) hands the library the outfit's stored icon (an Equipment Manager outfit's glyph override,
-- else its set's icon; none is the wildcard) and its color, so it opens on the tab that owns it with it
-- selected. Choose goes to NS.Outfits.SetIcon(id, icon, color), refused in combat by the library;
-- `valid` closes it unwritten when the outfit is gone. While open the outfit window is out of
-- UISpecialFrames (`lift`), so Escape closes the browser only. What closes it, as Cancel: Escape, its
-- X and Cancel, the outfit window hiding (modules/Dock.lua, Close("opener"), the sheet's close among
-- them; only while the outfit menu's Open owns the browser, so the default icon's chooser keeps its
-- own across a window close, ORB-9) and the stand-down (Suspend: the lease's StandDown, which also
-- refuses an Open until Resume, whoever opened it).
-- The lease is handed no `db` and `settingsFrame = false`: outfits are per character, so a profile
-- switch does not close the browser, and it opens from the outfit menu, so the settings window
-- hiding does not either. IconBrowser.Lease() hands the lease to whatever else shares the browser;
-- IconBrowser.DefaultOpener() opens it for the default outfit icon's chooser row (IC-OR,
-- settings/OutfitWindow.lua), where no outfit is edited: Recommended then lists the default and the
-- triggers' icons.
--
-- DEGRADED (the library absent): no path is a glyph and only "none" is a color, so a stored glyph
-- falls through to the next rung of the icon ladder and nothing draws tinted. The
-- browser never opens: Open answers false and Browser() nil.

local IB = LibStub and LibStub("LibKa0s-IconBrowser-1.0", true)

local Glyph = {}
NS.Glyph = Glyph

--- The catalog name of glyph path `v` (at any addon's folder), or nil: a fileID, a texture path, nil.
--- @param v any
--- @return string|nil
function Glyph.IsGlyph(v)
    if not IB then return nil end
    return IB.IsGlyph(v)
end

--- Whether `v` is a stored glyph color: nil, or six lowercase hex digits. `false` (the library's
--- ColorFrom answer for white) is not stored, so it is not one here.
--- @param v any
--- @return boolean
function Glyph.ValidColor(v)
    if v == nil then return true end
    if v == false or not IB then return false end
    return IB.ValidColor(v) == true
end

--- Whether `v` is a plain FileDataID: a positive whole number, never NaN or infinite. The one host
--- test (ORB-16): the library's IB.ValidFileId, else the same expression with no library, read by the
--- default outfit icon (NS.DefaultOutfitIcon, its settings row's validate) and the chooser's opener.
--- @param v any
--- @return boolean
function Glyph.ValidFileId(v)
    if IB and type(IB.ValidFileId) == "function" then return IB.ValidFileId(v) == true end
    return type(v) == "number" and v == v and v > 0 and v < math.huge and v == math.floor(v)
end

--- A stored color as r, g, b (0..1); for none or a malformed one, the skin's `icon.tint` now (U-22).
--- @param hex string|nil
--- @return number, number, number
function Glyph.Tint(hex)
    if hex ~= nil and IB and IB.ValidColor(hex) == true then return IB.Tint(hex) end
    local r, g, b = NS.SkinColor("icon.tint")   -- never nil: NS.SKIN_FALLBACK holds it degraded
    return r, g, b
end

--- Inline `|T...|t` markup for glyph `path` in r, g, b, drawn whole (a catalog mark is not cropped, as
--- an item icon's markup is) at the line's height. Markup cannot be repainted: the caller writes it
--- again after a skin switch (the broker builds its menu at each open).
--- @return string
function Glyph.Markup(path, r, g, b)
    local function byte(x) return math.floor((tonumber(x) or 1) * 255 + 0.5) end
    return ("|T%s:0:0:0:0:64:64:0:64:0:64:%d:%d:%d|t"):format(tostring(path), byte(r), byte(g), byte(b))
end

-- ── the browser ───────────────────────────────────────────────────────────────────────────────

local L = NS.L
local WILDCARD = 134400   -- "Outfitter chooses": SetIcon stores it as no icon
-- The outfit window's global name (modules/Dock.lua), lifted out of UISpecialFrames while open.
local WINDOW_NAME = "OutfitterRebornWindow"

local IconBrowser = {}
NS.IconBrowser = IconBrowser

local openId   -- the outfit the open browser edits

-- A host tab over `collect(add, rec)`: its icons in first-seen order, each named by what it came from.
local function hostTab(key, label, collect)
    local names = {}
    local function list()
        local icons, seen = {}, {}
        names = {}
        -- No outfit is the default outfit icon's chooser (IconBrowser.DefaultOpener); an outfit gone
        -- since the open lists nothing.
        local rec = openId and NS.Outfits.Get(openId)
        if openId and not rec then return icons end
        collect(function(icon, name)
            if type(icon) ~= "number" or seen[icon] then return end
            seen[icon] = true
            icons[#icons + 1] = icon
            names[icon] = name and tostring(name) or nil
        end, rec)
        return icons
    end
    return {
        key = key, label = label, list = list,
        name = function(icon) return names[icon] end,
        owns = function(icon)
            for _, v in ipairs(list()) do if v == icon then return true end end
            return false
        end,
    }
end

-- An outfit's: the wildcard, its items' icons, every trigger's. The default outfit icon's (no `rec`):
-- the addon's own default first, then every trigger's; the wildcard is an outfit's choice, not a default.
local function recommended(add, rec)
    if rec then
        add(WILDCARD, L["Outfitter chooses"])
        for _, item in pairs(NS.Outfits.Items(rec)) do
            if item.id and item.id ~= 0 then add(NS.Compat.ItemIcon(item.id), item.name) end
        end
    else
        add(NS.Constants.DEFAULT_OUTFIT_ICON, L["Default outfit icon"])
    end
    for _, d in ipairs(NS.Triggers.All()) do add(d.icon, d.name) end
end

local function equipped(add)
    for _, info in ipairs(NS.Inventory.Cache().all or {}) do add(NS.Compat.ItemIcon(info.id), info.name) end
end

-- The spec handed to the library (see THE BROWSER above); `helpers` is read at the first build, as
-- the Options instance may come after this file.
local function spec()
    local LAYERS = NS.Constants.LAYERS
    return {
        owner = addonName, title = NS.BRAND,
        helpers = function() local h = NS.Helpers; return type(h) == "table" and h or nil end,
        layers = { strata = LAYERS.STRATA.MODAL, level = LAYERS.LEVEL.ICON_BROWSER, popup = LAYERS.STRATA.POPUP },
        tabs = { hostTab("recommended", L["Recommended"], recommended),
                 hostTab("equipped", L["Equipped and bags"], equipped) },
        hide = { markers = true },
        print = function(line) NS.Print(line) end,
        inCombat = function() return NS.Compat.InCombatLockdown() end,
        settingsFrame = false,
    }
end

-- The lease (IconBrowser 1.3.3). The vendored copy carries it, and LibStub keeps the newest minor,
-- so a major without Lease is treated as absent.
local lease = IB and type(IB.Lease) == "function" and IB.Lease(spec()) or nil

--- The lease over the browser, for whatever shares it; nil without the major.
--- @return table|nil
function IconBrowser.Lease() return lease end

-- The default outfit icon's opener (IC-OR): the same lease, opened for no outfit, so Recommended
-- lists the default's icons and not the last outfit's. The Outfit Window page's O.IconChooser row
-- takes it as `spec.lease` (any table with Open(req)); everything else is the lease's own.
-- The shared browser keeps its Glyphs tab, so a glyph can be picked here; the row is FileDataID-only
-- and the library drops that pick unwritten, so the wrapped onChoose says so in one muted line first
-- (ORB-1). Retired once the lease takes a per-request fileIdOnly (review 2026-12-08 U-002).
local defaultOpener = lease and {
    Open = function(_, req)
        openId = nil
        local inner = req and req.onChoose
        if type(inner) == "function" then
            req.onChoose = function(picked, ...)
                if not Glyph.ValidFileId(picked) then
                    local gray = NS.SkinEscape("text.muted")
                    local line = L["The default outfit icon takes a game icon; a glyph is not kept"]
                    NS.Print(gray and (gray .. line .. "|r") or line)
                    return
                end
                return inner(picked, ...)
            end
        end
        return lease:Open(req)
    end,
} or nil

--- The opener the default outfit icon's chooser row hands the library; nil without the major.
--- @return table|nil
function IconBrowser.DefaultOpener() return defaultOpener end

--- The library's browser, built on the first ask; nil without the major or the Options instance.
--- @return table|nil
function IconBrowser.Browser()
    return lease and lease:Browser() or nil
end

-- What the browser opens on: the outfit's stored icon and color. An Equipment Manager outfit's is its
-- glyph override, else its set's icon; none is the wildcard, so "Outfitter chooses" shows selected.
local function stored(rec)
    local icon, color = rec.icon, rec.iconColor
    if rec.kind == "em" then
        icon, color = NS.Outfits.EMGlyph(rec)
        if not icon then icon = NS.EM.Icon(rec) end
    end
    if icon == nil then return WILDCARD, nil end
    return icon, color
end

--- Open the browser on outfit `id` (the outfit menu's Change icon...).
--- @param id string
--- @return boolean opened
function IconBrowser.Open(id)
    local rec = NS.Outfits.Get(id)
    if NS.IsStoodDown() or not rec then return false end
    local b = IconBrowser.Browser()
    if not b then return false end
    if b:IsOpen() then b:Cancel() end
    openId = id
    local icon, color = stored(rec)
    local ok = b:Open({
        icon = icon, color = color, owner = addonName, lift = { WINDOW_NAME },
        valid = function() return NS.Outfits.Get(id) ~= nil end,
        onChoose = function(chosen, c) openId = nil; NS.Outfits.SetIcon(id, chosen, c) end,
    })
    if not ok then openId = nil end
    return ok
end

--- Close the outfit menu's browser without choosing (the window or the sheet closing). Only while
--- Open(id) owns it: a browser the default icon's chooser opened (openId nil) is the Settings
--- window's, and the outfit window hiding leaves it be (ORB-9). Both openers share the owner, so the
--- library's Cancel(owner) cannot tell them apart.
--- @param reason string|nil  for the caller's record only
function IconBrowser.Close(reason) -- luacheck: ignore 212/reason
    if openId == nil then return end
    openId = nil
    if lease then lease:Cancel() end
end

function IconBrowser.IsOpen() return lease ~= nil and lease:IsOpen() == true end

--- Stand-down: closed, and refused until the stand-up.
function IconBrowser.Suspend()
    openId = nil
    if lease then lease:StandDown() end
end

function IconBrowser.Resume()
    if lease then lease:StandUp() end
end
