# Spec Delta

## MODIFIED Requirements

### Requirement: Starts at the exit and searches
Each level's first Giant SHALL start at the exit end of the maze and walk through the maze to find the player. A Giant SHALL NOT pass through or over walls, and SHALL NOT know the player's position unless its senses reveal it.

#### Scenario: Game begins
- **WHEN** a new game starts
- **THEN** the first Giant is at the exit end and begins walking to find the player

## ADDED Requirements

### Requirement: Additional Giants
Each additional Giant SHALL start at a random place in the maze that is a long walk from the player's start. Every Giant SHALL sense, search and pursue on its own, and any of them SHALL be able to catch the player.

#### Scenario: Second Giant
- **WHEN** a level with two Giants starts
- **THEN** the second stands at a random place far from the player

#### Scenario: One sees, one does not
- **WHEN** one Giant sees the player and another cannot sense the player
- **THEN** only the first pursues

#### Scenario: Through a door
- **WHEN** the player passes through a magic door while pursued by two Giants
- **THEN** both lose direct pursuit
