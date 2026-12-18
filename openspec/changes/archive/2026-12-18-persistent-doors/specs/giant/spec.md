# Spec Delta

## MODIFIED Requirements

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
