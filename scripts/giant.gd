extends Node3D
## The Giant's body: walks the corridor center lines toward the brain's target.

const Brain := preload("res://scripts/brain.gd")

var maze
var config
var brain := Brain.new()
var _visited := {}
var _search_cell := Vector2i(-1, -1)
var _arrived := false
var _listening := 0.0
var _last_state := Brain.State.SEARCH
var model: Node3D
var _animations: AnimationPlayer


func setup(p_maze, p_config) -> void:
	maze = p_maze
	config = p_config
	position = maze.center(maze.exit)
	rotation.y = PI  # face into the maze
	if ResourceLoader.exists(config.giant_model_path):
		attach_model(load(config.giant_model_path))
	else:
		_build_body()


func eye() -> Vector3:
	return position + Vector3(0, config.giant_eye_height, 0)


func arrived() -> bool:
	return _arrived


func step(delta: float) -> void:
	_visited[maze.cell_of(position)] = true
	# Trail gone cold: stand and listen. Anything he senses ends the pause at once.
	if brain.state != Brain.State.SEARCH:
		_listening = 0.0
	elif _last_state == Brain.State.INVESTIGATE:
		_listening = config.giant_listen_time
	_last_state = brain.state
	if _listening > 0.0:
		_listening -= delta
		_arrived = false
		play("idle")
		return
	var before := position
	var goal := brain.target
	if brain.state == Brain.State.SEARCH:
		if _search_cell.x < 0 or maze.cell_of(position) == _search_cell:
			_search_cell = _nearest_unvisited()
		goal = maze.center(_search_cell)
	else:
		_search_cell = Vector2i(-1, -1)
	var budget: float = config.giant_speed * delta
	var points: Array[Vector3] = maze.route(position, goal)
	while budget > 0.0 and not points.is_empty():
		var to := points[0] - position
		if to.length() > 0.001:
			rotation.y = lerp_angle(rotation.y, atan2(-to.x, -to.z), minf(1.0, delta * 8.0))
		if to.length() <= budget:
			budget -= to.length()
			position = points.pop_front()
		else:
			position += to.normalized() * budget
			budget = 0.0
	_arrived = points.is_empty()
	play("idle" if position.is_equal_approx(before) else "walk")


func _nearest_unvisited() -> Vector2i:
	var queue: Array[Vector2i] = [maze.cell_of(position)]
	var seen := {queue[0]: true}
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_front()
		if not _visited.has(cell):
			return cell
		for n: Vector2i in maze.neighbors(cell):
			if not seen.has(n):
				seen[n] = true
				queue.append(n)
	_visited.clear()  # everywhere searched: start over
	return maze.exit if maze.cell_of(position) != maze.exit else maze.start


## Shows a model instead of the placeholder: feet on the floor, fitted in height.
func attach_model(scene: PackedScene) -> void:
	for child in get_children():
		child.free()
	model = Node3D.new()
	var body: Node3D = scene.instantiate()
	model.add_child(body)
	var bounds := _bounds(body, Transform3D.IDENTITY)
	var factor: float = config.giant_model_scale
	if factor <= 0.0:
		factor = config.giant_model_height / maxf(bounds.size.y, 0.001)
	model.scale = Vector3.ONE * factor
	model.rotation_degrees.y = config.giant_model_yaw
	model.position.y = -bounds.position.y * factor
	add_child(model)
	var players := body.find_children("*", "AnimationPlayer", true, false)
	_animations = players[0] if not players.is_empty() else null
	play("idle")


## Plays the configured animation for walk, idle or attack, if the model has one.
func play(kind: String) -> void:
	if _animations == null:
		return
	var anim := _find_animation(kind)
	if anim == "" or _animations.assigned_animation == anim:
		return
	if kind != "attack":
		_animations.get_animation(anim).loop_mode = Animation.LOOP_LINEAR
	var speed := 1.0
	if kind == "walk" and anim == config.giant_anim_walk and config.giant_anim_walk_speed > 0.0:
		speed = config.giant_speed / config.giant_anim_walk_speed
	_animations.play(anim, 0.3, speed)


func _find_animation(kind: String) -> String:
	var wanted: String = config.get("giant_anim_" + kind)
	if _animations.has_animation(wanted):
		return wanted
	for anim in _animations.get_animation_list():
		if anim.to_lower().contains(kind):
			return anim
	return ""


func _bounds(node: Node, parent: Transform3D) -> AABB:
	var here := parent
	if node is Node3D:
		here = parent * (node as Node3D).transform
	var box := AABB()
	if node is VisualInstance3D:
		box = here * (node as VisualInstance3D).get_aabb()
	for child in node.get_children():
		var other := _bounds(child, here)
		if other.has_volume():
			box = box.merge(other) if box.has_volume() else other
	return box


## Placeholder: narrow and hunched, so it fits the corridors.
func _build_body() -> void:
	var skin := _material(Color(0.62, 0.6, 0.58))
	var cloth := _material(Color(0.22, 0.2, 0.18))
	var hair := _material(Color(0.03, 0.03, 0.03))
	var s: float = config.giant_model_height / 13.9
	for side in [-1.0, 1.0]:
		_part(Vector3(side * 0.55, 2.8, 0) * s, Vector3(0.7, 5.6, 0.8) * s, skin)
		_part(Vector3(side * 1.35, 7.3, -0.4) * s, Vector3(0.55, 6.2, 0.65) * s, skin)
	_part(Vector3(0, 6.0, 0) * s, Vector3(2.0, 1.9, 1.2) * s, cloth)
	_part(Vector3(0, 9.2, -0.3) * s, Vector3(2.3, 4.6, 1.3) * s, skin)
	_part(Vector3(0, 12.6, -1.0) * s, Vector3(1.5, 1.9, 1.4) * s, skin)
	_part(Vector3(0, 13.0, -0.9) * s, Vector3(1.8, 1.8, 1.8) * s, hair)
	_part(Vector3(0, 11.9, -1.75) * s, Vector3(1.5, 2.4, 0.15) * s, hair)
	for side in [-1.0, 1.0]:
		var glint := _material(Color.WHITE)
		glint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_part(Vector3(side * 0.3, 12.8, -1.86) * s, Vector3(0.14, 0.08, 0.05) * s, glint)


func _material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	return m


func _part(pos: Vector3, size: Vector3, material: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = pos
	add_child(node)
