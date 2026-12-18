extends "res://tests/test_case.gd"


## A stand-in model: a 2 x 4 x 1 box centred on the origin with two animations.
func _scene() -> PackedScene:
	var root_node := Node3D.new()
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(2, 4, 1)
	mesh.mesh = box
	root_node.add_child(mesh)
	mesh.owner = root_node
	var player := AnimationPlayer.new()
	var library := AnimationLibrary.new()
	for name in ["Walk", "Idle"]:
		var animation := Animation.new()
		animation.length = 1.0
		library.add_animation(name, animation)
	player.add_animation_library("", library)
	root_node.add_child(player)
	player.owner = root_node
	var scene := PackedScene.new()
	scene.pack(root_node)
	root_node.free()
	return scene


func test_model_is_fitted_and_animated() -> void:
	var game = await make_game(4)
	var giant = game.giant
	giant.attach_model(_scene())
	check(giant.get_child_count() == 1, "placeholder still there")
	check(is_equal_approx(giant.model.scale.y * 4.0, game.config.giant_model_height), "wrong height")
	check(is_equal_approx(giant.model.position.y, giant.model.scale.y * 2.0), "feet not on the floor")
	giant.brain.state = 1
	giant.brain.target = game.maze.center(game.maze.start)
	giant.step(0.1)
	check(giant._animations.assigned_animation == "Walk", "not walking")
	giant.brain.target = giant.position
	giant.step(0.1)
	check(giant._animations.assigned_animation == "Idle", "not idle")


func test_the_real_model_uses_the_configured_animations() -> void:
	var game = await make_game(4)
	var giant = game.giant
	if giant.model == null:
		return  # no models/giant.glb: the placeholder is in use
	giant.brain.state = 1
	giant.brain.target = game.maze.center(game.maze.start)
	giant.step(0.1)
	check(giant._animations.assigned_animation == game.config.giant_anim_walk, "wrong walk")
	check(is_equal_approx(giant._animations.get_playing_speed(),
			game.config.giant_speed / game.config.giant_anim_walk_speed), "walk not matched to speed")
	giant.play("attack")
	check(giant._animations.assigned_animation == game.config.giant_anim_attack, "wrong attack")


func test_end_animations() -> void:
	for escaped in [true, false]:
		var game = await make_game(4)
		if game.giant.model == null:
			return
		game.giant.play("walk")
		game._end(game.Result.WON if escaped else game.Result.LOST)
		await ticks(3)
		var wanted: String = game.config.giant_anim_idle if escaped else game.config.giant_anim_attack
		check(game.giant._animations.assigned_animation == wanted, "wrong end animation, escaped %s" % escaped)
		game.free()
