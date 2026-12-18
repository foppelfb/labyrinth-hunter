extends "res://tests/test_case.gd"

const Brain := preload("res://scripts/brain.gd")


## Puts the player in front of an inner wall, facing it (west to east).
func _face_wall(game, outer := false):
	for wall in game.maze.walls:
		var c: Vector3 = wall.box.get_center()
		if wall.outer == outer and wall.box.size.x < wall.box.size.z and (not outer or c.x > 1.0):
			game.player.position = Vector3(c.x - 1.0, 0, c.z)
			game.player.rotation.y = -PI / 2
			return wall


func test_door_passes_stays_open_and_counts_down() -> void:
	var game = await make_game(6)
	var wall = _face_wall(game)
	var links: int = game.maze.neighbors(game.maze.cell_of(game.player.position)).size()
	await ticks(1)
	game.use_door()
	check(game.doors.remaining == 2 and wall.open, "door not opened")
	check(game.maze.neighbors(game.maze.cell_of(game.player.position)).size() == links, "graph changed")
	var passed := [0]
	game.doors.passed_through.connect(func(): passed[0] += 1)
	game.input_override = Vector2(0, -1)
	await ticks(40)
	game.input_override = Vector2.ZERO
	check(game.player.position.x > wall.box.end.x + 0.3, "did not get through")
	check(wall.open and passed[0] == 1, "closed or not counted")
	# And back again: the door is still there and counts again.
	game.input_override = Vector2(0, 1)
	await ticks(60)
	game.input_override = Vector2.ZERO
	check(game.player.position.x < wall.box.position.x - 0.3, "could not walk back")
	check(wall.open and passed[0] == 2 and game.doors.remaining == 2, "second crossing")
	game.use_door()
	check(game.doors.remaining == 2, "spent a door on a placed door")


func test_only_the_archway_is_open() -> void:
	var game = await make_game(6)
	var wall = _face_wall(game)
	await ticks(1)
	var mid: Vector3 = wall.box.get_center() * Vector3(1, 0, 1)
	var across := func(z: float, y: float):
		return game.maze.raycast(mid + Vector3(-1, y, z), mid + Vector3(1, y, z))
	game.paint_ahead()
	game.use_door()
	check(across.call(0.0, 1.6).is_empty(), "arch not see-through")
	check(not across.call(1.4, 1.6).is_empty(), "pier see-through")
	check(not across.call(0.0, wall.box.end.y - 0.1).is_empty(), "see-through above the arch")
	check(not across.call(0.8, 2.6).is_empty(), "corner of the arch open")
	check(game.paint.hidden_marks.has(0), "mark floats")
	game.player.position.z = mid.z + 1.4
	game.input_override = Vector2(0, -1)
	await ticks(40)
	check(game.player.position.x < mid.x, "walked through the pier")
	game.input_override = Vector2.ZERO
	game.player.position = mid + Vector3(1.0, 0, 0)
	await ticks(5)
	check(wall.open and across.call(0.0, 1.6).is_empty(), "arch closed")
	check(game.paint.hidden_marks.has(0), "mark reappeared in the arch")


func test_door_stays_open_while_player_is_in_it() -> void:
	var game = await make_game(6)
	var wall = _face_wall(game)
	await ticks(1)
	game.use_door()
	game.player.position.x = wall.box.get_center().x + 0.1
	await ticks(3)
	check(wall.open, "closed on the player")
	game.player.position.x = wall.box.get_center().x - 1.0
	await ticks(3)
	check(wall.open, "closed although the player went back")


func test_no_door_on_outer_wall_or_when_empty() -> void:
	var game = await make_game(6)
	var outer = _face_wall(game, true)
	await ticks(1)
	game.use_door()
	check(game.doors.remaining == 3 and not outer.open, "outer wall opened")
	game.doors.remaining = 0
	var inner = _face_wall(game)
	await ticks(1)
	game.use_door()
	check(not inner.open and game.doors.remaining == 0, "opened without doors")


