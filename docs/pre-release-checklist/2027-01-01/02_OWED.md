# OutfitterReborn: owed before the next release, 2027-01-01

## The owner, in game

- **REL-LOAD-1** (docs/smoke-tests.md:1304, B7): log in and `/reload` on Retail and on WoW Forever with Lua errors on. Its
  passes are from 2026-12-25, one day before the last release, so each client needs a new date.
- **A capture** (B11): `/or perf`, by the protocol of performance-§7, with an aura trigger set up, so that `auraScan` and
  `triggerDispatch` fire. The last capture had one aura scan and no trigger. Record it with `/dev-copilot:wow-perf-analysis`. The code it is for:
  modules/States.lua:147, :240; modules/Triggers_Binder.lua:167; modules/Triggers_CondGeneral.lua:109;
  modules/PlayerState.lua:48. Or waive B11, with a reason; the changes are small.

### Smoke rows that block (B8, 25)

Each is run in game or ruled by the owner. SEED-OR-1 needs Hyjal Summit open to a character. The tables of D2, RB4 and
FS1-9 have no Result column, so write `Result: ...` in the first cell, as S2 does.

| Check | Where | State | Why it counts | What it checks |
|---|---|---|---|---|
| FF-OR-15 | docs/smoke-tests.md:1134 | blank | new id | the Tool window scale tooltip and the five windows it names |
| TSM-OR-14 | docs/smoke-tests.md:1246 | blank | new id | `/or test full`: the window scrolls to Test Outfit 18, the bar holds eighteen, a long name stays on one line |
| TSM-OR-15 | docs/smoke-tests.md:1247 | blank | new id | `/or test empty`, a swap to full, then `/or test` |
| FX-OR-1 | docs/smoke-tests.md:1256 | blank | new id | `/or diagnostics` with Copy at once, and a disable while it writes |
| FX-OR-2 | docs/smoke-tests.md:1257 | blank | new id | long outfit and item names end in an ellipsis |
| FX-OR-3 | docs/smoke-tests.md:1258 | blank | new id | the test bar stays beside a rescaled window |
| SET-OR-1 | docs/smoke-tests.md:1267 | blank | new id | Outfit window scale, in and out of a fight |
| SET-OR-2 | docs/smoke-tests.md:1268 | blank | new id | Outfit window opacity |
| SET-OR-3 | docs/smoke-tests.md:1269 | blank | new id | the reworded General > Behavior rows |
| SET-OR-4 | docs/smoke-tests.md:1270 | blank | new id | the Outfit Bar page's General tab |
| SET-OR-5 | docs/smoke-tests.md:1271 | blank | new id | the reworded Layout tab |
| SET-OR-6 | docs/smoke-tests.md:1272 | blank | new id | the Outfit Window page's layout |
| SET-OR-7 | docs/smoke-tests.md:1273 | blank | new id | defaults in the tooltips |
| SEED-OR-1 | docs/smoke-tests.md:1283 | blank | new id | Hyjal Summit puts the 20 player raid outfit on (WoW Forever only, once the raid is open to you) |
| DBG-OR-1 | docs/smoke-tests.md:1293 | blank | new id | log lines for wearing an outfit |
| DBG-OR-2 | docs/smoke-tests.md:1294 | blank | new id | log lines for a trigger |
| DBG-OR-3 | docs/smoke-tests.md:1295 | blank | new id | log lines for edits, swaps by hand and equipment sets |
| DBG-OR-4 | docs/smoke-tests.md:1296 | blank | new id | log lines for the window, the bar, the bank and a search |
| DBG-OR-5 | docs/smoke-tests.md:1297 | blank | new id | log lines for login and profiles |
| DBG-OR-6 | docs/smoke-tests.md:1298 | blank | new id | the settings and worn outfits in `/or diagnostics` |
| DBG-OR-7 | docs/smoke-tests.md:1299 | blank | new id | a quiet log while nothing changes |
| DBG-OR-8 | docs/smoke-tests.md:1300 | blank | new id | log lines for refusals |
| D2 | docs/smoke-tests.md:92 | no Result line | its line was reworded since the tag | `/or diagnostics` shows ten sections and no error |
| RB4 | docs/smoke-tests.md:356 | no Result line | its line was reworded since the tag | the Layout tab: vertical, icons per line, padding, spacing, growth |
| FS1-9 | docs/smoke-tests.md:543 | no Result line | its line was reworded since the tag | turning off the outward flyouts gives Blizzard's own back |

## The owner, a decision

- The version: 2.3.0 is proposed, with five drafted release notes (03_VERSION.md).
- The Retail Interface number 120107 was worked out by the chain; confirm it if you can. It does not block.
- Warnings to read: W1 (older smoke rows), W3 (screenshots), W6 (OR-21, already ruled `leave`), W7 (two small gaps and the
  library's timer). See 01_CHECKLIST.md.

No question in the attempt file is open.

## A command

- `/dev-copilot:wow-screenshot-showcase` refreshes the screenshots (W3). It is not needed for the release.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, once the record reads ready. `/dev-copilot:wow-release` runs it.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply` (releasing-§4 step 6), then
  `/dev-copilot:wow-release-checklist after-bump commit`.
