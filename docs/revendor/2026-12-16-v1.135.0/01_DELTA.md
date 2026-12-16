Delta: LibKa0s v1.134.0 -> v1.135.0

Recorded before the copy. Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.135.0 LibKa0s testkit tools` (tag commit ec4c6d03). The tag is LOCAL: it was cut on the library's run branch `feat/2026-12-16-owner-feedback-r8b` and is pushed only at the run's finalize. Run on `feat/2026-12-16-owner-feedback-r8b` as item R8B-RV1 of Ka0sAddonsCommonTasks `docs/2026-12-15-OWNER_FEEDBACK_ROUND8/` (grip brief `plan-data/grip-brief.md`). No owner interview: the run's brief decides adoption. This run makes no GitHub writes.

## Step 0 pre-flight

Run for this addon only. Newest single-tag bundle `2026-12-15-v1.134.0` states base v1.133.0 on line 1, which the provenance line named before its re-vendor (0897580). `ok`: no base correction is owed.

## 3a Base

- `grep -n '[Bb]undles' CLAUDE.md` printed `47:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.134.0 (MIT).`
- `git -C ../LibKa0s log --oneline v1.134.0..v1.135.0` lists: c6f27cd2 (R8B-LK1), 07386942 (v1.135.0), ec4c6d03 (release record), after the merge of the fade/fold run.
- `diff -rq --strip-trailing-cr <v1.135.0 extract>/LibKa0s libs/LibKa0s` before the copy printed only the four files in 3c and `media/sounds/callout` (the sound prune): the payload was v1.134.0. The base is v1.134.0.

## 3b/3c Per-file minors

| File | Old | New |
|---|---|---|
| `Core.lua` | 21 | 22 |
| `Widgets.lua` | 32 | 33 |
| `WidgetsHeader.lua` | 6 | 7 |
| `OptionsComposeMaster.lua` | 3 | 4 |

Every other file is at its v1.134.0 minor. No file added or removed, no `NEEDS_*` floor rises, no cross-major skew.

## 3d Diffs

After the copy, before the prune: both content diffs (`diff -r --strip-trailing-cr`) of both payloads printed nothing.

## 3e Consumption

Unchanged from v1.134.0. Of the moved surfaces this addon reaches `Core.MakeResizable` only as a re-export (`core/CoreSetup.lua:280`, `NS.MakeResizable = lib.MakeResizable`) that no addon file calls; `W.Footer` without `opts.resize` (`modules/Window.lua:292` via `core/WidgetsSetup.lua:320`); `W.Fold` with `resize = false` on the outfit bar (`modules/Bar_Chrome.lua:139`), a window with no grip.

## 3f Kit

`Kit.VERSION` 76 on both sides: no kit move in this range.

## 3g Contract delta (blockers)

None. Step 8 duties of the tag's `docs/releasing.md` / the CHANGELOG's *What a consumer owes*:
- Re-pins of suites pinning Core 21, Widgets 32, WidgetsHeader 6, OptionsComposeMaster 3, or the old *Lock frame* sentence: `grep -rn` over `tests/` (excluding `_kit/`) finds none.
- The *Lock frame* tooltip sentence: this addon composes no Lock frame row from OptionsComposeMaster and quotes the sentence nowhere.
- CoreSetup stubs: the degraded branch stubs `NS.*` members, not the Core library table, and no suite runs `assertSurfaceParity` against `LibKa0s-Core-1.0`; no `SyncResizeGrips` stub is owed.

## 3h Span

Nothing vendored and unrecorded.

## 3i/3j Icons

`LibKa0s icons: all (icon browser).` kept under the provenance line. No suite assumes the whole icon folder beyond the kit gate.
