# Tasks

## 1. Surfaces

- [x] 1.1 Apply stone textures with triplanar mapping to walls and floor, with credits and import settings; verify by screenshot and a web export

## 2. Archway

- [x] 2.1 Open a door as an archway where the player aims; verify by test that only the opening is passable and see-through and the wall is restored, and by screenshot
- [x] 2.2 Hide paint marks that would float in the opening and restore them on closing; verify by test

## 3. Giant model

- [x] 3.1 Load `models/giant.glb` when present, fitted to the Giant's height, with the placeholder as fallback; verify by test and with a temporary generated `.glb`
- [x] 3.2 Document the model requirements in `models/README.md` and verify the settings named there exist

## 4. Surroundings

- [x] 4.1 Show the daysky panorama as sky and landscape, with the floor ending at the maze; verify by screenshot and tests

- [x] 4.2 Give the outer wall the dark rock texture; verify by screenshot and tests

- [x] 4.3 Add the opening and escape flights; verify by test that the game waits, the camera never crosses a wall and ends in the right place, and by screenshot

- [x] 4.4 Play the alert animation on escape; verify by test both end animations

- [x] 4.5 Add the start screen; verify by test that it holds the game, Start, Enter and Space begin it, it does not return after R, and its text covers premise, movement and doors; and by screenshot

- [x] 4.6 Use the pillar of light model for the beacon and show items as pictures with their keys; verify by test that the pictures match the counts and the keys, and by screenshot
- [x] 4.7 Add a tool that renders the item pictures from the models, and verify the pictures exist and are not empty

## 5. Integration

- [x] 5.1 Verify all tests pass and both builds export
