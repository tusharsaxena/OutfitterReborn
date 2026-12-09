# Settings rework 2026-12-09: proposal

Phase 2a of `/dev-copilot:wow-settings-rework`. It is checked against the Ka0s WoW Addon Standard
**v2.128.0** and the vendored LibKa0s **v1.129.0**. The evidence is in `01_INVENTORY.md`, where P1 to
P6 are diagnosis points. **Nothing here is executed until the owner approves it.** Phase 2b moves
rows only: no schema path moves, so no stored value or profile needs a migration.

## 1. What is confusing now

| # | Row(s) | Where it is now | What it actually changes |
|---|---|---|---|
| P1 | *Open the item flyout when you click an empty slot or drop an item on it* (`quickSlots.enabled`) | General > Behavior > Character sheet | The character sheet's item flyout. Its twin, *Show the flyout arrows and open flyouts outward* (`window.drawer`), is on another page. Neither row depends on the outfit window (`modules/QuickSlots.lua:120-124, 313-319`) |
| P2 | the label "Character sheet" | a subsection on General > Behavior **and** a tab on Outfit Window | Each one holds half of P1 |
| P3 | *Show which outfits use an item*, *Compare items with your outfits* | General > Tooltips: the whole tab is one line | Item tooltips. options-ui-§13 wants at least two lines per tab |
| P4 | *Icon size (px)* | Outfit Bar > Icons > Size: one row, and the heading restates the label | The icons. options-ui-§7 asks a one-row subsection to merge |
| P5 | *Worn outfit highlight* (`bar.worn.style`) | Outfit Bar > Display | Each icon's look (corner mark, accent border), not the bar's display (`modules/Bar_Buttons.lua:205`) |
| P6 | *Delete all outfits…* | General > Behavior, drawn after the flyout row | This character's outfits. On screen it sits under the "Character sheet" heading (`libs/LibKa0s/OptionsFlow.lua:366-386`: the act follows the last subsection drawn) |

## 2. The proposed layout

The page order stays as it is: landing, General, Outfit Bar, Outfit Window, Profiles. No page is
added, removed or renamed, and every internal page key stays the same.

### Landing page: unchanged (options-ui-§5)

### General (`general`): strip goes from 5 tabs to 4

| Tab | Subsection | Rows, in order | Change |
|---|---|---|---|
| **Master controls** | none | the composed canonical set, then Reset position and Reset all settings | stays (options-ui-§15) |
| **Behavior** | **Tooltips** | *Show which outfits use an item*, *Compare items with your outfits* | **moved in** from the Tooltips tab, which is retired (fixes P3). The heading reuses the existing `L["Tooltips"]` key, so the six translation overlays keep their entries |
| | **Outfit changes** | *Switch outfits automatically*, *Mute sound effects while changing outfits*, *Show equip errors*, *Announce outfit changes from key bindings* | stays. Now the tab's last subsection |
| | *(after the tab, no heading)* | **Delete all outfits…** | stays last (options-ui-§7, *No heading over an act*). It now reads under **Outfit changes**, the outfit-related subsection (fixes P6) |
| **Skin** | none | the library's Appearance tab | stays (skinning-§3) |
| **Keybindings** | none | the library's tab | stays last (options-ui-§20) |

*Character sheet* leaves Behavior (fixes P1 and P2). Tooltips goes **first** within Behavior so that
the act lands under the outfit subsection. Every row is still on screen in one short scroll (about
four lines plus the button), so the order inside the tab costs nothing to find.

### Outfit Bar (`bar`): same 5 tabs

| Tab | Subsection | Rows, in order | Change |
|---|---|---|---|
| **Display** | none | *Show outfit bar* (leads, unheaded), *Opacity in combat (%)*; then the Reset position button | *Worn outfit highlight* **moves out** (fixes P5). This is the page's first tab, so the two-line minimum does not apply, and it still holds a line of rows plus the button line |
| **Layout** | none | unchanged | stays |
| **Icons** | **Size and highlight** | *Icon size (px)*, *Worn outfit highlight* | **renamed** from *Size*. *Worn outfit highlight* **moves in** after *Icon size*, so the subsection holds two rows on one line (fixes P4 and P5) |
| | Border | the composed Border block, then *Use the skin's color* | stays |
| **Labels** | none / Font | unchanged | stays |
| **Frame** | Background / Border | unchanged | stays |

The Reset position button stays on Display. It is the owner's recorded design (smoke round 2 G6),
not a stray duplicate.

### Outfit Window (`window`): same 2 tabs

