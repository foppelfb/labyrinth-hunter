# Tasks

## 1. Project setup

- [x] 1.1 Install Godot 4 (standard, without .NET) and its export templates, and verify `godot --version` or the editor shows the matching template version
- [x] 1.2 Create the Godot project in the repository root with GDScript and the Compatibility renderer, and verify it opens and runs an empty 3D scene
- [x] 1.3 Add a headless test runner script and a README with the run and test commands, and verify a sample test passes and a failing one exits non-zero
- [x] 1.4 Add desktop and web export presets, document them in the README, and verify both builds start

## 2. Maze

- [x] 2.1 Generate the grid maze by randomized depth-first search from a stored seed, with start and exit on opposite edges; verify by test that every cell is reachable, the maze is a tree and the same seed repeats it
- [x] 2.2 Build walls, floor and collision from the grid using adjustable cell width and wall height; verify in game that walls are closed and cannot be seen over
- [x] 2.3 Verify the web build of a 15 x 15 maze runs smoothly in Chrome and Safari, and note the frame rate in the README

## 3. Player and game outcome

- [x] 3.1 Add the first-person controller with mouse look, walking and running; verify running is faster and walls stop the player, on desktop and web
- [x] 3.2 Add game start, winning at the exit and a new random maze on restart; verify by playing to the exit twice
- [x] 3.3 Document the controls in the README and verify each listed control works

## 4. Giant movement and sight

- [x] 4.1 Add a placeholder Giant with 13 m eye height that starts at the exit and walks the cell graph; verify by test that its paths never cross a wall
- [x] 4.2 Add sight by ray casts to the player; verify by test a clear line, a blocked line and a view over a wall from close range
- [x] 4.3 Add the search, investigate and pursue states, with speed between walk and run; verify by test each transition and that leaving sight ends pursuit
- [x] 4.4 End the game as lost when the Giant catches the player; verify in game
- [x] 4.6 Stop to listen for a few seconds when a trail goes cold; verify by test that the Giant pauses, moves on, and breaks off when it senses the player
- [x] 4.5 Play the first prototype and check the Giant shows over the walls often enough; record the chosen wall height and speeds in design.md

## 5. Hearing and smell

- [x] 5.1 Emit noise for walking and running and none when standing still; verify by test that a distance between the two ranges hears only running
- [x] 5.2 Add the fading scent trail and let the Giant follow it; verify by test that it moves toward fresher scent and ignores faded scent
- [x] 5.3 Add an on-screen debug view of Giant state, noise and scent, off by default, and verify it matches behavior in game

## 6. Paint brush

- [x] 6.1 Paint marks on walls and floor as quads batched with `MultiMesh`; verify marks stay after leaving and returning, on desktop and web
- [x] 6.2 Verify by test that painted marks do not change the Giant's behavior

## 7. Magic doors

- [x] 7.1 Let the player open a door in an inner wall with a count of 3 shown on screen; verify by test the count drops and nothing happens at zero or on the outer wall
- [x] 7.2 Close the door once the player is through and keep the Giant's graph unchanged; verify by test that the wall is solid again and the player is never trapped inside it
- [x] 7.3 End direct pursuit when the player passes through a door; verify by test, including that the Giant can detect the player again afterwards

## 8. Exit beacon

- [x] 8.1 Add 3 beacons that show a pillar of light at the exit for 8 seconds, with the count on screen and the key in the README; verify by test the count, expiry, reuse while lit and none left, and by screenshot that the pillar shows over the walls
- [x] 8.2 Verify by test that a lit beacon does not change the Giant's behavior

## 9. Integration

- [x] 9.1 Play complete games on the desktop and web builds covering win, loss, paint, doors and beacons, and verify every scenario in `specs/` holds
- [x] 9.2 Playtest whether the player can still get past the Giant with no doors left by luring it into a side branch, and record the result in design.md
