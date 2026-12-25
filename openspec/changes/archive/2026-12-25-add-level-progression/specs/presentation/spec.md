# Spec Delta

## MODIFIED Requirements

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

### Requirement: Giant end animations
When the game ends, every Giant SHALL stop walking: all play their alert animation if the player escaped. If the player was caught, the Giant that caught them plays its attack animation and the others their alert animation.

#### Scenario: Escaped
- **WHEN** the player reaches the exit
- **THEN** every Giant plays the alert animation

#### Scenario: Caught
- **WHEN** a Giant catches the player
- **THEN** that Giant plays the attack animation
