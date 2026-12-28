# Dependencies — Ka0s Outfitter Reborn

What you need installed to build, run, test or release this addon. Commands are for
**WSL2 / Ubuntu** (the collection's development environment). How to *verify* the addon once you are
set up is `docs/testing.md`; this file only covers *what to install*.

Every entry says what needs it and how that is known. Anything only plausibly required is marked as
such rather than listed as a requirement.

## Runtime (in-game): what a player needs

- **World of Warcraft, Retail (Midnight) or WoW Forever,** at the interface the TOC declares for
  that client: `## Interface: 120107, 16001` in `OutfitterReborn.toc`, Retail's number first and
  Forever's second (toc-file-§3). One codebase serves both clients (clients-§1).
- **Nothing else.** Every library is vendored under `libs/` and committed (library-stack), LibKa0s
  at the release the provenance line in `CLAUDE.md` names (no version is restated here), so the player installs no separate library
  addon. `## OptionalDeps:` names the vendored libraries, EllesmereUI, Pawn and WeightsWatcher for
  load ordering, not as things to download. Pawn and WeightsWatcher are optional stat sources: the
  addon reads them when they are loaded and falls back to its own scoring when they are not.
  EllesmereUI and ChonkyCharacterSheet are optional too: when one's character sheet is up, the
  outfit tab and window follow it (`modules/Sheet.lua`), and EllesmereUI can be the skin source.
  ForeverDB is not a dependency: this addon never reads it (ISF-OR-01, 2026-11-25; only Drop
  Watcher does). The re-vendor prunes LibKa0s's opt-in ForeverDB files (`LibKa0s forever: no` in
  `CLAUDE.md`; LibKa0s#153), so the payload carries none of them and the TOC lists only `LibKa0s.xml`.
  Game icon art is cropped by LibKa0s Core's icon API (`ICON_CROP`, `IsIconArt`, `CropIcon`, `SetIcon`,
  v1.138.0), through the `NS` proxies in `core/CoreSetup.lua`.
  Ace3: WoWUIDev/Ace3@ac3d1225 (untagged master; LibKa0s#76).
- **Large data: none** (performance-§14). No large dependency, embedded data file or large
  SavedVariables table is loaded or walked at a moment: nothing for the library's load scheduler, no
  load setting, no combat rule to state. `/or diagnostics` says so in its `timing` section.

## Development: the contributor toolchain

| Tool | Version | Needed for | Evidence |
|---|---|---|---|
| `lua5.1` (+ `luac`) | **5.1 exactly** | the headless suite, `lua tests/run.lua` | `tests/_kit/loader.lua` sandboxes each file with `setfenv` |
| `luacheck` | any recent (verified with 1.2.0) | `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`, the other half of the commit gate | `.luacheckrc` at the repo root |
| `git` | any recent | the suite itself, and vendoring | `tests/_kit/test_eol.lua`, `test_layout_cap.lua` and `test_prose.lua` read the tracked tree through `git ls-files`; `tests/_kit/vendor_sync.lua` compares the payloads; library-stack-§7 |
| `ka0s-bounded` | from the dev-copilot plugin | every lint and long Lua run, `~/.claude/dev-copilot/bin/ka0s-bounded` | `luacheck` loads no kit, so the commit gate runs it through this runner (`CLAUDE.md`, testing-§15) |
| POSIX shell | any | the suite's `-j` workers and the kit's bounds | `tests/_kit/framework.lua` shells out through `os.execute` and `io.popen` |
| `lizard` | any recent (verified with 1.24.0) | the `complexity` suite of `tests/_kit/run-automated-tests.sh` | the runner calls `lizard` over the sighted shadow `tests/_kit/lizard_sighted.lua` builds, because `lizard` alone is blind in places in Lua (automated-tests-§3) |
| `bash` | **4.x or later** | `tests/_kit/run-automated-tests.sh`, the automated-test bundle | its shebang is `#!/usr/bin/env bash` and it declares `declare -A ST DUR NOTE`, which POSIX `sh` cannot parse |
| `python3` | **3.8+**, standard library only (`pytest` optional) | the seed tool's offline cases, `python3 -m pytest -q tools/seeds` (or `python3 -m unittest discover -s tools/seeds -p 'test_*.py'`), part of the commit gate | `CLAUDE.md`'s green gate names them (SF-OR-01); `tools/seeds/test_seeds.py`. Ubuntu 24.04 ships `python3`; the seed check's network needs are in [Release / assets](#release--assets) |

**Lua 5.1 is a requirement, not a preference.** The harness sandboxes each source file with
`setfenv`, which was removed in 5.2.

```sh
# Lua 5.1 and luacheck
sudo apt-get update
sudo apt-get install -y lua5.1 luarocks
sudo luarocks install luacheck

# lizard: via pipx, NOT pip. Ubuntu 24.04 marks its Python EXTERNALLY-MANAGED (PEP 668),
# so `pip install lizard` fails; pipx installs it into its own venv and puts it on PATH.
sudo apt-get install -y pipx
pipx ensurepath          # then open a new shell, or: source ~/.bashrc
pipx install lizard

# verify: each of these must print a version
lua5.1 -v                # Lua 5.1.5 ...   (if `lua` is not 5.1, use lua5.1 explicitly)
luacheck --version
lizard --version
git --version
python3 --version        # 3.8 or newer, for the seed tool's cases in the gate
bash --version           # GNU bash 4.x or 5.x; Ubuntu ships one
```

## Installing the checkout in the client

The shipped folder is **`OutfitterReborn`**, and the GitHub repository has the same name (renamed from
`Outfitter` on 2026-11-09), so a plain clone lands in the right folder
(`git clone https://github.com/tusharsaxena/OutfitterReborn`); the owner's checkout is
`GIT/OutfitterReborn`. The client loads an addon only from a folder named after its TOC, so a development install is a
junction named `OutfitterReborn` in `World of Warcraft\_retail_\Interface\AddOns\` pointing at this
checkout. A junction named `Outfitter` loads nothing.

```bat
mklink /J "C:\Program Files (x86)\World of Warcraft\_retail_\Interface\AddOns\OutfitterReborn" "<path to this checkout>"
```

A WoW Forever install is the same junction, named `OutfitterReborn`, in the Forever client's own
`Interface\AddOns\` folder; both junctions can point at the one checkout.

## Release / assets

**Three entries: Pillow, curl and Python with a network connection.**

**Pillow**, only for **regenerating** the logo. The four files in `media/logos/` are
committed; `outfitterreborn.logo.128.tga` (the TOC icon, the minimap button and the launcher's
broker icon; the sheet tab, and the Outfits broker while no outfit is worn, draw the default outfit
icon instead: the game's chest-armor art, fileID 132724, until the player picks another on the Outfit
Window settings page) and `outfitterreborn.logo.tga` (the settings landing page) are cut from the
2000×2000 `outfitterreborn.logo.png` with the layout-§4 recipe when the art changes. `.pkgmeta`
keeps the `.png` and `.jpg` out of the package. **None of this group is needed to build, run or test
the addon.**

```sh
sudo apt-get install -y python3-pil     # Pillow from apt avoids the PEP 668 pip refusal
python3 -c "import PIL; print(PIL.__version__)"
```

**curl**, only for **refreshing** the zone table. `tools/gen-zones.lua` diffs a wago.tools `Map.db2`
export against `defaults/Zones.lua`, pinned to one build:
`lua tools/gen-zones.lua --build <build> --fetch Map.csv` runs curl against
`https://wago.tools/db2/Map/csv?build=<build>` before the diff (the build is the newest live `wow`
build from `https://wago.tools/api/builds`). Like Pillow, it is not needed to build, run or test the
addon.

