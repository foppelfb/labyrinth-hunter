# Design

## Context

`scripts/doors.gd` keeps a list of open doors. `use()` calls `maze_view.open_arch()` (marks `wall.open`, builds arch parts that `maze.raycast` and the player's collision use) and `update()` tracks each door's crossing and calls `close_arch()` once the player is past and clear. The Giant navigates by the cell graph (`maze.cell_of`, `linked`, `route`), which doors never change, so it cannot walk through an arch; it sees through it via `maze.raycast`. `_caught()` also uses `linked`, so a door never lets the Giant catch the player through the wall. See proposal.md for motivation.

## Goals / Non-Goals

**Goals:**
- A placed door stays open for the whole game and every crossing is detected.
- Giant behavior toward doors stays as is (no walking through, sight passes).

**Non-Goals:**
- Giant using doors, removing or relocating a door, or saving doors across games.

## Decisions

- **Stop closing; keep the door record.** `update()` keeps detecting crossings but never calls `close_arch()` or removes the entry. Alternative: remove the entry and detect crossings elsewhere; rejected as more code for no gain.
- **Crossing detection per crossing, not once.** Replace the `side`/`passed` state with: inside the arch span and near the plane, a sign change of the offset along the wall's thin axis emits `passed_through`. `last` is updated every frame. This is the existing sign-change test minus the "was it on the far side of the start" check, so walking back through emits again.
- **Pursuit ends on every crossing.** Keeps the existing `passed_through → giant.brain.lose_player` wiring. Alternative: only the first crossing of each door; rejected because it would make a reused door pointless as an escape. Cost is the finite supply of 3 doors.
- **Drop `closed` signal and `close_arch` call from gameplay.** `paint.set_hidden(false)` is no longer reachable; marks inside an arch stay hidden. `MazeView.close_arch` is kept only if tests or `maze.gd` still need it, otherwise removed.
- **Door model replaces the procedural arch visuals.** Copy `models/originals/stone_doorway_3k.glb` to `models/door.glb` (the originals folder is `.gdignore`d, so Godot cannot import it from there). In `MazeView._build_arch`, instance the model instead of the brick boxes and jamb ring; scale it so its opening matches `ARCH_RADIUS`/`ARCH_SPRING` and its depth fills the wall thickness, and stand it on the floor using its bounds (as `beacon.gd` does). The wall parts, collision shapes and sight blocking stay as they are, so gameplay is unchanged. Alternative: the model fills only the opening inside the procedural arch; rejected by the user. If the model's opening differs from the arch shape, change `ARCH_*` to match the model rather than stretching it. The model has 4 large 3k textures; check load time and size.
- **Placement unchanged.** `use()` already refuses a wall with `wall.open` ("There is already a door here") without spending a door, which covers re-aiming at a placed door.

## Risks / Trade-offs

- [Doors make the maze shortcut-able for good, weakening difficulty] → Supply stays at 3; `door_count` remains configurable in `GameConfig`.
- [Two doors in a row could open a wide gap for the player in neighbouring walls] → Existing arch placement already clamps clear of neighbouring walls; add a test with adjacent doors.
- [Repeated crossing makes pursuit-reset spammable at one door] → Accepted; the Giant re-detects by senses, and a door near the Giant is risky.
- [The model's doorway may not fit the 0.9 m radius, 1.8 m spring opening, or may be thicker than the 0.3 m wall] → Measure its bounds first; scale uniformly, and adjust `ARCH_*` constants if needed, keeping the opening passable for the 0.35 m player radius.
- [Existing tests assert closing] → Rewrite them to assert persistence.
