extends CanvasLayer
## Door count, messages, the end screen and the F3 debug view.

var game
var _icons := {}  # "door" / "beacon" -> Array[TextureRect], one per item
var _rows := VBoxContainer.new()
const StartScreen := preload("res://scripts/start_screen.gd")
const Scoreboard := preload("res://scripts/scoreboard.gd")

var _message := Label.new()
var _start := StartScreen.new()
var board := Scoreboard.new()
var _status := Label.new()
var _dot := ColorRect.new()
var _debug := Label.new()
var _markers := MultiMeshInstance3D.new()
var _message_until := 0.0


func setup(p_game) -> void:
	game = p_game
	_rows.position = Vector2(16, 12)
	_rows.add_theme_constant_override("separation", 6)
	_rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_row("door", "E", load("res://textures/icon_door.png"), game.config.door_count)
	_add_row("beacon", "Q", load("res://textures/icon_pillar.png"), game.config.beacon_count)
	_debug.position = Vector2(16, 180)  # below the item rows
	_debug.visible = false
	_message.set_anchors_preset(Control.PRESET_FULL_RECT)
	_message.offset_top = 240  # keep the crosshair clear
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_message.add_theme_font_size_override("font_size", 32)
	_status.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_status.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_status.offset_top = 12
	_status.offset_right = -16
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_status.add_theme_font_size_override("font_size", 24)
	_dot.size = Vector2(4, 4)
	_dot.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_KEEP_SIZE)
	for control in [_dot, _rows, _status, _debug, _message]:
		control.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if control is Label:
			control.add_theme_constant_override("outline_size", 6)
			control.add_theme_color_override("font_outline_color", Color.BLACK)
		add_child(control)
	add_child(board)
	_build_markers()
	if not game.intro_enabled:
		flash("Click to look around.  Find the exit.")
	refresh()


## One row per item: the key that uses it, then one picture for each left.
func _add_row(id: String, key: String, picture: Texture2D, count: int) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var badge := Label.new()
	badge.text = key
	badge.custom_minimum_size = Vector2(44, 44)
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.add_theme_font_size_override("font_size", 24)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.08, 0.1, 0.8)
	style.border_color = Color(0.9, 0.9, 0.9, 0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	badge.add_theme_stylebox_override("normal", style)
	row.add_child(badge)
	_icons[id] = []
	for i in count:
		var icon := TextureRect.new()
		icon.texture = picture
		icon.custom_minimum_size = Vector2(72, 72)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(icon)
		_icons[id].append(icon)
	_rows.add_child(row)


func show_start_screen() -> void:
	_start.start_pressed.connect(game.begin)
	add_child(_start)
	_status.hide()
	_rows.hide()
	_message.text = ""


func hide_start_screen() -> void:
	_start.hide()
	_status.show()
	_rows.show()
	flash("Click to look around.  Find the exit.")


func set_crosshair(shown: bool) -> void:
	_dot.visible = shown


func flash(text: String) -> void:
	if text != "":
		_message.text = text
		_message_until = game.time + 3.0


func toggle_debug() -> void:
	_debug.visible = not _debug.visible
	_markers.visible = _debug.visible
	refresh()


func refresh() -> void:
	for pair in [["door", game.doors.remaining], ["beacon", game.beacon.remaining]]:
		for i in _icons[pair[0]].size():
			_icons[pair[0]][i].visible = i < pair[1]
	var score: int = game.progress.score
	_status.text = "Level %d\nPoints %d\nScore %d" % [game.level,
			game.earned if game.result == game.Result.WON else game.points(), score]
	_status.visible = game.result != game.Result.LOST and not game.waiting_to_start
	match game.result:
		game.Result.WON:
			_message.text = "Level %d cleared!  +%d points\nScore %d   Best %d\nPress R for level %d" % [
					game.level, game.earned, score, game.progress.best, game.progress.level]
			_message.offset_top = 560  # leave the view of the maze clear
		game.Result.LOST:
			_message.text = ""  # the scoreboard says it
		_:
			if game.time > _message_until:
				_message.text = ""
	if _debug.visible:
		_refresh_debug()


func _refresh_debug() -> void:
	var noise := 0.0
	if game.player.moving:
		noise = game.config.run_noise_range if game.player.running else game.config.walk_noise_range
	var lines: Array[String] = []
	for i in game.giants.size():
		var each = game.giants[i]
		lines.append("Giant %d: %s  distance %.0f m  sees %s  hears %s" % [i + 1,
				game.Brain.State.keys()[each.brain.state], each.position.distance_to(game.player.position),
				game.senses[i].sees, game.senses[i].hears])
	lines.append("your noise %.0f m  scent points %d" % [noise, game.scent.points.size()])
	lines.append("seed %d (%s, %d rooms)  fps %d" % [game.seed_value, game.maze.style,
			game.maze.rooms.size(), Engine.get_frames_per_second()])
	_debug.text = "\n".join(lines)
	var points: Array = game.scent.points
	var multi := _markers.multimesh
	multi.instance_count = points.size() + game.giants.size()
	for i in points.size():
		var fresh: float = 1.0 - (game.time - points[i].time) / game.scent.lifetime
		multi.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * maxf(fresh, 0.1)), points[i].pos + Vector3(0, 0.2, 0)))
	for i in game.giants.size():
		var each = game.giants[i]
		var goal: Vector3 = each.brain.target if each.brain.state != game.Brain.State.SEARCH else each.position
		multi.set_instance_transform(points.size() + i, Transform3D(Basis.from_scale(Vector3(2, 30, 2)), goal))


func _build_markers() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.9, 0.2, 0.9)
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var ball := BoxMesh.new()
	ball.size = Vector3(0.2, 0.2, 0.2)
	ball.material = material
	_markers.multimesh = MultiMesh.new()
	_markers.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_markers.multimesh.mesh = ball
	_markers.custom_aabb = AABB(Vector3(-10, -1, -10), Vector3(200, 20, 200))  # covers 41 x 41 cells
	_markers.visible = false
	game.add_child(_markers)
