# OutfitterReborn: owed before the next release, 2027-01-01

Nothing is owed in game. B7 and B8 passed on the owner's word of 2027-01-01, and the owner waived B11 that day.

## The owner, a decision

- The version: 2.3.0 is proposed, with five drafted release notes (03_VERSION.md).
- The Retail Interface number 120107 was worked out by the chain; confirm it if you can. It does not block.
- Warnings to read: W1 (39 older smoke rows by the helper's count, not marked by the 2027-01-01 pass, and more it cannot read), W3 (screenshots), W6 (OR-21, already ruled `leave`), W7 (two small gaps and the
  library's timer). See 01_CHECKLIST.md.

No question in the attempt file is open.

## A command

- B4, the one row that blocks: run the commit gate of CLAUDE.md at HEAD (`lua tests/run.lua` under both clients, the same two
  with `--jobs auto`, `ka0s-bounded luacheck .`, `python3 -m pytest -q tools/seeds`), then
  `/dev-copilot:wow-release-checklist commit`. The battery still holds and needs no new run.
- `/dev-copilot:wow-screenshot-showcase` refreshes the screenshots (W3). It is not needed for the release.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, once the record reads ready. `/dev-copilot:wow-release` runs it.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply` (releasing-§4 step 6), then
  `/dev-copilot:wow-release-checklist after-bump commit`.
