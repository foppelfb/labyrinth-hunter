# Spec Delta

## MODIFIED Requirements

### Requirement: Scoreboard after death
When the player dies, the game SHALL show an arcade-style scoreboard of the 10 highest run scores, online when it can be reached and otherwise from this computer, each with rank, name, score and the level reached.

#### Scenario: Dying
- **WHEN** a Giant catches the player
- **THEN** the scoreboard is shown, ordered from the highest score down

#### Scenario: Online board
- **WHEN** the run has been sent and the service answers
- **THEN** the online top 10 is shown, with this run highlighted if it is on it

### Requirement: Leaderboard on the start screen
The start screen SHALL alternate on its own between the directions (20 seconds) and the leaderboard (8 seconds), beginning with the directions. The leaderboard SHALL be the online one when it can be reached. Starting the game MUST work from either.

#### Scenario: Waiting
- **WHEN** the start screen has shown the directions for 20 seconds
- **THEN** the leaderboard is shown, and 8 seconds later the directions again

#### Scenario: Online board
- **WHEN** the start screen is shown and the service answers
- **THEN** the leaderboard page lists the online top 10 and says it is online

## ADDED Requirements

### Requirement: Declining to be recorded
The name entry screen SHALL offer to not record the run. Choosing it SHALL remove the run from the local leaderboard, send nothing online and end name entry. The personal best score SHALL be kept.

#### Scenario: Declined
- **WHEN** the player chooses not to record the run
- **THEN** it is on no leaderboard, any entry it pushed off the local board is back, and R starts a new run

#### Scenario: Best score
- **WHEN** a declined run had the highest score so far
- **THEN** the best score still shows it
