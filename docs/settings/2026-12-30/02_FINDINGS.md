# 02 - Findings (2026-12-30)

The panel is in good shape: every feature has its row, nothing is over the density ceilings, and no row sits in the wrong
place. What is missing is a size and opacity for the outfit window, a list of what stays fixed, and a default in each of
this addon's own tooltips.

## Coverage now

| | Count |
|---|---|
| Elements and knobs in `01_INVENTORY.md` | 64 |
| Reached by a row, a token, a recorded deviation or the client | 25 |
| Drafted as fixed by the audit (OR-23) and waiting there | 4 |
| Not covered and not registered | 35 |
| of those, worth a setting | 2 (SC-1) |
| of those, better fixed with a reason | 33 (SC-2) |

One gap is on WoW Forever only (the *Spirit Regeneration* wait), and one more is the size of the ammo picker, also Forever
only. The rest are the same on both clients.

## Missing (SC)

| Id | Priority | Element | Evidence | Rule | Decision |
|---|---|---|---|---|---|
| SC-1 | P2 | The outfit window always draws at 1.25 scale and full opacity. *Master scale* and *Master opacity* reach the bar only | `modules/Window.lua:361`, `modules/Dock.lua:567` | options-ui-§25 | D-1 |
| SC-2 | P3 | 33 fixed sizes, limits, timings and behaviors with no reason on record | the `SC-2` marks in `01_INVENTORY.md` | options-ui-§25, §27 | D-2 |

The audit's OR-23 already asks for the *Fixed by design* section and four rows (list rows, the bar's own scale, the mount
check, the login wait). SC-2 does not repeat them.

## Misplaced (SL)

None. The layout is the one the owner approved on 2026-12-09, plus the library's *Window* tab and the default outfit icon.

## Badly worded (SR)

### General > Behavior

| Id | Row | What is wrong | Rule | Decision |
|---|---|---|---|---|
| SR-1 | *Mute sound effects while changing outfits* (`equip.muteSounds`) | 41 characters, over the budget of 40. The tooltip says it silences the equip sounds; it turns off all of the game's sound effects until the change is done | options-ui-§35, §32 | D-3 |
| SR-2 | *Announce outfit changes from key bindings* (`equip.announceKeys`) | 41 characters | options-ui-§35 | D-3 |
| SR-3 | *Compare items with your outfits* (`tooltip.compare`) | the tooltip leaves out that the comparison key must be held, and that at most five items of uncommon quality or better are shown (`modules/Tooltips_Compare.lua:46`, `:251`) | options-ui-§32 | D-3 |

### Outfit Bar > Display

| Id | Row | What is wrong | Rule | Decision |
|---|---|---|---|---|
| SR-4 | the tab's name | the page's first tab holds the bar's on/off switch and its reset, and such a tab is named *General* | options-ui-§13 | D-4 |
| SR-5 | *Opacity in combat (%)* (`bar.combatAlpha`) | the tooltip never says what the slider does; it opens with how to hide the bar | options-ui-§32, §33 | D-4 |

### Outfit Bar > Layout

| Id | Row | What is wrong | Rule | Decision |
|---|---|---|---|---|
| SR-6 | *Grow horizontally*, *Grow vertically* (`bar.layout.growH`, `growV`) | the shared name is *Growth direction* | options-ui-§33 | D-5 |
| SR-7 | *Per row or column (0 = one line)* (`bar.layout.perLine`) | a limit is named *Maximum ...* | options-ui-§33, §21 | D-5 |
| SR-8 | *Vertical layout* (`bar.vertical`) | "One column per category" is wrong while *Grouping* is Collapsed, which draws one group | options-ui-§32 | D-5 |

### Outfit Window > Character sheet

| Id | Row | What is wrong | Rule | Decision |
|---|---|---|---|---|
| SR-9 | *Sort the item flyout and leave out what you're wearing* (`quickSlots.enabled`) | 54 characters | options-ui-§35 | D-6 |
| SR-10 | *Show the flyout arrows and open flyouts outward* (`window.drawer`) | 47 characters | options-ui-§35 | D-6 |
| SR-11 | *Gap from the character sheet (px)* (`window.dockGap`) | *Gap* is a listed variant of *Spacing* | options-ui-§33 | D-6 |

### Every page

| Id | Row | What is wrong | Rule | Decision |
|---|---|---|---|---|
| SR-12 | the 35 rows whose tooltip is this addon's own | none says its default. The library adds the sentence to its own rows only | options-ui-§32 | D-7 |
| SR-13 | the **Defaults** buttons of Outfit Bar and Outfit Window | they do not follow the shared sentence, do not say *on this profile*, and do not list what they cover. General's says *addon default* | options-ui-§33, §12 | D-7 |

The 35 rows of SR-12: six on Behavior; two on Display; seven on Layout; three on Icons (*Icon size (px)*, *Worn outfit
highlight*, *Use the skin's color*); three on Labels (*Show category labels*, *Use the skin's color*, *Use the skin's
shadow*); three on Frame (*Use the skin's background*, *Show border*, *Use the skin's color*); five on Character sheet; six
on List with the icon chooser.

## Checked and clean

Every number has a range, a step and a unit. Schema defaults come from `defaults/Profile.lua` itself, so the two cannot
differ, and every key there is reached by a row or is stored state (dialog places). Labels hidden by *Grouping* have their
note row. Dependent rows gray and say what they need. Tab and section names other than SR-4 are fine. No setting waits for a
reload. No new hot-path read: the item tooltip line is cached per item.

The bar's look rows stay live while *Show outfit bar* is off. That is right: test mode shows the bar with the switch off, so
the rows still do something.

## Upstream items

- The *Window* tab's two duration sliders lack a *Needs Fade windows and displays.* ending
  (`libs/LibKa0s/OptionsWindowTab.lua:192`), and border rows stay live while *Show border* is off. The reviews of Ka0s
  WhatGroup and Ka0s Consumable Master already ask about both in this run, so they are not asked again here.

## Side findings

- `tests/dock_scene.lua:70` replaces the window's scale constant. D-1 has to change that line with it.

## Taste notes

- *Default outfit icon* sits under *Outfit rows* but also changes the bar, the broker display and the sheet button. Its
  tooltip says so, so it stays.
- Outfits on the bar run in the order they were made, while the window lists them by name.

## For another part

All three parts ran.

## Carried forward

- D1 (the flyout sort row on Outfit Window), D2 (the tab name *Behavior*) and D3 (the worn highlight on Icons) of 2026-12-09
  stand. So does the second *Reset position* button on the Outfit Bar page.
