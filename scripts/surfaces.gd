extends RefCounted
## Stone materials. World-space triplanar mapping keeps one stone size on any box.

static func stone(prefix: String, metres_per_tile: float, tint := Color.WHITE) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.albedo_texture = load("res://textures/%s_color.jpg" % prefix)
	m.normal_enabled = true
	m.normal_texture = load("res://textures/%s_normal.jpg" % prefix)
	m.roughness_texture = load("res://textures/%s_rough.jpg" % prefix)
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE / metres_per_tile
	return m
