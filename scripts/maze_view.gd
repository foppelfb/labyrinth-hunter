extends Node3D
## Meshes and collision for a maze. Walls are one MultiMesh.

const Surfaces := preload("res://scripts/surfaces.gd")

var maze
var _multi := MultiMesh.new()
var _shapes: Array[CollisionShape3D] = []
var _body := StaticBody3D.new()
var _arches := {}  # wall -> Node3D


func setup(p_maze) -> void:
	maze = p_maze
	var box := BoxMesh.new()
	var stone := Surfaces.stone("brick", 3.0)
	stone.vertex_color_use_as_albedo = true
	box.material = stone
	_multi.transform_format = MultiMesh.TRANSFORM_3D
	_multi.use_colors = true
	_multi.mesh = box
	_multi.instance_count = maze.walls.size()
	add_child(_body)
	var rng := RandomNumberGenerator.new()
	rng.seed = maze.seed_value
	for i in maze.walls.size():
		var wall = maze.walls[i]
		_multi.set_instance_transform(i, _transform(wall))
		var shade := rng.randf_range(0.9, 1.1)  # slight variation between walls
		_multi.set_instance_color(i, Color(shade, shade, shade))
		var shape := CollisionShape3D.new()
		var cube := BoxShape3D.new()
		cube.size = wall.box.size
		shape.shape = cube
		shape.position = wall.box.get_center()
		_body.add_child(shape)
		_shapes.append(shape)
	var walls := MultiMeshInstance3D.new()
	walls.multimesh = _multi
	add_child(walls)
	_build_outer()
	_build_floor()


const ARCH_RADIUS := 0.47  # fits the opening of models/door.glb
const ARCH_SPRING := 1.98  # height where the curve starts; the player is 1.8 tall
const DOOR_MODEL_PATH := "res://models/door.glb"
const DOOR_MODEL_SIZE := Vector3(1.8886, 1.767, 0.8775)  # bounds of the unscaled model
const DOOR_MODEL_SCALE := Vector3(1.4, 1.9, 0.57)  # opening ~0.94 wide and ~2.45 high, a little thicker than the wall
const DOOR_BACKING := 0.1  # thickness of the plain wall left behind the model
const DOOR_MODEL_FLOOR := -0.89739  # lowest point of the unscaled model
const ARCH_SLICES := 24


## How far the opening's middle may sit from the wall's middle, so the door model stays inside the wall.
func door_room(wall) -> float:
	var along := 2 if wall.box.size.x < wall.box.size.z else 0
	return maxf(wall.box.size[along] / 2 - DOOR_MODEL_SIZE.x * DOOR_MODEL_SCALE.x / 2 - 0.05, 0.0)


## Replaces the wall by an archway whose middle is `offset` along the wall.
func open_arch(wall, offset: float) -> void:
	var i: int = maze.walls.find(wall)
	var box: AABB = wall.box
	var along := 2 if box.size.x < box.size.z else 0
	var mid: float = box.get_center()[along] + offset
	var parts: Array[AABB] = []
	parts.append(_slab(box, along, box.position[along], mid - ARCH_RADIUS, 0.0))
	parts.append(_slab(box, along, mid + ARCH_RADIUS, box.end[along], 0.0))
	var step := ARCH_RADIUS * 2 / ARCH_SLICES
	for n in ARCH_SLICES:
		var from := mid - ARCH_RADIUS + n * step
		var x := from + step / 2 - mid
		var bottom := ARCH_SPRING + sqrt(ARCH_RADIUS * ARCH_RADIUS - x * x)
		parts.append(_slab(box, along, from, from + step + 0.004, bottom))  # overlap: no seams for sight
	wall.open = true
	wall.parts = parts
	_shapes[i].disabled = true
	_multi.set_instance_transform(i, _transform(wall).scaled_local(Vector3.ZERO))
	_arches[wall] = _build_arch(wall, along, mid, parts)


func _slab(box: AABB, along: int, from: float, to: float, bottom: float) -> AABB:
	var position_ := box.position
	var size := box.size
	position_[along] = from
	size[along] = to - from
	position_.y = bottom
	size.y = box.end.y - bottom
	return AABB(position_, size)