| Tab | Subsection | Rows, in order | Change |
|---|---|---|---|
| **Character sheet** | **Outfit window** | *Show the button on the character sheet*, *Show slot check boxes*, *Gap from the character sheet (px)* | **new heading** over the three rows that serve the docked window |
| | **Item flyouts** | *Open the item flyout when you click an empty slot or drop an item on it*, *Show the flyout arrows and open flyouts outward* | **new heading**. `quickSlots.enabled` **moves in** from General > Behavior (fixes P1 and P2). The tab now covers two subjects, so options-ui-§7 calls for the two headings |
| **List** | Item sections / Outfit rows | unchanged, with the icon chooser after Outfit rows | stays |

The tooltips of the two flyout rows say how the rows differ. The click row's tooltip gains one
sentence pointing at its neighbor, and the arrows row's tooltip says it works with or without the
outfit window. This is wording only: neither row gets a `disabledIf`, because they are independent
(`modules/QuickSlots.lua:82-85, 720-721`: the drawer and its arrows work with the click row off).

### Profiles: unchanged (options-ui-§3)

### Execution notes for Phase 2b

- **Declaration order decides placement** (`01_INVENTORY.md` section 3). The `quickSlots.enabled`
  literal **moves** from `settings/General.lua` into `settings/OutfitWindow.lua`, after the
  *Outfit window* rows and before `window.drawer`, with `page = "window"`. If it were restamped in
  place, it would sort ahead of every Outfit Window row and split *Item flyouts* in two, drawing that
  heading twice. Its `onChange` (`NS.QuickSlots.SetEnabled`) goes with it. The Outfit Window header
  comment's "No row carries an onChange" and its stale drawer sentence (side finding S1) are rewritten
  in the same change.
- `bar.worn.style` moves into the Icons block after `bar.icons.size` (both `order` 0, so declaration
  order puts it second, ahead of the Border block at order 100).
- The tooltip rows move to the top of the Behavior literal with `group = BEHAVIOR`,
  `subgroup = L["Tooltips"]`, and the `TOOLTIPS` group is deleted.
- New locale keys: "Outfit window", "Item flyouts", "Size and highlight". A retired key is removed only
  where no other row still uses it: `L["Size"]` is checked first (`locales/enUS.lua:225`).
- Defaults tooltips. **General:** "Restore every General setting on this profile to its addon
  default: Master controls, Behavior and the skin." followed by `KEYBINDS_UNCHANGED`. **Outfit
  Window:** "Restore every Outfit Window setting to its default, the item flyout's click-to-open
  included." **Outfit Bar:** unchanged.

## 3. Why it stays inside the standard

| Rule | How the proposal meets it |
|---|---|
| options-ui-§5 landing page | Not touched |
| options-ui-§15 Master controls, anti-pattern #68 | General's first tab stays *Master controls*, composed, with nothing added or reordered. No Sim mode row is owed: the addon ships no simulator (ARCHITECTURE H18) |
| options-ui-§20 Keybindings, anti-pattern #98 | Stays the General page's last tab, a host tab with no `before`. No intro line is passed, so the one-line limit holds |
| skinning-§3 Skin tab | Stays immediately before Keybindings. General's order becomes *Master controls*, *Behavior*, *Skin*, *Keybindings*: the canonical first tab, the addon's own tabs, Skin, Keybindings |
| options-ui-§3 Profiles | Not touched. It stays out of every reset through `skipRestoreAll` |
| options-ui-§13 tab strip, anti-pattern #69 | Tab counts are 4, 5 and 2, all within eight. Every row carries a `group`. After the move no tab is a single line: Behavior has three lines plus the act, Display (the page's first tab) has a row line plus the button line, Character sheet has four. Page-wide Defaults are unchanged in kind, and their tooltips are rewritten in the same change as the moves (§13, last bullet). The active tab is still not persisted |
| options-ui-§14 a row is stamped to the page that draws it | `quickSlots.enabled` is restamped `page = "window"` along with its move, so the page that draws it is the page whose Defaults resets it |
| options-ui-§7 subsection headings, anti-pattern #71 | Behavior, Icons and Character sheet each cover more than one subject and each carries a heading per subject. No subgroup restates its tab: *Tooltips* under *Behavior*, *Size and highlight* under *Icons*, *Outfit window* and *Item flyouts* under *Character sheet*. *Outfit window* echoes the **page** title, which §7 does not forbid. The leading unheaded rows stay as they are (*Show outfit bar*, *Show category labels*). The one-row *Size* subsection is merged. The act keeps no heading and stays last on its tab. Every heading is a `subgroup`, drawn by the library's `Section` |
| options-ui-§4 load-on-demand threshold | Still four sub-pages, counting Profiles. No page is added |
| options-ui-§21 labels | New headings are sentence case. Every row label is unchanged. Location strings: none names General > Tooltips, General > Behavior > Character sheet or Outfit Bar > Display > Worn outfit highlight (`01_INVENTORY.md` section 2.4), so no ` > ` string has to change. Each moved row's dependent tooltips are checked in 2b |
| options-ui-§22 hidden sections | Not touched (the Labels `shownWhen` rows) |
| options-ui-§17 class-color companion | Not touched. No color row moves |
| options-ui-§18 reorder lists, anti-pattern #75 | None on any page |
| preview-mode, the test-mode switch | *Test mode* stays a composed Master row |
| launcher, default keys | Not touched |
| savedvariables, defaults | No path moves, and no default changes |
| testing, case inventory and badge | Cases that pin the layout change. `docs/test-cases.md` and the README badge are regenerated if names or counts move (testing-§5) |
| documentation | `docs/settings-panel.md` stays the home of the page and tab tables (documentation-§3, Tier 1). It is updated with the module map, testing, smoke and common-tasks rows that name these tabs |

