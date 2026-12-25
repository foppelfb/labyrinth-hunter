extends SceneTree
## Renders the giant model to tools/splash_base.png (then run stamp_version.gd).  Run: godot --path . --script tools/render_splash.gd
func _init() -> void:
	var vp := Window.new()
	var sv := SubViewport.new()
	sv.size = Vector2i(1280, 720)
	sv.transparent_bg = OS.get_environment("TRANSPARENT") != ""
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sv.msaa_3d = Viewport.MSAA_4X
	root.add_child(sv)
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR if OS.get_environment("TRANSPARENT") != "" else Environment.BG_COLOR
	env.background_color = Color("#0d0d0f")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.35, 0.37, 0.42)
	var we := WorldEnvironment.new(); we.environment = env; sv.add_child(we)
	var model: Node3D = (load("res://models/giant.glb") as PackedScene).instantiate()
	sv.add_child(model)
	var ap: AnimationPlayer = model.find_child("AnimationPlayer", true, false)
	if ap:
		print("anims: ", ap.get_animation_list())
		var a := "Alert" if ap.has_animation("Alert") else ap.get_animation_list()[0]
		ap.play(a); ap.seek(0.5, true); ap.pause()
	var key := DirectionalLight3D.new(); key.light_color = Color(1.0, 0.9, 0.75)
	key.light_energy = 1.6; key.rotation_degrees = Vector3(-30, 40, 0); sv.add_child(key)
	var rim := DirectionalLight3D.new(); rim.light_color = Color(0.5, 0.6, 1.0)
	rim.light_energy = 1.0; rim.rotation_degrees = Vector3(-10, -150, 0); sv.add_child(rim)
	var cam := Camera3D.new(); cam.fov = 30; sv.add_child(cam)
	await process_frame; await process_frame
	var aabb := AABB()
	var first := true
	for m in model.find_children("*", "MeshInstance3D", true, false):
		var b: AABB = (m as MeshInstance3D).global_transform * (m as MeshInstance3D).get_aabb()
		aabb = b if first else aabb.merge(b); first = false
	print("aabb ", aabb)
	var c := aabb.get_center()
	var yaw := float(OS.get_environment("YAW")) if OS.get_environment("YAW") != "" else 0.0
	model.rotation_degrees.y = yaw
	var dist := aabb.size.y * 2.3
	cam.position = c + Vector3(0, 0, dist)
	cam.look_at(c)
	for i in 5: await process_frame
	await RenderingServer.frame_post_draw
	var out := OS.get_environment("OUT") if OS.get_environment("OUT") != "" else "res://tools/splash_base.png"
	sv.get_texture().get_image().save_png(out)
	quit()
