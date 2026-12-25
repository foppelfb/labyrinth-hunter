extends Node
## Magic doors: open one inner wall for good. The player can walk through it any number of times.

signal passed_through
signal opened(hole: AABB)

var view
var remaining := 0
var used := 0  # each costs points, unlimited or not
var unlimited := false  # `remaining` stays as it is
var _open: Array[Dictionary] = []  # {wall, axis, plane, last, hole}


func setup(p_view, count: int) -> void:
	view = p_view
	remaining = count


## Returns "" on success, otherwise why no door was placed.
func use(eye: Vector3, forward: Vector3, reach: float) -> String:
	if remaining <= 0:
		return "No doors left"
	var hit: Dictionary = view.maze.raycast(eye, eye + forward * reach)
	if hit.is_empty():
		return "No wall in reach"
	var wall = hit.wall
	if wall.outer:
		return "The outer wall resists the magic"
	if wall.open:
		return "There is already a door here"
	var axis := 0 if wall.box.size.x < wall.box.size.z else 2
	var plane: float = wall.box.get_center()[axis]
	if not unlimited:
		remaining -= 1
	used += 1
	# The arch appears where the player aims, clear of the neighbouring walls.
	var across := 2 - axis
	var room: float = view.door_room(wall)
	var offset := clampf(hit.point[across] - wall.box.get_center()[across], -room, room)
	view.open_arch(wall, offset)
	var hole: AABB = wall.box.grow(0.05)
	hole.position[across] = wall.box.get_center()[across] + offset - view.ARCH_RADIUS
	hole.size[across] = view.ARCH_RADIUS * 2
	hole.position.y = 0.0
	hole.size.y = view.ARCH_SPRING + view.ARCH_RADIUS
	_open.append({"wall": wall, "axis": axis, "plane": plane,
		"last": eye[axis] - plane, "hole": hole})
	opened.emit(hole)
	return ""


func update(player_pos: Vector3, _radius: float) -> void:
	for door: Dictionary in _open:
		var axis: int = door.axis
		var across: int = 2 - axis
		var box: AABB = door.wall.box
		var offset: float = player_pos[axis] - door.plane
		var in_span: bool = player_pos[across] > box.position[across] and player_pos[across] < box.end[across]
		# Only a crossing inside the opening counts, not walking round by corridors.
		if in_span and minf(absf(offset), absf(door.last)) < 1.0 and signf(offset) != signf(door.last):
			passed_through.emit()
		door.last = offset
