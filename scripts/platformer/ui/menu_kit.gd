class_name MenuKit
extends RefCounted
## Shared look and building blocks for the main menu, pause menu and end screen, so they stay
## consistent. The look is plain type on the scenery: no boxes, borders or shadows. Items rest
## in soft ivory; the selected one turns white with a short underline. Sub-pages sit on a dark
## veil drawn by their menu. Everything works with keyboard, controller (focus) and mouse.

const INK := Color(0.98, 0.93, 0.84)
const SOFT := Color(0.98, 0.93, 0.84, 0.58)  # an item that is not selected
const WATER := Color(0.50, 0.94, 0.89)       # HUD accents (not used by the menus)
const DIM := Color(0.72, 0.66, 0.72)
const WARN := Color(1.0, 0.62, 0.52)        # "press again to confirm"
const ROW_HEIGHT := 48.0
const VEIL := Color(0.05, 0.02, 0.06, 0.74)  # behind sub-pages and the pause menu

static var _knob: Texture2D

static func theme() -> Theme:
	var result := Theme.new()
	result.default_font = AssetLibrary.font()
	result.default_font_size = 22
	var empty := StyleBoxEmpty.new()
	empty.content_margin_left = 6
	empty.content_margin_right = 6
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		result.set_stylebox(state, "Button", empty)
	result.set_color("font_color", "Button", SOFT)
	for key in ["font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		result.set_color(key, "Button", SOFT)
	result.set_color("font_focus_color", "Button", Color.WHITE)
	result.set_color("font_disabled_color", "Button", Color(DIM, 0.5))
	result.set_color("font_color", "Label", INK)
	# Sliders: a hairline track, filled in ivory, with a round knob. No focus ring: the row's
	# label brightens instead.
	var track := StyleBoxFlat.new()
	track.bg_color = Color(1, 1, 1, 0.16)
	track.set_corner_radius_all(2)
	track.content_margin_top = 2
	track.content_margin_bottom = 2
	var filled := track.duplicate() as StyleBoxFlat
	filled.bg_color = Color(INK, 0.9)
	result.set_stylebox("slider", "HSlider", track)
	result.set_stylebox("grabber_area", "HSlider", filled)
	result.set_stylebox("grabber_area_highlight", "HSlider", filled)
	result.set_icon("grabber", "HSlider", knob())
	result.set_icon("grabber_highlight", "HSlider", knob())
	result.set_stylebox("focus", "HSlider", StyleBoxEmpty.new())
	return result

## The slider knob: a small ivory disc, drawn once.
static func knob() -> Texture2D:
	if _knob == null:
		var image := Image.create(18, 18, false, Image.FORMAT_RGBA8)
		for y in 18:
			for x in 18:
				var d := Vector2(x + 0.5 - 9.0, y + 0.5 - 9.0).length()
				image.set_pixel(x, y, Color(INK, clampf(7.5 - d, 0.0, 1.0)))
		_knob = ImageTexture.create_from_image(image)
	return _knob

# --- Layout --------------------------------------------------------------------------------

## A full-screen holder for one menu page, registered in pages under name.
static func page(parent: Control, pages: Dictionary, name: String) -> Control:
	var holder := Control.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(holder)
	pages[name] = holder
	return holder

## The first visible button or slider in a page, for keyboard and controller focus.
static func first_focus(node: Node) -> Control:
	for child in node.get_children():
		if (child is BaseButton or child is Range) and (child as Control).visible:
			return child
		var found := first_focus(child)
		if found:
			return found
	return null

## A centred column with an optional serif heading. Returns the column to fill.
static func card(parent: Control, width: float, title: String = "") -> VBoxContainer:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(center)
	var column := VBoxContainer.new()
	column.custom_minimum_size = Vector2(width, 0)
	column.add_theme_constant_override("separation", 2)
	center.add_child(column)
	if title != "":
		heading(column, title, 38)
		column.add_child(gap(18))
	return column

static func gap(height: float) -> Control:
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, height)
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return spacer

