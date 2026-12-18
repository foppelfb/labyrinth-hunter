# game-outcome Specification

## Purpose
Defines how a game of Labyrinth Hunter starts and how the player wins or loses it.

## Requirements

### Requirement: Game start
Each game SHALL start with the player at the end of the maze opposite the exit.

#### Scenario: Start position
- **WHEN** a new game starts
- **THEN** the player stands at the start, with the exit at the other end

### Requirement: Winning
The player SHALL win by reaching the exit.

#### Scenario: Reaching the exit
- **WHEN** the living player reaches the exit
- **THEN** the game ends as won

### Requirement: Losing
The player SHALL die if the Giant catches them.

#### Scenario: Caught
- **WHEN** the Giant catches the player
- **THEN** the player is dead and the game ends as lost
