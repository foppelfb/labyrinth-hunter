extends MultiMeshInstance3D
## Painted marks. They are never removed during a game, and the Giant's
## senses do not know about them.

const SIZE := 0.45
const SPACING := 0.15
const BLOCK := 256

var marks: Array[Transform3D] = []
var hidden_marks := {}  # index -> true, while inside an open archway


func _ready() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_texture = _blob()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var quad := QuadMesh.new()
	quad.size = Vector2(SIZE, SIZE)
	quad.material = material
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = quad


func add_mark(point: Vector3, normal: Vector3) -> void:
	var up := Vector3.FORWARD if absf(normal.y) > 0.9 else Vector3.UP
	var side := up.cross(normal).normalized()
	var transform_ := Transform3D(Basis(side, normal.cross(side), normal), point + normal * 0.012)
	for mark in marks.slice(-8):
		if mark.origin.distance_to(transform_.origin) < SPACING:
			return
	marks.append(transform_)
	if marks.size() > multimesh.instance_count:
		multimesh.instance_count += BLOCK  # resizing clears the buffer
		for i in marks.size():
			_place(i)
	else:
		_place(marks.size() - 1)
	multimesh.visible_instance_count = marks.size()
	# Instances move the bounds; without this new marks can be culled away.
	custom_aabb = custom_aabb.expand(point) if marks.size() > 1 else AABB(point, Vector3.ONE * SIZE)


## Marks inside an open archway would hang in mid air, so hide them for a while.
func set_hidden(hole: AABB, hide_them: bool) -> void:
	for i in marks.size():
		if hole.has_point(marks[i].origin) and marks[i].origin.y > 0.05:
			if hide_them:
				hidden_marks[i] = true
			else:
				hidden_marks.erase(i)
			_place(i)


func _place(i: int) -> void:
	multimesh.set_instance_transform(i, marks[i].scaled_local(Vector3.ZERO) if hidden_marks.has(i) else marks[i])


func _blob() -> ImageTexture:
	var image := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for y in 64:
		for x in 64:
			var d := Vector2(x - 31.5, y - 31.5).length() / 32.0
			var inside := d + rng.randf_range(-0.15, 0.15) < 0.75
			image.set_pixel(x, y, Color(0.95, 0.75, 0.1, 1.0 if inside else 0.0))
	return ImageTexture.create_from_image(image)
