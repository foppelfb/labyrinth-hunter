# Labyrinth Hunter

Find the way out of a random labyrinth while the Giant hunts you by sight,
sound and smell. Built with Godot 4.8 (standard, no .NET), Compatibility renderer.

![Start screen](docs/screenshots/start.png)

| | |
|---|---|
| ![The maze from above](docs/screenshots/overhead.png) | ![Inside a corridor](docs/screenshots/corridor.png) |
| The opening flight over the maze | Walking the corridors |

![The Giant, taller than the walls](docs/screenshots/giant.png)


## Controls

| Key | Action |
|---|---|
| Enter / Start button | Leave the start screen |
| Click | Capture the mouse |
| Mouse | Look around |
| W A S D / arrow keys | Walk |
| Shift | Run (faster than the Giant, but loud) |
| Left mouse button (hold) | Paint the wall or floor |
| E | Open a magic door in the wall ahead (3 per game, stays open once placed); the top left shows how many are left |
| Q | Light a beacon: a pillar of light marks the exit for 8 s (3 per game) |
| Space | Skip the opening flight |
| R | Next level after escaping, new run after dying |
| F3 | Debug view: Giant state, noise, scent |
| Esc | Pause: resume, settings, new run, quit |

## Levels and score

Each level's maze has 15% more floor area than the one before, up to 41×41 cells
(level 16). Another Giant joins at level 5, 10, 15 and so on. A level is worth 1000
points: 25 are lost for every 10 seconds, 100 for each door and each beacon. What is
left when you escape is added to your score. Dying ends the run.

The run is saved, so closing the game resumes at the same level. The 10 best runs
are kept on a scoreboard on your computer.

There is also an online leaderboard, served by [server/scoreboard](server/scoreboard/README.md).
A run is sent only when you confirm a name for it, and you can choose not to record it at
all. Runs that used a cheat stay on your computer. Without a connection the game shows the
local board. The server's address is `online_url` in the game config; empty turns it off.

The start screen takes turns showing the directions and the leaderboard. It comes back
after a game over if nothing is pressed for 15 seconds.

## Run and test

```sh
GODOT=/Applications/Godot.app/Contents/MacOS/Godot
$GODOT --path .                                              # play
$GODOT --headless --path . --import                          # once, after a fresh checkout
$GODOT --headless --path . -s res://tests/run_tests.gd       # all tests
$GODOT --headless --path . -s res://tests/run_tests.gd -- --only=maze
```

`-- --fail-sample` adds a failing test, to check that the runner exits non-zero.

## Build

Needs the 4.8 export templates.

```sh
mkdir -p build/web build/macos && touch build/.gdignore
$GODOT --headless --path . --export-release Web build/web/index.html
$GODOT --headless --path . --export-release macOS build/macos/LabyrinthHunter.zip
python3 -m http.server 8000 --bind 127.0.0.1 --directory build/web   # then open http://localhost:8000
```

The macOS build is ad-hoc signed and not notarized.

### Version

The `VERSION` file holds the version number. The start screen reads it, and
`tools/stamp_version.gd` puts it on the loading screen. To release, change the file, run the
tool, commit both and push the matching tag (`v1.3.0`). The release workflow refuses a tag
that does not match.

```sh
$GODOT --headless --path . -s res://tools/stamp_version.gd
```

### Package the web version for upload

```sh
sh tools/package_web.sh
```

Runs the tests, exports, checks that no development files slipped in, and writes `dist/labyrinth-hunter-web-VERSION-YYYYMMDD.zip` with a `.sha256` file. The zip holds the site plus `DEPLOY.txt` (hosting requirements).

### Screenshots

```sh
$GODOT --path . -s res://tools/take_screenshots.gd   # needs a window, not --headless
```

Rewrites `docs/screenshots/` with a fixed maze seed.

## Sound

All sounds are from [freesound.org](https://freesound.org), licensed CC0. To add or replace sounds, see `audio/README.md`.

## Art

Textures are CC0, see `textures/SOURCES.md`. To give the Giant a real model, see `models/README.md`.

## Tuning

Each maze uses a random style (winding, branchy, mixed, patchwork or halls), with
loops (`loop_share`) and open rooms (`max_rooms`). F3 shows which one you are in.

All sizes, speeds and ranges are in `config/game.tres` (open it in the editor).
Keep walk speed < Giant speed < run speed.
