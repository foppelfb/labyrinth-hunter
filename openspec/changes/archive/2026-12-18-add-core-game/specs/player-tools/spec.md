# Spec Delta

## Purpose

Defines the two tools the player has for finding the way and escaping the Giant: paint brush, magic doors and exit beacon.

## ADDED Requirements

### Requirement: Painting marks
The player SHALL be able to paint marks on walls and on the floor with a paint brush, and the marks SHALL remain for the rest of the game.

#### Scenario: Returning to a mark
- **WHEN** the player paints a wall or floor and later returns
- **THEN** the mark is still there

### Requirement: Three magic doors
The player SHALL start each game with 3 magic doors, each usable once to pass through a wall.

#### Scenario: Using a door
- **WHEN** the player with at least one door uses it on a wall
- **THEN** the player can pass through that wall and the door count drops by one

#### Scenario: No doors left
- **WHEN** the player with no doors tries to use one
- **THEN** the wall stays impassable

### Requirement: Doors close behind the player
A magic door SHALL close once the player has passed through, leaving the wall as before. The Giant MUST NOT be able to use a magic door.

#### Scenario: After passing through
- **WHEN** the player has passed through a magic door
- **THEN** the wall is solid again for both the player and the Giant

### Requirement: Outer wall is closed to doors
A magic door MUST NOT allow the player to pass through the outer wall of the maze.

#### Scenario: Door on the outer wall
- **WHEN** the player tries to use a door on the outer wall
- **THEN** the door is not placed and is not used up

### Requirement: Paint has no smell
Painted marks MUST NOT help the Giant detect the player.

#### Scenario: Marks near the Giant
- **WHEN** the Giant passes a painted mark while the player is beyond the reach of its senses
- **THEN** the Giant's behavior does not change

### Requirement: Exit beacon
The player SHALL start each game with 3 beacons. Using one SHALL show a pillar of light at the exit, visible above the walls from anywhere in the maze, for 8 seconds.

#### Scenario: Using a beacon
- **WHEN** the player with at least one beacon uses it
- **THEN** a pillar of light stands at the exit, the beacon count drops by one, and the pillar disappears after 8 seconds

#### Scenario: Already lit
- **WHEN** the player uses a beacon while the pillar is showing
- **THEN** no beacon is used up

#### Scenario: No beacons left
- **WHEN** the player with no beacons tries to use one
- **THEN** no pillar appears

### Requirement: Beacon does not affect the Giant
The beacon MUST NOT help the Giant detect the player.

#### Scenario: Beacon lit
- **WHEN** a beacon is lit while the player is beyond the reach of the Giant's senses
- **THEN** the Giant's behavior does not change
