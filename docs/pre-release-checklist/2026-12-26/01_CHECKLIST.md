# OutfitterReborn: pre-release checklist, 2026-12-26

Standard v2.142.0 (sibling checkout ../WowAddonStandards, clean, HEAD 10ff37b = `git ls-remote origin master`; the
raw.githubusercontent.com STANDARDS.md fetched today is byte-identical). Run with dev-copilot 2.37.0,
`interface=120107`, `commit`: releasing-§4 step 7, after the 2.2.0 bump, its push and the CurseForge apply. HEAD
f532760 on master; last release 2.1.0-release (2026-12-17), 61 commits since.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current default branch | pass | branch master = default; porcelain empty (record left out); 0 ahead, 0 behind origin/master after `git fetch` |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:49 v1.142.0 = newest remote tag v1.142.0; byte identity proved by the B4 commit gate |
| releasing-§2.B3 | Standard reference current | pass | three places present (TOC X-Standard, README badge, CLAUDE.md); docs/midnight-quirks.md and docs/forever-quirks.md stamps v2.142.0 = current |
| releasing-§2.B4 | Four-suite battery | pass | check: `ka0s-bounded lua tests/run.lua` 1793 passed, 0 failed, 83 skipped (1876); `KA0S_KIT_CLIENT=forever` 1820 passed, 0 failed, 56 skipped (1876); `ka0s-bounded luacheck .` 0 warnings / 0 errors in 217 files. bump: docs/automated-tests/20261226-134104/manifest.json (release 2.2.0, git 6a8c8d7 clean, committed in f532760) verdict green, lint/tests/perf/complexity all `pass`, complexity warnings 0, maxCcn 15, blindFiles 0 |
| releasing-§2.B5 | Interface numbers current | pass | OutfitterReborn.toc `120107, 16001` (Clients Retail · Forever); Retail 120107 confirmed by the owner (`interface=120107`, Ka0sAddonsCommonTasks docs/2026-12-26-RELEASE/00_PLAN.md); Forever 16001 = clients-§1; badges Midnight-12.1.7, Forever-1.60.1 match (`badges_match` true) |
| releasing-§2.B6 | Quirks catalogs current | pass | both expected files present, both stamped v2.142.0 |
| releasing-§2.B7 | Loads clean on each client | pass | docs/smoke-tests.md:1230-1234 REL-LOAD-1 `Result: Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`, both on or after 2026-12-17 |
| releasing-§2.B8 | No smoke debt since last release | pass | 21 checks new since 2.1.0-release, all cleared; `smoke.blocking` empty |
| releasing-§2.B9 | No open critical/high bug | pass | `timeout 30 gh issue list --repo tusharsaxena/OutfitterReborn --state open --label bug --label severity:critical` → none; severity:high → none |
| releasing-§2.B10 | Changed schema has upgrade test | n/a | `schema.changed` false: SCHEMA 3 at tag and HEAD (core/Database.lua:6), no migration file changed |
| releasing-§2.B11 | Changed hot paths have fresh capture | n/a (owner-waived) | owner waived B11 for this release (Ka0sAddonsCommonTasks docs/2026-12-26-RELEASE/00_PLAN.md, *B11 waived for this release* names OutfitterReborn); hot paths changed since the tag listed below; newest capture docs/perf-analysis/20261210-121303 predates the tag |
| releasing-§2.B12 | Version named everywhere | pass | OutfitterReborn.toc:5 `## Version: 2.2.0`; README.md:151 top Version History row `2.2.0 \| 2026-12-26`; core/Namespace.lua `NS.FALLBACK_VERSION = "2.2.0"`; docs/ARCHITECTURE.md, docs/slash-dispatch.md and docs/smoke-tests.md (L3, F6-1) name 2.2.0; no README badge carries the version; `git grep 2.1.1` outside frozen bundles finds nothing |
| releasing-§2.B13 | No doc drift outside README | pass | report-only sync-docs pass found nothing (below) |
| releasing-§2.B14 | CurseForge page matches repo | pass | published (OutfitterReborn.toc X-Curse-Project-ID 1698220); docs/curseforge.json present at HEAD; the lead's apply after the push, Ka0sAddonsCommonTasks docs/2026-12-26-RELEASE/CF_SYNC.md (*Second pass*): save PUT answered 200 with the 2.2.0 row, public page shows 2.2.0 dated 2026-12-26, name/slug/summary equal the repo, no other managed source changed since the 2026-12-24/25 sync (no browser opened by this run) |
| releasing-§2.B15 | Test and sim re-look | pass | docs/automated-tests/20261226-134104/ANALYSIS.md:67-73 `## Preview and simulation data`, Answer: Refreshed (TS3-1, 48877ac), carried from the 2.1.1 run with no reviewed file changed since |
| releasing-§2.B16 | README passes wow-readme check | pass | no finding; README.md 198 lines; Usage 8 sub-sections, total 1367 (outline below) |
| releasing-§2.W1 | Older smoke debt | warn | 39 older checks not cleared (list below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | pass | bugs medium 0, low 0; enhancements 0 (`gh issue list` with each label printed nothing) |
| releasing-§2.W3 | Screenshots older than the look | warn | newest media/screenshots commit 2026-12-12; visual commits since the tag below |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` false (TOC, core/, modules/, libs/ changed) |

No id in the fetched releasing-§2 is missing from or new to the command's list; no description in the
command is stale against v2.142.0.

## B11: hot-path files and handlers (base 2.1.0-release), owner-waived

- modules/Optimize_Genetic.lua: `step`/`resume`, the optimizer's per-frame resume (4 ms a resume, up to 12 ms a
  frame at high speed), driven every frame while a stat build runs.
- modules/Broker.lua: the Outfits broker's hover menu reads the cached list order and statuses (menu fill).
- Judged not hot or debug-only: libs/LibKa0s/DebugLogTiming.lua long-frame watch (gated on logging);
  Window/Window_ListModel/Inventory_Lists (window rows on open and scroll; 8b8c24d's `outfitEntries`/`itemEntries`
  split of `LM.Build` keeps the behavior); PlayerState title cache; EquipmentManager sync after combat.
- f532760 (the 2.2.0 re-version) changes no Lua beyond the `FALLBACK_VERSION` string and the tests' version strings.
- The owner waived the capture for this release, so the row reads n/a with the ruling cited.

## B13: report-only pass

- The morning pass: documentation map both ways, docs/ slash verbs against `NS.COMMANDS` (docs/slash-dispatch.md
  covers all), count claims against docs/test-cases.md (Total 1875, docs/test-cases.md:2264; README badge
  1875/1875), comment citations (unresolved ones are cross-repo or historical: DpsRace, the original Outfitter.lua,
  Blizzard XML).
- Commits since read: 8b8c24d (modules/Window_ListModel.lua, `outfitEntries` and `itemEntries` split out of
  `LM.Build`; no doc names them), 6a8c8d7 (2.1.1 bump) and f532760 (2.2.0: TOC, `NS.FALLBACK_VERSION`, README row
  retitled, docs/ARCHITECTURE.md "What ships in 2.2.0", docs/slash-dispatch.md help header, docs/smoke-tests.md
  L3/F6-1 and the build line, tests' version strings, release bundle and RESULTS.md row). No current doc quotes an
  older version; the counts still agree (1875).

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
| Version History (item 11) | pass, top row 2.2.0 (2026-12-26) = TOC, bulleted highlights |
| Credits (item 12, #58) | pass |
| No numbered lists, no placeholders | pass |
| README-side slash parity | pass, README.md:93 names `/or config` |
| Links resolve | pass |
| de-AI (check mode) | pass |

Usage outline: (lead) 0; Getting started 238; The outfit window 193; The outfit menu 156; Triggers 78; The
outfit bar 136; Minimap button, broker and keys 191; Test mode and skins 112; WoW Forever 237; (configuration
line, README.md:93) 26; total 1367. Since the morning check the README changed only by the new Version History row
(added as 2.1.1, retitled 2.2.0).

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

21 checks, every one cleared: WT-OR-1, PL-OR-1..11, IR-OR-1..7, TSM-OR-13, REL-LOAD-1; see facts.json
`smoke.since_tag`.
