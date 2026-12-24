extends "res://tests/test_case.gd"


func _links(maze) -> int:
	var total := 0
	for y in 15:
		for x in 15:
			total += maze.neighbors(Vector2i(x, y)).size()
	return total / 2


func _make(seed_value: int, loops: float, rooms: int, style: String):
	return Maze.new(15, 15, 4.0, 3.5, 0.3, seed_value, loops, rooms, style)


func test_every_style_is_a_tree_before_loops_and_rooms() -> void:
	for style in Maze.STYLES:
		for seed_value in 10:
			var maze = _make(seed_value, 0.0, 0, style)
			check(_links(maze) == 15 * 15 - 1, "not a tree: %s %d" % [style, seed_value])
			for y in 15:
				for x in 15:
					check(not maze.cell_path(maze.start, Vector2i(x, y)).is_empty(), "unreachable: " + style)


func test_loops_and_rooms_open_more_ways() -> void:
	for style in Maze.STYLES:
		check(_links(_make(1, 0.5, 0, style)) > 15 * 15 - 1, "no loops: " + style)
	var seen_rooms := {}
	for seed_value in 30:
		var maze = make_maze(seed_value)
		seen_rooms[maze.rooms.size()] = true
		for room: Rect2i in maze.rooms:
			var a: Vector2i = room.position
			check(maze.open_between(a, a + Vector2i.ONE), "wall inside a room")
	check(seen_rooms.has(0) and seen_rooms.size() > 2, "room count does not vary")


func test_every_style_turns_up() -> void:
	var seen := {}
	for seed_value in 60:
		seen[make_maze(seed_value).style] = true
	check(seen.size() == Maze.STYLES.size(), "styles seen: %s" % [seen.keys()])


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
