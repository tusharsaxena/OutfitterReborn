# CLAUDE.md — Ka0s Outfitter Reborn

**Ka0s WoW addon.** Adheres to the **Ka0s WoW Addon Standard** —
https://github.com/tusharsaxena/WowAddonStandards

## Standards compliance (read first)

This repo is built to the **Ka0s WoW Addon Standard** (URL above). All development here — features,
refactors, doc changes — MUST conform to it. The standard is the source of truth for layout, TOC
shape, the Ace substrate, schema-driven settings, slash/prefix conventions, locales, Compat,
tests/lint, and doc structure.

**If a change would deviate from the standard, STOP and flag the deviation explicitly.** Do not
silently deviate and do not silently "fix" to match. Surface it and let the user decide which of
two things it is:

1. **An accepted deviation** — this addon intentionally differs; record it as a row in
   `docs/ARCHITECTURE.md` -> `## Documented deviations`, shaped
   `| Rule | What differs | Why | Decided | Re-check trigger |`, where Rule is the `filename-§N`
   reference. That register is the single home: the reasoning may live in the issue-audit GitHub
   issue or an audit bundle and the row cites it, but a deviation not in the register is not ratified.
2. **A change to the standard itself** — the standard's definition should evolve; the update
   belongs upstream in the WowAddonStandards repo, after which this addon conforms to the new rule.

When in doubt, treat standard conformance as a hard requirement and ask.

Start here, then read the docs:

- **`docs/ARCHITECTURE.md`** — module map, settings schema, message bus, slash surface, event
  wiring, taint notes, known limitations, documented deviations. What this addon actually is.
  Read its Overview and `docs/data-flow.md` before touching the equip or trigger path.
- **`docs/testing.md`** — how to verify: the headless harness, lint, and the green commit gate.
- Topic detail in `docs/` as needed (`scope.md`, `module-map.md`, `schema.md`, `settings-panel.md`,
  `data-flow.md`, `common-tasks.md`, `message-bus.md`, `slash-dispatch.md`, `profiles.md`,
  `debug.md`, `performance.md`, `smoke-tests.md`, `compat-layer.md`, `midnight-quirks.md`,
  `forever-quirks.md`, `forever-probes.md`, `known-limitations.md`, `taint.md`, `validate-seeds.md`,
  `window-chrome.md`).

Green gate before every commit: `lua tests/run.lua`, `KA0S_KIT_CLIENT=forever lua tests/run.lua` (the
addon serves Retail and WoW Forever, so the suite runs under both kit profiles, clients-§6), the same
two with `--jobs auto` (every suite stands on its own, `docs/testing.md` -> Suite order and `--jobs`) and
`~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` (0/0; the kit bounds the suite on load, and
`luacheck` loads no kit, so it runs through the bounded runner, testing-§15), plus
`python3 -m pytest -q tools/seeds` (the seed tool's own cases, the `## Gate` of
`docs/validate-seeds.md`; without pytest, `python3 -m unittest discover -s tools/seeds -p 'test_*.py'`).
Never
auto-stage/commit/push and never bump the version without an explicit instruction.

Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.142.0 (MIT).
LibKa0s icons: all (icon browser).
LibKa0s forever: no.
