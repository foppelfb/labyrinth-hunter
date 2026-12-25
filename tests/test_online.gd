extends "res://tests/test_case.gd"
## The online leaderboard, with the network played by `_answer`.

const Progress := preload("res://scripts/progress.gd")
const OnlineBoard := preload("res://scripts/online_board.gd")

var sent: Array = []  # {method, body}
var result := HTTPRequest.RESULT_SUCCESS
var status := 200
var reply := '{"entries":[{"name":"World","score":9000,"level":12}],"rank":1}'


func _online() -> void:
	Engine.set_meta("online_url", "https://example.invalid/")
	Engine.set_meta("online_transport", _answer)


func _answer(method: int, _url: String, body: String, finish: Callable) -> void:
	sent.append({"method": method, "body": JSON.parse_string(body) if body != "" else null})
	finish.call(result, status, PackedStringArray(), reply.to_utf8_buffer())


func _posts() -> Array:
	return sent.filter(func(s): return s.method == HTTPClient.METHOD_POST)


## A run at level 3 with 900 points that has just ended.
func _dead_game(cheated := false):
	var progress = Progress.new()
	progress.level = 3
	progress.score = 900
	progress.cheated = cheated
	progress.save()
	var game = await make_game(6)
	game._end(game.Result.LOST)
	return game


func _cells(node: Node) -> Array:
	return node.find_children("*", "Label", true, false).map(func(l): return l.text)


func test_answers_are_checked() -> void:
	var good := OnlineBoard.parse(0, 201, reply.to_utf8_buffer())
	check(good.rank == 1 and good.entries[0] == {"name": "World", "score": 9000, "level": 12}, "not read")
	for body in ["<html>", "[]", '{"entries":3}', '{"entries":[{"name":1}]}']:
		check(OnlineBoard.parse(0, 200, body.to_utf8_buffer()).is_empty(), "accepted %s" % body)
	check(OnlineBoard.parse(0, 503, reply.to_utf8_buffer()).is_empty(), "accepted an error status")
	check(OnlineBoard.parse(HTTPRequest.RESULT_TIMEOUT, 0, PackedByteArray()).is_empty(), "accepted a timeout")


func test_confirming_sends_the_run_once() -> void:
	_online()
	var game = await _dead_game()
	var board = game.hud.board
	check(board._notice.visible and board._notice.text.contains("7 days"), "no notice")
	check(sent.is_empty(), "sent before the name was confirmed")
	board._edit.text_submitted.emit("Ann")
	check(_posts().size() == 1, "%d submissions" % _posts().size())
	var run: Dictionary = _posts()[0].body
	check(run.name == "Ann" and run.score == 900 and run.level == 3 and run.run.length() == 32, "sent %s" % run)
	check(board._source.text == "Online leaderboard" and _cells(board._table).has("World"), "online board not shown")
	check(not board._notice.visible and not board._decline.visible, "entry still open")


func test_leaving_without_a_name_sends_nothing() -> void:
	_online()
	var game = await _dead_game()
	game._process(game.GAME_OVER_TIME)
	load("res://scripts/game.gd").seen_start = true
	check(game.restarts == 1 and sent.is_empty(), "sent %s" % [sent])
	check(Progress.new().board[0].name == "PLAYER", "not kept locally")


func test_konami_runs_stay_local() -> void:
	_online()
	var progress = Progress.new()
	progress.level = 3
	progress.score = 900
	progress.save()
	var first = await make_game(6)
	for code in first.KONAMI:
		first._listen_for_konami(code)
	first.free()
	check(Progress.new().cheated, "forgotten on closing the game")
	var game = await make_game(6)
	game._end(game.Result.LOST)
	check(game.hud.board.entering and not game.hud.board._notice.visible, "notice for a local run")
	game.hud.board._edit.text_submitted.emit("Cheat")
	check(_posts().is_empty(), "sent a cheated run")
	check(not Progress.new().cheated, "the next run is still marked")


func test_declining_records_nothing() -> void:
	_online()
	var progress = Progress.new()
	progress.best = 900
	for i in 10:
		progress.board.append({"name": "p%d" % i, "score": 100 - i, "level": 2})
	progress.save()
	var dead = Progress.new()
	dead.level = 3
	dead.score = 900
	dead.save()
	var game = await make_game(6)
	game._end(game.Result.LOST)
	var board = game.hud.board
	check(Progress.new().board[0].score == 900 and board._decline.visible, "no run to decline")
	board._decline.pressed.emit()
	var after = Progress.new()
	check(after.board.size() == 10 and after.board[0].name == "p0" and after.board[9].name == "p9", "board not restored")
	check(after.best == 900, "best score lost")
	check(_posts().is_empty() and not board.entering, "still recorded")
	game._input(InputEventKey.new())
	var r := InputEventKey.new()
	r.physical_keycode = KEY_R
	r.pressed = true
	game._unhandled_input(r)
	check(game.restarts == 1, "R does not start again")


func test_unreachable_service_leaves_the_local_board() -> void:
	_online()
	result = HTTPRequest.RESULT_CANT_CONNECT
	var game = await _dead_game()
	var board = game.hud.board
	board._edit.text_submitted.emit("Ann")
	check(board._source.text == "This computer" and _cells(board._table).has("Ann"), "local board gone")
	check(board._hint.text.contains(board.UNREACHABLE) and board._hint.text.contains("R"), "not said")


func test_start_screen_shows_the_online_board() -> void:
	_online()
	var progress = Progress.new()
	progress.board.append({"name": "Local", "score": 100, "level": 2})
	progress.save()
	var screen = load("res://scripts/start_screen.gd").new()
	tree.root.add_child(screen)
	check(screen._source.text == "Online leaderboard" and _cells(screen._table).has("World"), "no online board")
	screen.free()
	status = 503
	var offline = load("res://scripts/start_screen.gd").new()
	tree.root.add_child(offline)
	check(offline._source.text.begins_with("This computer") and _cells(offline._table).has("Local"), "no local board")
