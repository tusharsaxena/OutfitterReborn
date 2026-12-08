# Ka0s Outfitter Reborn — proposed changes (2026-12-08)

**Standard resolved:** v2.127.0, read from the sibling `../WowAddonStandards` checkout at `969d90b`.
The checkout was clean, and its HEAD equals `origin/master` per `git ls-remote`. Every change below
was checked against it.

**What a change here may not do:** none of these changes touches `libs/` or `tests/_kit/`. Upstream
work is its own change-set, below. None changes the pass count unless its entry says so. Where an
entry adds a case, `docs/test-cases.md` and the README `[tests]` badge move in the same commit
(testing-§5).

## HLD

### Theme A: the shared icon browser serves a FileDataID-only opener honestly (F-001, F-003, U-002)

**Rationale.** IC-OR chose one browser for two openers, the outfit menu (glyphs allowed) and the
Default outfit icon chooser (FileDataID only). That was deliberate, and the right call against a
second browser (options-ui; IC-OR's "one browser, never a second"). But the browser's tab set and
its Choose rule are fixed when the browser is built, so the chooser inherits a tab whose every pick
it must refuse.

**The route, in two steps:**

1. **Now, host-side:** when the chooser's write path receives a non-FileDataID, it prints one line
   saying why. The write guard already refuses the glyph. What it lacks is a message.
2. **Upstream:** an additive `req.fileIdOnly` on `Browser:Open` (U-002). For that request it hides
   Markers and Glyphs and makes Choose refuse with `"notFileId"`, exactly as a FileDataID-only
   browser does today. The host's `DefaultOpener` then passes `fileIdOnly = true` in its request,
   and the dead tab disappears.

**Alternatives rejected:**

- **A second browser** (the chooser's own `browserKey` lease). It contradicts the IC-OR ruling, and
  `tests/test_window_settings.lua:468-469` pins that ruling.
- **Hiding Glyphs for the outfit menu too.** It removes a feature the outfit icon model is built on
  (`NS.Glyph`).
- **Patching the vendored `IconBrowser.lua`.** It is forbidden by library-stack-§5 and by
  anti-pattern *forking the library*.

**F-003** belongs to the same theme. The window-hide close should cancel only a browser the outfit
menu opened. The host already tracks `openId` for that opener, so this is host-only.

### Theme B: the sheet button repaints from current state at the stand-up (F-002, F-004)

**Rationale.** performance-§6 and slash-commands-§7 say the stand-up rebuilds from **current**
settings. Dock's stand-up repositions the button but leaves its default-icon textures as they were
at the stand-down. The fix makes `Dock.Resume` call the existing `paintDefaultIcon()` and corrects
the comment. It adds no second teardown path. In the same function, `Dock.Suspend` resets
`replacePending`, so a canceled timer cannot strand it (F-004).

**Alternative rejected:** keeping the Dock's `SETTINGS_CHANGED` receiver live while stood down. The
bus record drops every receiver by design (slash-commands-§7: no registration survives the
stand-down), and a carve-out would be a draw-gate-shaped exception.

### Theme C: evidence that can go red, and a floor that matches what is leased (F-006, F-007, F-009)

These are small test and doc edits with no runtime change:

- **F-006:** assert the Choose's answer, and add a `-- red under:` comment.
- **F-007:** add `Tooltip.lua` to the runner's `EXPECTED` floor, and make the count say eighteen.
- **F-009:** record today's `equipPlan` figure and its headroom in `docs/performance.md`.

### Theme D: small hygiene (F-005, F-008, F-010)

- **F-005:** bank moves answer the Batch's `ok`.
- **F-008:** heading-in-words citations replace line numbers.
- **F-010:** the two host copies of the FileDataID test call the library's `IB.ValidFileId` through
  one host helper. With the library absent, the helper falls back to the same expression, kept once.

## Upstream change-set (separate; never edited in this repo)

| ID | Repo / file | Change | Version bump | Consumer step |
|---|---|---|---|---|
| U-001 | LibKa0s `testkit/mock_record.lua` (`M.__fire`, `M.__registrations`) | Walk the live registrations without building a list on every fire (or cache the list, invalidated on register/unregister). `__registrations()` keeps its public shape for the suites that assert on it | `Kit.VERSION` 68 → next | Re-vendor `tests/_kit/` whole, as its own commit (`RV<tag>-OR: re-vendor …`). Expect `equipPlan` and `triggerFanout` to fall by about 896 B per live registration. Re-pin both ceilings downward in the same commit, recorded in `docs/performance.md` |
| U-002 | LibKa0s `LibKa0s/IconBrowser.lua` (`Browser:Open`, `Browser:Choose`, the tab filter) | Additive `req.fileIdOnly`: for that request, hide Markers and Glyphs and refuse a non-FileDataID Choose. A browser built FileDataID-only stays so whatever the request says | IconBrowser file minor bump. Options' `OptionsIconChooser` may pass `fileIdOnly` through on a host lease (its own minor) | Re-vendor `libs/LibKa0s/` whole. Then the host-side change C-001b below |

## LLD

### C-001: Default outfit icon chooser (F-001)

- **C-001a (now, host-only)**, `settings/OutfitWindow.lua`, `afterList` → `choose`. The library's
  guard returns before `choose` is called for a glyph, so the host cannot see the refusal there.
  Instead, wrap the opener. `NS.IconBrowser.DefaultOpener()` (`modules/IconBrowserSetup.lua:173`)
  wraps `req.onChoose` so a non-FileDataID pick prints one gray line and leaves the setting alone:

  ```lua
  Open = function(_, req)
      openId = nil
      local inner = req.onChoose
      req.onChoose = function(icon, c)
          if not validFileId(icon) then return NS.Print(L["That icon can't be the default: pick a game icon, not a glyph."]) end
          if inner then return inner(icon, c) end
      end
      return lease:Open(req)
  end,
  ```

  Here `validFileId` is the C-010 helper. The new `L` key goes into `locales/enUS.lua` and every
  locale file (as enUS until translated, localization-§2).
  **Tests:** extend `tests/test_window_settings.lua`'s drawn-row case to assert `b:Choose()` answers
  `true` and that one line was printed. +0 cases, so the count is unchanged.
  **Risk:** low. The wrapper adds a message only.
- **C-001b (after U-002 is re-vendored):** `DefaultOpener` passes `fileIdOnly = true` in `req`, and
  the C-001a wrapper is deleted. **Tests:** the drawn-row case asserts the Glyphs tab is not offered
  (`b.byKey.glyphs` absent for that request) and drops the glyph Choose step. +0 cases.

### C-002: Stand-up repaints the sheet button's default icon (F-002)

- `modules/Dock.lua`, `Dock.Resume` (`:859`): call `paintDefaultIcon()` after `Dock.Install()` (the
  button exists by then when it was built at all; `paintDefaultIcon` returns early without a button).
- `modules/Dock.lua:741`: change the comment to "Repainted at every stand-up (Dock.Resume): the
  receivers are down while stood down, so a write then is read here."
- **Tests:** a new case in `tests/test_window_settings.lua` or `tests/test_dock.lua`:

  ```text
  stand down → set outfits.defaultIcon → stand up → button.icon texture equals the new value
  -- red under: Dock.Resume without paintDefaultIcon()
  ```

  **+1 case**, so `docs/test-cases.md` and the README badge (1705 → 1706) move in the same commit.
  Run it under both profiles. On Forever the `sidetab` look already passes, so assert on the look
  in use.

### C-003: Window-hide close scoped to the outfit menu's browser (F-003)

- `modules/IconBrowserSetup.lua`: `IconBrowser.Close(reason)` cancels only while `openId ~= nil`,
  that is, while the outfit menu opened it. `Suspend` keeps the unconditional `lease:StandDown()`.
  A new `IconBrowser.CloseAll()` is not needed: the stand-down already covers "close everything".
- **Tests:** a case in which the chooser opens the browser and the outfit window hides, after which
  the browser is still open; plus the existing outfit-menu close case unchanged. **+1 case**, which
  moves the count and the badge.
- **Risk:** the `openId` bookkeeping must be cleared on every close path. The browser's `onChoose`
  and Cancel do not reset it today, because `hostTab` reads it only while open. Clear it in `Close`
  and on a successful `Open` of the default opener (as now).

### C-004: `replacePending` reset at the stand-down (F-004)

- `modules/Dock.lua`, `Dock.Suspend` (`:845-856`): `replacePending = false` beside
  `events:CancelAllTimers()`. The local must be declared above `Dock.Suspend`; it already is
  (`:679`).
- **Tests:** in `tests/test_dock.lua`, fire the strip's `SetPoint` hook, stand down before the timer
  runs, stand up, fire it again, then assert one timer is scheduled. `-- red under:` the reset
  removed. **+1 case**, which moves the count and the badge.

### C-005: Bank moves answer the bracket's result (F-005)

- `modules/Bank.lua`, `run` (`:68-77`):

  ```lua
  local ok = NS.Equip.Batch(body, rec)
  if not ok then return false end
  ```

  `Changed` is announced only on success. `Commands.Bank` prints nothing extra, because the Batch
  already surfaced the error.
- **Tests:** in `tests/test_bank.lua`, a body that raises (stub `NS.Changes.ForMoves` to error)
  answers false and sends no `OUTFIT_EDITED`. **+1 case**, which moves the count and the badge.

### C-006: The glyph case proves its reach (F-006)

- `tests/test_window_settings.lua:511`: `assertTrue(b:Choose(), "the glyph Choose did not run")`,
  with `-- red under: the chooser's fileIdOnly and the row's validate both dropped`. Fold this into
  C-001a, which edits the same lines. +0 cases.

### C-007: The library floor names Tooltip (F-007)

- `tests/run.lua:16`: "seventeen" → "eighteen". Add `"Tooltip.lua"` to `EXPECTED` (`:20-38`), and
  drop "Tooltip" from no list (the parenthesis names only what is not leased). +0 cases: the floor
  is an `assert`, not a test.

### C-008: Citations by heading (F-008)

- `settings/Slash.lua:30`: `(standalone-windows :52)` → `(standalone-windows, *The Ka0s window edge*, the window-verb SHOULD)`.
  `tests/test_slash.lua:624` asserts on `"no window-toggle verb"`, which this keeps.
- `.luacheckrc:46`, `core/Compat.lua:2` and `:31`: `compat.md :7` → `compat, *The compat family*`,
  and `:11` → `compat, *When to split*`.
- **Check:** `bash ../WowAddonStandards/scripts/check-standard.sh` is the standard's own gate, not
  this repo's. Here `lua tests/run.lua` (`test_prose`) is the gate.

### C-009: `docs/performance.md` carries today's figure (F-009)

- Below the second re-pin paragraph (`:105-113`), add one dated paragraph: "2026-12-08: `equipPlan`
  237648, `triggerFanout` 108091 (IC-OR's two Broker receivers, 2 × 896). Headroom 2352 B and
  1409 B: one or two more subscribers re-pin again until U-001 lands." Name the run as
  `tests/perf.lua` on this date. Do not edit the earlier paragraphs: they are a dated history.

### C-010: One host FileDataID test (F-010)

- Add `NS.ValidFileId(v)` once (in `modules/IconBrowserSetup.lua`, beside `NS.Glyph`, which already
  owns the library seam): `IB.ValidFileId` when the major is loaded, else the current expression.
- Make `settings/OutfitWindow.lua`'s `validFileId` and `modules/Outfits.lua:664` call it.
- **Load order:** IconBrowserSetup loads before Outfits and settings. Both call it at call time, so
  no TOC change. +0 cases. The existing "junk" and "fraction" cases cover it.

## Standards conformance (per change)

| Change | Conformance note |
|---|---|
| C-001a/b | No second browser (IC-OR ruling; options-ui). The new line goes through `NS.Print` and a new `L` key (localization-§2). C-001b depends on an **additive** upstream member (library-stack-§5; anti-pattern *forking the library*) |
| C-002 | Stand-up rebuilds from current state (performance-§6). No second teardown path (slash-commands-§7, anti-pattern #85's "don't propose a second teardown path") |
| C-003 | Host-only. The stand-down still closes everything (slash-commands-§7) |
| C-004 | Host-only. No new registration |
| C-005 | events-frames-taint-§1 is unaffected. The Batch's surfacing stays the one error path (no double report) |
| C-006, C-007 | testing-§12 (falsifiable negatives) and testing-§9 (an explicit library list in XML order, with a floor) |
| C-008 | documentation (cite an unnumbered section by its heading, never a line; the eleven bare-filename sections) |
| C-009 | performance-§9 (offline figures are dated orientation, not a gate) |
| C-010 | The library seam lives in the module's setup file (library-stack), not re-implemented: the fallback is the stub arm, which is allowed |
| U-001, U-002 | Upstream only, followed by whole-folder re-vendors (library-stack-§5, testing-§1) |

**Expected movement at the next release regeneration** (a note for the release, not a task now):

- **Pass count:** +4 cases (C-002, C-003, C-004, C-005), so 1705 → 1709.
- **Complexity:** no watch-list entry is expected to move. Every change is a line or two in functions
  well under CCN 15.
