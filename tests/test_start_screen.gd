extends "res://tests/test_case.gd"

const GameScript := preload("res://scripts/game.gd")


func _key(code: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = true
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _fresh_game():
	GameScript.seen_start = false
	var game = GameScript.new()
	game.seed_value = 3
	game.input_override = Vector2(0, -1)
	tree.root.add_child(game)
	await ticks(3)
	return game


func test_start_screen_holds_everything_until_started() -> void:
	var game = await _fresh_game()
	var giant_at: Vector3 = game.giant.position
	check(game.waiting_to_start and game.hud._start.visible, "no start screen")
	check(game.flyover.current and not game.flyover.active, "not hovering overhead")
	game._process(10.0)
	await ticks(10)
	check(game.waiting_to_start and game.player.moving == false and game.giant.position == giant_at, "game ran behind it")
	game.begin()
	check(not game.waiting_to_start and not game.hud._start.visible and game.flyover.active, "did not start")
	GameScript.seen_start = true


func test_enter_and_space_start_it_and_a_new_maze_skips_it() -> void:
	for code in [KEY_ENTER, KEY_SPACE]:
		var game = await _fresh_game()
		_key(code)
		check(not game.waiting_to_start and game.flyover.active, "key %s did not start" % OS.get_keycode_string(code))
		game.free()
	var again = GameScript.new()
	again.seed_value = 4
	tree.root.add_child(again)
	await ticks(2)
	check(not again.waiting_to_start and again.flyover.active, "start screen shown again")


func test_start_screen_takes_turns_with_the_leaderboard() -> void:
	var progress = load("res://scripts/progress.gd").new()
	progress.complete_level(500)
	progress.die()
	var game = await _fresh_game()
	var screen = game.hud._start
	check(screen._text.modulate.a == 1.0 and screen._board.modulate.a == 0.0, "directions not first")
	screen._process(screen.DIRECTIONS_TIME)
	check(screen._text.modulate.a == 0.0 and screen._board.modulate.a == 1.0, "no leaderboard")
	var cells: Array = screen._board.find_children("*", "Label", true, false).map(func(l): return l.text)
	check(cells.has("LEADERBOARD") and cells.has("500"), "run not listed: %s" % [cells])
	screen._process(screen.BOARD_TIME)
	check(screen._text.modulate.a == 1.0 and screen._board.modulate.a == 0.0, "directions not back")
	GameScript.seen_start = true


func test_version_is_shown_on_both_screens() -> void:
	var version := FileAccess.get_file_as_string("res://VERSION").strip_edges()
	var screen = load("res://scripts/start_screen.gd").new()
	tree.root.add_child(screen)
	check(screen._version.text == "Version " + version, "start screen says '%s'" % screen._version.text)
	var expected: Image = load("res://tools/stamp_version.gd").stamped(version)
	var splash := Image.load_from_file(ProjectSettings.globalize_path("res://splash.png"))
	splash.convert(Image.FORMAT_RGBA8)
	check(splash.get_data() == expected.get_data(), "splash.png is stale: run tools/stamp_version.gd")


func test_start_screen_explains_the_game() -> void:
	var text: String = load("res://scripts/start_screen.gd").TEXT
	for word in ["Giant", "exit", "W A S D", "Shift", "[b]E[/b]", "archway", "outer wall", "Q"]:
		check(text.contains(word), "start screen lacks '%s'" % word)
