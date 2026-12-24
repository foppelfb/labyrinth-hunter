# Proposal

## Why

Publishing the game to a store needs basics it lacked: Esc only freed the mouse while the Giant kept hunting, nothing was adjustable, and there was no way to add sound.

## What Changes

- Esc pauses the game and opens a menu: resume, settings, new maze, quit.
- Volume, mouse speed, field of view and fullscreen are adjustable and kept between runs.
- Sound hooks: audio files dropped into `audio/` play at the matching moments. No audio files are included.

## Capabilities

### New Capabilities

- `menu`: pausing and the player's settings.
- `sound`: which moments have sounds and where they come from.

### Modified Capabilities

None.

## Impact

- New `scripts/pause_menu.gd`, `scripts/settings.gd`, `scripts/sound.gd`, `audio/README.md`, `tests/test_menu.gd`.
- `scripts/game.gd`, `scripts/player.gd`, `scripts/start_screen.gd`, `README.md`, `tests/run_tests.gd`.
- Out of scope: the audio files themselves, gamepad support, hiding the debug view.
