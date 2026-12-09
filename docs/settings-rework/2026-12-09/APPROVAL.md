# Settings rework 2026-12-09: lead approval

**Decision: approve.** I approved this as the run lead's delegate, acting on the owner's ruling. The
proposal is `02_PROPOSAL.md`, with its evidence in `01_INVENTORY.md`. Phase 2b may run as written,
with no amendments.

I checked it against Ka0s WoW Addon Standard v2.128.0 (options-ui-§7, §13, §14 and §21 read in full)
and the addon's code. Every citation I spot-checked holds:

- `settings/General.lua:125-130` puts the click row on Behavior > Character sheet.
- `settings/General.lua:134-145` holds the one-line Tooltips tab.
- `settings/OutfitWindow.lua:10-12` carries the stale drawer comment.
- `modules/QuickSlots.lua:120-124` gates on `quickSlots.enabled` alone.
- `modules/QuickSlots.lua:313-319` gates the drawer on the paper doll, not on the window.
- `settings/OutfitBar.lua:165` has the one-row *Size* subsection.

## Open decisions

- **D1: move `quickSlots.enabled` to Outfit Window > Character sheet > Item flyouts.** Accepted as
  recommended. Both flyout switches act on the same paper-doll surface, and neither depends on the
  outfit window (`modules/QuickSlots.lua:120-124, 313-319`). Splitting them across two pages is the
  defect. The alternative, location tails in both tooltips, only documents the split: a player still
  has to go to two pages. The page title is a slight stretch for these rows. The tab they land on,
  *Character sheet*, names their surface exactly, and that tab is where a player looks. The move also
  retires the colliding "Character sheet" subsection (P2) and moves the reset to the page that draws
  the row (options-ui-§14). The literal must **move** into `settings/OutfitWindow.lua`. Restamping it
  in place would split *Item flyouts* into two runs, as the execution notes say.
- **D2: keep the tab name *Behavior*.** Accepted as recommended. The *Tooltips* subsection heading
  already tells a scanning player where the item-tooltip rows are, and the tab stays one short scroll.
  *Behavior and tooltips* would rename a tab players already know, and it would touch the smoke row
  S2 and the Defaults tooltip for nothing the heading does not already give. Tooltip rows also change
  what the addon does to an item tooltip, so filing them under *Behavior* is defensible.
- **D3: move *Worn outfit highlight* to Icons, under *Size and highlight*.** Accepted as recommended.
  The row changes each icon's corner mark and accent border (`modules/Bar_Buttons.lua:205`), so it
  belongs with the icons. The move fixes P4 and P5 together. The alternative, renaming *Size* to
  *Icon size*, still leaves a one-row subsection whose heading restates its label (options-ui-§7 says
  a one-row subsection SHOULD merge), and it leaves the row misfiled. *Size and highlight* does not
  restate *Icons*, and it joins its two subjects with "and" (options-ui-§21).

## Items the proposal calls Claude's call (confirmed)

- **Tooltips first inside Behavior.** Confirmed. With Tooltips first, the delete act lands under
  *Outfit changes*, the subject it belongs to, and no longer under a character-sheet heading (P6).
  The tab is short enough that the row order costs nothing to find.
- **Subsection names on Character sheet (*Outfit window*, *Item flyouts*).** Confirmed. I considered
  *Docked window* in place of *Outfit window* and rejected it. Placed beside *Item flyouts*, *Outfit
  window* tells the player plainly that these three rows matter only if they use the window. That is
  the distinction P1 was about. Echoing the page title is not restating the tab, which is all §7
  forbids.
- **Defaults tooltip text.** Confirmed. options-ui-§13 requires the tooltips to be rewritten in the
  same change as the row moves. The Outfit Window tooltip's mention of the click row is right for a
  release in which that row's reset changes page.
- **Keeping the Reset position twin on Outfit Bar > Display.** Confirmed. It is the owner's recorded
  design (smoke round 2 G6). It is not a duplicate to remove.

## Side findings

- **S1, the stale `settings/OutfitWindow.lua:10-12` comment.** Fixed inside Phase 2b, as the
  proposal says, together with the "No row carries an onChange" sentence, which the moved row makes
  false. Phase 2b runs in this change, so there is nothing to record separately in the side-findings
  ledger.
- **S2, the standard does not say where an act goes on a subsectioned tab.** Kept. It is already
  recorded in the run's gap ledger
  (`Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/plan-data/gaps/OutfitterReborn.md`) for the
  standards pass. Ordering fixes it locally here, so the addon owes nothing more.

## Conditions on Phase 2b (from the proposal; restated so they are checked)

- No schema path moves and no default changes. Profiles need no migration.
- The new layout case carries a `-- red under:` line. `tests/test_schema.lua:65`'s page map becomes
  `quickSlots.enabled = window`.
- `L["Size"]` is removed only if no other row still uses it. The new keys reach all six translation
  overlays in the usual way.
- Smoke rows S2 and R3W1 are rewritten and owe a new sign-off. RB3 and R3S4 get path updates only.
  No `Result:` is filled in.
- `docs/settings-panel.md`, `docs/test-cases.md` and the README badge are updated in the same change
  whenever names or counts move.
