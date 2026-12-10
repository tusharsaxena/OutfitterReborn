# Candidates: LibKa0s v1.130.0 -> v1.130.1

Sources, in order: `git -C ../LibKa0s log --oneline v1.130.0..v1.130.1` (67f4cb8f, 8fbfb952, 0fb3ee3e), the tag `CHANGELOG.md` v1.130.1 block, and the `Since` markers of every major whose minor moved. No major moved a minor (01_DELTA.md 3b/3c), so there is no `docs/api/<Major>/` document to diff; the one API document in the range is the kit's `docs/api/testkit/version-74-docs.md`.

## A. Delivered on the re-vendor alone

- **Kit revision 74: the automated-test runner reads perf rows wider than five columns** (tag `CHANGELOG.md`, v1.130.1 block, *The runner reads perf rows wider than five columns*; `testkit/run-automated-tests.sh`, the `PERF_ROW` reader). No host change. This addon's `tests/perf.lua:334` prints five columns, which the new reader takes exactly as before and tables byte for byte as before, so the next `/dev-copilot:wow-automated-tests` run records the same scenario count and Perf table it would have under revision 73.

## B. Host change required

None. The range adds no public surface, descriptor field, row type or seam.

## C. Whole-module adoption

None new. No major entered the payload in this range; the majors this addon does not look up are unchanged from v1.130.0 and their standing is recorded in `2026-12-09-v1.130.0/02_CANDIDATES.md`.

## Blockers (not candidates)

None (01_DELTA.md 3g).
