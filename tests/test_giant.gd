extends "res://tests/test_case.gd"

const Brain := preload("res://scripts/brain.gd")
const Senses := preload("res://scripts/senses.gd")
const Config := preload("res://config/game.tres")


## A wall running north-south and the point in the middle of its west face.
func _some_wall(maze):
	for wall in maze.walls:
		if not wall.outer and wall.box.size.x < wall.box.size.z:
			return wall


func test_sight_clear_blocked_and_over_a_wall() -> void:
	var maze = make_maze()
	var mid: Vector3 = _some_wall(maze).box.get_center() * Vector3(1, 0, 1)
	var player := mid + Vector3(1.0, 0, 0)
	check(Senses.can_see(maze, player + Vector3(0.5, 13, 0), player), "clear line not seen")
	check(not Senses.can_see(maze, mid + Vector3(-1, 1.5, 0), player), "seen through wall")
	var behind := mid + Vector3(0.6, 0, 0)
	check(not Senses.can_see(maze, mid + Vector3(-30, 13, 0), behind), "seen in the blind spot")
	var out := mid + Vector3(1.8, 0, 0)
	check(Senses.can_see(maze, mid + Vector3(-2, 13, 0), out), "not seen over wall from close")


func test_noise_ranges() -> void:
	var at := Vector3(20, 0, 0)  # between walking (10) and running (28) range
	check(Senses.can_hear(Vector3.ZERO, at, true, true, Config), "running not heard")
	check(not Senses.can_hear(Vector3.ZERO, at, true, false, Config), "walking heard")
	check(not Senses.can_hear(Vector3.ZERO, Vector3(1, 0, 0), false, false, Config), "standing heard")


func test_scent_fresher_first_and_fades() -> void:
	var scent := Senses.Scent.new(30.0)
	scent.update(Vector3(0, 0, 0), 0.0)
	scent.update(Vector3(2, 0, 0), 10.0)
	scent.update(Vector3(4, 0, 0), 20.0)
	check(scent.pick(Vector3.ZERO, 6.0, -1.0, 21.0).pos == Vector3(4, 0, 0), "not the freshest")
	check(scent.pick(Vector3.ZERO, 6.0, 20.0, 21.0).is_empty(), "went back to older scent")
	check(scent.pick(Vector3.ZERO, 6.0, -1.0, 60.0).is_empty(), "faded scent picked up")


func test_brain_transitions() -> void:
	var brain := Brain.new()
	var at := Vector3(5, 0, 5)
	brain.update(false, false, at, {}, false)
	check(brain.state == Brain.State.SEARCH, "should search")
	brain.update(false, true, at, {}, false)
	check(brain.state == Brain.State.INVESTIGATE and brain.target == at, "should investigate noise")
	brain.update(false, false, Vector3.ZERO, {}, true)
	check(brain.state == Brain.State.SEARCH, "should give up")
	brain.update(false, false, Vector3.ZERO, {"pos": at, "time": 1.0}, false)
	check(brain.state == Brain.State.INVESTIGATE, "should follow scent")
	brain.update(true, false, at, {}, false)
	check(brain.state == Brain.State.PURSUE, "should pursue")
	brain.update(false, false, Vector3(50, 0, 50), {}, true)
	check(brain.state == Brain.State.INVESTIGATE and brain.target == at, "should go to last seen")
	brain.update(true, false, at, {}, false)
	brain.lose_player()
	check(brain.state == Brain.State.INVESTIGATE, "door should end pursuit")
	brain.update(true, false, at, {}, false)
	check(brain.state == Brain.State.PURSUE, "should see the player again")


func test_starts_at_exit_and_stays_in_corridors() -> void:
	var game = await make_game(4)
	var giant = game.giant
	check(giant.position == game.maze.center(game.maze.exit), "not at exit")
	var last: Vector3 = giant.position
	var travelled := 0.0
	for i in 2000:
		giant.step(0.05)
		check(game.maze.raycast(last + Vector3.UP, giant.position + Vector3.UP).is_empty(), "walked through wall")
		travelled += giant.position.distance_to(last)
		last = giant.position
	check(travelled > 300, "did not keep searching")


func test_speed_is_between_walk_and_run() -> void:
	check(Config.walk_speed < Config.giant_speed and Config.giant_speed < Config.run_speed, "speed order")


func test_catching_ends_the_game_but_not_through_walls() -> void:
	var game = await make_game(4)
	var maze = game.maze
	var wall = _some_wall(maze)
	var mid: Vector3 = wall.box.get_center() * Vector3(1, 0, 1)
	game.giant_active = true
	game.giant.position = mid + Vector3(-2, 0, 0)
	game.player.position = mid + Vector3(0.55, 0, 0)
	game.config.catch_radius = 3.0
	check(not game._caught(), "caught through a wall")
	game.config.catch_radius = 2.2
	game.player.position = game.giant.position + Vector3(0.5, 0, 0)
	await ticks(2)
	check(game.result == game.Result.LOST, "not lost")


func test_hunts_down_a_player_who_stands_still() -> void:
	for seed_value in 3:
		var game = await make_game(seed_value)
		game.giant_active = true
		for i in 60 * 400:
			game._physics_process(1.0 / 60.0)
			if game.result != game.Result.PLAYING:
				break
		check(game.result == game.Result.LOST, "never found the player, seed %d" % seed_value)


func test_giant_follows_a_fresh_scent_and_not_a_faded_one() -> void:
	for faded in [false, true]:
		var game = await make_game(4)
		var at: Vector3 = game.maze.center(game.maze.exit)
		var near: Vector3 = game.maze.center(game.maze.neighbors(game.maze.exit)[0])
		game.scent.update(near, -100.0 if faded else 0.0)
		var smell: Dictionary = game.scent.pick(at, 6.0, -1.0, 1.0)
		game.giant.brain.update(false, false, Vector3.ZERO, smell, false)
		if faded:
			check(game.giant.brain.state == Brain.State.SEARCH, "followed faded scent")
		else:
			game.giant.step(0.2)
			check(game.giant.position.distance_to(near) < at.distance_to(near), "did not move toward scent")
		game.free()


func test_stops_to_listen_when_the_trail_goes_cold() -> void:
	var game = await make_game(4)
	var giant = game.giant
	giant.brain.state = Brain.State.INVESTIGATE
	giant.step(0.1)
	giant.brain.state = Brain.State.SEARCH
	var at: Vector3 = giant.position
	for i in 30:
		giant.step(0.1)
	check(giant.position == at, "did not stop")
	for i in 20:
		giant.step(0.1)
	check(giant.position != at, "never moved on")
	giant.brain.state = Brain.State.INVESTIGATE
	giant.step(0.1)
	giant.brain.state = Brain.State.SEARCH
	giant.step(0.1)
	giant.brain.state = Brain.State.PURSUE
	giant.brain.target = game.maze.center(game.maze.start)
	at = giant.position
	giant.step(0.1)
	check(giant.position != at, "kept listening while pursuing")
