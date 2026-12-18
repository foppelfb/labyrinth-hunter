# Proposal

## Why

A magic door currently closes as soon as the player has passed through, so each of the 3 doors buys exactly one crossing. Once placed, a door is a valuable shortcut that the player has paid for; it should stay, so the player can use it again later (to flee back, to cut across a known route, or to escape the Giant a second time).

## What Changes

- A placed magic door stays open for the rest of the game instead of closing after the player passes through.
- The player can walk through a placed door any number of times, in either direction.
- Placing a door still costs one door from the player's supply; a placed door is never refunded.
- The Giant still cannot walk through a magic door, but can see through the archway (unchanged).
- The placed door is shown with the stone doorway model (`models/door.glb`, taken from `models/originals/stone_doorway_3k.glb`) instead of the procedural stone arch, scaled to fit the opening in the wall.
- Each time the player crosses a placed door while pursued, the Giant's direct pursuit ends (unchanged rule, now applies to every crossing).
- **BREAKING**: the "doors close behind the player" behavior is removed; the maze no longer has exactly one path once a door is placed (the single-path rule already applies only "when no magic door is used").

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `player-tools`: a door no longer closes after use; it persists and can be reused. The "Doors close behind the player" requirement is replaced.
- `presentation`: the archway stays in the wall once placed; the "Closing" scenario is removed.
- `giant`: pursuit ends on every crossing of a placed door, and the Giant cannot walk through it.

## Impact

- `scripts/doors.gd`: stop closing doors; keep tracking placed doors for crossing detection; remove `closed` handling.
- `scripts/game.gd`: drop the `closed` → `paint.set_hidden(false)` connection.
- `models/door.glb` (new, copied from the 3k original so Godot imports it); `scripts/maze_view.gd` swaps the procedural arch visuals for the model. Wall parts, collision and sight stay as the arch shape.
- `scripts/maze_view.gd`, `scripts/maze.gd`: `close_arch` no longer called from gameplay; wall `open` state is permanent.
- `scripts/start_screen.gd`: help text should say doors stay open.
- `tests/test_tools.gd`: tests that expect closing must be rewritten.
- Out of scope: Giant using doors, picking up/removing doors, saving doors between games ("future" means later in the same game).
