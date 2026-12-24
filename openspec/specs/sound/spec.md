# sound Specification

## Purpose

Defines which moments in the game have sounds and where they are heard from.

## Requirements

### Requirement: Optional sound files
Each sound SHALL play from a file in `audio/` named for it, when that file exists. A missing file MUST NOT cause an error or change how the game behaves.

#### Scenario: No file
- **WHEN** a moment with a sound occurs and there is no file for it
- **THEN** the game carries on silently

### Requirement: Moments with sounds
The game SHALL have sounds for: ambience, the player's walking and running steps, the Giant's steps, the Giant catching sight of the player, the Giant's attack, being caught, escaping, a magic door opening, passing through a door, lighting a beacon, painting, and a tool that cannot be used.

#### Scenario: Lighting a beacon
- **WHEN** the player lights a beacon
- **THEN** the beacon sound plays

### Requirement: The Giant is heard from where he is
The Giant's steps, alert and attack SHALL come from the Giant's position.

#### Scenario: Giant to one side
- **WHEN** the Giant walks to the player's left
- **THEN** his steps are heard from the left

### Requirement: Sound does not affect the Giant
Playing or muting sounds MUST NOT change what the Giant senses.

#### Scenario: Muted
- **WHEN** the volume is zero and the player runs
- **THEN** the Giant hears the player as before
