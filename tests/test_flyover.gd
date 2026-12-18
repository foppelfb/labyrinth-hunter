extends "res://tests/test_case.gd"


func _intro_game():
	var game = load("res://scripts/game.gd").new()
	game.seed_value = 3
	game.input_override = Vector2(0, -1)
	load("res://scripts/game.gd").seen_start = true
	tree.root.add_child(game)
	await ticks(3)
	return game


func test_intro_starts_overhead_and_the_game_waits() -> void:
	var game = await _intro_game()
	var start: Vector3 = game.player.position
	var giant_at: Vector3 = game.giant.position
	check(game.intro and game.flyover.current, "no intro")
	check(game.flyover.position.y > 30, "not high up")
	await ticks(10)
	check(game.player.position == start and game.giant.position == giant_at and game.time == 0.0, "game did not wait")
	game._process(10.0)
	check(not game.intro and game.player.camera.current, "did not land")
	check(game.flyover.position.distance_to(game.player.camera.global_position) < 0.01, "landed elsewhere")
	await ticks(5)
	check(game.player.position != start and game.giant.position != giant_at, "game did not start")


func test_flight_never_cuts_through_a_wall() -> void:
	var game = await _intro_game()
	var last: Vector3 = game.flyover.pose(0.0).origin
	for i in range(1, 201):
		var point: Vector3 = game.flyover.pose(i / 200.0).origin
		check(game.maze.raycast(last, point).is_empty(), "camera crosses a wall")
		last = point


func test_escaping_rises_to_the_overhead_view() -> void:
	var game = await make_game(3)
	game.player.position = game.maze.center(game.maze.exit) + Vector3(0, 0, -3)
	await ticks(2)
	check(game.result == game.Result.WON and game.flyover.current, "no outro")
	game._process(10.0)
	check(game.flyover.position.distance_to(game.flyover.overhead_of(game.maze).origin) < 0.01, "not overhead")