static func heading(parent: Container, text: String, font_size: int = 34, serif: bool = true) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if serif:
		label.add_theme_font_override("font", AssetLibrary.font(true))
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", INK)
	parent.add_child(label)
	return label

static func note(parent: Container, text: String, font_size: int = 17, colour: Color = DIM) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", colour)
	parent.add_child(label)
	return label

# --- Controls ------------------------------------------------------------------------------

## A centred text item. It also reports ui_move/ui_accept for the menu sound slots.
static func button(parent: Container, text: String, action: Callable, sound: Callable) -> Button:
	var result := _item(Item.new(), text, sound)
	result.alignment = HORIZONTAL_ALIGNMENT_CENTER
	result.pressed.connect(func() -> void: sound.call("ui_accept"))
	result.pressed.connect(action)
	parent.add_child(result)
	return result

## A left-aligned item with a small dim detail on its right (a chapter number, a confirmation).
static func detail_button(parent: Container, text: String, detail: String, action: Callable, sound: Callable) -> Button:
	var result := button(parent, text, action, sound)
	result.alignment = HORIZONTAL_ALIGNMENT_LEFT
	var label := Label.new()
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.offset_right = -6.0
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 16)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	result.add_child(label)
	result.set_meta("detail", label)
	set_detail(result, detail)
	return result

static func set_detail(target: Button, text: String, colour: Color = DIM) -> void:
	var label := target.get_meta("detail") as Label
	label.text = text
	label.add_theme_color_override("font_color", colour)

## An on/off row: the label on the left, a small switch on the right. Read it with button_pressed.
static func switch(parent: Container, text: String, on: bool, on_change: Callable, sound: Callable) -> Button:
	var result := _item(Switch.new(), text, sound)
	result.toggle_mode = true
	result.button_pressed = on
	result.alignment = HORIZONTAL_ALIGNMENT_LEFT
	result.toggled.connect(func(_on: bool) -> void: result.queue_redraw())
	result.toggled.connect(on_change)
	result.toggled.connect(func(_on: bool) -> void: sound.call("ui_accept"))
	parent.add_child(result)
	return result

static func _item(result: Button, text: String, sound: Callable) -> Button:
	result.text = text
	result.custom_minimum_size = Vector2(0, ROW_HEIGHT)
	result.focus_entered.connect(func() -> void: sound.call("ui_move"))
	result.focus_entered.connect(result.queue_redraw)
	result.focus_exited.connect(result.queue_redraw)
	result.mouse_entered.connect(result.grab_focus)
	return result

## A labelled 0..1 slider with its value ("Off", "40%") on the right. The label brightens while
## the slider has focus.
static func slider(parent: Container, text: String, value: float, on_change: Callable, sound: Callable) -> HSlider:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(0, ROW_HEIGHT)
	row.add_theme_constant_override("separation", 20)
	var label := Label.new()
	label.text = text
	label.custom_minimum_size = Vector2(170, 0)
	label.add_theme_color_override("font_color", SOFT)
	row.add_child(label)
	var result := HSlider.new()
	result.min_value = 0.0
	result.max_value = 1.0
	result.step = 0.1
	result.value = value
	result.custom_minimum_size = Vector2(0, 24)
	result.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	result.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(result)
	var shown := Label.new()
	shown.custom_minimum_size = Vector2(52, 0)
	shown.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	shown.add_theme_font_size_override("font_size", 18)
	shown.add_theme_color_override("font_color", DIM)
	row.add_child(shown)
	result.set_meta("value_label", shown)
	result.value_changed.connect(func(_v: float) -> void: sync_slider(result))
	result.value_changed.connect(on_change)
	result.focus_entered.connect(func() -> void: sound.call("ui_move"))
	result.focus_entered.connect(func() -> void: label.add_theme_color_override("font_color", Color.WHITE))
	result.focus_exited.connect(func() -> void: label.add_theme_color_override("font_color", SOFT))
	result.mouse_entered.connect(result.grab_focus)
	parent.add_child(row)
	sync_slider(result)
	return result

## Refreshes a slider's value text (call after set_value_no_signal).
static func sync_slider(target: HSlider) -> void:
	(target.get_meta("value_label") as Label).text = "Off" if target.value <= 0.0 else "%d%%" % roundi(target.value * 100.0)

