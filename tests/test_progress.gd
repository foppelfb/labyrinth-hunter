extends "res://tests/test_case.gd"
## Levels, score, scoreboard and several Giants.

const Progress := preload("res://scripts/progress.gd")
const Brain := preload("res://scripts/brain.gd")
const Config := preload("res://config/game.tres")


func _game_at(level: int, seed_value := 6, score := 0):
	var progress = Progress.new()
	progress.level = level
	progress.score = score
	progress.save()
	return await make_game(seed_value)


func _escape(game) -> void:
	game.player.position = game.maze.center(game.maze.exit) + Vector3(0, 0, -3)
	await ticks(2)


func _die(game) -> void:
	game._end(game.Result.LOST)


func _type(code: Key, character := "") -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.unicode = character.unicode_at(0) if character != "" else 0
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()


func test_saved_run_round_trip_and_bad_file() -> void:
	var progress = Progress.new()
	check(progress.level == 1 and progress.score == 0 and progress.best == 0, "not a fresh start")
	progress.complete_level(700)
	var again = Progress.new()
	check(again.level == 2 and again.score == 700 and again.best == 700, "not kept")
	var file := FileAccess.open(Progress.path(), FileAccess.WRITE)
	file.store_string("[run]\nlevel=\"seven\"\nscore=-5\nboard=3\n")
	file.close()
	var bad = Progress.new()
	check(bad.level == 1 and bad.score == 0 and bad.board.is_empty(), "bad values used")


func test_maze_sizes_and_giant_counts() -> void:
	for pair in [[1, 15], [2, 16], [5, 20], [10, 28], [16, 41], [25, 41]]:
		check(Progress.maze_side(15, pair[0], Config) == pair[1], "side at level %d" % pair[0])
	for pair in [[4, 1], [5, 2], [10, 3]]:
		check(Progress.giant_count(pair[0], Config) == pair[1], "giants at level %d" % pair[0])


func test_escaping_leads_to_the_next_level() -> void:
	var game = await _game_at(3, 6, 800)
	check(game.maze.width == Progress.maze_side(15, 3, Config), "wrong size for level 3")
	game.time = 135.0  # 325 points gone
	_type(KEY_Q)
	await _escape(game)
	check(game.result == game.Result.WON and game.earned == 575, "earned %d" % game.earned)
	check(game.progress.score == 1375 and game.progress.best == 1375, "score %d" % game.progress.score)
	game._unhandled_input(_key_event(KEY_R))
	check(game.restarts == 1, "R does not continue")
	game.free()
	var next = await make_game(7)
	check(next.level == 4 and next.doors.remaining == 3 and next.beacon.remaining == 3, "not a fresh level 4")


