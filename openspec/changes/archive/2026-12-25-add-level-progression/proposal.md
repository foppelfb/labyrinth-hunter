# Proposal

## Why

Every game is the same size with one Giant and no score, so there is little reason to play a second time. Levels that grow harder and a score to beat give each run something at stake.

## What Changes

- Escaping leads to the next level. Each level's maze has 15% more floor area than the one before, up to 41×41 cells (reached at level 16).
- At level 5, 10, 15 and so on another Giant joins, at a random spot.
- Each level starts with 1000 points. 25 are lost for every 10 seconds of play, 100 for each magic door placed and 100 for each beacon lit. Points left on escaping are added to the score.
- Dying ends the run: back to level 1 with a score of 0. The best score is kept.
- After dying, an arcade-style scoreboard shows the 10 best runs, and a player who makes it enters a name. It is kept on this computer; an online scoreboard is left as a TODO.
- The run (level and score) is saved; reopening the game starts a new maze at the saved level.
- **BREAKING**: the pause menu's "New maze" becomes "New run" and returns to level 1, so a maze cannot be swapped for a fresh one at no cost.

## Capabilities

### New Capabilities

- `progression`: levels, maze growth, the number of Giants, ending a run and saving it.
- `scoring`: a level's points, their costs, the run's score and the best score.
- `scoreboard`: the table of best runs and entering a name.

### Modified Capabilities

- `giant`: there can be several Giants; only the first starts at the exit.
- `menu`: "New maze" is replaced by "New run".
- `presentation`: the start screen explains levels and points, and the end animations cover several Giants.

## Impact

- `scripts/game.gd` (several Giants, level setup, outcomes), `scripts/hud.gd`, `scripts/start_screen.gd`, `scripts/pause_menu.gd`, `scripts/sound.gd` (steps and calls per Giant), `scripts/maze.gd` (faster sight rays), `config/game.tres` through `scripts/game_config.gd`.
- A new saved file, `user://progress.cfg`, which also holds the scoreboard.
- Tests that assume one Giant or a fixed maze size.
- Out of scope: an online scoreboard (noted as a TODO), level selection, new tools or enemy types.
