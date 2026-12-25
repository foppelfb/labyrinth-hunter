extends RefCounted
## The current run (level and score), the best score and the scoreboard, kept
## between starts in user://progress.cfg. The level rules live here too.

const BOARD_SIZE := 10
const NAME_LENGTH := 10
const DEFAULT_NAME := "PLAYER"

var level := 1
var score := 0
var best := 0
var board: Array[Dictionary] = []  # {name, score, level}, highest score first
var cheated := false  # the Konami code was used in this run, which keeps it offline
var _pushed_off := {}  # the entry the newest run pushed off the board


## Tests set the "progress_path" meta, so they leave the real file alone.
static func path() -> String:
	return Engine.get_meta("progress_path", "user://progress.cfg")


## Cells along one side: each level has `level_growth` times the floor area of the one before.
static func maze_side(base: int, at_level: int, config) -> int:
	return mini(roundi(base * pow(config.level_growth, (at_level - 1) / 2.0)), config.max_maze_side)


static func giant_count(at_level: int, config) -> int:
	return 1 + floori(float(at_level) / config.levels_per_giant)


## What a level is still worth after `seconds` of play and the tools used.
static func level_points(seconds: float, doors: int, beacons: int, config) -> int:
	var lost: int = floori(seconds / config.time_penalty_seconds) * config.time_penalty \
			+ doors * config.door_cost + beacons * config.beacon_cost
	return maxi(config.points_per_level - lost, 0)


## A missing or unreadable file means a fresh start.
func _init() -> void:
	var file := ConfigFile.new()
	if file.load(path()) != OK:
		return
	level = maxi(_number(file, "level", 1), 1)
	score = maxi(_number(file, "score", 0), 0)
	best = maxi(_number(file, "best", 0), 0)
	cheated = file.get_value("run", "cheated", false) == true
	var stored: Variant = file.get_value("run", "board", [])
	if stored is Array:
		for entry: Variant in stored:
			if entry is Dictionary and entry.get("name") is String and entry.get("score") is int \
					and entry.get("level") is int and board.size() < BOARD_SIZE:
				board.append(entry)


func save() -> void:
	var file := ConfigFile.new()
	file.set_value("run", "level", level)
	file.set_value("run", "score", score)
	file.set_value("run", "best", best)
	file.set_value("run", "board", Array(board))
	file.set_value("run", "cheated", cheated)
	file.save(path())


## The player escaped with this many points.
func complete_level(points: int) -> void:
	score += points
	best = maxi(best, score)
	level += 1
	save()


## The run is over. Returns its place on the scoreboard, or -1 if it did not make it.
func die() -> int:
	var rank := _add_to_board(score, level)
	new_run()
	return rank


func new_run() -> void:
	level = 1
	score = 0
	cheated = false
	save()


func rename(rank: int, new_name: String) -> void:
	var clean := new_name.strip_edges().left(NAME_LENGTH)
	board[rank].name = clean if clean != "" else DEFAULT_NAME
	save()


## The player does not want this run recorded. The best score stays.
func forget(rank: int) -> void:
	board.remove_at(rank)
	if not _pushed_off.is_empty():
		board.append(_pushed_off)
		_pushed_off = {}
	save()


func _add_to_board(points: int, at_level: int) -> int:
	if points <= 0:
		return -1
	var rank := 0
	while rank < board.size() and board[rank].score >= points:
		rank += 1
	if rank >= BOARD_SIZE:
		return -1
	board.insert(rank, {"name": DEFAULT_NAME, "score": points, "level": at_level})
	_pushed_off = {}
	if board.size() > BOARD_SIZE:
		_pushed_off = board.pop_back()
	return rank


func _number(file: ConfigFile, key: String, fallback: int) -> int:
	var stored: Variant = file.get_value("run", key, fallback)
	return stored if stored is int else fallback
