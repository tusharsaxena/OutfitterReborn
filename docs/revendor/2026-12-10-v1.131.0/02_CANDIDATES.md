# Candidates: LibKa0s v1.130.1 -> v1.131.0

Sources, in order: `git -C ../LibKa0s log --oneline v1.130.1..v1.131.0` (247cee3e, 075790de, 75db4188, 889da520, 7b1687f1, 034cfdcb, 1eb4f011), the tag `CHANGELOG.md` v1.131.0 block, and the documents of the three majors whose minor moved: `docs/api/Perf/version-18.1.1.14-docs.md`, `docs/api/TooltipBlock/version-3-docs.md` and `docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.13.3.1.2.5.2-docs.md`, each read against its superseded predecessor's new "Moving to" section.

## A. Delivered on the re-vendor alone

- **Perf 18: an empty bucket table prints `(no bucket fired)`** (PF-LK-01; tag `CHANGELOG.md` v1.131.0, *An empty bucket table says so*; `docs/api/Perf/version-17.1.1.14-docs.md`, *Moving to version 18.1.1.14*: "Take it; nothing to change"). This addon's `/or perf finish` report gains the line for a capture in which no bucket fired; every other report renders as before.
- **OptionsSkinPicker 13 / Queue 3: a close with no choice leaves the client's default skin** (PF-LK-04; tag `CHANGELOG.md` v1.131.0, *A skin picker closed with no choice ...*: "What a consumer owes: nothing in code"). This addon's `get` (`NS.SkinChoice`, `core/SkinSetup.lua:219-222`) answers the stored skin or `NS.DEFAULT_SKIN` (`Skin:DefaultSkin()`, `core/SkinSetup.lua:95`), so a close already wore the client default; the settle is a no-op here and the outcome is now pinned by `tests/test_skinsetup.lua` ("a new profile's picker closed without a choice leaves the client's default skin"), in the re-vendor commit.

## B. Host change required

None in a consumed major. Perf and Options add no member, field, row type or seam (both documents: "No member moves").

## C. Whole-module adoption

- **TooltipBlock 3: the optional `NewBlock` field `perfParent`** (PF-LK-02; `docs/api/TooltipBlock/version-2-docs.md`, *Moving to version 3*). This addon does not look up `LibKa0s-TooltipBlock-1.0` (01_DELTA.md 3e), so the field has no call site here. Adopting it would mean adopting TooltipBlock itself, which nothing in this run asks for. Blast radius if adopted: replaces this addon's own tooltip building (replacement, not additive). Recommendation: decline (not now).

The majors this addon does not look up are otherwise unchanged from v1.130.1; their standing is recorded in `2026-12-09-v1.130.0/02_CANDIDATES.md`.

## Blockers (not candidates)

None (01_DELTA.md 3g).
