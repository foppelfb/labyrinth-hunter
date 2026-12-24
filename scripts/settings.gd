extends RefCounted
## The player's own choices, kept between runs in user://settings.cfg.

const DEFAULTS := {
	"master_volume": 1.0,
	"effects_volume": 1.0,
	"ambience_volume": 0.7,
	"mouse_sensitivity": 1.0,
	"field_of_view": 80.0,
	"fullscreen": false,
}

static var _values := {}


## Tests set the "settings_path" meta, so they leave the real file alone. It lives on
## Engine because a static var is lost when the script is unloaded.
static func path() -> String:
	return Engine.get_meta("settings_path", "user://settings.cfg")


static func value(key: String) -> Variant:
	if _values.is_empty():
		reload()
	return _values[key]


static func put(key: String, new_value: Variant) -> void:
	if _values.is_empty():
		reload()
	_values[key] = new_value


static func reload() -> void:
	_values = DEFAULTS.duplicate()
	var file := ConfigFile.new()
	if file.load(path()) != OK:
		return
	for key: String in DEFAULTS:
		var stored: Variant = file.get_value("settings", key, DEFAULTS[key])
		if typeof(stored) == typeof(DEFAULTS[key]):
			_values[key] = stored


static func save() -> void:
	var file := ConfigFile.new()
	for key: String in _values:
		file.set_value("settings", key, _values[key])
	file.save(path())
