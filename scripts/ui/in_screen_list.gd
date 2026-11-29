class_name InScreenList
extends RefCounted
## A dropdown list that opens inside the current screen, under the button that
## opened it. Used instead of Godot's OptionButton, whose list is a separate
## popup window: on the web page it landed in the wrong place, and it's
## unreliable inside the XR panel.
##
##   _layer = InScreenList.open(button, ["Warm", "Flute"], 0, func(i): ...)
## A tap on an item closes the list and calls on_pick(index); a tap anywhere
## else just closes it. The returned layer is freed when the list closes.
## A list taller than the room on screen scrolls (drag, or the mouse wheel).


static func open(anchor: Control, items: PackedStringArray, chosen: int, on_pick: Callable,
		min_width := 340.0) -> Control:
	var screen := screen_root(anchor)
	var layer := Control.new()
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_to_group(DragScroll.BLOCK_GROUP)   # the page doesn't scroll under the list
	layer.gui_input.connect(func(ev: InputEvent):
		# Clicks close it; the mouse wheel doesn't (it scrolls the list).
		if ev is InputEventMouseButton and ev.pressed and ev.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
			layer.queue_free())
	screen.add_child(layer)

	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = UI.CARD
	sb.border_color = UI.ACCENT.darkened(0.3)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(16)
	sb.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", sb)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	scroll.add_child(DragScroll.new())
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 6)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	# As wide as the button (at least min_width), but never wider than the screen.
	var width := clampf(maxf(min_width, anchor.size.x), 0.0, screen.size.x - 16.0)
	for i in items.size():
		var b := Button.new()
		b.text = items[i]
		b.custom_minimum_size = Vector2(width - 20.0, 96)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.clip_text = true
		b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		b.add_theme_font_size_override("font_size", 40)
		var is_chosen := i == chosen
		UI._style_button(b, UI.ACCENT.darkened(0.55) if is_chosen else UI.CARD_HI, is_chosen)
		if is_chosen:
			b.add_theme_color_override("font_color", UI.ACCENT)
		b.pressed.connect(func():
			layer.queue_free()
			on_pick.call(i))
		list.add_child(b)
	layer.add_child(panel)

	# Right-aligned under the anchor (or above it, if there's more room
	# there), kept inside the screen; scrolls when the room is too short.
	var r := anchor.get_global_rect()
	var origin := screen.get_global_rect().position
	var below := screen.size.y - (r.end.y - origin.y) - 16.0
	var above := (r.position.y - origin.y) - 16.0
	var content := list.get_combined_minimum_size()
	var frame := 24.0   # panel margins and border
	var room := maxf(below, above) - frame
	var h := minf(content.y, maxf(room, 96.0))
	scroll.custom_minimum_size = Vector2(content.x + (16.0 if h < content.y else 0.0), h)
	panel.reset_size()
	var size := panel.get_combined_minimum_size()
	var x := clampf(r.end.x - size.x - origin.x, 8.0, screen.size.x - size.x - 8.0)
	var y := r.end.y - origin.y + 8.0
	if size.y > below and above > below:
		y = maxf(8.0, r.position.y - origin.y - 8.0 - size.y)
	panel.position = Vector2(x, y)
	# Start with the current choice in view.
	# (After the next layout pass, which sets how far it can scroll.)
	if chosen >= 0 and chosen < list.get_child_count() and h < content.y:
		var target := int(chosen * (96 + 6) - h / 2.0 + 48)
		var show_choice := func():
			if is_instance_valid(scroll):
				scroll.scroll_vertical = target
		scroll.get_tree().process_frame.connect(show_choice, CONNECT_ONE_SHOT)
	return layer


## True while `layer` (from open) is still showing.
static func is_open(layer: Control) -> bool:
	return layer != null and is_instance_valid(layer) and not layer.is_queued_for_deletion()


## The screen `n` is on (App.go's screen node), so the list covers it.
static func screen_root(n: Node) -> Control:
	var top: Node = n
	while top.get_parent() and not top.has_meta("screen_name"):
		top = top.get_parent()
	if top is Control and top.has_meta("screen_name"):
		return top
	# Not inside an App screen (tests, the free-sing sandbox): the outermost Control.
	var c: Node = n
	while c.get_parent() is Control:
		c = c.get_parent()
	return c as Control
