# menu Specification

## Purpose

Defines how the player pauses the game and changes their own settings.

## Requirements

### Requirement: Pausing
Pressing Esc SHALL pause the game and show a menu, and pressing it again or choosing Resume SHALL continue where it left off. Nothing in the game SHALL move or make progress while paused.

#### Scenario: Pause and resume
- **WHEN** the player presses Esc during a game and later presses it again
- **THEN** the game stands still in between and then carries on

### Requirement: Pausing when play is interrupted
During play, the game SHALL pause by itself when its window loses focus, and in a browser also when the mouse is released.

#### Scenario: Switching away
- **WHEN** the player switches to another window during play
- **THEN** the game is paused

### Requirement: Settings
The pause menu SHALL let the player set the overall, effects and ambience volume, the mouse speed, the field of view and fullscreen. A change SHALL apply at once and SHALL still be in effect the next time the game is opened.

#### Scenario: Kept between runs
- **WHEN** the player changes a setting, closes the menu and later reopens the game
- **THEN** the setting is as the player left it

### Requirement: Pause menu actions
The pause menu SHALL offer to resume, to start a new run and, outside a browser, to quit the game. A new run SHALL begin at level 1 with a score of 0.

#### Scenario: New run
- **WHEN** the player chooses New run
- **THEN** level 1 starts with a score of 0

#### Scenario: In a browser
- **WHEN** the menu is shown in the web version
- **THEN** there is no quit button
