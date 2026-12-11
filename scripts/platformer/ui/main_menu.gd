extends Control
## Title screen and main menu: Continue, New journey, Chapters, Settings, Controls, Quit.
## The title and the choices sit on the left over the scenery; Chapters, Settings and Controls
## open as a centred card. Background: ui/title_background.png if installed, else the Sacred
## Rock scenery drifting slowly. Title: ui/logo.png if installed, else the title in the serif font.

signal continue_requested
signal new_game_requested
signal chapter_requested(index: int)
signal quit_requested
signal settings_changed(settings: Dictionary)
signal ui_sound(id: String)

const TAGLINE := "A journey of water and stone"
const LEFT := 96.0          # the title and the choices line up on this x

var save: SaveData
var page := "main"
var _time := 0.0
var _pages := {}
var _continue_button: Button
var _new_button: Button
var _confirm_new := false
var _pending_chapter := -1
var _chapter_buttons: Array[Button] = []
var _settings: VBoxContainer
var _version := ""
var _background: Texture2D
var _layers: Array[Dictionary] = []   # the source theme's scenery, drifting behind the menu
var _logo: Texture2D

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = MenuKit.theme()
	_background = AssetLibrary.ui_texture("title_background")
	_logo = AssetLibrary.ui_texture("logo")
	if _background == null:
		_layers = AssetLibrary.environment_layers("source")
	_version = "v" + str(ProjectSettings.get_setting("application/config/version", "1.0.0"))
	var sound := func(id: String) -> void: ui_sound.emit(id)
	_build_main(sound)
	_build_chapters(sound)
	_build_settings(sound)
	_build_controls(sound)
	visible = false

func open(save_data: SaveData) -> void:
	save = save_data
	_settings.show_values(save)
	_continue_button.visible = save.in_progress
	if save.in_progress:
		MenuKit.set_detail(_continue_button, LevelCatalog.layout(save.level).title)
	visible = true
	show_page("main")

func close() -> void:
	visible = false

## Shows the saved settings again (after F11 switched fullscreen, say).
func refresh_settings(save_data: SaveData) -> void:
	_settings.show_values(save_data)

func show_page(name: String) -> void:
	page = name
	_confirm_new = false
	MenuKit.set_detail(_new_button, "")
	_pending_chapter = -1
	for i in _chapter_buttons.size():
		MenuKit.set_detail(_chapter_buttons[i], "Chapter %d" % (i + 1))
	for key in _pages:
		(_pages[key] as Control).visible = key == name
	var first := MenuKit.first_focus(_pages[name])
	if first:
		first.grab_focus()
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if page != "main" and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause")):
		show_page("main")
		get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	if visible:
		_time += delta
		queue_redraw()

