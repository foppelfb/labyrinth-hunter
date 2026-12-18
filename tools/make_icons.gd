extends SceneTree
## Renders the HUD icons from the 3D models. Run after changing a model:
##   godot --path . -s res://tools/make_icons.gd
## The doorway is not used in 3D, so only these pictures go into the game.

const SIZE := 160
const JOBS := {
	"res://models/originals/stone_doorway_3k.glb": "res://textures/icon_door.png",
	"res://models/pillar_of_light.glb": "res://textures/icon_pillar.png",
}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	for source: String in JOBS:
		await _render(source, JOBS[source])
	quit()


func _render(source: String, target: String) -> void:
	var document := GLTFDocument.new()
	var state := GLTFState.new()
	if document.append_from_file(source, state) != OK:
		push_error("cannot read " + source)
		return
	var model := document.generate_scene(state)
	var viewport := SubViewport.new()
	viewport.size = Vector2i(SIZE, SIZE)
	viewport.transparent_bg = true
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	viewport.add_child(model)
	var box := AABB()
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var part: AABB = mesh.global_transform * mesh.get_aabb()
		box = part if box.size == Vector3.ZERO else box.merge(part)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-35, 25, 0)
	viewport.add_child(light)
	var environment := Environment.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color.WHITE
	environment.ambient_light_energy = 0.55
	environment.background_mode = Environment.BG_CLEAR_COLOR
	var world := WorldEnvironment.new()
	world.environment = environment
	viewport.add_child(world)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = maxf(box.size.x, box.size.y) * 1.1
	viewport.add_child(camera)
	camera.position = box.get_center() + Vector3(0, 0, maxf(box.size.x, box.size.y) * 3)
	camera.look_at(box.get_center())
	for i in 10:
		await process_frame
	var image := viewport.get_texture().get_image()
	print(target, " ", image.get_size(), " opaque pixels ", _opaque(image))
	image.save_png(target)
	viewport.queue_free()
	await process_frame


func _opaque(image: Image) -> int:
	var count := 0
	for y in image.get_height():
		for x in image.get_width():
			if image.get_pixel(x, y).a > 0.5:
				count += 1
	return count
