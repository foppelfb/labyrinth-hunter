# scoreboard Specification

## Purpose

Defines the arcade-style table of the best runs, shown when a run ends, and how the player puts a name on it.

## Requirements

### Requirement: Scoreboard after death
When the player dies, the game SHALL show an arcade-style scoreboard of the 10 highest run scores, each with rank, name, score and the level reached.

#### Scenario: Dying
- **WHEN** a Giant catches the player
- **THEN** the scoreboard is shown, ordered from the highest score down

### Requirement: Entering a name
When the run's score is above 0 and among the 10 highest, the player SHALL be able to type a name of up to 10 characters for that entry and confirm it with Enter. Typing MUST NOT trigger game keys.

#### Scenario: High score
- **WHEN** the player dies with a score that makes the board and types a name containing R
- **THEN** the R appears in the name and no new game starts until the name is confirmed

#### Scenario: Not high enough
- **WHEN** the player dies with a score that does not make the board
- **THEN** the board is shown without a name field

#### Scenario: No name given
- **WHEN** the player confirms an empty name
- **THEN** the entry is named PLAYER

### Requirement: Kept scoreboard
The scoreboard SHALL be kept on this computer between runs of the game. A score that makes it SHALL be kept even if the game is closed before a name is confirmed.

#### Scenario: Closed during entry
- **WHEN** the game is closed while the name field is open
- **THEN** the score is on the board under the name PLAYER

### Requirement: Leaderboard on the start screen
The start screen SHALL alternate on its own between the directions (20 seconds) and the leaderboard (8 seconds), beginning with the directions. Starting the game MUST work from either.

#### Scenario: Waiting
- **WHEN** the start screen has shown the directions for 20 seconds
- **THEN** the leaderboard is shown, and 8 seconds later the directions again

### Requirement: Return to the start screen
After a death, the game SHALL return to the start screen once 15 seconds have passed with no key press or click. R SHALL still start a new run at once.

#### Scenario: Left alone
- **WHEN** the scoreboard has been up for 15 seconds without input
- **THEN** the start screen is shown

#### Scenario: Still typing
- **WHEN** the player is typing a name
- **THEN** each key press starts the 15 seconds again
