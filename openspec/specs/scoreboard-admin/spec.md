# scoreboard-admin Specification

## Purpose

Defines how the owner of the online leaderboard signs in and removes or corrects entries that should not be public.

## Requirements

### Requirement: Signing in
The admin page SHALL show and change nothing until the admin password has been entered. After 5 wrong passwords from an address within 15 minutes, further attempts from it SHALL be refused for the rest of that time.

#### Scenario: Not signed in
- **WHEN** someone opens the admin page or sends a change without being signed in
- **THEN** no entries are shown and nothing is changed

#### Scenario: Guessing
- **WHEN** a sixth attempt follows five wrong passwords
- **THEN** it is refused even if the password is right

### Requirement: Moderating entries
A signed-in admin SHALL be able to list all stored entries, with the IP address while it is still kept, rename an entry and delete an entry. A change SHALL show on the public board at once. A change MUST only be accepted from the admin page itself.

#### Scenario: Offensive name
- **WHEN** the admin deletes an entry
- **THEN** it is gone from the public board and the next entry moves up

#### Scenario: Forged request
- **WHEN** another website makes the admin's browser send a delete request
- **THEN** nothing is deleted

### Requirement: Names shown as text
Names SHALL be displayed as plain text and MUST NOT be interpreted as markup or script, on the admin page and in the game.

#### Scenario: Markup in a name
- **WHEN** an entry is named `<b>x</b>`
- **THEN** those characters are shown as typed
