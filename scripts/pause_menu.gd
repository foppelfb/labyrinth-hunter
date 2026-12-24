extends CanvasLayer
## Esc stops the game and shows this: resume, settings, new maze, quit.

const Settings := preload("res://scripts/settings.gd")

signal opened
signal closed
signal settings_changed
signal new_maze_pressed

## [key, label, lowest, highest, step]
const SLIDERS := [
	["master_volume", "Volume", 0.0, 1.0, 0.05],
	["effects_volume", "Effects", 0.0, 1.0, 0.05],
	["ambience_volume", "Ambience", 0.0, 1.0, 0.05],
	["mouse_sensitivity", "Mouse speed", 0.2, 3.0, 0.1],
	["field_of_view", "Field of view", 60.0, 110.0, 1.0],
]

var _sliders := {}  # key -> HSlider
var _fullscreen := CheckButton.new()
var _resume := Button.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # works while everything else is paused
	layer = 2
	visible = false
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.6)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var middle := CenterContainer.new()
	middle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(middle)
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.05, 0.07, 0.95)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", style)
	middle.add_child(panel)
	var column := VBoxContainer.new()
	column.custom_minimum_size = Vector2(440, 0)
	column.add_theme_constant_override("separation", 12)
	panel.add_child(column)
	var title := Label.new()
	title.text = "Paused"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	column.add_child(title)
	for row in SLIDERS:
		_add_slider(column, row)
	_fullscreen.text = "Fullscreen"
	_fullscreen.button_pressed = Settings.value("fullscreen")
	_fullscreen.toggled.connect(func(on: bool): _change("fullscreen", on))
	column.add_child(_fullscreen)
	_add_button(column, _resume, "Resume  (Esc)", close)
	_add_button(column, Button.new(), "New maze", func():
		close()
		new_maze_pressed.emit())
	if not OS.has_feature("web"):  # a browser tab cannot be quit from inside
		_add_button(column, Button.new(), "Quit game", func(): get_tree().quit())


func open() -> void:
	if visible:
		return
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_resume.grab_focus()
	opened.emit()


func close() -> void:
	if not visible:
		return
	visible = false
	get_tree().paused = false
	Settings.save()
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_ESCAPE:
		if visible:
			close()
		else:
			open()
		get_viewport().set_input_as_handled()


func _exit_tree() -> void:
	if visible:
		get_tree().paused = false


func _add_slider(column: Container, row: Array) -> void:
	var line := HBoxContainer.new()
	var label := Label.new()
	label.text = row[1]
	label.custom_minimum_size = Vector2(160, 0)
	line.add_child(label)
	var slider := HSlider.new()
	slider.min_value = row[2]
	slider.max_value = row[3]
	slider.step = row[4]
	slider.value = Settings.value(row[0])
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.value_changed.connect(func(v: float): _change(row[0], v))
	line.add_child(slider)
	column.add_child(line)
	_sliders[row[0]] = slider


func _add_button(column: Container, button: Button, text: String, action: Callable) -> void:
	button.text = text
	button.custom_minimum_size = Vector2(0, 40)
	button.pressed.connect(action)
	column.add_child(button)


func _change(key: String, new_value: Variant) -> void:
	Settings.put(key, new_value)
	settings_changed.emit()
