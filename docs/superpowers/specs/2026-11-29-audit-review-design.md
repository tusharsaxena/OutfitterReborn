# Audit + review remediation (2026-11-29): design

**Inputs:** the standards audit `docs/audits/2026-11-29/` (v2.122.0; 6 roots, OR-08 to OR-14) and the
review `docs/reviews/2026-11-29/` (F-001 to F-006), both measured at `master` `f36e745`.
**Plan:** `docs/superpowers/plans/2026-11-29-audit-review.md`.

## Collated action items

The two passes overlap on one defect: review F-003 is the same defect as audit OR-10 and OR-10a.

| Item | Sources | Severity | What |
|------|---------|----------|------|
| A1 | F-001 | Critical (kept, D1) | Quick-slot click-to-open runs Blizzard's flyout handlers under addon taint. Kept; tracked in #4; deviation row; the false "writes none of it" claims in code comments and `docs/taint.md` corrected |
| A2 | F-003, OR-10, OR-10a, OR-10b, OR-10c | Medium | The broker overlay's raw `PLAYER_REGEN_DISABLED` moves to `NS.SafeRegisterEvent` and is dropped in `Broker.Suspend`; the stand-down also stops the hover watcher and closes the broker's hover menu; `test_disabled` builds the overlay before disabling (review C-3, audit S1.1/S1.2) |
| A3 | F-002 | Medium | A stand-down in lockdown queues the drawer put-back on `NS.SecureQueue`; the Forever ammo arrow and `Ammo.Open` refuse while stood down (review C-2) |
| A4 | OR-13 | Medium | The skin picker takes `spec.preview = { mode = "test", … }` instead of `onPreview` (audit S1.3 to S1.5) |
| A5 | F-004, F-005, F-006 | Low | The combat gate waits on the regen edge instead of re-arming a timer; drop the dead reset `RunMigrations` call; `/or missing` routes on a flag, not a translated sentence (review C-4 to C-6) |
| A6 | OR-08, OR-11, OR-12, OR-14 | Low/Info | `.pkgmeta` hygiene; citations with no line numbers and a pinned Forever citation; the forever-quirks trigger cell; the hub split (D3) |
| A7 | — | — | Docs synced to the code, inventory and badge, one consolidated in-client smoke section (D2) |

## Decisions

- **D1 (owner, 2026-11-29):** F-001 is **kept**: click-to-open stays, and the risk is tracked in
  tusharsaxena/OutfitterReborn#4 (state:triaged, severity:critical). Keeping it differs from the
  standard's taint rules, so under CLAUDE.md it is recorded as an accepted deviation in the register,
  citing #4 and the review. Re-check trigger: smoke T-1 confirms the block in the client, or #4 is
  picked up. The code is unchanged; only the comments and docs that claim no Blizzard state is
  written get corrected.
- **D2 (owner):** in-client smoke tests are batched. Every smoke step from the review (T-1 to T-5,
  regression and taint) and from the audit (the S1.5 skin-picker step) goes into one section of
  `docs/smoke-tests.md`. The owner runs it before giving the merge go-ahead. The builder never
  marks a smoke step passed.
- **D3 (owner):** OR-14 is fixed, not accepted. `## Frame layering` leaves the hub: docked-surface
  layering goes to `docs/data-flow.md`, *Window chrome* to a new Tier 3 `docs/window-chrome.md`, and
  the hub keeps a summary and links.
- **D4:** one branch for the run, with one commit or more per plan step (`AR-n: ` subjects).
  Pushes go to origin at milestones, and nothing merges without the owner.
- **D5:** no upstream issues. Neither pass found an upstream or cross-addon item. The sibling
  `../WowAddonStandards` checkout is at a local v2.122.2 that is not on origin; that is noted for
  the owner and left untouched.
- **D6:** no version bump, and no regeneration of `docs/automated-tests/` (that happens at release).
</content>
</invoke>
<invoke name="Bash">
<parameter name="command">cd /mnt/d/Profile/Users/Tushar/Documents/GIT/OutfitterReborn; sed -i 's/(items A1 to A7, decisions D1 to D6)/(items A1 to A7, decisions D1 to D6)/' docs/superpowers/plans/2026-11-29-audit-review.md; head -3 docs/superpowers/plans/2026-11-29-audit-review.md; git add docs/audits/2026-11-29 docs/reviews/2026-11-29 docs/superpowers/specs/2026-11-29-audit-review-design.md docs/superpowers/plans/2026-11-29-audit-review.md && git commit -q -m "AR-0: the 2026-11-29 audit and review bundles, the remediation design and plan

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01JV4dmM9SNyhxRYCPvN2iNh" && git log --oneline -1 && git push -q -u origin fix/2026-11-29-audit-review 2>&1 | tail -2