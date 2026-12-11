class_name MenuKit
extends RefCounted
## Shared look and building blocks for the main menu, pause menu and end screen, so they stay
## consistent: text buttons that light up with a water-blue edge, cards for sub-pages, on/off
## switches, sliders that show their value and a controls table with key caps.
## Everything works with keyboard, controller (focus) and mouse.

const INK := Color(0.98, 0.93, 0.84)
const WATER := Color(0.50, 0.94, 0.89)
const DIM := Color(0.72, 0.66, 0.72)
const WARN := Color(1.0, 0.62, 0.52)        # "press again to confirm"
const FAINT := Color(1, 1, 1, 0.09)
const CARD := Color(0.07, 0.04, 0.09, 0.86)
const ROW_HEIGHT := 50.0
const INSET := 20.0                          # text inset inside a row; switches and values sit this far from the right

static var _knob: Texture2D

static func theme() -> Theme:
	var result := Theme.new()
	result.default_font = AssetLibrary.font()
	result.default_font_size = 22
	var plain := _row_box(Color(0, 0, 0, 0), false)
	var lit := _row_box(Color(1, 1, 1, 0.07), true)
	# Hover grabs focus, so the focus box is the one highlight; switches look the same on or off.
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		result.set_stylebox(state, "Button", plain)
	result.set_stylebox("focus", "Button", lit)
	result.set_color("font_color", "Button", INK)
	for key in ["font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		result.set_color(key, "Button", INK)
	result.set_color("font_focus_color", "Button", Color.WHITE)
	result.set_color("font_disabled_color", "Button", DIM)
	result.set_color("font_color", "Label", INK)
	# Sliders: a slim track filled in water blue, a round knob, a soft ring when focused.
	var track := StyleBoxFlat.new()
	track.bg_color = Color(1, 1, 1, 0.16)
	track.set_corner_radius_all(3)
	track.content_margin_top = 3
	track.content_margin_bottom = 3
	var filled := track.duplicate() as StyleBoxFlat
	filled.bg_color = Color(WATER, 0.85)
	result.set_stylebox("slider", "HSlider", track)
	result.set_stylebox("grabber_area", "HSlider", filled)
	result.set_stylebox("grabber_area_highlight", "HSlider", filled)
	result.set_icon("grabber", "HSlider", knob())
	result.set_icon("grabber_highlight", "HSlider", knob())
	var ring := StyleBoxFlat.new()
	ring.draw_center = false
	ring.set_border_width_all(2)
	ring.border_color = Color(WATER, 0.7)
	ring.set_corner_radius_all(10)
	ring.set_expand_margin_all(6)
	result.set_stylebox("focus", "HSlider", ring)
	return result

static func _row_box(fill: Color, accent: bool) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.set_corner_radius_all(10)
	if accent:
		box.border_width_left = 4
		box.border_color = WATER
	box.content_margin_left = INSET
	box.content_margin_right = INSET
	box.content_margin_top = 8
	box.content_margin_bottom = 8
	return box

## The slider knob: a soft ivory disc, drawn once.
static func knob() -> Texture2D:
	if _knob == null:
		var image := Image.create(22, 22, false, Image.FORMAT_RGBA8)
		for y in 22:
			for x in 22:
				var d := Vector2(x + 0.5 - 11.0, y + 0.5 - 11.0).length()
				image.set_pixel(x, y, Color(INK, clampf(9.5 - d, 0.0, 1.0)))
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

## A centred card with an optional heading and divider. Returns the column to fill.
static func card(parent: Control, width: float, title: String = "") -> VBoxContainer:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(center)
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = CARD
	style.set_corner_radius_all(18)
	style.set_border_width_all(1)
	style.border_color = FAINT
	style.shadow_color = Color(0, 0, 0, 0.35)
	style.shadow_size = 30
	style.content_margin_left = 30
	style.content_margin_right = 30
	style.content_margin_top = 26
	style.content_margin_bottom = 24
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var column := VBoxContainer.new()
	column.custom_minimum_size = Vector2(width, 0)
	column.add_theme_constant_override("separation", 4)
	panel.add_child(column)
	if title != "":
		var indent := MarginContainer.new()
		indent.add_theme_constant_override("margin_left", int(INSET))
		column.add_child(indent)
		heading(indent, title, 34).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var line := ColorRect.new()
		line.color = FAINT
		line.custom_minimum_size = Vector2(0, 1)
		column.add_child(gap(4))
		column.add_child(line)
		column.add_child(gap(10))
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

static func note(parent: Container, text: String, font_size: int = 17, colour: Color = WATER) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", colour)
	parent.add_child(label)
	return label

# --- Controls ------------------------------------------------------------------------------

## A text button. It also reports ui_move/ui_accept for the menu sound slots.
static func button(parent: Container, text: String, action: Callable, sound: Callable) -> Button:
	var result := Button.new()
	result.text = text
	result.alignment = HORIZONTAL_ALIGNMENT_LEFT
	result.custom_minimum_size = Vector2(0, ROW_HEIGHT)
	result.pressed.connect(func() -> void: sound.call("ui_accept"))
	result.pressed.connect(action)
	result.focus_entered.connect(func() -> void: sound.call("ui_move"))
	result.mouse_entered.connect(result.grab_focus)
	parent.add_child(result)
	return result

## A button with a small dim detail on its right (a chapter number, a confirmation prompt).
static func detail_button(parent: Container, text: String, detail: String, action: Callable, sound: Callable) -> Button:
	var result := button(parent, text, action, sound)
	var label := Label.new()
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.offset_right = -INSET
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

## An on/off row: the label on the left, a switch on the right. Read it with button_pressed.
static func switch(parent: Container, text: String, on: bool, on_change: Callable, sound: Callable) -> Button:
	var result := Switch.new()
	result.text = text
	result.toggle_mode = true
	result.button_pressed = on
	result.alignment = HORIZONTAL_ALIGNMENT_LEFT
	result.custom_minimum_size = Vector2(0, ROW_HEIGHT)
	result.toggled.connect(func(_on: bool) -> void: result.queue_redraw())
	result.toggled.connect(on_change)
	result.toggled.connect(func(_on: bool) -> void: sound.call("ui_accept"))
	result.focus_entered.connect(func() -> void: sound.call("ui_move"))
	result.mouse_entered.connect(result.grab_focus)
	parent.add_child(result)
	return result

## A labelled 0..1 slider with its value ("Off", "40%") on the right.
static func slider(parent: Container, text: String, value: float, on_change: Callable, sound: Callable) -> HSlider:
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", int(INSET))
	margin.add_theme_constant_override("margin_right", int(INSET))
	margin.custom_minimum_size = Vector2(0, ROW_HEIGHT)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	margin.add_child(row)
	var label := Label.new()
	label.text = text
	label.custom_minimum_size = Vector2(150, 0)
	row.add_child(label)
	var result := HSlider.new()
	result.min_value = 0.0
	result.max_value = 1.0
	result.step = 0.1
	result.value = value
	result.custom_minimum_size = Vector2(0, 28)
	result.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	result.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(result)
	var shown := Label.new()
	shown.custom_minimum_size = Vector2(56, 0)
	shown.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	shown.add_theme_font_size_override("font_size", 18)
	shown.add_theme_color_override("font_color", DIM)
	row.add_child(shown)
	result.set_meta("value_label", shown)
	result.value_changed.connect(func(_v: float) -> void: sync_slider(result))
	result.value_changed.connect(on_change)
	result.focus_entered.connect(func() -> void: sound.call("ui_move"))
	parent.add_child(margin)
	sync_slider(result)
	return result

## Refreshes a slider's value text (call after set_value_no_signal).
static func sync_slider(target: HSlider) -> void:
	(target.get_meta("value_label") as Label).text = "Off" if target.value <= 0.0 else "%d%%" % roundi(target.value * 100.0)

## Every control as a table: action, keyboard keys, controller buttons.
static func controls_table(parent: Container) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 30)
	grid.add_theme_constant_override("v_separation", 9)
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
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", int(INSET))
	margin.add_child(grid)
	parent.add_child(margin)
	return grid