## 4. Trade-offs

- **Page count against the load-on-demand threshold.** No page is added. Subsections inside existing
  tabs carry the regrouping.
- **What each Defaults button resets.** `quickSlots.enabled` moves from General's Defaults to Outfit
  Window's. Both pages hold cheap rows only. Outfits are per-character data, which no Defaults button
  reaches (the delete is a separate act behind a popup), so no costly user data shares a reset with
  cosmetic rows. Both tooltips are rewritten to say what they reset.
- **Tabs against subsections.** I kept *Tooltips* as a subsection rather than a tab because a one-line
  tab is what §13 steers away from, and Behavior stays one short scroll. The alternative, keeping the
  tab and recording a deviation for a SHOULD, buys a fifth tab for two check boxes.
- **"Behavior" as the home for item tooltips.** Tooltips are a display surface rather than a behavior.
  The tab name could become *Behavior and tooltips* (options-ui-§21 joins two subjects with "and"),
  but that relabels a tab players already know for a gain the heading already gives. Open decision D2
  below.
- **Item flyouts under Outfit Window.** The flyout rows work without the window, so their page title
  is a slight stretch. They still belong to the **character sheet**, which is the tab they land on and
  the surface the window docks to. Leaving one switch on General keeps P1. Renaming the page (to
  *Character Sheet*, say) would mislabel the List tab. Open decision D1 below.
- **Cross-addon consistency and library-owned words.** No library drop-in is renamed or relabeled.
  The Skin and Keybindings tabs and the Master rows keep the library's words.
- **Test churn.** These cases pin the layout and move with it:
  `tests/test_settings.lua:47-60` (General's tab order), `:84-97` (Behavior rows), `:99-103`
  (Tooltips rows), `:153-229` (Outfit Bar rows), `tests/test_window_settings.lua:49-57` (Outfit Window
  rows) and `tests/test_schema.lua:65` (the page map has `quickSlots.enabled` = `general`). The Delete
  all case (`test_settings.lua:123-149`) keys on `Behavior` and still holds. A new case pins each
  changed page's strip order and subsection runs, with a `-- red under:` line.
- **Smoke records.** S2 (General's tab list) is the layout row: it is rewritten and owes a new
  sign-off. R3W1 (the Outfit Window page) is rewritten for its new subsections and also owes one. RB3
  (*Worn outfit highlight*, now under Icons) and R3S4 (the flyout rows, now together) get updated step
  paths only. No `Result:` is filled by this command.

## 5. Side findings (reported, not changed)

- **S1: a stale comment.** `settings/OutfitWindow.lua:10-12` says the drawer row "is where the arrows
  sit while the window is open" and says "so that row stays on General". Forever smoke S7
  (`modules/QuickSlots.lua:313-315`) made the drawer follow the paper doll whether or not the window is
  open. If the proposal is approved, 2b rewrites the comment anyway. If it is declined, the comment
  still needs a one-line fix.
- **S2: the standard is silent on an act after subsections.** options-ui-§7 puts an act last on its
  tab with no heading. On a tab that has subsections, the flow engine draws it under the last heading
  drawn, so it reads as part of that subject. That is P6, here solved by ordering. This is filed as a
  standard gap for P4: the run's gap ledger at
  `Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/plan-data/gaps/OutfitterReborn.md`.

## 6. Open decisions (recommendation first)

- **D1. Where the item-flyout click switch lives.** **Recommended:** move `quickSlots.enabled` to
  Outfit Window > Character sheet > Item flyouts, beside the arrows switch. The alternative is to leave
  it on General > Behavior and add a location tail to each tooltip naming the other row.
- **D2. Behavior's tab name once it holds Tooltips.** **Recommended:** keep *Behavior*. The
  alternative is *Behavior and tooltips*, which also changes the smoke row S2 wording and the
  General Defaults tooltip.
- **D3. Worn outfit highlight.** **Recommended:** move it to Icons under a *Size and highlight*
  heading. The alternative is to leave it on Display and just rename Icons > *Size* to *Icon size*,
  which still leaves a one-row subsection that options-ui-§7 asks to merge.

Everything else above is Claude's call and is not open: Tooltips first inside Behavior, the
subsection names on Character sheet, the Defaults tooltip text, and keeping the Reset position twin.
