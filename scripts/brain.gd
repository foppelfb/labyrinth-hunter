extends RefCounted
## The Giant's three states. It only ever learns positions from its senses.

enum State { SEARCH, INVESTIGATE, PURSUE }

var state := State.SEARCH
var target := Vector3.ZERO
var last_scent_time := -1.0


func update(sees: bool, hears: bool, player_pos: Vector3, scent: Dictionary, arrived: bool) -> void:
	if sees:
		state = State.PURSUE
		target = player_pos
		return
	var was_pursuing := state == State.PURSUE
	lose_player()
	if hears:
		state = State.INVESTIGATE
		target = player_pos
	elif not scent.is_empty() and scent.time > last_scent_time:
		state = State.INVESTIGATE
		target = scent.pos
		last_scent_time = scent.time
	elif state == State.INVESTIGATE and arrived and not was_pursuing:
		state = State.SEARCH


## Ends direct pursuit: go to where the player was last seen.
func lose_player() -> void:
	if state == State.PURSUE:
		state = State.INVESTIGATE