func _build_arch(wall, along: int, mid: float, parts: Array[AABB]) -> Node3D:
	var arch := Node3D.new()
	add_child(arch)
	var stone := Surfaces.stone("brick", 3.0, Color(1.1, 1.1, 1.1))
	var model_scene: Variant = load(DOOR_MODEL_PATH) if ResourceLoader.exists(DOOR_MODEL_PATH) else null
	var across := 2 - (2 if wall.box.size.x < wall.box.size.z else 0)
	for part in parts:
		var look := part.size
		if model_scene != null:
			look[across] = DOOR_BACKING  # the model is the door; keep only a thin wall behind it
		_add_box(arch, part.get_center(), look, stone)
		var shape := CollisionShape3D.new()
		var cube := BoxShape3D.new()
		cube.size = part.size
		shape.shape = cube
		shape.position = part.get_center()
		var body := StaticBody3D.new()
		body.add_child(shape)
		arch.add_child(body)
	if model_scene != null:
		var model: Node3D = model_scene.instantiate()
		arch.add_child(model)
		var centre: Vector3 = wall.box.get_center()
		centre[along] = mid
		model.scale = DOOR_MODEL_SCALE
		model.position = Vector3(centre.x, -DOOR_MODEL_FLOOR * DOOR_MODEL_SCALE.y, centre.z)
		if along == 2:
			model.rotation.y = PI / 2  # the wall runs along z
		return arch
	# A thin glowing edge marks the arch as magic.
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(0.4, 0.8, 1.0)
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var centre: Vector3 = wall.box.get_center()
	centre[along] = mid
	var radius := ARCH_RADIUS + 0.035
	for face in [-1.0, 1.0]:
		var front := centre
		front[across] += face * (wall.box.size[across] / 2 + 0.008)
		for side in [-1.0, 1.0]:
			var jamb := front
			jamb[along] += side * radius
			jamb.y = ARCH_SPRING / 2
			var size := Vector3(0.07, ARCH_SPRING, 0.07)
			size[across] = 0.016
			_add_box(arch, jamb, size, glow)
		for n in ARCH_SLICES:
			var angle := PI * (n + 0.5) / ARCH_SLICES
			var point := front
			point[along] += cos(angle) * radius
			point.y = ARCH_SPRING + sin(angle) * radius
			var size := Vector3(0.07, 0.07, 0.07)
			size[along] = PI * radius / ARCH_SLICES + 0.03
			size[across] = 0.016
			var piece := _add_box(arch, point, size, glow)
			# Turn the piece to follow the curve.
			var tilt := angle - PI / 2
			piece.rotate(Vector3.BACK if along == 0 else Vector3.RIGHT, tilt if along == 0 else -tilt)
	return arch


func _add_box(parent: Node3D, center: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = center
	parent.add_child(node)
	return node


func _transform(wall) -> Transform3D:
	return Transform3D(Basis.from_scale(wall.box.size), wall.box.get_center())


## The outer wall is dark rock, so the player can tell no door will work there.
## It never opens, so it gets its own MultiMesh and is hidden in the brick one.
func _build_outer() -> void:
	var box := BoxMesh.new()
	box.material = Surfaces.stone("rock", 3.0)
	var outer: Array = maze.walls.filter(func(w): return w.outer)
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = box
	multi.instance_count = outer.size()
	for i in outer.size():
		multi.set_instance_transform(i, _transform(outer[i]))
		_multi.set_instance_transform(maze.walls.find(outer[i]), _transform(outer[i]).scaled_local(Vector3.ZERO))
	var node := MultiMeshInstance3D.new()
	node.multimesh = multi
	add_child(node)


func _build_floor() -> void:
	var size: Vector2 = Vector2(maze.width, maze.height) * maze.cell_size
	var plane := PlaneMesh.new()
	plane.size = size + Vector2.ONE  # beyond this is the landscape in the sky picture
	var dirt := Surfaces.stone("floor", 3.0, Color(0.55, 0.55, 0.55))
	plane.material = dirt
	var node := MeshInstance3D.new()
	node.mesh = plane
	node.position = Vector3(size.x / 2, 0, size.y / 2)
	add_child(node)
