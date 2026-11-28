# 04 — Technical design: closing the 2026-11-29 deviations

Six roots and three dependents. No re-vendor is needed: every fix is host code, a suite case or a
doc line on the vendored LibKa0s v1.114.0. The two Mediums are separate changes in separate files
and can land in either order. The docs follow them, because `/dev-copilot:sync-docs` should see the
code it describes.

## OR-13 — the skin picker's preview contract (skinning-§10)

**Files:** `core/SkinSetup.lua` (the spec), `tests/test_skinsetup.lua` (cases), and
`docs/smoke-tests.md` (one step).

**Shape.** Replace the one-shot eye with the contract the vendored `OptionsSkinPicker` already
implements (minor 11, `libs/LibKa0s/OptionsSkinPicker.lua:787-800`):

```lua
local PREVIEW = {
    mode     = "test",                                         -- ADDONS.md: Skin picker preview = test
    enter    = function() if NS.Preview then NS.Preview.Start() end end,
    exit     = function() if NS.Preview then NS.Preview.Stop() end end,
    isActive = function() return NS.Preview ~= nil and NS.Preview.IsActive() == true end,
    isShown  = function() return NS.Dock ~= nil and NS.Dock.IsShown() == true end,
}
-- in NS.SkinPickerSpec(): preview = PREVIEW, and drop onPreview
```

