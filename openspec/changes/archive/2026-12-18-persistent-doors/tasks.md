# Tasks

## 1. Persistent doors

- [x] 1.1 In `scripts/doors.gd`, stop closing doors: remove the `close_arch` call, the `closed` signal and the door-erasing logic, and emit `passed_through` on every crossing in either direction. Verify with a test that walks through a door twice (there and back) and gets two `passed_through` emissions with `wall.open` still true and `remaining` unchanged.
- [x] 1.2 In `scripts/game.gd`, remove the `doors.closed` → `paint.set_hidden(false)` connection (and `Doors.closed` consumers, if any). Verify the project loads with no errors (`godot --headless` test run).
- [x] 1.3 Remove `MazeView.close_arch` and `_arches` cleanup if nothing else uses it; otherwise leave it. Verify with `grep` that no caller is left dangling and the tests pass.
- [x] 1.4 Update `tests/test_tools.gd`: rewrite `test_door_passes_closes_and_counts_down` and the "wall restored" part of `test_only_the_archway_is_open` to assert the door stays open; keep `test_door_stays_open_while_player_is_in_it`; add tests for: re-aiming at a placed door spends no door, the Giant cannot cross or catch through a placed door, and each crossing ends pursuit (`test_passing_a_door_ends_pursuit` for a second crossing). Verify the full test run passes.

## 2. Door model

- [x] 2.1 Copy `models/originals/stone_doorway_3k.glb` to `models/door.glb` and let Godot import it (remove the stray root `Stone_Doorway_3k*` files only if unused). Verify `load("res://models/door.glb")` instantiates in a headless run and note its bounds.
- [x] 2.2 In `scripts/maze_view.gd`, show the model in `_build_arch` in place of the procedural brick arch, scaled and positioned to fit the opening and wall, and freed on removal. Keep wall parts, collision and sight unchanged. Verify with tests that `raycast` and the player collision still use only the arch opening, and by screenshot that the model sits in the wall.
- [x] 2.3 Add a test that a placed door contains a node from the model, and that the game still runs if the model file is removed (fall back to the procedural arch). Verify the test run passes.

## 3. Player-facing text

- [x] 3.1 Update the magic doors paragraph in `scripts/start_screen.gd` to say a placed door stays open and can be reused. Verify with `tests/test_start_screen.gd` (extend if it checks the text) and by viewing the start screen.
- [x] 3.2 Update README/docs mentions of doors closing, if any (`grep -i door README.md models/README.md`). Verify no stale "closes" wording remains.

## 4. Integration check

- [x] 4.1 Play through manually: place a door, cross it, return through it, and confirm the archway persists, the count shows one fewer, and the Giant cannot follow through it. Run `openspec validate persistent-doors` and confirm it passes.
