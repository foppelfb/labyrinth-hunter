extends "res://tests/test_case.gd"


func _shown(game, id: String) -> int:
	return game.hud._icons[id].filter(func(icon): return icon.visible).size()


func test_one_picture_per_item_left() -> void:
	var game = await make_game(6)
	check(_shown(game, "door") == 3 and _shown(game, "beacon") == 3, "not 3 and 3")
	game.doors.remaining = 1
	game.beacon.use()
	game.hud.refresh()
	check(_shown(game, "door") == 1 and _shown(game, "beacon") == 2, "not 1 and 2")
	game.doors.remaining = 0
	game.hud.refresh()
	check(_shown(game, "door") == 0, "pictures left with no doors")


func test_keys_are_shown_beside_the_items() -> void:
	var game = await make_game(6)
	var keys := []
	for row: HBoxContainer in game.hud._rows.get_children():
		keys.append((row.get_child(0) as Label).text)
	check(keys == ["E", "Q"], "keys %s" % str(keys))
