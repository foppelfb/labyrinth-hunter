extends CenterContainer
## The title card: the premise and how to play. Sits over the bird's-eye view.

signal start_pressed

const TEXT := """[center][font_size=34][b]LABYRINTH HUNTER[/b][/font_size][/center]
[b]The story[/b]
You wake at one end of a huge labyrinth. The only way out is at the far end, and a [b]Giant[/b] is waiting there.
The walls are too high for you to see over, but he is taller than they are, so you can see him coming, and he can see you. He also hunts by [b]sound[/b] and [b]smell[/b]. If he catches you, you are dead.
Find the exit before he finds you.
[font_size=8] [/font_size]
[b]Moving[/b]
[b]W A S D[/b] or the arrow keys to walk, the [b]mouse[/b] to look. Hold [b]Shift[/b] to run: you outrun him, but running is loud. Standing still is silent.
[font_size=8] [/font_size]
[b]Magic doors[/b]  (3 per game)
Face a wall and press [b]E[/b]. A stone archway opens right where you are looking. The door stays open for the rest of the game, so you can use it again. The Giant cannot follow through it, and each time you go through, he loses you for a moment. The dark outer wall cannot be opened.
[font_size=8] [/font_size]
[b]Also[/b]
Hold the [b]left mouse button[/b] to paint the walls and floor, so you can see where you have been.
Press [b]Q[/b] to light a beacon over the exit for a few seconds (3 per game).
[b]Space[/b] skips the opening flight. [b]R[/b] gives you a new maze. [b]Esc[/b] pauses and opens the settings. [b]F3[/b] shows a debug view.
"""

var _button := Button.new()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.05, 0.07, 0.8)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 24)
	panel.add_child(row)
	# The giant, rendered by tools/render_splash.gd (TRANSPARENT=1 OUT=giant_portrait.png).
	var giant := TextureRect.new()
	giant.texture = load("res://giant_portrait.png")
	giant.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	giant.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	giant.custom_minimum_size = Vector2(300, 470)
	giant.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	giant.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(giant)
	var column := VBoxContainer.new()
	column.custom_minimum_size = Vector2(780, 0)
	column.add_theme_constant_override("separation", 14)
	row.add_child(column)
	var text := RichTextLabel.new()
	text.bbcode_enabled = true
	text.fit_content = true
	text.scroll_active = false
	text.text = TEXT
	text.add_theme_font_size_override("normal_font_size", 16)
	text.add_theme_font_size_override("bold_font_size", 16)
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(text)
	_button.text = "Start  (Enter)"
	_button.custom_minimum_size = Vector2(0, 44)
	_button.add_theme_font_size_override("font_size", 20)
	_button.focus_mode = Control.FOCUS_NONE  # Enter and Space are handled by the game
	_button.pressed.connect(func(): start_pressed.emit())
	column.add_child(_button)
