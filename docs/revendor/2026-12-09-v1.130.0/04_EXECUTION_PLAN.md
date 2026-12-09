# 04 Execution plan

One commit per candidate, in this order, each gated by luacheck 0/0, `lua tests/run.lua` under both
kit profiles, `pytest tools/seeds`, the 1500-line cap and the eol check. A count move regenerates
`docs/test-cases.md` and the README badge in the same commit. Commit subjects start `LG: `.

1. **`placement`.** Test first: `tests/test_bar.lua`, *out of combat test mode shows the bar whatever
   the visibility rule; in combat the rule governs*, for *Never* and *In combat*: `Bar.ShouldShow()`
   true and the frame shown out of combat, the stored rule unchanged, in combat the stored rule's
   answer, and hidden again once test mode ends. Red under the shipped order (visibility first).
   Then `Bar.ShouldShow` skips the visibility rule while test mode is on out of combat, and the
   header comment says so. Docs: `docs/settings-panel.md` (the General visibility row),
   `docs/smoke-tests.md` (a new section 33 row).
2. **`refuse-in-combat`.** Test first: `tests/test_reset.lua`, Reset all and Delete all opened from
   the settings page and accepted in combat write nothing, print the library's gray notice once and
   no sentence of the addon's; the slash routes keep their own rules (Reset all runs, Delete all
   refuses in its own words). Then the popups carry their origin in `data`, both `OnAccept`s ask
   `O.RefuseInCombat` on the settings route, and the two settings entry points pass `"settings"`.
   The press is the library's button, already refused through the same function (`OptionsWidgets.lua`
   `refused("button", ...)`, an alias target of `O.RefuseInCombat`). Smoke row in section 33.
3. **`reset-test-default`.** Test first: `tests/test_settings.lua` pins the composed Test mode row
   (`default == false`, `sessionOnly`) as the composer emits it, before the host's loop; then the
   stamp narrows to the debug console. `tests/test_reset.lua`'s Reset all case already proves the
   end-to-end reset (Stop once, test mode off); its comment names the composer.
4. **`act-comment`.** Comment only in `settings/General.lua`: Delete all outfits… is the Behavior
   tab's whole-subject act, drawn after every subsection through `afterGroup` (options-ui-§7).
5. **`doc-map-stores`.** `docs/ARCHITECTURE.md` names `docs/settings-rework/` with `docs/test-sim/`
   in the Documentation map's frozen-stores sentence.
6. **`kit-expose`.** `tests/run.lua` drops `secret`, `isSecret`, `reveal` and `installSecretValue`
   from its `Kit.expose{}` call. Proof: every suite that reads `T.secret` stays green, and a case in
   `tests/test_secrets.lua` asserts the four members on the exposed table.
7. **`needs-labels`.** Test first: every row the Labels `FontGroup` emits, and its two `extra`
   rows, ends with `Needs Show category labels.`. Then `needs = L["Show category labels"]` on the
   composer and the tail on the two hand-written tooltips (`locales/enUS.lua`).
