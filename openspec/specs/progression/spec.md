# progression Specification

## Purpose

Defines how a run advances from level to level, how each level gets harder, and how a run ends and is kept.

## Requirements

### Requirement: Levels
A run SHALL start at level 1. Escaping SHALL lead to the next level, each with a newly generated maze and a full set of magic doors and beacons.

#### Scenario: Next level
- **WHEN** the player has escaped level 3 and continues
- **THEN** level 4 starts with a new maze, 3 doors and 3 beacons

### Requirement: Growing mazes
Level 1 SHALL be 15×15 cells. Each further level SHALL have about 15% more floor area than the one before, as a square maze with its side rounded to whole cells, up to 41×41.

#### Scenario: Sizes
- **WHEN** levels 1, 2, 5, 10 and 16 are started
- **THEN** their mazes are 15, 16, 20, 28 and 41 cells on a side

#### Scenario: Largest size
- **WHEN** a level above 16 is started
- **THEN** its maze is 41×41

### Requirement: More Giants
Levels 1 to 4 SHALL have one Giant, and one more SHALL be added at level 5 and at every fifth level after it.

#### Scenario: Counting Giants
- **WHEN** levels 4, 5 and 10 are started
- **THEN** they have 1, 2 and 3 Giants

### Requirement: Death ends the run
When the player dies, the next game SHALL be level 1.

#### Scenario: Caught at level 7
- **WHEN** the player is caught at level 7 and continues
- **THEN** level 1 starts with one Giant

### Requirement: Saved run
The level and score of the current run SHALL be kept when the game is closed. A level left unfinished SHALL start again with a new maze and 1000 points.

#### Scenario: Reopening
- **WHEN** the game is closed during level 4 and opened again
- **THEN** level 4 starts with a new maze and the score from the first three levels

#### Scenario: Closing after death
- **WHEN** the player dies and closes the game
- **THEN** it opens at level 1 with a score of 0
