extends RefCounted
## Talks to the leaderboard service in server/scoreboard. Its failing never holds
## up the game: every request answers its callback, with {} if it went wrong.

const Config := preload("res://config/game.tres")
const TIMEOUT := 5.0
const SHOWN := 10


## Empty turns the online board off. Tests and tools set the "online_url" meta.
static func url() -> String:
	return Engine.get_meta("online_url", Config.online_url)


## `done` gets {entries, rank}. The request lives as long as `parent`.
static func fetch(parent: Node, done: Callable) -> void:
	_send(parent, HTTPClient.METHOD_GET, "", done)


## `run` is {run, name, score, level}. Give a parent that outlives the scene.
static func submit(parent: Node, run: Dictionary, done: Callable) -> void:
	_send(parent, HTTPClient.METHOD_POST, JSON.stringify(run), done)


static func new_run_id() -> String:
	return Crypto.new().generate_random_bytes(16).hex_encode()


static func parse(result: int, code: int, body: PackedByteArray) -> Dictionary:
	if result != HTTPRequest.RESULT_SUCCESS or (code != 200 and code != 201):
		return {}
	var json := JSON.new()
	if json.parse(body.get_string_from_utf8()) != OK or not json.data is Dictionary \
			or not json.data.get("entries") is Array:
		return {}
	var entries: Array[Dictionary] = []
	for entry: Variant in json.data.entries:
		if not (entry is Dictionary and entry.get("name") is String and entry.get("score") is float
				and entry.get("level") is float):
			return {}
		if entries.size() < SHOWN:
			entries.append({"name": entry.name, "score": int(entry.score), "level": int(entry.level)})
	var rank: Variant = json.data.get("rank")
	return {"entries": entries, "rank": int(rank) if rank is float else -1}


static func _send(parent: Node, method: int, body: String, done: Callable) -> void:
	if url() == "":
		return
	var finish := func(result: int, code: int, _headers: PackedStringArray, bytes: PackedByteArray):
		if done.is_valid():  # the screen that asked may be gone
			done.call(parse(result, code, bytes))
	if Engine.has_meta("online_transport"):  # tests answer in place of the network
		Engine.get_meta("online_transport").call(method, url(), body, finish)
		return
	var http := HTTPRequest.new()
	http.timeout = TIMEOUT
	http.accept_gzip = not OS.has_feature("web")  # the browser unpacks it itself
	http.process_mode = Node.PROCESS_MODE_ALWAYS  # also while paused
	parent.add_child(http)
	http.request_completed.connect(finish)
	http.request_completed.connect(func(_r, _c, _h, _b): http.queue_free())
	var headers := PackedStringArray(["Content-Type: application/json"] if body != "" else [])
	if http.request(url(), headers, method, body) != OK:
		http.queue_free()
		finish.call(HTTPRequest.RESULT_CANT_CONNECT, 0, PackedStringArray(), PackedByteArray())
