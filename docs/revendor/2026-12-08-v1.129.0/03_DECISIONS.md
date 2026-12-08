# 03 Decisions

Decided by the run, not interviewed: Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`
(`01_SPEC.md` §6 mandated adoptions; the owner's ruling that the lead decides the rest and adopts a
candidate only when it retires host code or a deviation, carries no behavior regression and is
testable headlessly). By owner ruling a decline is a row in that run's `DECLINES.md` (this addon's
rows in `plan-data/declines/OutfitterReborn.md`), never a GitHub issue.

| Id | Outcome | Why | Commit |
|---|---|---|---|
| `fileidonly` | adopt (ORB-17) | Mandated (LIB-ORB-17's addon side). Retires ORB-1's glyph-refusing wrapper and its locale line; the browser no longer offers a tab whose every pick is refused | cc6cd01 |
| `skinnoticearm` | adopt | Mandated (LIB-PCS-25): this addon carried the hand-rolled `NOTICE_RETRY` block | b6dae2c |
| `perfheld` | decline | Retires nothing: `NS.RunVerb` bypasses the dispatcher | DECLINES row |
| `skin-escape` | decline | Different shape; rewrites four call sites to retire one function | DECLINES row |
| `pixelstop` | decline | The window is the addon's own UIParent child | DECLINES row |
| `place-width` | decline | No `spec.place` host | DECLINES row |
| `gapbelow` | decline (mandated, inapplicable) | #127's survey: clean | DECLINES row |
| `fn-tooltip` | decline | No state-dependent tooltip | DECLINES row |
| `unchanged-suffix` | decline | No held-pass counting | DECLINES row |
| `kit-hooks` | decline | Hooks already fire through the modeled entry points | DECLINES row |
| Export (class C) | decline | No export path | DECLINES row |
| Recipes (class C) | decline | No recipe data | DECLINES row |

Also carried in this run, from the plan's items: ORB-3 (the perf ceilings re-pinned down on kit 72,
f8a17d8). No LIB-* finding of this addon is left: LIB-ORB-3 is ORB-3, LIB-ORB-17 is ORB-17.