## Key caps in a row ("+" between keys stays plain text), then a dim tip.
static func _keys(caps: Array, tip: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	for cap in caps:
		if str(cap) == "+":
			var plus := Label.new()
			plus.text = "+"
			plus.add_theme_color_override("font_color", DIM)
			plus.add_theme_font_size_override("font_size", 16)
			row.add_child(plus)
			continue
		var box := PanelContainer.new()
		var style := StyleBoxFlat.new()
		style.bg_color = Color(1, 1, 1, 0.10)
		style.set_border_width_all(1)
		style.border_width_bottom = 3
		style.border_color = Color(1, 1, 1, 0.22)
		style.set_corner_radius_all(6)
		style.content_margin_left = 9
		style.content_margin_right = 9
		style.content_margin_top = 2
		style.content_margin_bottom = 2
		box.add_theme_stylebox_override("panel", style)
		box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var label := Label.new()
		label.text = str(cap)
		label.add_theme_font_size_override("font_size", 16)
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

## The switch drawn on the right of an on/off row: a pill, water blue with the knob right when on.
class Switch extends Button:
	func _draw() -> void:
		var h := 26.0
		var w := 48.0
		var at := Vector2(size.x - w - 20.0, (size.y - h) * 0.5)
		var on := button_pressed
		var track := Color(0.50, 0.94, 0.89) if on else Color(1, 1, 1, 0.18)
		draw_rect(Rect2(at + Vector2(h * 0.5, 0.0), Vector2(w - h, h)), track)
		draw_circle(at + Vector2(h * 0.5, h * 0.5), h * 0.5, track)
		draw_circle(at + Vector2(w - h * 0.5, h * 0.5), h * 0.5, track)
		var knob_x := w - h * 0.5 if on else h * 0.5
		draw_circle(at + Vector2(knob_x, h * 0.5), h * 0.5 - 3.0, Color(0.07, 0.04, 0.09) if on else Color(0.98, 0.93, 0.84))
