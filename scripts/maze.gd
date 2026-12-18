extends RefCounted
## The grid is the single source of truth: walls, sight and the Giant's
## path graph are all derived from it.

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
var walls: Array[Wall] = []
var _links := {}  # Vector2i -> Array[Vector2i]
var _astar := AStar2D.new()


func _init(p_width: int, p_height: int, p_cell: float, p_wall_height: float, p_thickness: float, p_seed: int) -> void:
	width = p_width
	height = p_height
	cell_size = p_cell
	seed_value = p_seed
	var rng := RandomNumberGenerator.new()
	rng.seed = p_seed
	start = Vector2i(rng.randi_range(0, width - 1), height - 1)
	exit = Vector2i(rng.randi_range(0, width - 1), 0)
	_carve(rng)
	_build_graph()
	_build_walls(p_wall_height, p_thickness)


## Randomized depth-first search: a spanning tree, so exactly one path.
func _carve(rng: RandomNumberGenerator) -> void:
	for y in height:
		for x in width:
			_links[Vector2i(x, y)] = []
	var seen := {start: true}
	var stack: Array[Vector2i] = [start]
	while not stack.is_empty():
		var cell: Vector2i = stack.back()
		var options: Array[Vector2i] = []
		for d in DIRS:
			var n := cell + d
			if in_bounds(n) and not seen.has(n):
				options.append(n)
		if options.is_empty():
			stack.pop_back()
			continue
		var next := options[rng.randi_range(0, options.size() - 1)]
		_links[cell].append(next)
		_links[next].append(cell)
		seen[next] = true
		stack.append(next)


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


func _id(cell: Vector2i) -> int:
	return cell.y * width + cell.x


func in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < width and cell.y < height


func linked(a: Vector2i, b: Vector2i) -> bool:
	return _links.has(a) and _links[a].has(b)


func neighbors(cell: Vector2i) -> Array:
	return _links[cell]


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
	for wall in walls:
		for box: AABB in (wall.parts if wall.open else [wall.box]):
			var hit: Variant = box.intersects_segment(from, to)
			if hit == null:
				continue
			var dist := from.distance_squared_to(hit)
			if dist < best_dist:
				best_dist = dist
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
