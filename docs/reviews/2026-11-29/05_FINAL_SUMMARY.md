# Final summary: review 2026-11-29

*This summary is written on the assumption that `02_PROPOSED_CHANGES.md` has been carried out as
planned in `04_EXECUTION_PLAN.md`, and that every check in `03_SMOKE_TESTS.md` passed. Until the
sign-off table there is filled in, read it as a plan, not as a record of what shipped.*

## Headline

The equipment flyout can no longer be tainted by Outfitter Reborn. Clicking an empty character-sheet
slot used to open Blizzard's flyout from addon code. That left Blizzard's own flyout state marked as
written by this addon, so a weapon swap from the flyout in combat could be blocked
(`ADDON_ACTION_BLOCKED` on `PickupInventoryItem`). The flyout now opens only from the slot's own
arrow, which the outward drawer shows on every slot.

Two disabled-state gaps are also closed:
- Turning the addon off in combat now puts the drawer back once combat ends, and the WoW Forever ammo
  arrow refuses while the addon is off.
- The broker's secure click no longer keeps a combat registration while the addon is off.

Three small cleanups: the equipment update waits for the combat-end edge instead of polling, a dead
migration call is gone, and `/or missing` no longer routes on translated text.

## Counts

Critical fixed: 1, High fixed: 0, Medium fixed: 2, Low fixed: 3. Nothing deferred, provided the
owner's M0 ruling took the recommended option (if it did not, F-001 is deferred to a deviation row).

## Changes by theme

### A: no Blizzard flyout function is called from addon code

- **What changed:** the slot PostClick hook no longer opens or closes Blizzard's flyout. When the
  drawer stands down, a locked flyout is left for Blizzard to close, and its arrow hides when it does.
- **Why it mattered:** Blizzard's flyout re-reads its lock every frame. Once this addon's call had
  written that lock, every later flyout built from that slot carried the taint into combat.
- **Findings:** F-001. **Changes:** C-1.
- **Files:** `modules/QuickSlots.lua`, `tests/test_quickslots.lua`, `tests/test_drawer.lua`,
  `docs/taint.md`, `docs/ARCHITECTURE.md`, `docs/test-cases.md`, `README.md`.

### B: a stand-down in combat finishes when combat ends

- **What changed:**
  - The drawer's put-back goes through the secure queue that survives the stand-down.
  - The ammo arrow and the ammo picker refuse while stood down.
  - The broker overlay registers its combat event through the addon's seam and drops it on stand-down.
- **Why it mattered:** "disabled means not running" (`slash-commands-§7`). A stand-down taken in
  lockdown left the drawer out and the ammo picker able to register events, and the broker kept
  receiving combat starts.
- **Findings:** F-002, F-003. **Changes:** C-2, C-3.
- **Files:** `modules/QuickSlots.lua`, `modules/QuickSlots_Ammo.lua`, `modules/Broker.lua`,
  `tests/test_disabled.lua`, `docs/taint.md`, `docs/test-cases.md`, `README.md`.

### C: small correctness and clarity fixes

- **What changed:**
  - The combat gate no longer re-arms every 1.5 s when the combat flag guarantees a regen edge.
  - The reset-profile migration call that could never run a step is gone.
  - `/or missing` routes on a returned flag.
- **Findings:** F-004, F-005, F-006. **Changes:** C-4, C-5, C-6.
- **Files:** `modules/Equip.lua`, `tests/test_equip_bracket.lua`, `core/Database.lua`,
  `modules/Bank.lua`, `modules/Commands.lua`.

## API / behavior changes

- **Removed:** clicking an empty sheet slot, or a slot with an item on the cursor, no longer opens
  the equipment flyout. Use the slot's arrow. Clicking the slot a flyout is open on no longer closes
  it; use the arrow, or click elsewhere.
- **Forever:** the ammo arrow does nothing while the addon is disabled.
- No slash verb, setting key, default, SavedVariables path, binding or public API member changed.
  `OutfitterReborn.API.v1` is untouched.

## Saved-variable / migration notes

None. `NS.SCHEMA_VERSION` stays 2. No step was added or removed: C-5 removes a call, not a step.

## Deprecated-API migrations

None.

## Performance impact

No perf-tagged change has a measured before/after. F-004 / C-4 was not measured: no offline
scenario covers a pending update in combat. This section deliberately carries no estimate.

## Test and complexity movement

| | Before (measured 2026-11-29 at `f36e745`) | After |
|---|---|---|
| `--list` Total | 1684 (+1 skipped) | 1684 − 4 (C-1's removed cases) + at least 2 (C-1) + 1 (C-2) + 1 (C-4) = **at least 1684**. Use the regenerated number |
| README badge | `Tests-1684/1684` | moved in the same commits as the inventory |
| Retail run | 1635 passed, 50 skipped | from the post-change run |
| Forever run | 1631 passed, 54 skipped | from the post-change run |

Complexity: the watch list should not move (max CCN 15 today, 0 warnings). `postClick` and
`waitOutCombat` get simpler. The next release regeneration should confirm this.

## Known follow-ups

- `docs/automated-tests/RESULTS.md` is 115 commits behind HEAD. It is regenerated at the next release
  (`/dev-copilot:bump-version`), not here.
- The roster is mid re-vendor (LibKa0s v1.113.0 to v1.120.0 across 19 addons). This addon is on
  v1.114.0, behind v1.118.0 and later. That is a `/dev-copilot:wow-revendor-libka0s` decision, not
  a finding.
- If the owner keeps click-to-open (M0), F-001 needs a deviation row and stays open as an accepted
  risk.

## Verification evidence

- `03_SMOKE_TESTS.md`, with its sign-off table filled in.
- The commit range on the fix branch (`04_EXECUTION_PLAN.md` → Commits).

## Suggested PR description

```
Review 2026-11-29 fixes: the flyout taint path, the combat stand-down, three cleanups

- F-001 (Critical, taint): the slot PostClick no longer calls EquipmentFlyoutPopoutButton_OnClick /
  EquipmentFlyout_Hide. Those writes (flyoutLocked, flyout.button, button.location) ran under this
  addon's taint and reopened FLY-TAINT-01's ADDON_ACTION_BLOCKED on PickupInventoryItem. The flyout
  now opens from the slot's own arrow only (owner ruling <date>).
- F-002: a stand-down taken in lockdown queues the drawer's put-back through NS.SecureQueue; the
  Forever ammo arrow and picker refuse while stood down.
- F-003: the broker's secure click registers PLAYER_REGEN_DISABLED through NS.SafeRegisterEvent and
  drops it at stand-down.
- F-004/F-005/F-006: the combat gate waits on the regen edge; a dead reset migration call removed;
  /or missing routes on a flag.

Tests: inventory and README badge regenerated in the same commits (1684 -> N).
Gate: both kit profiles green, luacheck 0/0, seed cases green. Smoke: 03_SMOKE_TESTS.md signed off.
```
