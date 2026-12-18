extends "res://tests/test_case.gd"
## Keyboard controls, sent through Godot's input system.


func _key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func test_movement_keys_and_running() -> void:
	var game = await make_game(2)
	game.input_override = null
	for pair in [[KEY_W, Vector2(0, -1)], [KEY_S, Vector2(0, 1)], [KEY_A, Vector2(-1, 0)], [KEY_D, Vector2(1, 0)],
			[KEY_UP, Vector2(0, -1)], [KEY_DOWN, Vector2(0, 1)], [KEY_LEFT, Vector2(-1, 0)], [KEY_RIGHT, Vector2(1, 0)]]:
		_key(pair[0], true)
		check(game._move_input() == pair[1], "key %s" % OS.get_keycode_string(pair[0]))
		_key(pair[0], false)
	_key(KEY_SHIFT, true)
	_key(KEY_W, true)
	await ticks(5)
	check(game.player.running, "Shift does not run")
	_key(KEY_SHIFT, false)
	_key(KEY_W, false)


func test_door_and_debug_keys() -> void:
	var game = await make_game(6)
	for wall in game.maze.walls:
		if not wall.outer and wall.box.size.x < wall.box.size.z:
			game.player.position = wall.box.get_center() * Vector3(1, 0, 1) - Vector3(1, 0, 0)
			game.player.rotation.y = -PI / 2
			break
	await ticks(1)
	_key(KEY_E, true)
	_key(KEY_E, false)
	check(game.doors.remaining == 2, "E does not use a door")
	check(not game.hud._debug.visible, "debug on by default")
	_key(KEY_F3, true)
	_key(KEY_F3, false)
	check(game.hud._debug.visible, "F3 does not toggle")
	_key(KEY_Q, true)
	_key(KEY_Q, false)
	check(game.beacon.visible and game.beacon.remaining == 2, "Q does not light a beacon")
