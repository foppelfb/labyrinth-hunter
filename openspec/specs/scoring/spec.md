# scoring Specification

## Purpose

Defines the points a level is worth, what lowers them, and how they add up to a run's score and a best score.

## Requirements

### Requirement: Level points
Each level SHALL start with 1000 points. Points MUST NOT fall below 0, and having none left MUST NOT stop the player from playing or using tools.

#### Scenario: Out of points
- **WHEN** the points have reached 0 and the player places a door
- **THEN** the door is placed and the points stay 0

### Requirement: Time costs points
25 points SHALL be lost for each full 10 seconds of play. Time on the start screen, in the opening flight and while paused MUST NOT count.

#### Scenario: Half a minute
- **WHEN** 35 seconds of play have passed
- **THEN** 75 points have been lost to time

#### Scenario: Paused
- **WHEN** the game is paused for a minute
- **THEN** no points are lost

### Requirement: Tools cost points
Placing a magic door SHALL cost 100 points and lighting a beacon SHALL cost 100 points. A refused use MUST NOT cost anything.

#### Scenario: Door placed
- **WHEN** the player places a door
- **THEN** 100 points are lost

#### Scenario: Refused
- **WHEN** the player tries to place a door with no wall in reach
- **THEN** no points are lost

### Requirement: Score
On escaping, the level's remaining points SHALL be added to the run's score. When the player dies, the score SHALL return to 0.

#### Scenario: Escaping
- **WHEN** the player with a score of 800 escapes with 650 points
- **THEN** the score is 1450

### Requirement: Best score
The highest score any run has reached SHALL be kept, including after the game is closed.

#### Scenario: Death after a good run
- **WHEN** a run with the highest score so far ends in death
- **THEN** the score becomes 0 and the best score is unchanged

### Requirement: Points are shown
During a level the game SHALL show the level, the points left and the score. When a level ends it SHALL also show the best score.

#### Scenario: Level finished
- **WHEN** the player escapes
- **THEN** the points earned, the new score and the best score are shown

### Requirement: Konami code
Typing up, up, down, down, left, right, left, right, B, A during play SHALL refill the doors and beacons and keep them from decreasing until the level ends. Each use SHALL still cost points, and entering the code MUST NOT give back points already spent.

#### Scenario: Unlimited tools
- **WHEN** the player types the code and then lights a beacon
- **THEN** the number of beacons stays full and 100 points are lost

#### Scenario: Next level
- **WHEN** the level ends after the code was entered
- **THEN** the next level's doors and beacons decrease as usual
