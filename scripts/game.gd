extends Node3D
## One game: builds the maze and runs the rules each physics tick.

const Maze := preload("res://scripts/maze.gd")
const MazeView := preload("res://scripts/maze_view.gd")
const Player := preload("res://scripts/player.gd")
const Giant := preload("res://scripts/giant.gd")
const Brain := preload("res://scripts/brain.gd")
const Senses := preload("res://scripts/senses.gd")
const Paint := preload("res://scripts/paint.gd")
const Doors := preload("res://scripts/doors.gd")
const Hud := preload("res://scripts/hud.gd")
const Beacon := preload("res://scripts/beacon.gd")
const Flyover := preload("res://scripts/flyover.gd")
const Settings := preload("res://scripts/settings.gd")
const Sound := preload("res://scripts/sound.gd")
const PauseMenu := preload("res://scripts/pause_menu.gd")

## Shown once per run of the program, not after R.
static var seen_start := false

enum Result { PLAYING, WON, LOST }

const FOG_DENSITY := 0.004

var config: Resource = preload("res://config/game.tres")
var seed_value := -1  # set before adding to the tree to replay a maze
var maze
var view := MazeView.new()
var player := Player.new()
var giant := Giant.new()
var paint := Paint.new()
var doors := Doors.new()
var hud := Hud.new()
var beacon := Beacon.new()
var flyover := Flyover.new()
var sound := Sound.new()
var pause_menu := PauseMenu.new()
var _was_captured := false
var intro_enabled := true
var intro := false  # true while falling onto the start; the game waits
var waiting_to_start := false  # the start screen is up
var _environment := Environment.new()
var scent
var result := Result.PLAYING
var time := 0.0
var sees := false
var hears := false
## Tests set these to drive the game without a keyboard.
var input_override: Variant = null  # Vector2
var run_override := false
var giant_active := true


func _ready() -> void:
	if seed_value < 0:
		seed_value = randi()
	maze = Maze.new(config.maze_width, config.maze_height, config.cell_size,
			config.wall_height, config.wall_thickness, seed_value, config.loop_share, config.max_rooms)
	_build_sky()
	for node in [view, player, giant, paint, doors, beacon, flyover, hud, sound, pause_menu]:
		add_child(node)
	view.setup(maze)
	player.setup(config)
	player.position = maze.center(maze.start)
	_face_open_passage()
	player.camera.make_current()
	giant.setup(maze, config)
	doors.setup(view, config.door_count)
	beacon.setup(maze, config)
	sound.setup(giant)
	doors.passed_through.connect(giant.brain.lose_player)
	doors.passed_through.connect(sound.play.bind("door_pass"))
	pause_menu.settings_changed.connect(apply_settings)
	pause_menu.closed.connect(_on_resumed)
	pause_menu.new_maze_pressed.connect(func(): get_tree().reload_current_scene())
	doors.opened.connect(paint.set_hidden.bind(true))
	scent = Senses.Scent.new(config.scent_lifetime)
	hud.setup(self)
	apply_settings()
	flyover.tilt = config.overhead_tilt
	if intro_enabled:
		intro = true
		hud.set_crosshair(false)
		if seen_start:
			_begin_flight()
		else:
			waiting_to_start = true
			flyover.show_overhead(maze)
			hud.show_start_screen()


func _begin_flight() -> void:
	flyover.start(maze, player.camera.global_transform, true, config.intro_hold, config.flight_time)


func apply_settings() -> void:
	player.look_sensitivity = Settings.value("mouse_sensitivity")
	player.camera.fov = Settings.value("field_of_view")
	flyover.fov = player.camera.fov
	if waiting_to_start:
		flyover.show_overhead(maze)
	Sound.apply_volumes()
	_apply_fullscreen()


func _apply_fullscreen() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var wanted: bool = Settings.value("fullscreen")
	var mode := DisplayServer.window_get_mode()
	var full := mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	if wanted != full:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if wanted else DisplayServer.WINDOW_MODE_WINDOWED)


func _on_resumed() -> void:
	if not waiting_to_start and result == Result.PLAYING:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _notification(what: int) -> void:
	# Switching away must not leave the Giant hunting.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and _in_play():
		pause_menu.open()


func _in_play() -> bool:
	return not waiting_to_start and not intro and result == Result.PLAYING


## Called by the start screen, or Enter / Space.
func begin() -> void:
	if not waiting_to_start:
		return
	waiting_to_start = false
	seen_start = true
	hud.hide_start_screen()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED  # the press was a click, so the browser allows it
	_begin_flight()


func _process(delta: float) -> void:
	# A browser keeps Esc to itself and only frees the mouse, so pause on that.
	var captured := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	if OS.has_feature("web") and _was_captured and not captured and _in_play():
		pause_menu.open()
	_was_captured = captured
	if flyover.active and flyover.advance(delta) and intro:
		_land()
	# Haze is for eye level; from above it would hide the maze.
	var height := get_viewport().get_camera_3d().global_position.y
	_environment.fog_density = FOG_DENSITY * clampf(1.0 - (height - 2.0) / 25.0, 0.0, 1.0)


func _land() -> void:
	intro = false
	flyover.active = false
	player.camera.make_current()
	hud.set_crosshair(true)
	hud.flash("Click to look around.  Find the exit.")


