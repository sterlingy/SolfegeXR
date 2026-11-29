class_name SoundPicker
extends VBoxContainer
## The playback-sound dropdown: "Sound" caption over a "Flute" button with a dropdown arrow. The
## list opens inside the current screen, right-aligned under the button
## (InScreenList: Godot's OptionButton popup landed in the wrong place on the
## web page and is unreliable inside the XR panel).
##
## Picking a sound saves it (App.set_timbre) and, when `can_preview` returns
## true, plays a short do-mi-sol-do in it.

var can_preview: Callable = func() -> bool: return true
var _button: Button
var _layer: Control      ## the open list, while open


## caption: "Sound" above the button. large: full-width, Settings-sized.
func _init(caption := true, large := false) -> void:
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	add_theme_constant_override("separation", 2)
	if caption:
		var cap := UI.muted(self, "Sound", 26)
		cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_button = UI.dropdown_button(large)
	_button.tooltip_text = "Playback sound"
	_button.pressed.connect(_open)
	add_child(_button)
	_refresh()


func _refresh() -> void:
	_button.text = SynthEngine.TIMBRE_NAMES[App.profile.timbre]


func _open() -> void:
	if InScreenList.is_open(_layer):
		_close()
		return
	_layer = InScreenList.open(_button, PackedStringArray(SynthEngine.TIMBRE_NAMES), App.profile.timbre, _pick)


func _pick(i: int) -> void:
	App.set_timbre(i)
	_refresh()
	if can_preview.call():
		App.preview_sound()


func _close() -> void:
	if InScreenList.is_open(_layer):
		_layer.queue_free()
	_layer = null


func _exit_tree() -> void:
	_close()
