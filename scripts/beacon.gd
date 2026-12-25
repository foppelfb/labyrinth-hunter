extends Node3D
## The pillar of light over the exit. Purely visual: no sense of the Giant picks it up.

const MODEL := preload("res://models/pillar_of_light.glb")
const BEAM_LENGTH := 500.0  # carries the light up above the walls, seen from anywhere
const BEAM_RADIUS := 0.4

var remaining := 0
var used := 0  # each costs points, unlimited or not
var unlimited := false  # `remaining` stays as it is
var time_left := 0.0
var duration := 0.0


func setup(maze, config) -> void:
	remaining = config.beacon_count
	duration = config.beacon_duration
	position = maze.center(maze.exit)
	var model: Node3D = MODEL.instantiate()
	add_child(model)
	var bounds := _bounds(model)
	var factor: float = config.beacon_model_scale
	model.scale = Vector3.ONE * factor
	model.position.y = -bounds.position.y * factor  # standing on the floor
	_glow(model)
	var top: float = bounds.size.y * factor
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(1.0, 0.85, 0.35, 0.7)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.disable_fog = true
	var beam := CylinderMesh.new()
	beam.top_radius = BEAM_RADIUS
	beam.bottom_radius = BEAM_RADIUS
	beam.height = BEAM_LENGTH
	beam.material = material
	var node := MeshInstance3D.new()
	node.mesh = beam
	node.position.y = top + BEAM_LENGTH / 2
	add_child(node)
	visible = false


## Returns "" on success, otherwise why nothing happened.
func use() -> String:
	if visible:
		return "The beacon is already lit"
	if remaining <= 0:
		return "No beacons left"
	if not unlimited:
		remaining -= 1
	used += 1
	time_left = duration
	visible = true
	return ""


func update(delta: float) -> void:
	if not visible:
		return
	time_left -= delta
	if time_left <= 0.0:
		visible = false


## The model shines like light: unlit, and not dimmed by haze.
func _glow(model: Node) -> void:
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for i in mesh.mesh.get_surface_count():
			var material: StandardMaterial3D = mesh.mesh.surface_get_material(i).duplicate()
			material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			material.disable_fog = true
			mesh.set_surface_override_material(i, material)


func _bounds(node: Node) -> AABB:
	var box := AABB()
	for mesh: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		var part: AABB = mesh.get_aabb()
		box = part if box.size == Vector3.ZERO else box.merge(part)
	return box
