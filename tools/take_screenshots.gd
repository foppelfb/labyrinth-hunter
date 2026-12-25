extends SceneTree
## Renders the README pictures into docs/screenshots. Needs a window (not --headless):
##   godot --path . -s res://tools/take_screenshots.gd

const Game := preload("res://main.tscn")
const OUT := "res://docs/screenshots/"
const SEED := 7


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	Engine.set_meta("progress_path", "user://screenshot_progress.cfg")  # always level 1
	Engine.set_meta("online_url", "")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	await _start_screen()
	await _overhead()
	await _corridor()
	await _giant()
	quit()


func _new_game(intro: bool) -> Node:
	var game := Game.instantiate()
	game.seed_value = SEED
	game.intro_enabled = intro
	game.giant_active = false
	root.add_child(game)
	game.time = 10.0  # past the first-line messages, so they are not drawn
	await _frames(5)
	return game


func _frames(n: int) -> void:
	for i in n:
		await process_frame
	await RenderingServer.frame_post_draw


func _save(name: String) -> void:
	await _frames(3)
	root.get_texture().get_image().save_png(OUT + name + ".png")


func _end(game: Node) -> void:
	game.queue_free()
	await _frames(2)


func _start_screen() -> void:
	var game = await _new_game(true)
	await _save("start")
	await _end(game)


func _overhead() -> void:
	var game = await _new_game(true)
	game.hud.hide_start_screen()
	game.waiting_to_start = false
	await _save("overhead")
	await _end(game)


func _corridor() -> void:
	var game = await _new_game(false)
	var m = game.maze
	var dir: Vector2i = m.neighbors(m.start)[0] - m.start
	var c: Vector3 = m.center(m.start)
	game.player.position = c
	game.player.rotation.y = atan2(-dir.x, -dir.y)
	game.paint.add_mark(c + Vector3(dir.x, 0, dir.y) * 1.2, Vector3.UP)
	await _save("corridor")
	await _end(game)


func _giant() -> void:
	var game = await _new_game(false)
	var m = game.maze
	# Find a straight open run of three cells and stand at one end, the Giant at the other.
	for x in m.width:
		for y in m.height:
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var a := Vector2i(x, y)
				var b := a + d
				var c := b + d
				if m.in_bounds(c) and m.linked(a, b) and m.linked(b, c):
					game.player.position = m.center(a)
					game.player.rotation.y = atan2(-d.x, -d.y)
					game.player.camera.rotation.x = 0.4
					game.giant.position = m.center(c)
					game.giant.look_at(m.center(a) * Vector3(1, 0, 1) + Vector3(0, game.giant.position.y, 0), Vector3.UP)
					await _save("giant")
					await _end(game)
					return
