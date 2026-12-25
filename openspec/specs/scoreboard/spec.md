# scoreboard Specification

## Purpose

Defines the arcade-style table of the best runs, shown when a run ends, and how the player puts a name on it.

## Requirements

### Requirement: Scoreboard after death
When the player dies, the game SHALL show an arcade-style scoreboard of the 10 highest run scores, online when it can be reached and otherwise from this computer, each with rank, name, score and the level reached.

#### Scenario: Dying
- **WHEN** a Giant catches the player
- **THEN** the scoreboard is shown, ordered from the highest score down

#### Scenario: Online board
- **WHEN** the run has been sent and the service answers
- **THEN** the online top 10 is shown, with this run highlighted if it is on it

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
The start screen SHALL alternate on its own between the directions (20 seconds) and the leaderboard (8 seconds), beginning with the directions. The leaderboard SHALL be the online one when it can be reached. Starting the game MUST work from either.

#### Scenario: Waiting
- **WHEN** the start screen has shown the directions for 20 seconds
- **THEN** the leaderboard is shown, and 8 seconds later the directions again

#### Scenario: Online board
- **WHEN** the start screen is shown and the service answers
- **THEN** the leaderboard page lists the online top 10 and says it is online

### Requirement: Return to the start screen
After a death, the game SHALL return to the start screen once 15 seconds have passed with no key press or click. R SHALL still start a new run at once.

#### Scenario: Left alone
- **WHEN** the scoreboard has been up for 15 seconds without input
- **THEN** the start screen is shown

#### Scenario: Still typing
- **WHEN** the player is typing a name
- **THEN** each key press starts the 15 seconds again

### Requirement: Declining to be recorded
The name entry screen SHALL offer to not record the run. Choosing it SHALL remove the run from the local leaderboard, send nothing online and end name entry. The personal best score SHALL be kept.

#### Scenario: Declined
- **WHEN** the player chooses not to record the run
- **THEN** it is on no leaderboard, any entry it pushed off the local board is back, and R starts a new run

#### Scenario: Best score
- **WHEN** a declined run had the highest score so far
- **THEN** the best score still shows it
