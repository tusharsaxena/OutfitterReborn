Delta: LibKa0s v1.131.1 -> v1.131.1 (span: v1.131.1)

Written 2026-12-13 by RV-OR (Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`), beside `../2026-12-13-v1.132.0/`. This is a records-only back-fill for the one tag this addon vendored without a bundle. No code, library or kit file moved because of it.

## Listing

```sh
horizon=$(ls -1 docs/revendor | sort | head -1 | cut -c1-10)    # 2026-11-03
# the audit's walk over libs/LibKa0s and tests/_kit, plus the CLAUDE.md commits that roll the line
# -> vendored.txt: 25 tags, v1.85.0 .. v1.131.1
grep -vxF -f recorded.txt vendored.txt
```

Output:

```
v1.131.1
```

v1.131.1 was vendored by `93b28f5` (RV-1311: re-vendor LibKa0s v1.131.1) from base v1.131.0: `libs/LibKa0s/SimPanelRender.lua` (minor 7) and the provenance line in `CLAUDE.md`. The kit stayed at revision 74. The commit wrote no bundle.
