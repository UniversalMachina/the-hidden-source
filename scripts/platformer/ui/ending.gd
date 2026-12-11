extends Control
## Closing sequence after the source is restored: a few quiet lines, then the end screen —
## "The End", the journey's stats, credits (assets/game/credits.txt) and two choices: begin a
## new journey or return to the main menu. Jump/accept skips the quiet lines.

signal new_game_requested
signal main_menu_requested
signal ui_sound(id: String)

const ENDING_LINES := [
	"The water had never left.",
	"It waited beneath the stone for someone willing to give it back.",
	"Where it runs, the forest wakes.",
]
const LINE_TIME := 3.6
const END_FADE := 1.2

var time := 0.0
var stats := {}          # play_time (s), respawns, husks_freed
var font: Font
var serif: Font
var credits := AssetLibrary.credits()
var _screen: Control
var _first: Button
var _buttons: Array[Button] = []

func setup(journey_stats: Dictionary) -> void:
	stats = journey_stats

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = MenuKit.theme()
	font = AssetLibrary.font()
	serif = AssetLibrary.font(true)
	_build_screen()

## Seconds of quiet lines before the end screen appears.
func lines_time() -> float:
	return LINE_TIME * ENDING_LINES.size()

## The whole sequence up to the fully shown end screen.
func total_time() -> float:
	return lines_time() + END_FADE

func screen_shown() -> bool:
	return _screen.visible

## True once the end screen is fully shown and its choices accept input.
func choices_ready() -> bool:
	return not _first.disabled

func _process(delta: float) -> void:
	time += delta
	if time >= lines_time() and not _screen.visible:
		_show_screen()
	if _screen.visible:
		_screen.modulate.a = clampf((time - lines_time()) / END_FADE, 0.0, 1.0)
		# The choices only take input once the screen has fully faded in.
		if _screen.modulate.a >= 1.0 and _first.disabled:
			for button in _buttons:
				button.disabled = false
			_first.grab_focus()
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if not _screen.visible and (event.is_action_pressed("jump") or event.is_action_pressed("ui_accept")):
		time = maxf(time, lines_time())   # skip the quiet lines
		get_viewport().set_input_as_handled()

func _show_screen() -> void:
	time = maxf(time, lines_time())
	_screen.visible = true

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.06, 0.03, 0.08, clampf(time / 1.5, 0.0, 0.94)))
	if time < lines_time():
		var index := mini(int(time / LINE_TIME), ENDING_LINES.size() - 1)
		var local := fmod(time, LINE_TIME)
		var alpha := clampf(local / 0.8, 0.0, 1.0) * clampf((LINE_TIME - local) / 0.8, 0.0, 1.0)
		_centered(serif, ENDING_LINES[index], size.y * 0.47, 34, Color(0.92, 1.0, 0.97, alpha))

func _centered(face: Font, text: String, y: float, font_size: int, colour: Color) -> void:
	var width := face.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(face, Vector2((size.x - width) * 0.5, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, colour)

func _build_screen() -> void:
	_screen = Control.new()
	_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_screen.visible = false
	add_child(_screen)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_screen.add_child(center)
	var column := VBoxContainer.new()
	column.custom_minimum_size = Vector2(640, 0)
	column.add_theme_constant_override("separation", 8)
	center.add_child(column)
	MenuKit.heading(column, "The End", 72)
	MenuKit.note(column, "The waters return.", 22, Color(MenuKit.INK, 0.85))
	column.add_child(_spacer(18))
	var summary := "Journey time  %s      Husks freed  %d      Returns to safety  %d" % [
		MenuKit.format_time(float(stats.get("play_time", 0.0))), int(stats.get("husks_freed", 0)), int(stats.get("respawns", 0))]
	MenuKit.note(column, summary, 18, MenuKit.INK)
	column.add_child(_spacer(18))
	for line in credits:
		MenuKit.note(column, line, 16, Color(0.97, 0.9, 0.78, 0.85))
	column.add_child(_spacer(22))
	var buttons := VBoxContainer.new()
	buttons.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	buttons.custom_minimum_size = Vector2(320, 0)
	column.add_child(buttons)
	var sound := func(id: String) -> void: ui_sound.emit(id)
	_first = MenuKit.button(buttons, "Begin a new journey", func() -> void: new_game_requested.emit(), sound)
	_buttons = [_first, MenuKit.button(buttons, "Main menu", func() -> void: main_menu_requested.emit(), sound)]
	for button in _buttons:
		button.disabled = true

static func _spacer(height: float) -> Control:
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, height)
	return gap
