extends TestCase
## Dropdown lists that open inside the screen (InScreenList), used by the sound
## and microphone pickers instead of OptionButton popups.

var vp: SubViewport
var screen: Control
var anchor: Button


func before_each() -> void:
	vp = SubViewport.new()
	vp.size = Vector2i(600, 1000)
	(Engine.get_main_loop() as SceneTree).root.add_child(vp)
	screen = Control.new()
	screen.size = Vector2(600, 1000)
	screen.set_meta("screen_name", "test")
	vp.add_child(screen)
	var col := VBoxContainer.new()
	screen.add_child(col)
	anchor = Button.new()
	anchor.position = Vector2(100, 100)
	anchor.size = Vector2(400, 80)
	col.add_child(anchor)


func after_each() -> void:
	vp.free()


func _items(layer: Control) -> Array[Button]:
	var out: Array[Button] = []
	for n in layer.find_children("*", "Button", true, false):
		out.append(n)
	return out


func test_list_opens_on_the_screen_with_every_item_and_the_choice_marked() -> void:
	var layer := InScreenList.open(anchor, ["Warm", "Flute", "Choir"], 1, func(_i): pass)
	assert_eq(layer.get_parent(), screen, "covers the screen, not just the button's column")
	var items := _items(layer)
	assert_eq(items.size(), 3)
	assert_eq(items[1].get_theme_color("font_color"), UI.ACCENT, "current choice is highlighted")
	assert_true(layer.is_in_group(DragScroll.BLOCK_GROUP), "page doesn't scroll under it")


func test_picking_an_item_reports_it_and_closes() -> void:
	var picked := [-1]
	var layer := InScreenList.open(anchor, ["A", "B", "C"], 0, func(i): picked[0] = i)
	_items(layer)[2].pressed.emit()
	assert_eq(picked[0], 2)
	assert_false(InScreenList.is_open(layer))


func test_tapping_outside_closes_without_picking() -> void:
	var picked := [-1]
	var layer := InScreenList.open(anchor, ["A", "B"], 0, func(i): picked[0] = i)
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	layer.gui_input.emit(ev)
	assert_eq(picked[0], -1)
	assert_false(InScreenList.is_open(layer))


func test_list_is_at_least_as_wide_as_the_button_for_long_names() -> void:
	var layer := InScreenList.open(anchor, ["Microphone Array (Realtek(R) Audio) with a long name"], 0, func(_i): pass)
	assert_true(_items(layer)[0].custom_minimum_size.x >= 380.0)


func test_mic_picker_lists_the_demo_singer() -> void:
	var was := App.use_demo_singer
	App.use_demo_singer = true
	var picker := MicPicker.new()
	screen.add_child(picker)
	assert_eq(picker._button.text, "Demo singer")
	App.use_demo_singer = was


func test_a_long_list_scrolls_inside_the_screen() -> void:
	var names := PackedStringArray()
	for i in 20:
		names.append("Microphone %d" % i)
	var layer := InScreenList.open(anchor, names, 15, func(_i): pass)
	var sc: ScrollContainer = layer.find_children("*", "ScrollContainer", true, false)[0]
	var content := (sc.get_child(1) as Control).get_combined_minimum_size().y
	assert_true(sc.custom_minimum_size.y < content, "list is cut to the room on screen")
	assert_true(sc.custom_minimum_size.y <= 1000.0 - 180.0, "fits below the button")
	assert_eq(sc.find_children("*", "DragScroll", true, false).size(), 1, "drag scrolls it")


func test_the_mouse_wheel_does_not_close_the_list() -> void:
	var layer := InScreenList.open(anchor, ["A", "B"], 0, func(_i): pass)
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_WHEEL_DOWN
	ev.pressed = true
	layer.gui_input.emit(ev)
	assert_true(InScreenList.is_open(layer))
