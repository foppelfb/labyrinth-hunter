# presentation Specification

## Purpose
Defines how the labyrinth, the magic doors and the Giant appear to the player.

## Requirements

### Requirement: Stone surfaces
Walls and floor SHALL show stone textures at the same scale regardless of the size of the surface.

#### Scenario: Walls of different length
- **WHEN** the player looks at two surfaces of different size
- **THEN** the stones on both are the same size

### Requirement: Magic door archway
A used magic door SHALL appear as the stone doorway model in `models/door.glb`, fitted to the opening in the wall where the player aimed, and SHALL remain there for the rest of the game. Only the arch opening SHALL be passable and see-through, for the player and the Giant's sight alike.

#### Scenario: Opening a door
- **WHEN** the player uses a magic door on a wall
- **THEN** the doorway model appears in the wall, and the rest of that wall stays solid

#### Scenario: Closing
- **WHEN** the player has passed through the archway
- **THEN** the archway is not closed and the wall is not restored

### Requirement: Replaceable Giant model
The game SHALL show the model in `models/giant.glb` as the Giant when that file exists, standing on the floor at the Giant's height, and SHALL show a placeholder otherwise. How the Giant moves and senses MUST NOT depend on the model.

#### Scenario: Model present
- **WHEN** a model file is present
- **THEN** the Giant is shown with that model, playing its walk and idle animations if it has them

#### Scenario: No model
- **WHEN** no model file is present
- **THEN** the placeholder is shown

### Requirement: Daylight surroundings
The game SHALL show a daytime sky above the maze and an open landscape around it.

#### Scenario: Looking out
- **WHEN** the player looks up or out of the exit
- **THEN** a daytime sky and the landscape around the maze are visible

### Requirement: Distinct outer wall
The outer wall of the maze SHALL look different from the inner walls, using dark rock.

#### Scenario: At the edge of the maze
- **WHEN** the player looks at the outer wall
- **THEN** it shows dark rock, and inner walls show brick

### Requirement: Giant end animations
When the game ends, every Giant SHALL stop walking: all play their alert animation if the player escaped. If the player was caught, the Giant that caught them plays its attack animation and the others their alert animation.

#### Scenario: Escaped
- **WHEN** the player reaches the exit
- **THEN** every Giant plays the alert animation

#### Scenario: Caught
- **WHEN** a Giant catches the player
- **THEN** that Giant plays the attack animation

### Requirement: Items shown as pictures
The game SHALL show the player's remaining magic doors and beacons as one picture of the item each, with the key that uses it beside them, instead of numbers.

#### Scenario: Items left
- **WHEN** the player has 3 doors and 2 beacons left
- **THEN** 3 door pictures with the key E and 2 beacon pictures with the key Q are shown

#### Scenario: Item used
- **WHEN** the player uses a door
- **THEN** one door picture disappears

### Requirement: Beacon model
The beacon SHALL appear at the exit as the pillar of light model, with its light reaching above the walls so that it can be seen from anywhere in the maze.

#### Scenario: Beacon lit
- **WHEN** the player lights a beacon
- **THEN** the pillar model stands at the exit with a beam of light above it

### Requirement: Start screen
When the game is first opened, it SHALL show a start screen over the bird's-eye view of the maze that explains the premise, how to move, how to use magic doors, including that a placed door stays open, and how levels and points work. Nothing SHALL move until the player starts. The start screen SHALL NOT appear when the player continues with a new maze, and SHALL appear again when a game over is left alone, as described in the scoreboard capability.

#### Scenario: First launch
- **WHEN** the game is opened
- **THEN** the start screen is shown and the Giant and the player stay still

#### Scenario: Starting
- **WHEN** the player presses Start, Enter or Space
- **THEN** the start screen closes and the opening flight begins

#### Scenario: New maze
- **WHEN** the player presses R after a game
- **THEN** the opening flight begins without the start screen

### Requirement: Opening flight
Each new game SHALL begin with an angled bird's-eye view of the whole maze, followed by the camera falling onto the player's start. The player and the Giant MUST NOT move until it arrives. The player SHALL be able to skip it.

#### Scenario: New game
- **WHEN** a new game begins
- **THEN** the maze is shown from above and the view falls onto the start, after which play begins

### Requirement: Escape flight
When the player escapes, the view SHALL rise from the player to an angled bird's-eye view of the whole maze.

#### Scenario: Reaching the exit
- **WHEN** the player reaches the exit
- **THEN** the camera zooms out until the whole maze is visible