func _draw() -> void:
	var view := size
	if _background:
		draw_texture_rect(_background, Rect2(Vector2.ZERO, view), false)
	else:
		for layer in _layers:
			var factor: Vector2 = layer.factor
			_draw_drifting(layer.texture, 6.0 + factor.x * 60.0, layer.size, float(layer.top))
	if page != "main":
		draw_rect(Rect2(Vector2.ZERO, view), Color(0.05, 0.02, 0.06, 0.55))
		return
	# A dark wash from the left so the title and the choices read over any scenery.
	var wash := Color(0.05, 0.02, 0.06, 0.82)
	var clear := Color(0.05, 0.02, 0.06, 0.0)
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(view.x * 0.62, 0.0), Vector2(view.x * 0.62, view.y), Vector2(0.0, view.y)]),
		PackedColorArray([wash, clear, clear, wash]))
	var title_y := 196.0
	if _logo:
		var logo_size := _logo.get_size() * minf(1.0, 520.0 / _logo.get_size().x)
		draw_texture_rect(_logo, Rect2(Vector2(LEFT, title_y - logo_size.y * 0.75), logo_size), false)
	else:
		draw_string(AssetLibrary.font(true), Vector2(LEFT, title_y), "The Hidden Source", HORIZONTAL_ALIGNMENT_LEFT, -1, 64, MenuKit.INK)
	draw_rect(Rect2(LEFT, title_y + 22.0, 44.0, 3.0), MenuKit.WATER)
	draw_string(AssetLibrary.font(), Vector2(LEFT, title_y + 60.0), TAGLINE, HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color(0.85, 1.0, 0.97, 0.8))
	var foot := AssetLibrary.font()
	draw_string(foot, Vector2(LEFT, view.y - 34.0), "Enter  select      Esc  back      F11  fullscreen", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, MenuKit.DIM)
	var width := foot.get_string_size(_version, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
	draw_string(foot, Vector2(view.x - width - 32.0, view.y - 34.0), _version, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(MenuKit.DIM, 0.6))

func _draw_drifting(texture: Texture2D, speed: float, tile: Vector2, y: float) -> void:
	var x := -fposmod(_time * speed, tile.x)
	while x < size.x:
		draw_texture_rect(texture, Rect2(Vector2(x, y), tile), false)
		x += tile.x

# --- Pages ---------------------------------------------------------------------------------


func _build_main(sound: Callable) -> void:
	var column := VBoxContainer.new()
	column.position = Vector2(LEFT - MenuKit.INSET, 300.0)
	column.custom_minimum_size = Vector2(400, 0)
	column.add_theme_constant_override("separation", 2)
	MenuKit.page(self, _pages, "main").add_child(column)
	_continue_button = MenuKit.detail_button(column, "Continue", "", func() -> void: continue_requested.emit(), sound)
	_new_button = MenuKit.detail_button(column, "New journey", "", _on_new_game, sound)
	MenuKit.button(column, "Chapters", func() -> void: show_page("chapters"), sound)
	MenuKit.button(column, "Settings", func() -> void: show_page("settings"), sound)
	MenuKit.button(column, "Controls", func() -> void: show_page("controls"), sound)
	MenuKit.button(column, "Quit", func() -> void: quit_requested.emit(), sound)

func _on_new_game() -> void:
	if save and save.in_progress and not _confirm_new:
		_confirm_new = true
		MenuKit.set_detail(_new_button, "Press again to start over", MenuKit.WARN)
		return
	new_game_requested.emit()

func _build_chapters(sound: Callable) -> void:
	var column := MenuKit.card(MenuKit.page(self, _pages, "chapters"), 560, "Chapters")
	for i in LevelCatalog.count():
		var index := i
		_chapter_buttons.append(MenuKit.detail_button(column, _chapter_label(i), "Chapter %d" % (i + 1), func() -> void: _on_chapter(index), sound))
	column.add_child(MenuKit.gap(8))
	MenuKit.note(column, "Each chapter starts with the gifts of water found before it. Starting one replaces the journey in progress.", 15, MenuKit.DIM)
	column.add_child(MenuKit.gap(8))
	MenuKit.button(column, "Back", func() -> void: show_page("main"), sound)

static func _chapter_label(index: int) -> String:
	return LevelCatalog.layout(index).title

func _on_chapter(index: int) -> void:
	if save and save.in_progress and _pending_chapter != index:
		if _pending_chapter >= 0:
			MenuKit.set_detail(_chapter_buttons[_pending_chapter], "Chapter %d" % (_pending_chapter + 1))
		_pending_chapter = index
		MenuKit.set_detail(_chapter_buttons[index], "Replaces your journey. Press again", MenuKit.WARN)
		return
	chapter_requested.emit(index)

func _build_settings(sound: Callable) -> void:
	var column := MenuKit.card(MenuKit.page(self, _pages, "settings"), 560, "Settings")
	_settings = preload("res://scripts/platformer/ui/settings_panel.gd").new()
	_settings.sound = sound
	column.add_child(_settings)
	_settings.changed.connect(func(values: Dictionary) -> void: settings_changed.emit(values))
	column.add_child(MenuKit.gap(8))
	MenuKit.button(column, "Back", func() -> void: show_page("main"), sound)

func _build_controls(sound: Callable) -> void:
	var column := MenuKit.card(MenuKit.page(self, _pages, "controls"), 820, "Controls")
	MenuKit.controls_table(column)
	column.add_child(MenuKit.gap(10))
	MenuKit.note(column, "The sword, dash and leap are gifts of water found along the way.", 15, MenuKit.DIM)
	column.add_child(MenuKit.gap(6))
	MenuKit.button(column, "Back", func() -> void: show_page("main"), sound)
