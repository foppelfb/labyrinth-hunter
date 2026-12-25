# Spec Delta

## REMOVED Requirements

### Requirement: Menu choices
**Reason**: Starting a fresh maze in the middle of a run would reset the level's points for free.
**Migration**: Use "New run", described in "Pause menu actions".

## ADDED Requirements

### Requirement: Pause menu actions
The pause menu SHALL offer to resume, to start a new run and, outside a browser, to quit the game. A new run SHALL begin at level 1 with a score of 0.

#### Scenario: New run
- **WHEN** the player chooses New run
- **THEN** level 1 starts with a score of 0

#### Scenario: In a browser
- **WHEN** the menu is shown in the web version
- **THEN** there is no quit button