- **Build the table once, at module level.** `NS.SkinPickerSpec()` is called on every show (`:361`,
  `:390`, `:429`). A table literal inside it would allocate on each call (anti-pattern #43).
- **Enter and exit must be the `/or test` handler.** That is the one the Master-controls *Test mode*
  checkbox and the launcher's `toggleTestMode` reach (`core/LauncherSetup.lua:163-164`). Do not call a
  frame `Show`. `NS.Preview.Start` already refuses in combat, and the library parks a refused restore
  on its end-of-combat park, so the host adds no park of its own.
- `NS.Preview` already has the pair: `Preview.Start()` (`modules/Preview.lua:55`) and
  `Preview.Stop(reason)` (`:75`), beside `Preview.IsActive()` (`:51`) and `Preview.Toggle()` (`:87`).
  Pass the library's `why` through as Stop's `reason`, so the debug line says the picker or the eye
  ended it. `NS.Dock.IsShown()` is at `modules/Dock.lua:106`.
- `isShown` reads the primary window, the outfit window. Do not read the bar: skinning-§10 counts
  "the primary window, where there is one", and while the sheet is closed the bar alone does not
  show the window's skin.
- Delete `previewSkin` and the `PREVIEW.` paragraph of the file header (`:274-277`), or rewrite that
  paragraph to describe the contract.

**Risk.** Auto-enter on the first-run picker puts sample outfits on the bar and centers the window at
login, two seconds after `OnEnable` (`core/OutfitterReborn.lua:67`). That is the intended behavior
(skinning-§10), and every close restores it. The case to watch is a login in combat: `Start` refuses,
the library records nothing, and nothing is restored. The suite case below pins that.

**Tests (red under the old spec).**
1. A fresh `NS.RunSkinVerb()` with test mode off and the window hidden enters test mode.
   `-- red under: onPreview in place of spec.preview.`
2. The eye toggles it off and on.
3. Each close route (Apply, X, Escape, `NS.HideSkinPicker`) leaves test mode as it was at open.
4. A picker shown while test mode is already on does not turn it off at close.
5. A start refused in combat leaves the restore with nothing to undo.

## OR-10 — the Broker overlay's registration (slash-commands-§7, events-frames-taint-§1)

**Files:** `modules/Broker.lua` and `tests/test_disabled.lua`.

**Shape.**
- Take the registration out of `buildOverlay` (`:285`). Register it in one place, a local
  `armOverlay()`, called from `showOverlay` after the build and from `Broker.Resume` when `overlay`
  exists:
  `NS.SafeRegisterEvent(overlay, "PLAYER_REGEN_DISABLED", nil, NS.rejectedEvents)`, keeping the
  existing `OnEvent` script. `SafeRegisterEvent` hands the frame's own `RegisterEvent` a nil handler,
  and the script dispatches. Check the library's frame branch accepts a raw frame target. If it
  takes only AceEvent targets, use `NS.SafeRegisterEvents`' frame form, or the unit-event helper's
  pattern without a unit.
- In `Broker.Suspend`, call `overlay:UnregisterEvent("PLAYER_REGEN_DISABLED")` beside the queued hide.
  `UnregisterEvent` is not a protected call, so it is safe in lockdown. Only the `Hide` needs the
  queue.
- OR-10c: call `stopWatch()` in `Broker.Suspend`, and close a broker-owned hover menu
  (`NS.CloseMenuFrom(function(a) return a == hoverFrom end)`) before `stopWatch` clears `hoverFrom`.

**Why not keep the raw line and just unregister it?** OR-10a: it is the only registration in the
addon that skips the `pcall`ed helper and the rejected list. Moving it costs one line and removes the
only exception from the census.

**Tests.** OR-10b: in `scene()`, after the bar and the window are up, hover the Outfits object once
while enabled (`obj.OnEnter(M.UIParent)`, with `CharacterMicroButton` present in the mock world).
That builds the overlay, so it lands in `R_on`. Step 1's `R_on` then includes `OutfitterRebornBrokerClick|…|PLAYER_REGEN_DISABLED`,
and step 3 goes red under a `Broker.Suspend` without the unregister. Add that `-- red under:` line
beside the existing one at `:153`. Step 9 then also proves the overlay comes back on `Resume`. Check
that the extra hover does not disturb the broker case at `:535-579`, which reads `obj.text` and the
menu rows, and close the hover menu at the end of `scene()`.

## OR-12, OR-11, OR-14 — the hub and the quirks doc (documentation-§3/§5/§6)

**Files:** `docs/ARCHITECTURE.md`, `docs/forever-quirks.md`, and possibly a new Tier 3 doc.

- **OR-12.** Rewrite the Conditional row for `forever-quirks.md` (`:393`) to state its trigger only.
  The own section's contents are the file's business, not the register's.
- **OR-11.** In AF-WVR-OR (`:429`), replace `modules/Window.lua:239-244` with `modules/Window.lua`,
  `NS.HeaderButtons`, and replace `modules/Dock.lua:225-228` with `modules/Dock.lua`, `canDrag`. In
  `docs/forever-quirks.md:210-211`, pin the Forever source:
  `wow-ui-source@d9c22e3:Interface/AddOns/Blizzard_FrameXML/Camelot/EquipmentFlyout.lua:304-307` and
  `:648`. Re-read both lines at the pin first. The contents were confirmed correct on 2026-11-29.
- **OR-14.** Move `## Frame layering`'s body (`:218-322`) out of the hub. The docked-surface strata
  belong with the Dock and the SlotEnables pipeline in `data-flow.md`. *Window chrome* is
  addon-specific geometry and fits a Tier 3 `docs/window-chrome.md`, registered in
  `### Addon-specific`. Leave a summary in the hub: "every strata and level reads
  `NS.Constants.LAYERS` (`core/Constants.lua`); the stack is its header comment". Add one link per
  moved block. That brings the hub back to about 360 lines. Frame-layering-§5 asks the hub to point
  at `LAYERS`, so the summary is the compliant shape, not a loss.
- After these three, run `/dev-copilot:sync-docs`. Its job here is to confirm `module-map.md`
  `docs/settings-panel.md` and `known-limitations.md` still read true after OR-13 and OR-10 change
  `core/SkinSetup.lua` and `modules/Broker.lua`.

## OR-08 — `.pkgmeta` (packaging)

Add `  - .pytest_cache   # pytest's cache from tools/seeds' cases (untracked, git-ignored)`. Comment
out the `.claude` line as `#   - .claude   # re-add if agent tooling is checked out here again`, the
commented form `packaging`'s template teaches. `tests/test_packaging.lua` reads `.pkgmeta`'s `ignore:`
list (`:11-13`). Update any expectation it pins in the same commit.

## Ordering constraints

- OR-10 and OR-10b go in **one** commit. The suite change without the fix would be red, and the fix
  without the suite change is unfalsifiable.
- OR-13 needs nothing new from `modules/Preview.lua`. Its `Start`/`Stop` are the seam.
- The docs (OR-11, OR-12, OR-14) come after both code changes, then `sync-docs`. The re-check
  triggers of the 13 register rows are unaffected.
- No change touches `libs/` or `tests/_kit/`. There is no re-vendor, and no `docs/revendor/` bundle
  is owed.