```sh
sudo apt-get install -y curl
curl --version | head -1
```

**Python 3.8+ and a network connection**, only for **re-validating** the seed ids.
`tools/seeds/seeds.py` checks the ids in `defaults/TriggerData.lua`, `defaults/Zones.lua`,
`defaults/Items.lua` and `defaults/Triggers.lua` against one pinned build of each client's DB2 on
wago.tools (`https://wago.tools/db2/<Table>/csv?build=<version>`, products `wow` and `wowf`), and
`/dev-copilot:wow-validate-seeds OutfitterReborn <retail|forever>` drives it through
[`docs/validate-seeds.md`](docs/validate-seeds.md). It imports only the standard library
(`argparse`, `csv`, `gzip`, `hashlib`, `json`, `urllib`, ...), so there is no `pip install` step; 3.8
is the floor because of its `from __future__ import annotations`. A run that is not `--replay`
fetches about 140 MB (Retail) or 21 MB (WoW Forever) per build into `tools/seeds/.cache/`
(git-ignored, `tools/seeds/.gitignore`); a frozen bundle re-derives offline. Its tests,
`python3 -m pytest -q tools/seeds`, need pytest, or run under the standard library's
`python3 -m unittest discover -s tools/seeds -p 'test_*.py'`. The tests need no network and
are part of `CLAUDE.md`'s green gate (SF-OR-01), so a contributor needs `python3` even without
re-validating anything; the network is needed only for the check itself.

```sh
python3 --version                     # 3.8 or newer
python3 tools/seeds/seeds.py status   # needs the network: prints CURRENT or NEW per client
```

The icons and the fonts come inside the vendored LibKa0s payload; regenerating them is that repo's
job and its toolchain.

## Am I set up correctly?

```sh
lua tests/run.lua                                             # the suite: must be green
KA0S_KIT_CLIENT=forever lua tests/run.lua                     # the suite as WoW Forever (clients-§6)
~/.claude/dev-copilot/bin/ka0s-bounded luacheck .             # must be 0 warnings / 0 errors
python3 -m pytest -q tools/seeds                              # the seed tool's cases, the gate's fourth part
bash tests/_kit/run-automated-tests.sh --suite lint --suite tests --no-bundle   # the commit gate
```
