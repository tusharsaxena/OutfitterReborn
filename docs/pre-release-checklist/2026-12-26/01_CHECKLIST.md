# OutfitterReborn: pre-release checklist, 2026-12-26

Standard v2.142.0 (sibling checkout ../WowAddonStandards, clean, HEAD 10ff37b = origin master). Run as
`/dev-copilot:bump-version` Step 0b (dev-copilot 2.37.0) with `interface=120107`. HEAD 5560e0d on master; last release
2.1.0-release (2026-12-17), 58 commits since.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current default branch | pass | branch master = default; porcelain empty (record left out); 0 ahead, 0 behind origin/master after `git fetch` |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:49 v1.142.0 = newest remote tag v1.142.0; byte identity proved in B4 |
| releasing-§2.B3 | Standard reference current | pass | three places present; docs/midnight-quirks.md and docs/forever-quirks.md stamps v2.142.0 = current |
| releasing-§2.B4 | Four-suite battery | owed — Step 2 | bump-version's Step 2 battery decides both halves; commit gate not run here |
| releasing-§2.B5 | Interface numbers current | pass | OutfitterReborn.toc `120107, 16001` (Clients Retail · Forever); Retail 120107 confirmed by the owner (`interface=120107`, Ka0sAddonsCommonTasks docs/2026-12-26-RELEASE/00_PLAN.md); Forever 16001 = clients-§1; badges Midnight-12.1.7, Forever-1.60.1 match |
| releasing-§2.B6 | Quirks catalogs current | pass | both expected files present, both stamped v2.142.0 |
| releasing-§2.B7 | Loads clean on each client | pass | docs/smoke-tests.md:1230-1234 REL-LOAD-1 `Result: Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`, both on or after 2026-12-17 |
| releasing-§2.B8 | No smoke debt since last release | pass | 21 checks new since 2.1.0-release, all cleared; `smoke.blocking` empty |
| releasing-§2.B9 | No open critical/high bug | pass | `timeout 30 gh issue list --repo tusharsaxena/OutfitterReborn --state open --label bug --label severity:critical` → none; severity:high → none |
| releasing-§2.B10 | Changed schema has upgrade test | n/a | `schema.changed` false: SCHEMA 3 at tag and HEAD (core/Database.lua:6), no migration file changed |
| releasing-§2.B11 | Changed hot paths have fresh capture | n/a | owner waived for this release (Ka0sAddonsCommonTasks docs/2026-12-26-RELEASE/00_PLAN.md, *B11 waived for this release* names OutfitterReborn); hot paths changed since the tag listed below; newest capture docs/perf-analysis/20261210-121303 predates the tag |
| releasing-§2.B12 | Version named everywhere | owed — Step 4 | TOC 2.1.0 = tag version; bump not run |
| releasing-§2.B13 | No doc drift outside README | pass | report-only sync-docs pass found nothing (below) |
| releasing-§2.B14 | CurseForge page matches repo | owed — after the bump (/dev-copilot:wow-update-curseforge-project apply) | published (OutfitterReborn.toc X-Curse-Project-ID 1698220); docs/curseforge.json present at HEAD |
| releasing-§2.B15 | Test and sim re-look | owed — Step 1b | asked and recorded by bump-version Step 1b |
| releasing-§2.B16 | README passes wow-readme check | pass | no finding; README.md 197 lines; Usage 8 sub-sections, total 1367 (outline below) |
| releasing-§2.W1 | Older smoke debt | warn | 39 older checks not cleared (list below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | pass | bugs medium 0, low 0; enhancements 0 (no open issues) |
| releasing-§2.W3 | Screenshots older than the look | warn | newest media/screenshots commit 2026-12-12; visual commits since the tag below |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` false |

No id in the fetched releasing-§2 is missing from or new to the command's list; no description in the
command is stale against v2.142.0.

## B11: hot-path files and handlers (base 2.1.0-release), waived

- modules/Optimize_Genetic.lua: `step`/`resume`, the optimizer's per-frame resume (4 ms a resume, up to 12 ms a
  frame at high speed), driven every frame while a stat build runs.
- modules/Broker.lua: the Outfits broker's hover menu reads the cached list order and statuses (menu fill).
- Judged not hot or debug-only: libs/LibKa0s/DebugLogTiming.lua long-frame watch (gated on logging);
  Window/Window_ListModel/Inventory_Lists (window rows on open and scroll); PlayerState title cache;
  EquipmentManager sync after combat.
- The owner waived the capture for this release, so the row reads n/a with the ruling cited.

## B13: report-only pass

- Documentation map both ways, docs/ slash verbs against `NS.COMMANDS` (docs/slash-dispatch.md covers all), count
  claims against docs/test-cases.md (Total 1875; README badge 1875/1875), comment citations (unresolved ones are
  cross-repo or historical: DpsRace, the original Outfitter.lua, Blizzard XML).
- Commits since the morning run (c792d29, f9b94db, 48877ac, 785f79d) read: README config line, quirks restamp,
  TS3-1 suite and docs/testing.md, smoke rulings.

## B16: README check (documentation-§1, v2.142.0)

| Rule | Result |
|---|---|
| Section order, no logo | pass |
| H1 (item 1) | pass, README.md:1 `# Outfitter Reborn (Retail and Forever)` |
| Badge row and keep-in-sync (item 2, #59) | pass, Midnight-12.1.7 / Forever-1.60.1 = TOC; Tests 1875/1875 = test-cases.md Total |
| Description and clients sentence (item 3) | pass |
| Screenshots (item 4) | pass |
| Usage (item 5, #148) | pass |
| How it works (item 6) | pass, `## How outfit changes work` |
| FAQ, Troubleshooting (items 7, 8) | pass |
| Reporting a bug (item 9) | pass |
| Issues (item 10) | pass |
| Version History (item 11) | pass, top row 2.1.0 = TOC |
| Credits (item 12, #58) | pass |
| No numbered lists, no placeholders | pass |
| README-side slash parity | pass, README.md:93 names `/or config` |
| Links resolve | pass |
| de-AI (check mode) | pass |

Usage outline: (lead) 0; Getting started 238; The outfit window 193; The outfit menu 156; Triggers 78; The
outfit bar 136; Minimap button, broker and keys 191; Test mode and skins 112; WoW Forever 237; (configuration
line, README.md:93) 26; total 1367.

## W1: older smoke debt (39, every one blank: no Result cell)

- ForeverDB and item sources: ISF-OR-1..4.
- Glyphs, flyout taint: GLYPH-1, FLY-TAINT-1, TAINT-1.
- Ammo (Forever): AMMO-1..6.
- Triggers and rounds: T-2a..c, T-3a..c, T-4, R-1..9.
- Re-vendor and icon checks: SM-RV124A-OR-1..3, SM-IC-OR-1..6.
- Perf: PF-S-OR1.

## W3: visual commits since the tag

0cf4897b Forever side tab's outfit icon drawn whole; 75dc2542 icon art cropped 0.08 through the library;
the LibKa0s re-vendors v1.137.0 to v1.142.0 (skinned window titles, settings widgets). Fix:
`/dev-copilot:wow-screenshot-showcase`.

## Smoke checks new since 2.1.0-release

21 checks, every one cleared; see facts.json `smoke.since_tag`.