func _key_event(code: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = true
	return event


func test_death_ends_the_run_at_once_and_keeps_the_best() -> void:
	var progress = Progress.new()
	progress.best = 5000
	progress.save()
	progress.level = 7
	progress.score = 900
	progress.save()
	var game = await make_game(6)
	check(game.level == 7 and game.giants.size() == 2, "not level 7")
	_die(game)
	var after = Progress.new()
	check(after.level == 1 and after.score == 0 and after.best == 5000, "run not reset on death")
	game.free()
	var next = await make_game(6)
	check(next.level == 1 and next.giants.size() == 1, "not level 1 again")


func test_reopening_mid_level_keeps_level_and_score() -> void:
	var game = await _game_at(4, 6, 2000)
	game.time = 50.0
	game.free()
	var again = await make_game(9)
	check(again.level == 4 and again.progress.score == 2000 and again.points() == 1000, "run not resumed")


func test_points() -> void:
	var game = await make_game(6)
	check(game.points() == 1000, "not 1000")
	game.time = 35.0
	check(game.points() == 925, "time: %d" % game.points())
	game.pause_menu.open()
	await ticks(10)
	check(game.time == 35.0, "time passed while paused")
	game.pause_menu.close()
	game.player.position = game.maze.center(game.maze.start)
	game.player.rotation.y = PI  # the outer wall behind the start refuses a door
	await ticks(1)
	var before: int = game.points()
	game.use_door()
	check(game.doors.remaining == 3 and game.points() == before, "refused door cost points")
	game.time = 100000.0
	game.use_beacon()
	check(game.points() == 0 and game.beacon.remaining == 2, "floor at 0")
	check(Progress.level_points(0.0, 1, 1, Config) == 800, "tool costs")


func test_konami_code_gives_unlimited_tools_that_still_cost() -> void:
	var game = await make_game(6)
	game.use_beacon()
	game.doors.remaining = 0
	var before: int = game.points()
	for code in game.KONAMI.slice(0, 9):
		_type(code)
	check(game.doors.remaining == 0, "refilled before the last key")
	_type(KEY_A)
	check(game.doors.remaining == 3 and game.beacon.remaining == 3, "not refilled")
	check(game.points() == before, "the code changed the points: %d" % game.points())
	game.beacon.visible = false  # the first one has burnt out
	game.use_beacon()
	check(game.beacon.remaining == 3, "a beacon was taken")
	check(game.points() == before - 100, "the beacon was free")


func test_game_over_returns_to_the_start_screen_when_left_alone() -> void:
	var script = load("res://scripts/game.gd")
	var game = await _game_at(3, 6, 500)
	_die(game)
	game._process(10.0)
	_type(KEY_A, "a")  # still typing a name
	game._process(10.0)
	check(game.restarts == 0 and script.seen_start, "left while the player was there")
	game._process(5.0)
	check(game.restarts == 1 and not script.seen_start, "did not return")
	game._process(30.0)
	check(game.restarts == 1, "returned twice")
	script.seen_start = true
	check(Progress.new().board.size() == 1, "score lost")


func test_new_run_resets() -> void:
	var game = await _game_at(5, 6, 1234)
	game.pause_menu.open()
	for button: Button in game.pause_menu.find_children("*", "Button", true, false):
		if button.text == "New run":
			button.pressed.emit()
	var after = Progress.new()
	check(after.level == 1 and after.score == 0 and after.board.is_empty() and game.restarts == 1, "not reset")


func test_scoreboard_order_limit_and_names() -> void:
	var progress = Progress.new()
	check(progress.die() == -1 and progress.board.is_empty(), "a zero score made the board")
	for points in [300, 900, 100, 500, 700, 200, 800, 400, 1000, 600]:
		progress.score = points
		progress.die()
	progress.score = 650
	check(progress.die() == 4, "wrong rank")
	check(progress.board.size() == 10 and progress.board[0].score == 1000 and progress.board[9].score == 200, "order or limit")
	progress.score = 50
	check(progress.die() == -1, "too low made it")
	progress.rename(0, "  ")
	progress.rename(1, "A very long name")
	var again = Progress.new()
	check(again.board[0].name == "PLAYER" and again.board[1].name == "A very lon" and again.board.size() == 10, "names not kept")


func test_typing_a_name_then_starting_again() -> void:
	var game = await _game_at(3, 6, 1500)
	_die(game)
	check(game.hud.board.visible and game.hud.board.entering, "no name field")
	check(Progress.new().board[0].name == "PLAYER", "score not kept before the name")
	await ticks(1)
	for pair in [[KEY_R, "R"], [KEY_E, "E"], [KEY_Q, "Q"], [KEY_SPACE, " "], [KEY_R, "r"]]:
		_type(pair[0], pair[1])
	check(game.hud.board._edit.text == "REQ r", "typed '%s'" % game.hud.board._edit.text)
	check(game.restarts == 0, "typing started a new game")
	_type(KEY_ENTER)
	check(not game.hud.board.entering and Progress.new().board[0].name == "REQ r", "name not confirmed")
	await ticks(1)
	_type(KEY_R, "r")
	check(game.restarts == 1, "R does not start again")


func test_no_name_field_without_a_place_on_the_board() -> void:
	var game = await make_game(6)
	_die(game)
	check(game.hud.board.visible and not game.hud.board.entering and not game.hud.board._edit.visible, "name asked")


func test_extra_giants_start_far_away_and_act_alone() -> void:
	var game = await _game_at(10)
	check(game.giants.size() == 3 and game.giant.position == game.maze.center(game.maze.exit), "setup")
	var distance: Dictionary = game.maze.distances_from(game.maze.start)
	for i in [1, 2]:
		var cell: Vector2i = game.maze.cell_of(game.giants[i].position)
		check(distance[cell] * 2 >= distance.values().max(), "spawned too near")
	check(game.giants[1].position != game.giants[2].position, "on top of each other")
	var second = game.giants[1]
	game.player.position = second.position + Vector3(0.5, 0, 0)
	game.scent.lifetime = -1.0
	game._update_giant(0, 0.0)
	game._update_giant(1, 0.0)
	check(second.brain.state == Brain.State.PURSUE and game.giant.brain.state == Brain.State.SEARCH, "not independent")
	game.giant.brain.state = Brain.State.PURSUE
	game.doors.passed_through.emit()
	check(second.brain.state != Brain.State.PURSUE and game.giant.brain.state != Brain.State.PURSUE, "door")
	game.giant_active = true
	game.player.position = second.position + Vector3(0.5, 0, 0)
	check(game._catcher() == second, "the second Giant cannot catch")
	await ticks(1)
	check(game.result == game.Result.LOST, "not lost")
	if second.model != null:
		check(second._animations.assigned_animation == Config.giant_anim_attack, "catcher does not attack")
		check(game.giant._animations.assigned_animation == Config.giant_anim_idle, "others do not stop")


func test_each_giant_has_its_own_sounds() -> void:
	var game = await _game_at(5)
	check(game.giants.size() == 2 and game.sound._giant_players.size() == 2, "not two sets")
	if game.sound._giant_players[0].has("giant_step"):
		check(game.sound._giant_players[1]["giant_step"].get_parent() == game.giants[1], "wrong place")
	game.sound.played.clear()
	game.sound.giant_moved(0, 1.5)
	game.sound.giant_moved(1, 1.5)
	check(game.sound.played.is_empty(), "strides added together")


func test_hud_shows_level_points_and_score() -> void:
	var game = await _game_at(2, 6, 450)
	check(game.hud._status.text == "Level 2\nPoints 1000\nScore 450", game.hud._status.text)
	await _escape(game)
	check(game.hud._message.text.contains("Best 1450") and game.hud._message.text.contains("level 3"), game.hud._message.text)


func test_points_are_hidden_behind_the_start_screen() -> void:
	load("res://scripts/game.gd").seen_start = false
	var game = load("res://scripts/game.gd").new()
	game.seed_value = 3
	tree.root.add_child(game)
	await ticks(2)
	check(not game.hud._status.visible, "shows through the start screen")
	check(not game.hud._rows.visible, "tool icons over the start screen")
	game.begin()
	check(game.hud._status.visible, "stays hidden")
	check(game.hud._rows.visible, "tool icons stay hidden")
	load("res://scripts/game.gd").seen_start = true


func test_quick_raycast_matches_testing_every_wall() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var wrong := 0
	for seed_value in 6:
		var maze = make_maze(seed_value, 9)
		var view = load("res://scripts/maze_view.gd").new()
		tree.root.add_child(view)
		view.setup(maze)
		if seed_value % 2 == 1:
			var inner: Array = maze.walls.filter(func(w): return not w.outer)
			for n in 8:
				var wall = inner[rng.randi_range(0, inner.size() - 1)]
				if not wall.open:
					view.open_arch(wall, 0.0)
		var point := func() -> Vector3:
			return Vector3(rng.randf_range(-8, 44), rng.randf_range(0, 7), rng.randf_range(-8, 44))
		for n in 1500:
			var from: Vector3 = point.call()
			var to: Vector3 = point.call()
			if n % 4 == 1:
				to.x = from.x  # straight along the grid
			elif n % 4 == 2:
				to.z = from.z
			elif n % 4 == 3:
				from.x = roundf(from.x / 4.0) * 4.0  # inside a wall's plane
			var expected := _every_wall(maze, from, to)
			var got: Dictionary = maze.raycast(from, to)
			if expected.is_empty() != got.is_empty() or (not got.is_empty() and (got.wall != expected.wall or got.point != expected.point)):
				wrong += 1
		view.free()
	check(wrong == 0, "%d rays differ" % wrong)


func _every_wall(maze, from: Vector3, to: Vector3) -> Dictionary:
	var best := {}
	var best_dist := INF
	for wall in maze.walls:
		for box: AABB in (wall.parts if wall.open else [wall.box]):
			var hit: Variant = box.intersects_segment(from, to)
			if hit != null and from.distance_squared_to(hit) < best_dist:
				best_dist = from.distance_squared_to(hit)
				best = {"wall": wall, "point": hit}
	return best
