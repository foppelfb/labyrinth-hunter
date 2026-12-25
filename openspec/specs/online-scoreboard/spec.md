# online-scoreboard Specification

## Purpose

Defines the leaderboard shared by all players: which runs are sent to it, what the service accepts and returns, and how the game behaves without it.

## Requirements

### Requirement: Submitting a run
The game SHALL send a run's name, score and level to the online leaderboard once, and only when the player confirms the name with Enter. A run that is declined or left unconfirmed MUST NOT be sent.

#### Scenario: Name confirmed
- **WHEN** the player confirms a name for a finished run
- **THEN** that run appears on the online leaderboard under that name

#### Scenario: Left alone
- **WHEN** the game returns to the start screen before a name was confirmed
- **THEN** nothing is sent, and the run stays on the local board as PLAYER

### Requirement: Konami runs stay local
A run in which the Konami code was entered at any level MUST NOT be sent, including after the game was closed and reopened during that run.

#### Scenario: Code used earlier
- **WHEN** the player used the code at level 2, reopened the game and died at level 4
- **THEN** the run is on the local board only

#### Scenario: Next run
- **WHEN** a new run is started after such a run and the code is not used
- **THEN** that run is sent

### Requirement: Accepted submissions
The service SHALL accept a run only if its name is 1 to 10 printable characters, its level is at least 1, and its score is above 0, a multiple of 25 and at most 1000 for each level before the one reached. Anything else MUST be refused and not stored.

#### Scenario: Impossible score
- **WHEN** a run claims level 3 with a score of 5000
- **THEN** it is refused

#### Scenario: Sent twice
- **WHEN** the same run is submitted a second time
- **THEN** the board holds it once

### Requirement: Submission limit
The service SHALL refuse further submissions from an address that has had 10 accepted within 10 minutes.

#### Scenario: Flooding
- **WHEN** an 11th submission arrives from that address within 10 minutes
- **THEN** it is refused and not stored

### Requirement: Recording addresses
The service SHALL record a player's IP address only when it accepts a score, and only to prevent manipulation. A read or a refused submission MUST NOT record it. The recorded address SHALL be deleted after 7 days, or sooner when its entry is deleted.

#### Scenario: Refused submission
- **WHEN** a submission is refused
- **THEN** nothing about the address is stored

#### Scenario: Seven days later
- **WHEN** 7 days have passed since a score was accepted
- **THEN** the entry remains and its address is gone

### Requirement: Reading the board
The service SHALL return the 10 highest entries with name, score and level, highest first and the earlier of equal scores first. It SHALL be readable from the game wherever the game is hosted.

#### Scenario: Web build on another host
- **WHEN** the game on itch.io asks for the board
- **THEN** the browser allows the answer to be read

### Requirement: Playing without the service
The service being slow, unreachable or answering with an error MUST NOT delay or block play. The game SHALL then show the local board and say that the online one could not be reached.

#### Scenario: Offline
- **WHEN** the player dies without a network connection
- **THEN** the local board is shown, a name can be entered and R starts a new run

### Requirement: Publishing and retention are announced
While the name field is shown for a run that will be sent, the game SHALL say that name and score are published and kept until removed or pushed out of the best 1000, and that the IP address is recorded only when a score is accepted, only to prevent manipulation, and deleted after 7 days.

#### Scenario: Entering a name
- **WHEN** the name field is shown for a run that will be sent
- **THEN** the notice is visible before the name is confirmed

#### Scenario: Local run
- **WHEN** the run stays local
- **THEN** no notice is shown
