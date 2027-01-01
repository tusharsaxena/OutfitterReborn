Status: closed
Lenses: coverage, layout, words

# 04 - Plan (2026-12-30)

## Rulings

The owner's answers of 2026-12-31, from `docs/pre-release-checklist/attempt.json`. Each is "yes, as recommended", with
nothing left out.

| Decision | Question id | Ruling |
|---|---|---|
| D-1 | `SETTINGS:gap:modules/Window.lua:scale-and-opacity` | build, both settings |
| D-2 | `SETTINGS:gap:docs/settings-panel.md:fixed-by-design` | fixed, all 28 rows |
| D-3 | `SETTINGS:words:General/Behavior` | fix |
| D-4 | `SETTINGS:words:Outfit Bar/Display` | fix |
| D-5 | `SETTINGS:words:Outfit Bar/Layout` | fix |
| D-6 | `SETTINGS:words:Outfit Window/Character sheet` | fix |
| D-7 | `SETTINGS:words:all/defaults` | fix |

## Final layout

Every decision was ruled in as proposed, so the panel is the target panel of `03_PROPOSAL.md`, unchanged. No existing row
moves and no stored path changes. The counts after the change:

| Page > tab | Sections | Rows per section |
|---|---|---|
| General > Master controls | 1 | 8 |
| General > Behavior | 2 | 2, 4 |
| General > Window | 1 | 4 |
| Outfit Bar > General | 1 | 2 |
| Outfit Bar > Layout | 1 | 7 |
| Outfit Bar > Icons | 2 | 2, 7 |
| Outfit Bar > Labels | 2 | 1, 9 |
| Outfit Bar > Frame | 2 | 3, 7 |
| Outfit Window > Character sheet | 2 | 5, 2 |
| Outfit Window > List | 2 | 3, 3 |

## Claude's calls

- The four values the audit drafted as fixed (OR-23) are not asked again. D-2 adds to the same section.
- Scale and opacity are one question, because they sit side by side and touch the same code.
- The new scale starts at 1.25, the number in the code, rather than at 1 over a hidden base.
- The default sentence is one question for the whole panel, since the answer cannot sensibly differ by tab.
- Two library gaps are left to the reviews that already ask about them in this run.
- A profile that holds no usable scale or opacity draws the default, as the other number rows do.
- The default sentences are typed, as the ruling words them, and a test holds each one to the row's real default.

## Ledger

| Decision | Findings | Ruling | Files | Test | Smoke row | Status | Commit |
|---|---|---|---|---|---|---|---|
| D-1 | SC-1 | build | `modules/Window.lua`, `modules/Dock.lua`, `settings/OutfitWindow.lua`, `defaults/Profile.lua` | `test_window_settings`, four cases | SET-OR-1, SET-OR-2 | done | 7968bb9 |
| D-2 | SC-2 | fixed | `docs/settings-panel.md` | none, a document | none | done | 4477771 |
| D-3 | SR-1 to SR-3 | fix | `settings/General.lua`, `README.md` | `test_settings`, the Behavior case | SET-OR-3 | done | ef6901d |
| D-4 | SR-4, SR-5 | fix | `settings/OutfitBar.lua`, `modules/Bar_Chrome.lua` | `test_settings`, `test_titlebar` | SET-OR-4 | done | 564acfe |
| D-5 | SR-6 to SR-8 | fix | `settings/OutfitBar.lua` | `test_settings`, the Outfit Bar case | SET-OR-5 | done | 8b135c8 |
| D-6 | SR-9 to SR-11 | fix | `settings/OutfitWindow.lua`, `docs/known-limitations.md` | `test_window_settings`, the Character sheet case | SET-OR-6 | done | 58e170d |
| D-7 | SR-12, SR-13 | fix | `settings/*.lua`, `locales/enUS.lua` | `test_settings`, the default sentence case | SET-OR-7 | done | a4bb4fd |
