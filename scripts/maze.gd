extends RefCounted
## The grid is the single source of truth: walls, sight and the Giant's
## path graph are all derived from it.

const STYLES: Array[String] = ["winding", "branchy", "mixed", "patchwork", "halls"]
const DIRS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]

class Wall:
	var box: AABB
	var outer: bool
	var open := false  # true while a magic door is open here
	var parts: Array[AABB] = []  # what still stands around the archway

var width: int
var height: int
var cell_size: float
var seed_value: int
var start: Vector2i
var exit: Vector2i
var style: String
var rooms: Array[Rect2i] = []
var walls: Array[Wall] = []
var _links := {}  # Vector2i -> Array[Vector2i]
var _astar := AStar2D.new()
var _near := {}  # grid cell -> indices of the walls touching it, to keep raycast quick


func _init(p_width: int, p_height: int, p_cell: float, p_wall_height: float, p_thickness: float, p_seed: int,
		p_loops := 0.5, p_max_rooms := 4, p_style := "") -> void:
	width = p_width
	height = p_height
	cell_size = p_cell
	seed_value = p_seed
	var rng := RandomNumberGenerator.new()
	rng.seed = p_seed
	start = Vector2i(rng.randi_range(0, width - 1), height - 1)
	exit = Vector2i(rng.randi_range(0, width - 1), 0)
	style = STYLES[rng.randi_range(0, STYLES.size() - 1)]
	if p_style != "":
		style = p_style
	_carve(rng)
	_add_loops(rng, p_loops * rng.randf_range(0.4, 1.0))
	_add_rooms(rng, rng.randi_range(0, p_max_rooms))
	_build_graph()
	_build_walls(p_wall_height, p_thickness)
	_index_walls()


## One of STYLES lays out a spanning tree; loops and rooms are then opened in it.
func _carve(rng: RandomNumberGenerator) -> void:
	for y in height:
		for x in width:
			_links[Vector2i(x, y)] = []
	match style:
		"winding":
			_grow(rng, 1.0)  # long twisting corridors
		"branchy":
			_grow(rng, 0.0)  # many short dead ends
		"mixed":
			_grow(rng, 0.5)
		"patchwork":
			_patchwork(rng)
		"halls":
			_divide(rng, Rect2i(0, 0, width, height))  # long straight walls


## Growing tree: extend from the newest cell (with chance `newest`) or a random one.
func _grow(rng: RandomNumberGenerator, newest: float) -> void:
	var seen := {start: true}
	var active: Array[Vector2i] = [start]
	while not active.is_empty():
		var i := active.size() - 1 if rng.randf() < newest else rng.randi_range(0, active.size() - 1)
		var cell := active[i]
		var options: Array[Vector2i] = []
		for d in DIRS:
			var n := cell + d
			if in_bounds(n) and not seen.has(n):
				options.append(n)
		if options.is_empty():
			active.remove_at(i)
			continue
		var next := options[rng.randi_range(0, options.size() - 1)]
		_link(cell, next)
		seen[next] = true
		active.append(next)


## Kruskal: join neighbours in random order unless they are already connected.
func _patchwork(rng: RandomNumberGenerator) -> void:
	var edges: Array = []
	for cell: Vector2i in _links:
		for d: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
			if in_bounds(cell + d):
				edges.append([cell, cell + d])
	var group := {}
	for cell: Vector2i in _links:
		group[cell] = cell
	var find := func(cell: Vector2i) -> Vector2i:
		while group[cell] != cell:
			group[cell] = group[group[cell]]
			cell = group[cell]
		return cell
	for i in range(edges.size() - 1, -1, -1):
		var j := rng.randi_range(0, i)
		var edge: Array = edges[j]
		edges[j] = edges[i]
		var a: Vector2i = find.call(edge[0])
		var b: Vector2i = find.call(edge[1])
		if a != b:
			group[a] = b
			_link(edge[0], edge[1])