func _physics_process(delta: float) -> void:
	if intro or result != Result.PLAYING:
		return
	time += delta
	var input := _move_input()
	var run: bool = run_override if input_override != null else Input.is_physical_key_pressed(KEY_SHIFT)
	var player_before := player.position
	var giant_before := giant.position
	player.step(input, run)
	var painting := false
	if input_override == null and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) \
			and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		painting = paint_ahead()
	sound.painting(painting)
	doors.update(player.position, Player.RADIUS)
	scent.update(player.position, time)
	beacon.update(delta)
	if giant_active:
		_update_giant(delta)
	sound.footsteps(player.position.distance_to(player_before), player.running,
			giant.position.distance_to(giant_before))
	_check_outcome()
	hud.refresh()


func _update_giant(delta: float) -> void:
	sees = Senses.can_see(maze, giant.eye(), player.position)
	hears = Senses.can_hear(giant.position, player.position, player.moving, player.running, config)
	var smell: Dictionary = scent.pick(giant.position, config.smell_range, giant.brain.last_scent_time, time)
	var was_pursuing: bool = giant.brain.state == Brain.State.PURSUE
	giant.brain.update(sees, hears, player.position, smell, giant.arrived())
	if not was_pursuing and giant.brain.state == Brain.State.PURSUE:
		sound.play("giant_alert")
	giant.step(delta)


func _check_outcome() -> void:
	if player.position.z < -0.5:
		_end(Result.WON)
	elif giant_active and _caught():
		_end(Result.LOST)


func _caught() -> bool:
	var gap := Vector2(player.position.x - giant.position.x, player.position.z - giant.position.z)
	if gap.length() > config.catch_radius:
		return false
	# Never through a wall, including one with an open magic door.
	var a: Vector2i = maze.cell_of(giant.position)
	var b: Vector2i = maze.cell_of(player.position)
	return maze.open_between(a, b)


func _end(outcome: Result) -> void:
	result = outcome
	sound.stop_steps()
	sound.painting(false)
	if outcome == Result.LOST:
		giant.play("attack")
		sound.play("giant_attack")
		sound.play("caught")
	elif outcome == Result.WON:
		sound.play("escaped")
		giant.play("idle")  # Alert: he stops and looks around for you
		flyover.start(maze, player.camera.global_transform, false, 0.0, config.flight_time)
		hud.set_crosshair(false)
	hud.refresh()


## Returns true if something was in reach to paint.
func paint_ahead() -> bool:
	var from := player.camera.global_position
	var to: Vector3 = from - player.camera.global_basis.z * config.paint_reach
	var hit: Dictionary = maze.raycast(from, to)
	var floor_hit: Variant = Plane(Vector3.UP, 0).intersects_segment(from, to)
	if floor_hit != null and (hit.is_empty() or from.distance_to(floor_hit) < from.distance_to(hit.point)):
		paint.add_mark(floor_hit, Vector3.UP)
	elif not hit.is_empty():
		paint.add_mark(hit.point, hit.normal)
	else:
		return false
	return true


func use_door() -> void:
	var eye := player.camera.global_position
	var forward := -player.global_basis.z  # level, so looking up or down still works
	var refusal: String = doors.use(eye, forward, config.door_reach)
	sound.play("door_open" if refusal == "" else "denied")
	hud.flash(refusal)


func use_beacon() -> void:
	var refusal: String = beacon.use()
	sound.play("beacon" if refusal == "" else "denied")
	hud.flash(refusal)
	hud.refresh()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED \
			and not waiting_to_start:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not intro:
		player.look(event.relative)
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_ENTER, KEY_KP_ENTER:
				begin()
			KEY_SPACE:
				if waiting_to_start:
					begin()
				elif intro:
					_land()
			KEY_E:
				if result == Result.PLAYING and not intro:
					use_door()
			KEY_Q:
				if result == Result.PLAYING and not intro:
					use_beacon()
			KEY_R:
				if result != Result.PLAYING:
					get_tree().reload_current_scene()
			KEY_F3:
				hud.toggle_debug()


func _move_input() -> Vector2:
	if input_override != null:
		return input_override
	var key := func(a: Key, b: Key) -> float:
		return 1.0 if Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b) else 0.0
	return Vector2(key.call(KEY_D, KEY_RIGHT) - key.call(KEY_A, KEY_LEFT),
			key.call(KEY_S, KEY_DOWN) - key.call(KEY_W, KEY_UP))


func _face_open_passage() -> void:
	var dir: Vector2i = maze.neighbors(maze.start)[0] - maze.start
	player.rotation.y = atan2(-dir.x, -dir.y)


func _build_sky() -> void:
	var environment := _environment
	var panorama := PanoramaSkyMaterial.new()
	panorama.panorama = load("res://textures/sky.jpg")
	var sky := Sky.new()
	sky.sky_material = panorama
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.7, 0.7, 0.75)
	environment.ambient_light_energy = 0.95
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.66, 0.74, 0.82)  # the horizon
	environment.fog_sky_affect = 0.0
	environment.fog_density = FOG_DENSITY
	var world := WorldEnvironment.new()
	world.environment = environment
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 0, 0)  # from the south, as in the sky picture
	sun.light_color = Color(1.0, 0.95, 0.85)
	sun.light_energy = 1.0
	add_child(sun)
