class_name MenuKit
extends RefCounted
## Shared look and building blocks for the main menu, pause menu and end screen, so they stay
## consistent. Everything is keyboard/controller navigable (focus) and also works with a mouse.

const INK := Color(0.98, 0.92, 0.80)
const WATER := Color(0.50, 0.94, 0.89)
const DIM := Color(0.62, 0.55, 0.60)
const PANEL := Color(0.10, 0.06, 0.11, 0.82)

static func theme() -> Theme:
	var result := Theme.new()
	result.default_font = AssetLibrary.font()
	result.default_font_size = 22
	var normal := _box(Color(0.16, 0.09, 0.17, 0.0), Color(0, 0, 0, 0))
	var focus := _box(Color(0.22, 0.12, 0.22, 0.85), WATER)
	var pressed := _box(Color(0.30, 0.16, 0.28, 0.9), WATER)
	for state in ["normal", "disabled"]:
		result.set_stylebox(state, "Button", normal)
		result.set_stylebox(state, "CheckBox", normal)
	for state in ["hover", "focus", "hover_pressed"]:
		result.set_stylebox(state, "Button", focus)
		result.set_stylebox(state, "CheckBox", focus)
	result.set_stylebox("pressed", "Button", pressed)
	result.set_stylebox("pressed", "CheckBox", normal)
	for type in ["Button", "CheckBox"]:
		result.set_color("font_color", type, INK)
		result.set_color("font_hover_color", type, Color.WHITE)
		result.set_color("font_focus_color", type, Color.WHITE)
		result.set_color("font_pressed_color", type, WATER)
		result.set_color("font_disabled_color", type, DIM)
	result.set_color("font_color", "Label", INK)
	return result

static func _box(fill: Color, border: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(0)
	box.border_width_left = 3 if border.a > 0.0 else 0
	box.set_content_margin_all(8)
	box.content_margin_left = 18
	box.set_corner_radius_all(4)
	return box

## A centred column on a dark rounded panel. Returns the column to fill.
static func centered_column(parent: Control, width: float) -> VBoxContainer:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(center)
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL
	style.set_corner_radius_all(10)
	style.set_content_margin_all(26)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var column := VBoxContainer.new()
	column.custom_minimum_size = Vector2(width, 0)
	column.add_theme_constant_override("separation", 6)
	panel.add_child(column)
	return column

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

## Button that also reports ui_move/ui_accept for the menu sound slots.
static func button(parent: Container, text: String, action: Callable, sound: Callable) -> Button:
	var result := Button.new()
	result.text = text
	result.alignment = HORIZONTAL_ALIGNMENT_LEFT
	result.pressed.connect(func() -> void: sound.call("ui_accept"))
	result.pressed.connect(action)
	result.focus_entered.connect(func() -> void: sound.call("ui_move"))
	result.mouse_entered.connect(result.grab_focus)
	parent.add_child(result)
	return result

static func slider(parent: Container, text: String, value: float, on_change: Callable, sound: Callable) -> HSlider:
	var row := HBoxContainer.new()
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
	result.value_changed.connect(on_change)
	result.focus_entered.connect(func() -> void: sound.call("ui_move"))
	row.add_child(result)
	parent.add_child(row)
	return result

static func toggle(parent: Container, text: String, on: bool, on_change: Callable, sound: Callable) -> CheckBox:
	var box := CheckBox.new()
	box.text = text
	box.button_pressed = on
	box.toggled.connect(on_change)
	box.focus_entered.connect(func() -> void: sound.call("ui_move"))
	box.mouse_entered.connect(box.grab_focus)
	parent.add_child(box)
	return box

## The full controls list as a label (keyboard · controller).
static func controls_label(parent: Container) -> Label:
	var label := Label.new()
	label.text = "\n".join(InputSetup.controls_lines())
	label.add_theme_font_size_override("font_size", 17)
	label.add_theme_color_override("font_color", Color(0.85, 1.0, 0.97))
	parent.add_child(label)
	return label

static func format_time(seconds: float) -> String:
	var total := int(seconds)
	var hours := floori(total / 3600.0)
	var minutes := floori(total / 60.0) % 60
	if hours > 0:
		return "%d:%02d:%02d" % [hours, minutes, total % 60]
	return "%d:%02d" % [floori(total / 60.0), total % 60]