## Every control as a table: action, keyboard keys, controller buttons.
static func controls_table(parent: Container) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 34)
	grid.add_theme_constant_override("v_separation", 10)
	for head in ["", "KEYBOARD", "CONTROLLER"]:
		var label := Label.new()
		label.text = head
		label.add_theme_font_size_override("font_size", 13)
		label.add_theme_color_override("font_color", DIM)
		grid.add_child(label)
	for row in InputSetup.CONTROLS:
		var name := Label.new()
		name.text = str(row.label)
		name.custom_minimum_size = Vector2(130, 0)
		name.add_theme_font_size_override("font_size", 19)
		grid.add_child(name)
		grid.add_child(_keys(row.caps, str(row.get("tip", ""))))
		grid.add_child(_keys(row.pad_caps, str(row.get("pad_tip", ""))))
	var center := CenterContainer.new()
	center.add_child(grid)
	parent.add_child(center)
	return grid

## Key caps in a row ("+" between keys stays plain text), then a dim tip.
static func _keys(caps: Array, tip: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	for cap in caps:
		var label := Label.new()
		label.text = str(cap)
		label.add_theme_font_size_override("font_size", 16)
		if str(cap) == "+":
			label.add_theme_color_override("font_color", DIM)
			row.add_child(label)
			continue
		var box := PanelContainer.new()
		var style := StyleBoxFlat.new()
		style.bg_color = Color(1, 1, 1, 0.09)
		style.set_corner_radius_all(6)
		style.content_margin_left = 9
		style.content_margin_right = 9
		style.content_margin_top = 2
		style.content_margin_bottom = 2
		box.add_theme_stylebox_override("panel", style)
		box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		box.add_child(label)
		row.add_child(box)
	if tip != "":
		var hint := Label.new()
		hint.text = tip
		hint.add_theme_font_size_override("font_size", 15)
		hint.add_theme_color_override("font_color", DIM)
		row.add_child(hint)
	return row

static func format_time(seconds: float) -> String:
	var total := int(seconds)
	var hours := floori(total / 3600.0)
	var minutes := floori(total / 60.0) % 60
	if hours > 0:
		return "%d:%02d:%02d" % [hours, minutes, total % 60]
	return "%d:%02d" % [floori(total / 60.0), total % 60]

## A menu item: while selected, a short ivory line sits under its text.
class Item extends Button:
	func _draw() -> void:
		if has_focus():
			_underline()

	func _underline() -> void:
		var font := get_theme_font("font")
		var font_size := get_theme_font_size("font_size")
		var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		var start := 6.0
		if alignment == HORIZONTAL_ALIGNMENT_CENTER:
			start = (size.x - width) * 0.5
		var mark := minf(26.0, width)
		var x := start + (width - mark) * 0.5 if alignment == HORIZONTAL_ALIGNMENT_CENTER else start
		draw_rect(Rect2(x, size.y * 0.5 + font_size * 0.62, mark, 2.0), Color(0.98, 0.93, 0.84, 0.9))

## An on/off row; the switch on the right is ivory with the knob right when on.
class Switch extends Item:
	func _draw() -> void:
		if has_focus():
			_underline()
		var h := 22.0
		var w := 40.0
		var at := Vector2(size.x - w - 6.0, (size.y - h) * 0.5)
		var on := button_pressed
		var track := Color(0.98, 0.93, 0.84, 0.92) if on else Color(1, 1, 1, 0.16)
		draw_rect(Rect2(at + Vector2(h * 0.5, 0.0), Vector2(w - h, h)), track)
		draw_circle(at + Vector2(h * 0.5, h * 0.5), h * 0.5, track)
		draw_circle(at + Vector2(w - h * 0.5, h * 0.5), h * 0.5, track)
		var knob_x := w - h * 0.5 if on else h * 0.5
		draw_circle(at + Vector2(knob_x, h * 0.5), h * 0.5 - 3.0, Color(0.10, 0.06, 0.11) if on else Color(0.98, 0.93, 0.84, 0.85))