func test_passing_a_door_ends_pursuit() -> void:
	var game = await make_game(6)
	game.giant.brain.state = Brain.State.PURSUE
	game.doors.passed_through.emit()
	check(game.giant.brain.state == Brain.State.INVESTIGATE, "still pursuing")
	game.giant.brain.update(true, false, game.player.position, {}, false)
	check(game.giant.brain.state == Brain.State.PURSUE, "cannot detect again")


func test_marks_stay() -> void:
	var game = await make_game(6)
	_face_wall(game)
	await ticks(2)
	game.paint_ahead()
	check(game.paint.marks.size() == 1, "no wall mark")
	game.player.camera.rotation.x = -1.3
	await ticks(2)
	game.paint_ahead()
	check(game.paint.marks.size() == 2 and game.paint.marks[1].origin.y < 0.1, "no floor mark")
	for i in 600:
		game.paint.add_mark(Vector3(i, 0, 0), Vector3.UP)
	game.player.position = game.maze.center(game.maze.start)
	await ticks(2)
	check(game.paint.marks.size() == 602 and game.paint.multimesh.visible_instance_count == 602, "marks lost")


func test_paint_does_not_change_the_giant() -> void:
	var trace := []
	for painted in [false, true]:
		var game = await make_game(8)
		game.giant_active = true
		# Out of reach of every sense: beyond the maze, standing still, no scent.
		game.player.position = Vector3(500, 0, 500)
		game.scent.lifetime = -1.0
		if painted:
			for point in game.maze.route(game.giant.position, game.maze.center(game.maze.start)):
				game.paint.add_mark(point, Vector3.UP)
		for i in 600:
			game._physics_process(1.0 / 60.0)
		trace.append([game.giant.position, game.giant.brain.state])
		game.free()
	check(trace[0] == trace[1], "behaviour differs: %s" % str(trace))


func test_beacon_counts_down_expires_and_runs_out() -> void:
	var game = await make_game(6)
	var beacon = game.beacon
	check(not beacon.visible and beacon.remaining == 3, "bad start")
	var exit: Vector3 = game.maze.center(game.maze.exit)
	check(beacon.position.x == exit.x and beacon.position.z == exit.z, "not at the exit")
	for left in [2, 1, 0]:
		check(beacon.use() == "" and beacon.visible and beacon.remaining == left, "not lit")
		beacon.use()
		check(beacon.remaining == left, "used up while lit")
		beacon.update(7.9)
		check(beacon.visible, "went out early")
		beacon.update(0.2)
		check(not beacon.visible, "still lit after 8 s")
	beacon.use()
	check(not beacon.visible and beacon.remaining == 0, "lit without beacons")


func test_beacon_does_not_change_the_giant() -> void:
	var trace := []
	for lit in [false, true]:
		var game = await make_game(8)
		game.giant_active = true
		game.player.position = Vector3(500, 0, 500)
		game.scent.lifetime = -1.0
		if lit:
			game.beacon.use()
		for i in 400:
			game._physics_process(1.0 / 60.0)
		trace.append([game.giant.position, game.giant.brain.state])
		game.free()
	check(trace[0] == trace[1], "behaviour differs")


func test_giant_cannot_catch_through_a_placed_door() -> void:
	var game = await make_game(6)
	var wall = _face_wall(game)
	await ticks(1)
	game.use_door()
	var mid: Vector3 = wall.box.get_center()
	game.giant_active = true
	game.player.position = Vector3(mid.x + 0.6, 0, mid.z)
	game.giant.position = Vector3(mid.x - 0.6, 0, mid.z)
	check(not game._caught(), "caught through the archway")


func test_placed_door_shows_the_model() -> void:
	var game = await make_game(6)
	_face_wall(game)
	await ticks(1)
	game.use_door()
	var arch: Node3D = game.view._arches.values()[0]
	var found := false
	for child in arch.get_children():
		if child.scene_file_path == "res://models/door.glb":
			found = true
	check(found, "door model not shown")
