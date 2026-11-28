# Audit + review remediation (2026-11-29): plan

**Design:** `docs/superpowers/specs/2026-11-29-audit-review-design.md` (items A1 to A7, decisions D1 to D6).
**Branch:** `fix/2026-11-29-audit-review` (from `master` at `f36e745`).

## Resuming

Git is the state. A step is done when the branch has a commit whose subject starts `AR-n: `. Run
`git log --oneline master..HEAD | grep -E '^[0-9a-f]+ AR-'`, take the first missing id, and check
`git status` for uncommitted work for it before starting it fresh. The ledger below is updated in the
step's own commit.

## Green gate (every commit)

`lua tests/run.lua`, `KA0S_KIT_CLIENT=forever lua tests/run.lua`,
`~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` (0/0), `python3 -m pytest -q tools/seeds`.
Any step that changes the test count regenerates `docs/test-cases.md` (`lua tests/run.lua --list`)
and the README badge in the same commit.

## Steps

| Id | Item | Files | Done when | Status |
|----|------|-------|-----------|--------|
| AR-0 | bundles, design, plan | docs/audits/2026-11-29, docs/reviews/2026-11-29, docs/superpowers/ | committed | done |
| AR-1 | A1 (F-001 kept, #4) | modules/QuickSlots.lua (comments only), docs/taint.md, docs/ARCHITECTURE.md (deviation row), docs/known-limitations.md | the false claims are gone; the row cites #4 | done |
| AR-2 | A2 (OR-10/a/b/c, F-003) | modules/Broker.lua, tests/test_disabled.lua | the overlay is in `R_on` and gone after disable; red-under proven | done |
| AR-3 | A3 (F-002) | modules/QuickSlots.lua, modules/QuickSlots_Ammo.lua, tests/test_disabled.lua, docs/taint.md | lockdown stand-down puts the drawer back at regen; the ammo arrow refuses while down | done |
| AR-4 | A4 (OR-13) | core/SkinSetup.lua, tests/test_skinsetup.lua | the picker enters and restores test mode on every close route | done |
| AR-5 | A5 (F-004, F-005, F-006) | modules/Equip.lua, tests/test_equip_bracket.lua, core/Database.lua, modules/Bank.lua, modules/Commands.lua | C-4, C-5, C-6 in place | done |
| AR-6 | A6 (OR-08, OR-11, OR-12, OR-14) | .pkgmeta, tests/test_packaging.lua, docs/ARCHITECTURE.md, docs/data-flow.md, docs/window-chrome.md, docs/forever-quirks.md | hub ≤ ~400 lines; doc map reconciles | done |
| AR-7 | A7 (docs sync, inventory, smoke) | docs/*, README.md | docs match code; one consolidated smoke section | todo |
| AR-8 | final verification | — | independent re-review of the branch diff clean; gate green; pushed | todo |

Milestone pushes: after AR-3 (code fixes for the review), after AR-6, after AR-8.

## After the owner's smoke run and merge go-ahead

Merge to `master` (`--no-ff`), push, then delete the branch (local and origin) and any worktrees
or stashes this run created.
</content>
</invoke>
<invoke name="Bash">
<parameter name="command">cd /mnt/d/Profile/Users/Tushar/Documents/GIT/OutfitterReborn; git add docs/audits/2026-11-29 docs/reviews/2026-11-29 docs/superpowers/specs/2026-11-29-audit-review-design.md docs/superpowers/plans/2026-11-29-audit-review.md && git commit -q -m "AR-0: the 2026-11-29 audit and review bundles, the remediation design and plan

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01JV4dmM9SNyhxRYCPvN2iNh" && git log --oneline -1