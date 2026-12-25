extends "res://tests/test_case.gd"
## Pause menu, settings and sound hooks.

const Settings := preload("res://scripts/settings.gd")


func _escape() -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = KEY_ESCAPE
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()


func test_escape_pauses_and_resumes() -> void:
	var game = await make_game(2)
	_escape()
	check(tree.paused and game.pause_menu.visible, "Esc does not pause")
	var at: float = game.time
	await ticks(5)
	check(game.time == at, "time passed while paused")
	_escape()
	check(not tree.paused and not game.pause_menu.visible, "Esc does not resume")
	await ticks(5)
	check(game.time > at, "did not carry on")


func test_leaving_a_paused_game_unpauses() -> void:
	var game = await make_game(2)
	game.pause_menu.open()
	game.free()
	check(not tree.paused, "tree left paused")


func test_settings_apply_and_are_kept() -> void:
	var game = await make_game(2)
	game.pause_menu.open()
	game.pause_menu._sliders["field_of_view"].value = 95.0
	game.pause_menu._sliders["mouse_sensitivity"].value = 2.0
	game.pause_menu._sliders["master_volume"].value = 0.0
	check(game.player.camera.fov == 95.0 and game.flyover.fov == 95.0, "field of view not applied")
	check(game.player.look_sensitivity == 2.0, "mouse speed not applied")
	check(AudioServer.is_bus_mute(0), "volume 0 is not silent")
	game.pause_menu.close()
	Settings.reload()
	check(Settings.value("field_of_view") == 95.0, "not saved")
	for key in Settings.DEFAULTS:
		Settings.put(key, Settings.DEFAULTS[key])
	Settings.save()
	game.apply_settings()


func test_actions_ask_for_their_sounds() -> void:
	var game = await make_game(6)
	game.use_beacon()
	game.use_beacon()
	check(game.sound.played == ["beacon", "denied"], "played %s" % str(game.sound.played))
	game.sound.played.clear()
	game.sound.footsteps(1.5, false)
	game.sound.giant_moved(0, 3.0)
	check(game.sound.played == ["player_step", "giant_step"], "played %s" % str(game.sound.played))


func test_player_steps_last_as_long_as_the_movement() -> void:
	var game = await make_game(6)
	for running in [false, false, true]:
		game.sound.footsteps(0.05, running)
	check(game.sound.played == ["player_step", "player_run"], "played %s" % str(game.sound.played))
	game.sound.footsteps(0.0, false)
	check(game.sound._step_loop == "", "steps go on while standing")


func test_paint_sound_lasts_as_long_as_the_painting() -> void:
	var game = await make_game(6)
	for on in [true, true, false, true]:
		game.sound.painting(on)
	check(game.sound.played == ["paint", "paint"], "played %s" % str(game.sound.played))
