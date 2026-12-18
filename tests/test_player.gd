extends "res://tests/test_case.gd"


func test_running_is_faster_than_walking() -> void:
	var game = await make_game(2)
	var distance := {}
	for run in [false, true]:
		game.player.position = game.maze.center(game.maze.start)
		game.run_override = run
		game.input_override = Vector2(0, -1)
		var from: Vector3 = game.player.position
		await ticks(20)
		distance[run] = from.distance_to(game.player.position)
	check(distance[true] > distance[false] * 1.5, "walk %s run %s" % [distance[false], distance[true]])


func test_walls_stop_the_player() -> void:
	var game = await make_game(2)
	game.run_override = true
	for dir in [Vector2(0, -1), Vector2(0, 1), Vector2(1, 0), Vector2(-1, 0)]:
		game.player.position = game.maze.center(Vector2i(7, 7))
		game.player.rotation.y = 0
		game.input_override = dir
		var last: Vector3 = game.player.position
		for i in 120:
			await ticks(1)
			check(game.maze.raycast(last + Vector3.UP, game.player.position + Vector3.UP).is_empty(), "through wall")
			last = game.player.position


func test_leaving_by_the_exit_wins() -> void:
	var game = await make_game(2)
	game.player.position = game.maze.center(game.maze.exit)
	game.player.rotation.y = 0  # north
	game.input_override = Vector2(0, -1)
	await ticks(90)
	check(game.result == game.Result.WON, "not won, z=%s" % game.player.position.z)


func test_each_new_game_has_a_new_maze() -> void:
	var a = load("res://scripts/game.gd").new()
	var b = load("res://scripts/game.gd").new()
	tree.root.add_child(a)
	tree.root.add_child(b)
	await ticks(1)
	check(a.seed_value != b.seed_value, "same seed")
