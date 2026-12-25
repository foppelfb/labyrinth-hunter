# Tasks

## 1. Levels and saved run

- [x] 1.1 Add `scripts/progress.gd` (level, score, best; load, save, redirectable path) and reset it between tests in `tests/run_tests.gd`; verify round-trip and bad-file tests pass.
- [x] 1.2 Add maze side and Giant count rules to `GameConfig`/`progress.gd`; verify a test gets sides 15, 16, 20, 28, 41 at levels 1, 2, 5, 10, 16 (41 at 25) and 1, 2, 3 Giants at levels 4, 5, 10.
- [x] 1.3 Build the maze from the current level in `game.gd`, advance on escape, reset on death, saving in `_end`; verify tests for next level, death at level 7 and reopening mid-level.
- [x] 1.4 Rename "New maze" to "New run" and make it reset the run; verify in `tests/test_menu.gd`, and update the Esc row in `README.md`.

## 2. Score

- [x] 2.1 Compute level points from play time and successful tool uses, and add them to the score on escape; verify tests for 35 s, pause, refused door, the floor at 0 and best score after death.
- [x] 2.2 Show level, points and score in `hud.gd`, and the result with best score on the end screen ("next level" or "start again"); verify with HUD tests and a screenshot.
- [x] 2.3 Explain levels and points in `start_screen.gd` and `README.md`; verify `tests/test_start_screen.gd` and that the start screen still fits 1280×720 in a screenshot.

- [x] 2.4 Keep a top-10 list in `progress.gd`, inserting a qualifying score on death; verify tests for order, the limit of 10, a zero score, the PLAYER default and reloading.
- [x] 2.5 Add `scripts/scoreboard.gd` with the arcade-style table and name field, shown on death; verify tests that typed R, E, Q and Space go into the name, Enter confirms, then R starts level 1, and check a screenshot at 1280×720.
- [x] 2.6 Leave a `TODO: online scoreboard` comment in `progress.gd` and a matching line in `README.md`; verify with `grep -rn "online scoreboard" scripts README.md`.

## 3. Several Giants

- [x] 3.1 Make `game.gd` run an array of Giants with far-from-start spawns, independent senses, catching by any, and end animations; verify tests for spawn distance, one-sees-one-does-not, door passing and catching by the second.
- [x] 3.2 Give each Giant its own footsteps and calls in `sound.gd`, and have the F3 view list each Giant; verify with a sound test at level 5.

## 4. Large mazes

- [x] 4.1 Make `maze.raycast` test only walls along the segment; verify it matches the all-walls result on random segments over several seeds with and without open arches, and record the timing at 41×41.

## 5. Integration

- [x] 5.1 Run all tests, then play levels 1, 5 and 16 natively and in the web build (a saved level can be edited in `progress.cfg`); verify smooth frame rate, the opening flight framing the whole maze, and report how long level 16 takes.