## Recursive division: split the area by a wall with one gap, then each half.
func _divide(rng: RandomNumberGenerator, area: Rect2i) -> void:
	if area.size.x == 1 or area.size.y == 1:
		var step := Vector2i(1, 0) if area.size.y == 1 else Vector2i(0, 1)
		for i in maxi(area.size.x, area.size.y) - 1:
			_link(area.position + step * i, area.position + step * (i + 1))
		return
	var axis := 0 if area.size.x > area.size.y else 1
	if area.size.x == area.size.y:
		axis = rng.randi_range(0, 1)
	var cut := rng.randi_range(1, area.size[axis] - 1)
	var first := area
	first.size[axis] = cut
	var second := area
	second.position[axis] += cut
	second.size[axis] -= cut
	_divide(rng, first)
	_divide(rng, second)
	var gap := second.position
	gap[1 - axis] += rng.randi_range(0, area.size[1 - axis] - 1)
	var back := Vector2i.ZERO
	back[axis] = 1
	_link(gap - back, gap)


## Opens a second way out of some dead ends, which makes circular routes.
func _add_loops(rng: RandomNumberGenerator, share: float) -> void:
	for cell: Vector2i in _links:
		if _links[cell].size() != 1 or rng.randf() >= share:
			continue
		var options: Array[Vector2i] = []
		for d in DIRS:
			var n := cell + d
			if in_bounds(n) and not linked(cell, n):
				options.append(n)
		if not options.is_empty():
			_link(cell, options[rng.randi_range(0, options.size() - 1)])


## Removes every wall inside a few small rectangles.
func _add_rooms(rng: RandomNumberGenerator, count: int) -> void:
	for i in count:
		var size := Vector2i(rng.randi_range(2, 3), rng.randi_range(2, 3))
		var room := Rect2i(rng.randi_range(0, width - size.x), rng.randi_range(0, height - size.y), size.x, size.y)
		rooms.append(room)
		for x in range(room.position.x, room.end.x):
			for y in range(room.position.y, room.end.y):
				var cell := Vector2i(x, y)
				for n: Vector2i in [cell + Vector2i(1, 0), cell + Vector2i(0, 1)]:
					if room.has_point(n):
						_link(cell, n)


func _link(a: Vector2i, b: Vector2i) -> void:
	if not linked(a, b):
		_links[a].append(b)
		_links[b].append(a)


func _build_graph() -> void:
	for cell: Vector2i in _links:
		_astar.add_point(_id(cell), Vector2(cell))
	for cell: Vector2i in _links:
		for n: Vector2i in _links[cell]:
			_astar.connect_points(_id(cell), _id(n))


func _build_walls(h: float, t: float) -> void:
	var c := cell_size
	for x in width + 1:
		for y in height:
			var a := Vector2i(x - 1, y)
			var b := Vector2i(x, y)
			if not linked(a, b):
				_add_wall(Vector3(x * c, h / 2, (y + 0.5) * c), Vector3(t, h, c + t), x == 0 or x == width)
	for y in height + 1:
		for x in width:
			var a := Vector2i(x, y - 1)
			var b := Vector2i(x, y)
			if not linked(a, b) and not (y == 0 and x == exit.x):
				_add_wall(Vector3((x + 0.5) * c, h / 2, y * c), Vector3(c + t, h, t), y == 0 or y == height)


func _add_wall(center: Vector3, size: Vector3, outer: bool) -> void:
	var wall := Wall.new()
	wall.box = AABB(center - size / 2, size)
	wall.outer = outer
	walls.append(wall)


func _index_walls() -> void:
	for i in walls.size():
		var box := walls[i].box.grow(0.01)
		for x in range(floori(box.position.x / cell_size), floori(box.end.x / cell_size) + 1):
			for y in range(floori(box.position.z / cell_size), floori(box.end.z / cell_size) + 1):
				var key := Vector2i(x, y)
				if not _near.has(key):
					_near[key] = PackedInt32Array()
				_near[key].append(i)


## Indices of every wall that a segment could touch: those of the grid cells it
## crosses, seen from above, one column at a time.
func _walls_along(from: Vector3, to: Vector3) -> Dictionary:
	var found := {}
	var step := to - from
	var low := minf(from.x, to.x)
	var high := maxf(from.x, to.x)
	for x in range(maxi(floori(low / cell_size), -1), mini(floori(high / cell_size), width) + 1):
		var a := 0.0
		var b := 1.0
		if absf(step.x) > 0.000001:
			var enter := (x * cell_size - from.x) / step.x
			var leave := ((x + 1) * cell_size - from.x) / step.x
			a = clampf(minf(enter, leave), 0.0, 1.0)
			b = clampf(maxf(enter, leave), 0.0, 1.0)
		var z0 := from.z + step.z * a
		var z1 := from.z + step.z * b
		for y in range(maxi(floori((minf(z0, z1) - 0.001) / cell_size), -1),
				mini(floori((maxf(z0, z1) + 0.001) / cell_size), height) + 1):
			for i in _near.get(Vector2i(x, y), []):
				found[i] = true
	return found


