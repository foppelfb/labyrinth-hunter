extends Node
## Every sound in the game. Each one plays audio/<name>.ogg, .wav or .mp3 if that
## file exists and is silent otherwise, so sounds can be added without code changes.

const Settings := preload("res://scripts/settings.gd")

const FOLDER := "res://audio/"
const EFFECTS := &"Effects"
const AMBIENCE := &"Ambience"
## Sounds that come from the Giant's position. The rest are heard everywhere.
const AT_GIANT: Array[String] = ["giant_step", "giant_alert", "giant_attack"]
const NAMES: Array[String] = ["ambience", "player_step", "player_run", "giant_step", "giant_alert",
	"giant_attack", "door_open", "door_pass", "beacon", "paint", "denied", "escaped", "caught"]
## Recordings of several steps, looped for as long as the player keeps moving.
const STEP_LOOPS: Array[String] = ["player_step", "player_run"]
## Metres between the Giant's footsteps.
const GIANT_STRIDE := 2.8

var played: Array[String] = []  # the latest requests, with or without a file
var _painting := false
var _players := {}  # name -> AudioStreamPlayer or AudioStreamPlayer3D
var _step_loop := ""  # which of STEP_LOOPS is running, "" when standing
var _giant_players: Array[Dictionary] = []  # one {name -> AudioStreamPlayer3D} per Giant
var _giant_walked: Array[float] = []


func setup(giants: Array) -> void:
	_add_bus(EFFECTS)
	_add_bus(AMBIENCE)
	apply_volumes()
	for giant in giants:
		_giant_players.append({})
		_giant_walked.append(0.0)
	for id in NAMES:
		var stream := _find(id)
		if stream == null:
			continue
		if id in AT_GIANT:
			for i in giants.size():
				var spatial := AudioStreamPlayer3D.new()
				spatial.unit_size = 8.0
				spatial.max_distance = 60.0
				spatial.position.y = 4.0
				spatial.stream = stream
				spatial.bus = EFFECTS
				spatial.max_polyphony = 3
				giants[i].add_child(spatial)
				_giant_players[i][id] = spatial
			continue
		var player := AudioStreamPlayer.new()
		add_child(player)
		player.stream = stream
		player.bus = AMBIENCE if id == "ambience" else EFFECTS
		player.max_polyphony = 3
		_players[id] = player
		if id == "ambience" or id == "paint" or id in STEP_LOOPS:
			player.finished.connect(player.play)  # start over at the end; stop() ends it
	if _players.has("ambience"):
		_players["ambience"].play()


## `giant` says which Giant a sound in AT_GIANT comes from.
func play(id: String, giant := 0) -> void:
	assert(id in NAMES)
	played.append(id)
	if played.size() > 32:
		played.pop_front()
	var from: Dictionary = _giant_players[giant] if id in AT_GIANT else _players
	if from.has(id):
		from[id].play()


## Call with the metres the player covered since the last tick.
func footsteps(player_moved: float, running: bool) -> void:
	var wanted := ""
	if player_moved > 0.005:
		wanted = "player_run" if running else "player_step"
	_loop_steps(wanted)


## Call with the metres a Giant covered since the last tick.
func giant_moved(giant: int, metres: float) -> void:
	_giant_walked[giant] += metres
	if _giant_walked[giant] >= GIANT_STRIDE:
		_giant_walked[giant] = 0.0
		play("giant_step", giant)


## Call every tick: the sound lasts as long as the brush is on something.
func painting(on: bool) -> void:
	if on == _painting:
		return
	_painting = on
	if on:
		play("paint")
	elif _players.has("paint"):
		_players["paint"].stop()


func stop_steps() -> void:
	_loop_steps("")


func _loop_steps(wanted: String) -> void:
	if wanted == _step_loop:
		return
	if _players.has(_step_loop):
		_players[_step_loop].stop()
	_step_loop = wanted
	if wanted != "":
		play(wanted)


static func apply_volumes() -> void:
	for pair in [[&"Master", "master_volume"], [EFFECTS, "effects_volume"], [AMBIENCE, "ambience_volume"]]:
		var bus := AudioServer.get_bus_index(pair[0])
		if bus < 0:
			continue
		var level: float = Settings.value(pair[1])
		AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(level, 0.0001)))
		AudioServer.set_bus_mute(bus, level <= 0.0)


static func _add_bus(id: StringName) -> void:
	if AudioServer.get_bus_index(id) >= 0:
		return
	AudioServer.add_bus()
	AudioServer.set_bus_name(AudioServer.bus_count - 1, id)


static func _find(id: String) -> AudioStream:
	for extension in ["ogg", "wav", "mp3"]:
		var file := "%s%s.%s" % [FOLDER, id, extension]
		if ResourceLoader.exists(file):
			return load(file)
	return null
