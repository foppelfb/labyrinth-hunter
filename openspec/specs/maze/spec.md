# maze Specification

## Purpose
Defines the randomly generated maze the player must escape and how the player sees it.

## Requirements

### Requirement: Random maze
The game SHALL generate the maze randomly for each new game.

#### Scenario: New game
- **WHEN** the player starts a new game
- **THEN** a newly generated maze is presented

### Requirement: Single exit
The maze SHALL have exactly one exit, reachable from the player's start without a magic door. The start and the exit SHALL be at opposite ends of the maze.

#### Scenario: Generated layout
- **WHEN** a maze is generated
- **THEN** every part of it, including the exit, can be reached from the start

### Requirement: Varied layouts
Mazes SHALL differ in character from game to game: they SHALL use different generation styles, MAY contain circular routes, and MAY contain open rooms.

#### Scenario: Several games
- **WHEN** many mazes are generated
- **THEN** different styles occur, routes can loop back, and the number of open rooms varies

### Requirement: First-person exploration
The player SHALL explore the maze by walking through it in a 3D first-person view.

#### Scenario: Walking into a wall
- **WHEN** the player walks against a wall
- **THEN** the player does not pass through it

### Requirement: Walls block the player's view
Maze walls MUST be too high for the player to see over.

#### Scenario: Looking toward another corridor
- **WHEN** a wall stands between the player and another corridor
- **THEN** the player cannot see into that corridor

### Requirement: Walking and running
The player SHALL be able to walk and to run. Running SHALL be faster than walking.

#### Scenario: Running
- **WHEN** the player runs
- **THEN** the player moves faster than when walking
