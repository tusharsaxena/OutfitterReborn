# Execution plan

One commit: both payloads whole, the provenance line, the prunes by the tag's `tools/prune-icons.lua`, the two items the
release says a consumer owes, the gate and this bundle.

1. Test first, in `tests/test_database.lua`: a profile switch, copy and reset each call `DropSaveDrafts` once, with no rows.
   After the copy and before the host change, the suite failed on this case and on the Options stub's parity case, and on
   nothing else (1803 passed, 2 failed, 83 skipped).
2. `core/Database.lua`: `NS.OnProfileChanged` calls it before anything else changes.
3. `settings/OptionsSetup.lua`: the stub's three new members do nothing.
4. `docs/profiles.md` and `docs/data-flow.md` name the step; `docs/test-cases.md` and the README's test badge are at 1887.
