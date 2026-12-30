# Analysis: WoW Forever seed re-validation, 2026-12-30 (build 1.60.1.71619)

Hand-written. The run's data is `candidates.json`, its rulings `RULINGS.md` (generated) and its
sources `SOURCES.md`. The previous bundle is `2026-11-15-forever` (build 1.60.1.70938).

## What changed

Nothing shipped changed. The 21 candidates and 30 flags are the same as in the previous bundle after
its D10 addendum, every one already has a ruling, and `apply` wrote nothing. No new ruling was made.

- **Shipped ids checked:** 98. All spells, skill lines, icons, difficulty ids and Classic battleground
  maps are present under the expected names. The 30 flags are Retail ids in tables both clients share.
- **Two new raid maps:** `Map` gains 2981 Hyjal Summit and 3052 The Barrow Deeps (InstanceType 2). The
  tool proposes maps for battlegrounds and arenas only, so they are not candidates.
- **New same-name spells:** the build adds Moonkin Form 1283810, Shadowmeld 1292262 and 1295227, and
  Stealth 1297597 and 1299884. None is on any skill line, so none is proposed.

## Candidates: 21, all rejected by standing rulings

Four are settled: 197, 243 and 256 (10 Player, ruling D7) and 214 (internal). The other 17 are still
marked **needs owner review**. The pre-release run of this date asks the owner about each one.

`MapDifficulty` for this build (https://wago.tools/db2/MapDifficulty/csv?build=1.60.1.71619), read by hand
beside the run and not kept in `raw/`, says which maps list each id. It shows what is possible, not what
the client reports in game:

| Id | Maps that list it |
| --- | --- |
| 1 (shipped) | 47 maps, the vanilla dungeons among them |
| 184 | 6 dungeons, each of which also lists 1 |
| 198 | Blackfathom Deeps and Gnomeregan (10 players) |
| 201 | 28 dungeons, each of which also lists 1 |
| 207 | 10 dungeons (1 player) |
| 213 | Deadmines |
| 215 | Sunken Temple (20 players) |
| 202, 203, 204 | none |
| 148 (shipped), 185 | Zul'Gurub and Ruins of Ahn'Qiraj, both ids on both raids |
| 226 | Molten Core and Zul'Gurub |
| 242, 255 | Hyjal Summit, and these are its only two ids |
| 9 (shipped), 186 | 9 on 11 raids; 186 on five of them, Molten Core among them |
| 231 | Blackwing Lair (1 player) |

Hyjal Summit is the one instance here with 20-player ids and none the addon ships. If a player can enter
it, *Equip in 20 player raids* does not match there. The Barrow Deeps lists only 243 and 256, the
10-player ids D7 leaves out.

## Re-check next time

- The owner's answers on the 17 rows, and probes P17 and P18, whose `Result:` lines are still blank.
- Whether Hyjal Summit and The Barrow Deeps are open to players, and which ids they report.
- Any new InstanceType 3 map and any new Difficulty row.
