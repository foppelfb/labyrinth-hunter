# Proposal

## Why

The core game uses flat grey boxes. Stone surfaces, a real archway and a slot for a proper Giant model let the game's look be judged and improved without further code changes.

## What Changes

- Stone textures on walls and floor.
- A daytime sky and landscape around the maze.
- A start screen with the premise and instructions.
- A bird's-eye flight down to the start, and back up after escaping.
- A magic door opens as a stone archway instead of removing the whole wall segment.
- The Giant uses `models/giant.glb` when present, and keeps the placeholder otherwise.

## Capabilities

### New Capabilities
- `presentation`: how walls, floor, magic doors and the Giant look

### Modified Capabilities

None.

## Impact

Builds on `add-core-game`. Adds CC0 textures to the repository and increases the web download. Creating the Giant model itself is out of scope.
