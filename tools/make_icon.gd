extends SceneTree
## Renders the app icon from icons/icon_source.svg ("Do re mi": the sung line
## climbing three note bars on the solfège lanes) at the sizes the web app,
## PWA and Android launcher need. Re-run after editing the SVG:
##   Godot_console.exe --headless --path . -s res://tools/make_icon.gd
## Each size is rendered straight from the vector art, so small ones stay sharp.
## The art stays inside the middle ~75%, so round and squircle masks don't cut it.

const SIZES := [512, 192, 180, 144]
const SOURCE := "res://icons/icon_source.svg"
const OUT_DIR := "res://icons"


func _initialize() -> void:
	var svg := FileAccess.get_file_as_string(SOURCE)
	for size in SIZES:
		var img := Image.new()
		var err := img.load_svg_from_string(svg, size / 512.0)
		if err != OK:
			push_error("could not render %s (%d)" % [SOURCE, err])
			quit(1)
			return
		img.save_png(ProjectSettings.globalize_path("%s/icon_%d.png" % [OUT_DIR, size]))
		print("wrote icons/icon_%d.png (%dx%d)" % [size, img.get_width(), img.get_height()])
	quit()
