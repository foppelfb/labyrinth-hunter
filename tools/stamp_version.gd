extends SceneTree
## Writes the loading screen: splash.png is tools/splash_base.png with the number in
## VERSION on it. Run it before exporting:
##   godot --headless --path . -s res://tools/stamp_version.gd
## Pixel digits, because without a window Godot cannot draw text.

const BASE := "res://tools/splash_base.png"
const OUT := "res://splash.png"
const SCALE := 4
const MARGIN := 24
const COLOR := Color(0.75, 0.75, 0.78)
## Five rows of three dots each, the left one the highest bit.
const GLYPHS := {
	"0": [7, 5, 5, 5, 7], "1": [2, 6, 2, 2, 7], "2": [7, 1, 7, 4, 7], "3": [7, 1, 7, 1, 7],
	"4": [5, 5, 7, 1, 1], "5": [7, 4, 7, 1, 7], "6": [7, 4, 7, 5, 7], "7": [7, 1, 1, 1, 1],
	"8": [7, 5, 7, 5, 7], "9": [7, 5, 7, 1, 7], ".": [0, 0, 0, 0, 2], "v": [0, 5, 5, 5, 2],
}


func _initialize() -> void:
	var version := FileAccess.get_file_as_string("res://VERSION").strip_edges()
	if not RegEx.create_from_string("^\\d+\\.\\d+\\.\\d+$").search(version):
		printerr("VERSION must look like 1.2.3, not '%s'" % version)
		quit(1)
		return
	var error := stamped(version).save_png(OUT)
	print("splash.png stamped v%s" % version if error == OK else "could not write splash.png")
	quit(0 if error == OK else 1)


## The base picture with "v1.2.3" centred near the bottom.
static func stamped(version: String) -> Image:
	var image := Image.load_from_file(ProjectSettings.globalize_path(BASE))
	image.convert(Image.FORMAT_RGBA8)
	var text := "v" + version
	var x := (image.get_width() - (text.length() * 4 - 1) * SCALE) / 2
	var y := image.get_height() - MARGIN - 5 * SCALE
	for character in text:
		var rows: Array = GLYPHS[character]
		for row in 5:
			for column in 3:
				if rows[row] & (4 >> column):
					image.fill_rect(Rect2i(x + column * SCALE, y + row * SCALE, SCALE, SCALE), COLOR)
		x += 4 * SCALE
	return image
