extends Camera3D
## The bird's-eye flight: down onto the start, and back up after escaping.

var active := false
var _ground: Transform3D
var _overhead: Transform3D
var _descending := true
var _hold := 0.0
var _duration := 1.0
var _elapsed := 0.0


var tilt := 55.0  # degrees below the horizon; 90 would be straight down


## The bird's-eye view: from the south, looking down at an angle, north ahead,
## far enough away that the whole maze and the Giant's height are in frame.
func overhead_of(maze) -> Transform3D:
	var size: Vector2 = Vector2(maze.width, maze.height) * maze.cell_size
	var middle := Vector3(size.x / 2, 0, size.y / 2)
	var basis_ := Basis(Vector3.RIGHT, -deg_to_rad(tilt))
	var view := get_viewport().get_visible_rect().size
	var half_height := tan(deg_to_rad(fov / 2)) * 0.9  # leave a margin
	var half_width := half_height * view.x / view.y
	var distance := 0.0
	for x in [-size.x / 2, size.x / 2]:
		for z in [-size.y / 2, size.y / 2]:
			for y in [0.0, 14.0]:
				var corner := basis_.inverse() * Vector3(x, y, z)  # in camera axes
				distance = maxf(distance, corner.z + absf(corner.y) / half_height)
				distance = maxf(distance, corner.z + absf(corner.x) / half_width)
	return Transform3D(basis_, middle + basis_.z * distance)


## Hover at the bird's-eye view without moving, until start() is called.
func show_overhead(maze) -> void:
	_overhead = overhead_of(maze)
	global_transform = _overhead
	make_current()


func start(maze, ground: Transform3D, descending: bool, hold: float, duration: float) -> void:
	_ground = ground
	_overhead = overhead_of(maze)
	_descending = descending
	_hold = hold
	_duration = maxf(duration, 0.01)
	_elapsed = 0.0
	active = true
	global_transform = pose(0.0 if descending else 1.0)
	make_current()


## Returns true once the flight has arrived.
func advance(delta: float) -> bool:
	_elapsed += delta
	var progress := clampf((_elapsed - _hold) / _duration, 0.0, 1.0)
	global_transform = pose(progress if _descending else 1.0 - progress)
	if progress < 1.0:
		return false
	active = false
	return true


## k = 0 is overhead, 1 is at eye level. Sideways movement finishes early, so the
## last part is a straight drop that never cuts through a wall.
func pose(k: float) -> Transform3D:
	var sideways := smoothstep(0.0, 0.7, k)
	var origin := _overhead.origin.lerp(_ground.origin, sideways)
	origin.y = lerpf(_overhead.origin.y, _ground.origin.y, smoothstep(0.0, 1.0, k))
	var turn := smoothstep(0.55, 1.0, k)
	var rotation_ := _overhead.basis.get_rotation_quaternion().slerp(_ground.basis.get_rotation_quaternion(), turn)
	return Transform3D(Basis(rotation_), origin)
