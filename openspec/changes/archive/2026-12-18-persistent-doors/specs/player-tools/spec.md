# Spec Delta

## MODIFIED Requirements

### Requirement: Three magic doors
The player SHALL start each game with 3 magic doors. Placing one on a wall SHALL use it up and make that wall passable through an archway for the rest of the game.

#### Scenario: Using a door
- **WHEN** the player with at least one door uses it on a wall
- **THEN** the player can pass through that wall and the door count drops by one

#### Scenario: No doors left
- **WHEN** the player with no doors tries to use one
- **THEN** the wall stays impassable

#### Scenario: Aiming at a placed door
- **WHEN** the player uses a door on a wall that already has a placed door
- **THEN** no door is placed and none is used up

## REMOVED Requirements

### Requirement: Doors close behind the player
**Reason**: Placed doors now persist so the player can reuse them.
**Migration**: See the added requirements "Doors stay open" and "Giant cannot use doors".

## ADDED Requirements

### Requirement: Doors stay open
A placed magic door SHALL remain open for the rest of the game, and the player SHALL be able to pass through it any number of times, in either direction.

#### Scenario: Passing through twice
- **WHEN** the player has passed through a placed door and later walks back through it
- **THEN** the player passes through again and the door count does not change

#### Scenario: Far away
- **WHEN** the player leaves a placed door and returns much later
- **THEN** the door is still open

### Requirement: Giant cannot use doors
The Giant MUST NOT be able to pass through a placed magic door, and a placed door MUST NOT let the Giant catch the player through the wall.

#### Scenario: Giant beside a door
- **WHEN** the Giant stands on one side of a placed door and the player on the other
- **THEN** the Giant does not cross and does not catch the player through the archway
