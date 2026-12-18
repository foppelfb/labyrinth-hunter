extends RefCounted
## Base class for test files.

const Maze := preload("res://scripts/maze.gd")

var tree: SceneTree
var failures: Array[String] = []


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func make_maze(seed_value := 1, size := 15):
	return Maze.new(size, size, 4.0, 3.5, 0.3, seed_value)


## A running game. The Giant stands still unless `giant_active` is set.
func make_game(seed_value := 1):
	var game = load("res://scripts/game.gd").new()
	game.seed_value = seed_value
	game.input_override = Vector2.ZERO
	game.giant_active = false
	game.intro_enabled = false
	tree.root.add_child(game)
	await ticks(2)
	return game


func ticks(count: int) -> void:
	for i in count:
		await tree.physics_frame
