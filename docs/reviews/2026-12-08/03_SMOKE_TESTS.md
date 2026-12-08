# Ka0s Outfitter Reborn — smoke tests for the 2026-12-08 review (in-client)

Run this in the client after the changes in `02_PROPOSED_CHANGES.md` land. The headless battery ran
in the review's measurement block. After the changes, re-run it once as pre-flight:
`lua tests/run.lua`, `KA0S_KIT_CLIENT=forever lua tests/run.lua` and
`~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`. All three must be green, and the pass count must
match `docs/test-cases.md` and the README badge.

## Pre-flight

- **Clients:** Retail 12.1.5 (`## Interface: 120105`) and WoW Forever 1.60.1 (`16001`). Run every
  section on both unless it says otherwise.
- **Characters:** one Retail character with the stock character sheet, a second session with
  ChonkyCharacterSheet loaded (Retail), and one Forever character with a ranged weapon and ammo.
- `/console scriptErrors 1`. Keep BugSack or the default error frame visible.
- Have at least two outfits, one with no icon of its own.

## C-001: the Default outfit icon chooser (F-001)

- **Setup:** standing up. Settings → Ka0s Outfitter Reborn → Outfit Window → List.
- **Steps:**
  1. Click the Default outfit icon row. The icon browser opens on Recommended.
  2. **C-001a:** switch to Glyphs, select any glyph, click Choose.
  3. **C-001b (after U-002):** look at the tab strip.
  4. Switch to Game icons, select one, click Choose.
- **Expected:**
  - At step 2 the browser closes, one gray chat line says a glyph can't be the default, and the row
    preview is unchanged.
  - At step 3 there is no Glyphs tab and no Markers tab.
  - At step 4 the row preview, the outfit-with-no-icon's row in the docked window, its outfit bar
    button, the Outfits broker's idle icon and the sheet button all show the new icon.
- **Pass:** no silent no-op, and all five surfaces agree after step 4.

## C-002: the sheet button after a write while disabled (F-002)

- **Setup:** Retail, stock sheet. Then repeat with ChonkyCharacterSheet. Then once on Forever.
- **Steps:**
  1. `/or disable`.
  2. Settings → Outfit Window → List → Default outfit icon: pick a different Game icon. Or type
     `/or set outfits.defaultIcon 135349`.
  3. `/or enable`.
  4. Open the character sheet.
- **Expected:** the sheet button (sidebar tab, Chonky tab or Forever side tab) shows the icon picked
  at step 2.
- **Pass:** it does on all three looks without `/reload`.

## C-003: closing the window leaves the settings chooser alone (F-003)

- **Setup:** character sheet open with the docked window showing.
- **Steps:**
  1. `/or config`, go to Outfit Window → List, and open the Default outfit icon chooser.
  2. Close the character sheet with its X (or `C`).
  3. Separately, open an outfit's menu → *Change icon...* and then close the character sheet.
- **Expected:** after step 2 the browser is still open and Choose still works. After step 3 the
  browser closes (unchanged behavior).
- **Pass:** both hold.

## C-004: the sheet button keeps following strip re-lays (F-004)

- **Setup:** Retail with ChonkyCharacterSheet, sheet open.
- **Steps:**
  1. Toggle Chonky's "Skin Character Tabs" and immediately `/or disable` (a macro holding both
     lines).
  2. `/or enable`.
  3. Toggle "Skin Character Tabs" again.
- **Expected:** after step 3 the sheet button sits at the new strip's last tab in the new skin.
- **Pass:** it moves. Before the fix it stayed at the old place until `/reload`.

## C-005: bank moves (F-005)

- **Setup:** bank open, one outfit with items in bags.
- **Steps:**
  1. `/or deposit <outfit>`.
  2. `/or withdraw <outfit>`.
- **Expected:** the items move both ways. No "An equipment update failed" line. No Lua error.
- **Pass:** a normal move still answers and moves. The raise path is headless-only (the new
  `test_bank` case).

## Regression suite

- `/reload` cleanly. Then a cold login: no Lua error during ADDON_LOADED → PLAYER_LOGIN →
  PLAYER_ENTERING_WORLD.
- **Combat:** in combat, open the sheet, then leave combat. The docked window comes back and no
  `ADDON_ACTION_BLOCKED` appears.
- **Taint, T-1 (DEV-TAINT-QS-CLICK, unchanged by this review but the addon's largest taint surface):**
  1. Out of combat, open a slot's flyout through its own arrow and pick an item.
  2. Then enter combat, open the same slot's flyout via its arrow, and pick.
  3. Confirm no `Interface action failed because of an AddOn`.
- **Profiles:** switch profile and back. The bar, window, broker and sheet button all show that
  profile's Default outfit icon.
- **Settings:** toggle every row on the Outfit Window page at least once. The panel opens from
  `/or config` and from Esc → Options → AddOns.
- **Cross-addon:** with several roster addons loaded, type each root (`/or`, `/outfitterreborn`, and
  the others') and confirm each reaches its own addon. Settings → AddOns lists each addon exactly
  once, and its pages once each.

## Performance spot-checks

- **C-009 / U-001** are offline only. After the U-001 re-vendor, `lua tests/perf.lua` shows
  `equipPlan` and `triggerFanout` lower by about 896 B per live registration, and both ceilings are
  re-pinned down in the same commit.
- No in-client capture is needed: no proposed change touches a bracketed hot path.

## Sign-off

| ID | Tested? | Pass/Fail | Notes |
|---|---|---|---|
| C-001a | | | |
| C-001b | | | after U-002 re-vendor |
| C-002 | | | stock / Chonky / Forever |
| C-003 | | | |
| C-004 | | | |
| C-005 | | | |
| C-006..C-010 | n/a (headless / docs) | | |
| Regression | | | |
