# Settings rework 2026-12-09: plan

Phase 2b of `/dev-copilot:wow-settings-rework` (dev-copilot 2.13.1). The proposal (`02_PROPOSAL.md`)
and its evidence (`01_INVENTORY.md`) are frozen from approval on (`APPROVAL.md`, decision approve, no
amendments); only the ledger below moves. Standard v2.128.0, vendored LibKa0s v1.129.0.

The run's lead ruled that no branch is created: the work lands on the run's branch,
`feat/2026-12-09-addon-polish`, which was already checked out. Commit subjects start `SR: `.

## Approved layout

No page is added, removed or renamed; every internal page key and every schema path stays.

- **General (`general`):** Master controls, **Behavior**, Skin, Keybindings. Behavior holds the
  *Tooltips* subsection first (`tooltip.usedBy`, `tooltip.compare`, moved in from the retired Tooltips
  tab), then *Outfit changes* (`auto.enabled`, `equip.muteSounds`, `equip.showErrors`,
  `equip.announceKeys`), then the unheaded *Delete all outfits…* act.
- **Outfit Bar (`bar`):** Display, Layout, Icons, Labels, Frame. Display loses `bar.worn.style`.
  Icons' first subsection is renamed *Size and highlight* and holds `bar.icons.size`, then
  `bar.worn.style`; the Border block follows.
- **Outfit Window (`window`):** Character sheet, List. Character sheet holds *Outfit window*
  (`window.sheetButton`, `window.slotBoxes`, `window.dockGap`) then *Item flyouts*
  (`quickSlots.enabled`, moved in from General, then `window.drawer`). List is unchanged.
- **Landing and Profiles:** unchanged.

## Owner's answers (through the lead)

- **D1:** accepted. `quickSlots.enabled` moves to Outfit Window > Character sheet > Item flyouts; the
  literal moves into `settings/OutfitWindow.lua` (restamping in place would split *Item flyouts*).
- **D2:** keep the tab name *Behavior*.
- **D3:** accepted. *Worn outfit highlight* moves to Icons under *Size and highlight*.

## Claude's calls (confirmed)

- Tooltips first inside Behavior, so the delete act reads under *Outfit changes* (P6).
- Character sheet's headings are *Outfit window* and *Item flyouts*.
- Defaults tooltips rewritten: General's names Master controls, Behavior and the skin; Outfit
  Window's names the item flyout's click-to-open.
- The Reset position twin on Outfit Bar > Display stays (smoke round 2 G6).
- The two flyout rows' tooltips say how they differ; neither gains a `disabledIf`.

## Side findings left alone

- **S1** (stale comment, `settings/OutfitWindow.lua:10-12`) is not left alone: Phase 2b rewrites it
  with the now-false "No row carries an onChange" sentence. Nothing goes to the side-findings ledger.
- **S2** (the standard is silent on an act after subsections) stays in the run's gap ledger,
  `Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/plan-data/gaps/OutfitterReborn.md`. Ordering
  fixes it locally.

## Ledger

| # | Step | Status | Commit |
|---|---|---|---|
| 1 | Plan (this file) | done | the rework commit |
| 2 | Rows: the tooltip rows moved to the top of Behavior (`subgroup` Tooltips), the Tooltips group deleted; the `quickSlots.enabled` literal moved into `settings/OutfitWindow.lua` with `page = "window"`, its onChange kept; `bar.worn.style` moved into Icons after `bar.icons.size`; Character sheet split into Outfit window and Item flyouts | done | the rework commit |
| 3 | Hooks: General's afterGroup map unchanged (Master tail, Behavior's act); no hook moved | done | the rework commit |
| 4 | Duplicates: none removed (the Reset position twin is G6) | done | the rework commit |
| 5 | Words: added "Outfit window", "Item flyouts", "Size and highlight"; removed `L["Size"]` (no other user); General and Outfit Window Defaults tooltips rewritten; both flyout tooltips say the rows work apart; the overlays carry none of these keys and fall back to English; no ` > ` location string named a moved tab | done | the rework commit |
| 6 | Tests: layout pins in `tests/test_settings.lua`, `tests/test_window_settings.lua`, `tests/test_schema.lua` (page map `quickSlots.enabled = window`); three strip cases with `-- red under:` (General, Outfit Bar, Outfit Window) replace the Tooltips tab case; 1711 to 1713 cases, `docs/test-cases.md` and the README badge regenerated | done | the rework commit |
| 7 | Docs: `docs/settings-panel.md`, `docs/module-map.md`, `docs/schema.md`, `docs/testing.md`, `docs/common-tasks.md`, README's 1.1.0 line, the three settings file headers (S1 fixed); smoke S2 and R3W1 rewritten and owe a new sign-off, RB3 and R3S4 step paths updated; no `Result:` filled | done | the rework commit |
| 8 | Gate: luacheck 0/0; `lua tests/run.lua` 1662 passed, 0 failed, 52 skipped; Forever 1660 passed, 0 failed, 54 skipped; pytest tools/seeds 17 passed; every touched file CRLF and under 1500 lines | done | the rework commit |
| 9 | Finish | done | the rework commit |
