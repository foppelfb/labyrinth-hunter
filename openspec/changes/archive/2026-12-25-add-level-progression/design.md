# Design

## Context

- `game.gd` builds one maze and one Giant in `_ready`, from sizes in `config/game.tres`. A new game is a scene reload.
- `maze.raycast` tests every wall. Measured headless on this Mac: 230 walls, 0.05 ms per ray at 15×15; 1627 walls, 0.31 ms at 41×41. `Senses.can_see` casts up to 7 rays per Giant per physics tick, so three hidden-player checks at 41×41 cost about 6.5 ms of a 16 ms frame, more in a browser.
- `settings.gd` already keeps a config file whose path tests redirect through an `Engine` meta.

## Goals / Non-Goals

**Goals:** carry level, score and best score across scene reloads and restarts; keep large mazes smooth.

**Non-Goals:** rebalancing speeds, senses or tool counts per level; an online scoreboard.

## Decisions

- **`scripts/progress.gd` holds the run**, saved to `user://progress.cfg`, built like `settings.gd`. `game.gd` reads it in `_ready` and keeps using a scene reload for the next level. Alternative: rebuild the level in place, rejected as more state to reset.
- **The outcome is saved the moment it happens** (in `_end`), not when R is pressed, so closing the game on the death screen cannot undo a death.
- **The scoreboard is part of `progress.gd`** (name, score, level), with its own `scripts/scoreboard.gd` panel. A qualifying score is inserted as PLAYER when the player dies and renamed on confirm, so no half-finished entry has to be remembered. Runs abandoned with "New run" are not recorded: the board is for runs that ended in death.
- **The name field takes the keyboard**: while it is open, `game.gd` ignores its keys and the mouse stays free. A plain text field was chosen over picking three initials with arrow keys, since the player has a keyboard.
- **Online scoreboard, later**: a `TODO` in `progress.gd` where entries are added, and a line in `README.md`. A server, cheat protection and player privacy need their own change.
- **Rules as pure functions**: maze side = `min(round(15 * 1.15 ^ ((level - 1) / 2)), 41)`; Giants = `1 + level / 5` (whole division); points = `max(0, 1000 - 25 * floor(seconds / 10) - 100 * (doors + beacons))`. The numbers live in `GameConfig`, with `maze_width`/`maze_height` as the level 1 size.
- **`game.giants` is an array**; `game.giant` stays as the first one so existing tools and tests keep working. Each Giant has its own brain, senses and footstep distance; `doors.passed_through` connects to all. `sound.gd` gives each Giant its own positional players.
- **Extra Giants spawn** on a cell chosen by the maze seed among those whose path from the start is at least half the longest one.
- **Sight rays check only nearby walls**: `maze.gd` files walls by grid cell and walks the cells the segment crosses. Alternatives: casting fewer times per second (changes how Giants react); physics raycasts (would split sight from the grid, which is the single source of truth).

Measured after the change, same machine: 0.04 ms per ray at 15×15 and 0.11 ms at 41×41. A game tick at level 16 with four Giants takes 1.5 ms on average (2.5 ms worst), and frames stay near 1.25 ms from level 1 to 16.

## Risks / Trade-offs

- [The faster ray misses a wall and Giants see through it] → test it against the all-walls version on many random segments and seeds, including open arches.
- [Quitting mid-level gives a fresh maze and full points] → accepted: the run resumes as chosen; death is saved at once.
- [Level 16+ may be unwinnable or too long: paths grow while points run out after 400 s] → values are in `GameConfig`; tune after playtesting.
- [Giants keep being added without limit] → growth is slow (5 Giants at level 20); revisit if playtesting gets that far.

## Migration Plan

No saved progress exists yet; a missing or unreadable file means level 1, score 0, best 0.
