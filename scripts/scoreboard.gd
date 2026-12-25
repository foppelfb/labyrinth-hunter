extends CenterContainer
## The arcade-style table of best runs, shown when a run ends.

const Progress := preload("res://scripts/progress.gd")
const OnlineBoard := preload("res://scripts/online_board.gd")

const NOTICE := "Your name and score are published on the online leaderboard and kept until removed or pushed out of the best 1000. Your IP address is recorded only when a score is accepted, only to prevent manipulation, and deleted after 7 days."
const UNREACHABLE := "The online leaderboard could not be reached."

var progress
var rank := -1  # the row of the run that just ended, -1 if it did not make the board
var entering := false  # true while the name field has the keyboard
var publish := false  # confirming the name sends the run online

var _summary := Label.new()
var _table := GridContainer.new()
var _edit := LineEdit.new()
var _hint := Label.new()
var _source := Label.new()  # whose board is in the table
var _notice := Label.new()
var _decline := Button.new()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.02, 0.02, 0.08, 0.92)
	style.border_color = Color(1.0, 0.8, 0.2)
	style.set_border_width_all(3)
	style.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	var column := VBoxContainer.new()
	column.custom_minimum_size = Vector2(520, 0)
	column.add_theme_constant_override("separation", 10)
	panel.add_child(column)
	column.add_child(_label("GAME OVER", 40, Color(1.0, 0.35, 0.3)))
	_style(_summary, 20, Color.WHITE)
	column.add_child(_summary)
	_style(_source, 16, Color(0.7, 0.7, 0.8))
	column.add_child(_source)
	_table.columns = 4
	_table.add_theme_constant_override("h_separation", 32)
	_table.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(_table)
	_edit.max_length = Progress.NAME_LENGTH
	_edit.placeholder_text = "Your name, then Enter"
	_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_edit.add_theme_font_size_override("font_size", 24)
	_edit.text_submitted.connect(_confirm)
	column.add_child(_edit)
	_style(_notice, 14, Color(0.75, 0.75, 0.75))
	_notice.text = NOTICE
	_notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_notice)
	_decline.text = "Don't record my score"
	_decline.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_decline.pressed.connect(_forget)
	column.add_child(_decline)
	_style(_hint, 20, Color(0.8, 0.8, 0.8))
	column.add_child(_hint)
	visible = false


## `score` and `level` are those of the run that just ended.
func show_board(p_progress, p_rank: int, score: int, level: int, cheated := false) -> void:
	progress = p_progress
	rank = p_rank
	entering = rank >= 0
	publish = entering and not cheated and OnlineBoard.url() != ""
	_summary.text = "You reached level %d with %d points.  Best: %d" % [level, score, progress.best]
	_source.text = "This computer"
	_source.visible = OnlineBoard.url() != ""
	_fill()
	_edit.clear()
	_edit.visible = entering
	_notice.visible = publish
	_decline.visible = entering
	_hint.text = "A new high score!" if entering else "Press R to start again"
	visible = true
	focus()
	if not entering:
		OnlineBoard.fetch(self, _show_online)


## Gives the name field the keyboard (again).
func focus() -> void:
	if entering:
		_edit.grab_focus()
		_edit.edit()


func _confirm(text: String) -> void:
	progress.rename(rank, text)
	var entry: Dictionary = progress.board[rank]
	_end_entry()
	_fill()
	if publish:
		# On the root, so that pressing R at once does not cancel it.
		OnlineBoard.submit(get_tree().root, {"run": OnlineBoard.new_run_id(), "name": entry.name,
				"score": entry.score, "level": entry.level}, _show_online)
	else:
		OnlineBoard.fetch(self, _show_online)


func _forget() -> void:
	progress.forget(rank)
	rank = -1
	_end_entry()
	_fill()
	OnlineBoard.fetch(self, _show_online)


func _end_entry() -> void:
	entering = false
	_edit.release_focus()
	_edit.visible = false
	_notice.visible = false
	_decline.visible = false
	_hint.text = "Press R to start again"


func _show_online(answer: Dictionary) -> void:
	if answer.is_empty():
		_hint.text = UNREACHABLE + "\nPress R to start again"
		return
	_source.text = "Online leaderboard"
	fill_table(_table, answer.entries, answer.rank - 1 if answer.rank > 0 else -1)


func _fill() -> void:
	fill_table(_table, progress.board, rank)


## The heading row and one row per entry; row `lit` is picked out in gold.
static func fill_table(table: GridContainer, entries: Array, lit := -1) -> void:
	for child in table.get_children():
		child.free()
	for heading in ["RANK", "NAME", "SCORE", "LEVEL"]:
		table.add_child(_label(heading, 18, Color(0.5, 0.8, 1.0)))
	for i in entries.size():
		var entry: Dictionary = entries[i]
		var color := Color(1.0, 0.85, 0.2) if i == lit else Color.WHITE
		for text in [str(i + 1), entry.name, str(entry.score), str(entry.level)]:
			table.add_child(_label(text, 18, color))


static func _label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	_style(label, size, color)
	return label


static func _style(label: Label, size: int, color: Color) -> void:
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
