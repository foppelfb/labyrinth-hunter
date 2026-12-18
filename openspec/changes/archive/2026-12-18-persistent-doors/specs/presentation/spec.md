# Spec Delta

## MODIFIED Requirements

### Requirement: Magic door archway
A used magic door SHALL appear as the stone doorway model in `models/door.glb`, fitted to the opening in the wall where the player aimed, and SHALL remain there for the rest of the game. Only the arch opening SHALL be passable and see-through, for the player and the Giant's sight alike.

#### Scenario: Opening a door
- **WHEN** the player uses a magic door on a wall
- **THEN** the doorway model appears in the wall, and the rest of that wall stays solid

#### Scenario: Closing
- **WHEN** the player has passed through the archway
- **THEN** the archway is not closed and the wall is not restored

### Requirement: Start screen
When the game is first opened, it SHALL show a start screen over the bird's-eye view of the maze that explains the premise, how to move, and how to use magic doors, including that a placed door stays open. Nothing SHALL move until the player starts. The start screen SHALL NOT appear again when the player begins a new maze.

#### Scenario: First launch
- **WHEN** the game is opened
- **THEN** the start screen is shown and the Giant and the player stay still

#### Scenario: Starting
- **WHEN** the player presses Start, Enter or Space
- **THEN** the start screen closes and the opening flight begins

#### Scenario: New maze
- **WHEN** the player presses R after a game
- **THEN** the opening flight begins without the start screen
