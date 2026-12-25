extends CenterContainer
## The title card. Sits over the bird's-eye view and takes turns showing the
## premise and how to play, and the leaderboard.

signal start_pressed

const Progress := preload("res://scripts/progress.gd")
const Scoreboard := preload("res://scripts/scoreboard.gd")
const OnlineBoard := preload("res://scripts/online_board.gd")

## Seconds each page stays up.
const DIRECTIONS_TIME := 20.0
const BOARD_TIME := 8.0

const TEXT := """[center][font_size=34][b]LABYRINTH HUNTER[/b][/font_size][/center]
You wake at one end of a huge labyrinth. The only way out is at the far end, and a [b]Giant[/b] is waiting there.
The walls are too high for you to see over, but he is taller than they are, so you can see him coming, and he can see you. He also hears you when you run and smells where you are. If he catches you, you are stomped to death.
Find the exit before he finds you.
[font_size=8] [/font_size]
[b]Levels and points[/b]
A level is worth 1000 points. You lose 25 every 10 seconds you stay in the maze and each door or beacon costs 100; what is left when you escape is added to your score. Mazes grow and more Giants join. If you die, you start again at level 1.
[font_size=8] [/font_size]
[b]Moving[/b]
[b]W A S D[/b] or the arrow keys to walk, the [b]mouse[/b] to look. Hold [b]Shift[/b] to run: you outrun him, but running is loud. Standing still is silent.
[font_size=8] [/font_size]
[b]Magic doors[/b]  (3 per level)
Face a wall and press [b]E[/b]. A stone archway opens right where you are looking. The door stays open for the rest of the level, so you can use it again. The Giant cannot follow through it, and each time you go through, he loses you for a moment. The dark outer wall cannot be opened.
[font_size=8] [/font_size]
[b]Also[/b]
Hold the [b]left mouse button[/b] to paint the walls and floor, so you can see where you have been.
Press [b]Q[/b] to light a beacon over the exit for a few seconds (3 per level).
[b]Space[/b] skips the opening flight. [b]R[/b] continues when a level ends. [b]Esc[/b] pauses and opens the settings. [b]F3[/b] shows a debug view.
"""

var _button := Button.new()
var _version := Label.new()
var _text := RichTextLabel.new()
var _board := VBoxContainer.new()
var _table := GridContainer.new()
var _source := Label.new()  # whose board is in the table
var _none := Label.new()
var _shown := 0.0  # how long the current page has been up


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
	column.custom_minimum_size = Vector2(880, 0)
	column.add_theme_constant_override("separation", 14)
	row.add_child(column)
	# Both pages share one space and are faded rather than hidden, so the card keeps its size.
	var pages := MarginContainer.new()
	column.add_child(pages)
	_text.bbcode_enabled = true
	_text.fit_content = true
	_text.scroll_active = false
	_text.text = TEXT
	_text.add_theme_font_size_override("normal_font_size", 16)
	_text.add_theme_font_size_override("bold_font_size", 16)
	_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pages.add_child(_text)
	pages.add_child(_board)
	_build_board()
	_show_board(false)
	_button.text = "Start  (Enter)"
	_button.custom_minimum_size = Vector2(0, 44)
	_button.add_theme_font_size_override("font_size", 20)
	_button.focus_mode = Control.FOCUS_NONE  # Enter and Space are handled by the game
	_button.pressed.connect(func(): start_pressed.emit())
	column.add_child(_button)
	# VERSION is packed into builds by the export presets' include filter.
	_version.text = "Version " + FileAccess.get_file_as_string("res://VERSION").strip_edges()
	_version.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_version.add_theme_font_size_override("font_size", 14)
	_version.add_theme_color_override("font_color", Color(0.65, 0.65, 0.7))
	column.add_child(_version)
	OnlineBoard.fetch(self, _show_online)


func _process(delta: float) -> void:
	if not visible:
		return
	_shown += delta
	var on_board := _board.modulate.a > 0.0
	if _shown >= (BOARD_TIME if on_board else DIRECTIONS_TIME):
		_show_board(not on_board)


func _show_board(shown: bool) -> void:
	_shown = 0.0
	_board.modulate.a = 1.0 if shown else 0.0
	_text.modulate.a = 0.0 if shown else 1.0


func _build_board() -> void:
	_board.alignment = BoxContainer.ALIGNMENT_CENTER
	_board.add_theme_constant_override("separation", 20)
	var title := Label.new()
	title.text = "LEADERBOARD"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color(1.0, 0.8, 0.2))
	_board.add_child(title)
	_source.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_source.visible = OnlineBoard.url() != ""
	_board.add_child(_source)
	_none.text = "No scores yet. Escape a maze to get on the board."
	_none.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_board.add_child(_none)
	_table.columns = 4
	_table.add_theme_constant_override("h_separation", 48)
	_table.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_board.add_child(_table)
	_fill_board(Progress.new().board, "This computer")


func _fill_board(entries: Array, source: String) -> void:
	_source.text = source
	_none.visible = entries.is_empty()
	_table.visible = not entries.is_empty()
	if not entries.is_empty():
		Scoreboard.fill_table(_table, entries)


func _show_online(answer: Dictionary) -> void:
	if answer.is_empty():
		_source.text = "This computer (the online leaderboard could not be reached)"
	else:
		_fill_board(answer.entries, "Online leaderboard")
