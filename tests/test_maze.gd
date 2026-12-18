extends "res://tests/test_case.gd"


func test_is_a_tree_with_every_cell_reachable() -> void:
	for seed_value in 30:
		var maze = make_maze(seed_value)
		var links := 0
		for y in 15:
			for x in 15:
				links += maze.neighbors(Vector2i(x, y)).size()
				check(not maze.cell_path(maze.start, Vector2i(x, y)).is_empty(), "unreachable cell")
		check(links / 2 == 15 * 15 - 1, "not a tree, seed %d" % seed_value)


func test_start_and_exit_are_on_opposite_edges() -> void:
	var maze = make_maze(5)
	check(maze.start.y == 14 and maze.exit.y == 0, "wrong edges")


func test_exit_is_the_only_gap_in_the_outer_wall() -> void:
	var maze = make_maze(3)
	var outer: int = maze.walls.filter(func(w): return w.outer).size()
	check(outer == 4 * 15 - 1, "outer walls: %d" % outer)


func test_same_seed_repeats_and_other_seed_differs() -> void:
	var boxes := func(m): return m.walls.map(func(w): return w.box)
	check(boxes.call(make_maze(9)) == boxes.call(make_maze(9)), "seed not repeatable")
	check(boxes.call(make_maze(9)) != boxes.call(make_maze(10)), "seeds identical")


func test_routes_never_cross_a_wall() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2
	for seed_value in 10:
		var maze = make_maze(seed_value)
		var from: Vector3 = maze.center(maze.exit)
		for i in 60:
			var to := Vector3(rng.randf_range(0, 60), 0, rng.randf_range(0, 60))
			var last := from
			for point: Vector3 in maze.route(from, to):
				check(maze.raycast(last + Vector3.UP, point + Vector3.UP).is_empty(), "route crosses wall")
				last = point
			# Stop part way, so later routes start between cell centers.
			var points: Array[Vector3] = maze.route(from, to)
			if not points.is_empty():
				from = from.move_toward(points[0], rng.randf_range(0.0, 3.0))
