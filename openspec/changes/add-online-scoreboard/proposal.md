# Proposal

## Why

The leaderboard lives only on the player's own computer, and in the web build only in one browser. With the game going onto itch.io, players should be able to compare their runs with each other.

## What Changes

- A small PHP web service with Redis storage at `https://foppel.de/maze/scoreboard/` that accepts finished runs and returns the top 10.
- The game sends a finished run only when the player confirms a name, and shows the online top 10 on the game over screen and the start screen. Without a connection it shows the local board as it does today.
- The name entry screen offers not to record the run at all: it is left off the local board too.
- Runs that used the Konami code are never sent; they stay on the local board.
- Names appear at once. A password-protected admin page lets the owner rename and delete entries.
- The name entry screen says that name and score are published, how long they are kept, and that the IP address is recorded only on an accepted score, only against manipulation, for 7 days.

## Capabilities

### New Capabilities

- `online-scoreboard`: the shared leaderboard: which runs are submitted, what the service accepts and returns, and how the game behaves when it cannot be reached.
- `scoreboard-admin`: how the owner signs in and moderates entries.

### Modified Capabilities

- `scoreboard`: the board shown after death and on the start screen is the online one when it can be reached, and a player can decline to be recorded.

## Impact

- New `server/scoreboard/` (PHP, Predis, tests, deployment notes), deployed by hand to foppel.de.
- Game: new online board script; changes to `progress.gd`, `scoreboard.gd`, `start_screen.gd`, `game.gd` and `game_config.gd`.
- Export presets and `tools/package_web.sh` must keep `server/` out of the game builds.
- The server stores names and scores that players publish, and IP addresses for 7 days. The itch.io page has to say so.
