class_name MicPicker
extends VBoxContainer
## Microphone chooser plus a warning when the input is digital silence
## (usually the wrong device: a loop-back, a VR headset's virtual mic...).
## With only_when_silent, it stays hidden until there's a problem.
##
## The list opens inside the screen (InScreenList), like the sound picker.
## Browsers only name the microphones once the page may use one, so until
## then the button reads "Show my microphones" and asks for the mic.

var only_when_silent := false

var _warn: Label
var _hint: Label
var _button: Button
var _layer: Control
var _devs: Array = []
var _signature := ""
var _timer := 0.0
var _ask_timer := 0.0


func _ready() -> void:
	add_theme_constant_override("separation", 12)
	_warn = UI.label(self, "Your microphone is sending complete silence, so it's probably the wrong input. Pick the one you sing into:", 34, UI.WARM)
	_button = UI.dropdown_button(true)
	_button.tooltip_text = "Microphone"
	_button.pressed.connect(_on_press)
	add_child(_button)
	_hint = UI.muted(self, "", 28)
	_hint.visible = false
	_refresh()


func _process(delta: float) -> void:
	_timer += delta
	_ask_timer += delta
	if _ask_timer >= 2.0:
		_ask_timer = 0.0
		App.pitch_source().refresh_devices()
	if _timer >= 0.5:
		_timer = 0.0
		_refresh()


func _refresh() -> void:
	var src := App.pitch_source()
	var silent := src.input_silent()
	_warn.visible = silent
	visible = silent or not only_when_silent
	var err := src.mic_error()
	_hint.text = ("The browser didn't allow the microphone. Allow it from the icon in the address bar, then tap the button again."
		if err != "" else "")
	_hint.visible = err != ""
	var devs := src.devices()
	var current := src.current_device()
	var sig := JSON.stringify(devs) + "|" + current
	if sig == _signature:
		return
	_signature = sig
	_devs = devs
	if devs.is_empty():
		_button.text = "Show my microphones"
		return
	var idx := _index_of(current)
	_button.text = str(devs[idx].label) if idx >= 0 else "Choose a microphone"


func _index_of(id: String) -> int:
	for i in _devs.size():
		if str(_devs[i].id) == id:
			return i
	return -1


func _on_press() -> void:
	if InScreenList.is_open(_layer):
		_layer.queue_free()
		_layer = null
		return
	if _devs.is_empty():
		# Starting the mic asks the browser for permission (this tap is the
		# user gesture it needs); the names show up once it's allowed.
		App.ensure_listening()
		_button.text = "Asking for the microphone…"
		_signature = ""
		return
	var labels := PackedStringArray()
	for d in _devs:
		labels.append(str(d.label))
	_layer = InScreenList.open(_button, labels, _index_of(App.pitch_source().current_device()), _pick)


func _pick(i: int) -> void:
	if i >= 0 and i < _devs.size():
		App.select_mic(str(_devs[i].id))
		_signature = ""


func _exit_tree() -> void:
	if InScreenList.is_open(_layer):
		_layer.queue_free()
