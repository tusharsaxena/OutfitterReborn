# 04 Execution plan

Each step: test first, then code, then luacheck 0/0, `lua tests/run.lua` and
`KA0S_KIT_CLIENT=forever lua tests/run.lua` green and `python3 -m pytest -q tools/seeds`, then its
own commit.

1. **ORB-3, the perf ceilings.** Files: `tests/perf.lua`, `docs/performance.md`. Proof: `lua
   tests/perf.lua` on kit 72 (equipPlan 132279.9, triggerFanout 61715.2; every other scenario within
   a byte or two of bundle `20261106-010454`), ceilings about 2% over. Commit f8a17d8.
2. **ORB-17, `fileidonly`.** Files: `modules/IconBrowserSetup.lua`, `locales/enUS.lua`,
   `tests/test_window_settings.lua`, `docs/smoke-tests.md` (SM-IC-OR-4), `docs/settings-panel.md`.
   Test first: *the default opener asks for a FileDataID-only browser, with no Glyphs tab*, seen red
   (`State().fileIdOnly` false) before the opener set it. The assertion that proves it: no `glyphs`
   or `markers` tab for the opener's request, a glyph refused with `"notFileId"`, and the outfit
   menu's next request with every tab back. Gate: `IB.MODULES.IconBrowser >= 4`. Commit cc6cd01.
3. **`skinnoticearm`.** Files: `core/SkinSetup.lua`, `tests/test_skinsetup.lua`,
   `tests/test_disabled.lua`. Characterization first: *a notice deferred by combat arms one retry,
   which asks again once combat ends*, green on the host block before the swap and on the library's
   after. Disabled 4's two red-unders re-pointed (drop `NOTICE_OPTS.schedule`; drop the stood-down
   `notice.Cancel()`) and both seen red by mutation. Commit b6dae2c.
4. **Bundle decisions.** This file, 02, 03 and 05; the DECLINES rows (outside the repo, never
   committed here).
