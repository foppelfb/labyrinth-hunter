# Proposal

## Why

Labyrinth Hunter is a new first-person 3D game: find the way out of a random maze while a giant, visible above the walls, searches for you. This change defines the first playable core, so that design and implementation have an agreed target.

## What Changes

- A randomly generated maze with one exit and one correct path to it, explored in first person, with walls too high for the player to see over.
- A Giant, much taller than the walls, that starts at the exit, searches for the player by sight, sound and smell, and kills the player on catching them.
- Walking and running: the Giant is faster than a walking player and slower than a running one, and running is louder.
- Two player tools: a paint brush for marking walls and floor, and 3 single-use magic doors for passing through walls, which close behind the player and cannot be used by the Giant. Paint has no smell.
- A third tool: 3 beacons, each showing a pillar of light at the exit for 8 seconds. The Giant ignores it.
- Winning by reaching the exit, losing by being caught.

The concept sheet `giant.png` lists only sound and smell; sight is added by this proposal.

## Capabilities

### New Capabilities
- `maze`: generation and layout of the maze, and the player's first-person view of it
- `giant`: the Giant's size, movement, senses and pursuit
- `player-tools`: the paint brush, the magic doors and the exit beacon
- `game-outcome`: how a game starts, is won and is lost

### Modified Capabilities

None.

## Impact

A new project with no existing code. Built with Godot 4 and GDScript for desktop and web.

## Open Questions

- How far each sense reaches, and the exact speeds (tuned in playtests).
- What the player can do with no doors left and the Giant blocking the only path (to be checked in playtests).
