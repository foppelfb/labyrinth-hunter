# giant Specification

## Purpose
Defines the Giant that hunts the player: its size, where it starts, how it senses the player and how it pursues.

## Requirements

### Requirement: Visible above the walls
The Giant SHALL be much taller than the maze walls, so that the player can see it from a distance.

#### Scenario: Giant far away
- **WHEN** the player looks toward the distant Giant and only walls lower than it are in between
- **THEN** the player sees the part of the Giant above the walls

### Requirement: Starts at the exit and searches
Each level's first Giant SHALL start at the exit end of the maze and walk through the maze to find the player. A Giant SHALL NOT pass through or over walls, and SHALL NOT know the player's position unless its senses reveal it.

#### Scenario: Game begins
- **WHEN** a new game starts
- **THEN** the first Giant is at the exit end and begins walking to find the player

### Requirement: Listening pause
When the Giant's trail goes cold, it SHALL stop for a short time to look and listen before searching on. Its senses SHALL stay active, and detecting the player SHALL end the pause at once.

#### Scenario: Trail goes cold
- **WHEN** the Giant reaches the last thing it sensed and finds nothing
- **THEN** it stands still for a few seconds and then continues searching

#### Scenario: Detected during the pause
- **WHEN** the Giant senses the player while pausing
- **THEN** it moves toward the player at once

### Requirement: Sight
The Giant SHALL see the player when no wall blocks the line from its eyes to the player, taking its height into account.

#### Scenario: Unobstructed line
- **WHEN** the line from the Giant's eyes to the player is clear
- **THEN** the Giant detects the player and pursues

#### Scenario: Hidden behind a wall
- **WHEN** a wall blocks that line
- **THEN** the Giant does not see the player

### Requirement: Hearing and smell
The Giant SHALL detect the player by sound and by smell, including when it cannot see the player, and SHALL move toward what it detects.

#### Scenario: Heard out of sight
- **WHEN** the player is out of sight and makes a sound the Giant can hear
- **THEN** the Giant moves toward the sound

#### Scenario: Smelled out of sight
- **WHEN** the player is out of sight and the Giant picks up the player's smell
- **THEN** the Giant follows it

### Requirement: Losing the player
Once the Giant has found the player, its direct pursuit SHALL end only when the player leaves its sight or passes through a magic door, including each later crossing of a door already placed. It can then find the player again through any of its senses.

#### Scenario: Out of sight
- **WHEN** a pursued player leaves the Giant's sight
- **THEN** direct pursuit ends and the Giant continues to search

#### Scenario: Through a door
- **WHEN** a pursued player passes through a magic door
- **THEN** direct pursuit ends and the Giant must detect the player anew

#### Scenario: Through a door again
- **WHEN** a pursued player passes through a door that was placed earlier
- **THEN** direct pursuit ends and the Giant must detect the player anew

### Requirement: Speed
The Giant SHALL move faster than the player walks and slower than the player runs.

#### Scenario: Player walks away
- **WHEN** the Giant pursues a walking player along a straight corridor
- **THEN** the distance between them shrinks

#### Scenario: Player runs away
- **WHEN** the Giant pursues a running player along a straight corridor
- **THEN** the distance between them grows

### Requirement: Movement noise
Running SHALL be audible to the Giant from farther away than walking. A player standing still SHALL make no movement noise.

#### Scenario: Running and walking at the same distance
- **WHEN** the player is out of sight, beyond the walking noise range but within the running noise range
- **THEN** the Giant hears the player only if the player runs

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
