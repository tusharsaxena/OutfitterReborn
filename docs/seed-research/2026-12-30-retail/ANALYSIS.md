# Analysis: Retail seed re-validation, 2026-12-30 (build 12.1.7.71586)

Hand-written on 2026-12-31, after the owner's answers. The run's data is `candidates.json`, its rulings
`RULINGS.md` (generated) and its sources `SOURCES.md`. The previous bundle is `2026-11-15-retail` (build
12.1.5.70783).

## What changed

Nothing shipped changed: no candidate was accepted, no flag was ruled `remove`, and `apply` wrote nothing.

- **Shipped ids checked:** 171. The 7 flags are the same as in the previous bundle. The 23 quest NPCs are
  still not checkable, and `RULINGS.md` lists them.
- **Four new difficulty rows:** 234 (Veteran), 238 (Heroic), 239 (Mythic) and 240 (Normal), all for raids of
  1 to 3 players. They are the only new candidates.
- **No new battleground, arena or brawl map**, and no new Vashj'ir uiMap.

## Candidates: 20, all rejected

Seven rejects are standing rulings: 24, 33 and 257 (Timewalking), 151, 205 (Follower), 220 (Story) and 233.
The owner answered the other 13 on 2026-12-31, each as recommended. None is marked **needs owner review**
any more.

`MapDifficulty` for this build (https://wago.tools/db2/MapDifficulty/csv?build=12.1.7.71586), read by hand
beside the run and not kept in `raw/`, says which maps list each id:

| Id | Maps that list it | Why it stays out |
| --- | --- | --- |
| 234, 238, 239, 240 | Tales of the Storyteller (2910) | 1 to 3 players; the raid toggles mean 10 or more |
| 18 | Molten Core, Blackwing Lair, Temple of Ahn'Qiraj | an event raid; no toggle describes one |
| 19 | five old dungeons | an event dungeon; no toggle describes one |
| 232 | Dastardly Dome | an event dungeon |
| 150 | Darkmaul Citadel and five unused maps | a new character's first dungeon |
| 216 | The Rookery, Priory of the Sacred Flame, Dawn of the Infinite | a quest version |
| 236 | six dungeons | Lorewalking, a story run |
| 241 | six raids | Lorewalking, a story run |
| 250 | The Tidebound Grotto | one raid; no toggle is named for it |

The thirteenth is **Prowl 102547**. It stays out for now, because ordinary Prowl passed in game on Retail
(smoke D10-4).

## Flags: 7, all kept

783 and the three phantom artifacts (134552, 128479, 134553) stand on earlier rulings. The owner kept the
other three on 2026-12-31:

- **1784 Stealth** (wrong-kind): the trigger passed in game on Retail (smoke OR3-39 and D10-4).
- **633 Lockpicking** (gone): the fallback text carries the trigger, which passed on both clients (OR3-38).
- **27503** (renamed): the build calls it Scroll of Strength V. The correction marks it as a scroll, which
  is right for either scroll.

## Re-check next time

- Prowl 102547, if a player reports that Prowl during Incarnation: Avatar of Ashamane misses the outfit.
- Whether `SkillLine` 633 returns, and whether Stealth gets its shapeshift aura back.
- Any new Difficulty row, and any new map of InstanceType 3 or 4.