## Steps along the corridors from `from` to every cell.
func distances_from(from: Vector2i) -> Dictionary:
	var out := {from: 0}
	var queue: Array[Vector2i] = [from]
	var next := 0
	while next < queue.size():
		var cell := queue[next]
		next += 1
		for n: Vector2i in neighbors(cell):
			if not out.has(n):
				out[n] = out[cell] + 1
				queue.append(n)
	return out


func _id(cell: Vector2i) -> int:
	return cell.y * width + cell.x


func in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < width and cell.y < height


func linked(a: Vector2i, b: Vector2i) -> bool:
	return _links.has(a) and _links[a].has(b)


func neighbors(cell: Vector2i) -> Array:
	return _links[cell]


## Whether two cells touch with no wall between: side by side, or across an open corner.
func open_between(a: Vector2i, b: Vector2i) -> bool:
	if a == b or linked(a, b):
		return true
	var c := Vector2i(a.x, b.y)
	var d := Vector2i(b.x, a.y)
	return linked(a, c) and linked(c, b) and linked(a, d) and linked(d, b)


func center(cell: Vector2i) -> Vector3:
	return Vector3((cell.x + 0.5) * cell_size, 0, (cell.y + 0.5) * cell_size)


func cell_of(p: Vector3) -> Vector2i:
	return Vector2i(clampi(floori(p.x / cell_size), 0, width - 1), clampi(floori(p.z / cell_size), 0, height - 1))


func cell_path(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for id in _astar.get_id_path(_id(a), _id(b)):
		out.append(Vector2i(id % width, floori(float(id) / width)))
	return out


## Closest point to p on the corridor center lines of p's cell.
func snap(p: Vector3) -> Vector3:
	var cell := cell_of(p)
	var mid := center(cell)
	var off := p - mid
	var x_axis := Vector3(off.x, 0, 0)
	var z_axis := Vector3(0, 0, off.z)
	var order := [x_axis, z_axis] if absf(off.x) >= absf(off.z) else [z_axis, x_axis]
	for along: Vector3 in order:
		var dir := Vector2i(int(signf(along.x)), int(signf(along.z)))
		if dir != Vector2i.ZERO and linked(cell, cell + dir):
			return mid + along.limit_length(cell_size / 2)
	return mid


## Waypoints from a point on a center line to the point nearest `to`.
func route(from: Vector3, to: Vector3) -> Array[Vector3]:
	var goal := snap(to)
	var points: Array[Vector3] = []
	for cell in cell_path(cell_of(from), cell_of(goal)):
		points.append(center(cell))
	points.append(goal)
	while points.size() >= 2 and (_between(from, points[0], points[1])
			or (points.size() == 2 and _between(goal, from, points[0]))):
		points.remove_at(0)
	return points


func _between(p: Vector3, a: Vector3, b: Vector3) -> bool:
	return a.distance_to(p) + p.distance_to(b) <= a.distance_to(b) + 0.001


## First thing the segment hits: {wall, point, normal}, or {} if clear.
## An open door lets the segment through its arch only. The floor is not included.
func raycast(from: Vector3, to: Vector3) -> Dictionary:
	var best := {}
	var best_dist := INF
	var best_index := -1
	for i: int in _walls_along(from, to):
		var wall := walls[i]
		for box: AABB in (wall.parts if wall.open else [wall.box]):
			var hit: Variant = box.intersects_segment(from, to)
			if hit == null:
				continue
			var dist := from.distance_squared_to(hit)
			# Where walls overlap at a corner, the first one in the list wins.
			if dist < best_dist or (dist == best_dist and i < best_index):
				best_dist = dist
				best_index = i
				best = {"wall": wall, "point": hit, "normal": _face_normal(box, hit)}
	return best


func _face_normal(box: AABB, p: Vector3) -> Vector3:
	var best := Vector3.UP
	var best_gap := INF
	for axis in 3:
		for side in [-1.0, 1.0]:
			var face: float = box.position[axis] if side < 0 else box.end[axis]
			var gap := absf(p[axis] - face)
			if gap < best_gap:
				best_gap = gap
				best = Vector3.ZERO
				best[axis] = side
	return best
