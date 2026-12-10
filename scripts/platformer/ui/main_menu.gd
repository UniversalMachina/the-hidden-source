extends Control
## Title screen and main menu: Continue, New journey, Chapters, Settings, Controls, Quit.
## Background: ui/title_background.png if installed, else the Sacred Rock scenery drifting slowly.
## Title: ui/logo.png if installed, else the title in the serif font.

signal continue_requested
signal new_game_requested
signal chapter_requested(index: int)
signal quit_requested
signal settings_changed(settings: Dictionary)
signal ui_sound(id: String)

const TAGLINE := "A journey of water and stone"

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
	_continue_button.text = "Continue — %s" % LevelCatalog.layout(save.level).title if save.in_progress else "Continue"
	visible = true
	show_page("main")

func close() -> void:
	visible = false

func show_page(name: String) -> void:
	page = name
	_confirm_new = false
	_new_button.text = "New journey"
	_pending_chapter = -1
	for i in _chapter_buttons.size():
		_chapter_buttons[i].text = _chapter_label(i)
	for key in _pages:
		(_pages[key] as Control).visible = key == name
	var first := _first_focus(_pages[name])
	if first:
		first.grab_focus()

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
	draw_rect(Rect2(Vector2.ZERO, view), Color(0.08, 0.03, 0.08, 0.35))
	var title_y := 150.0
	if _logo:
		var logo_size := _logo.get_size() * minf(1.0, 560.0 / _logo.get_size().x)
		draw_texture_rect(_logo, Rect2(Vector2((view.x - logo_size.x) * 0.5, title_y - logo_size.y * 0.6), logo_size), false)
	else:
		var serif := AssetLibrary.font(true)
		_centered(serif, "The Hidden Source", title_y, 64, MenuKit.INK)
		_centered(AssetLibrary.font(), TAGLINE, title_y + 44.0, 22, Color(0.85, 1.0, 0.97, 0.85))

func _draw_drifting(texture: Texture2D, speed: float, tile: Vector2, y: float) -> void:
	var x := -fposmod(_time * speed, tile.x)
	while x < size.x:
		draw_texture_rect(texture, Rect2(Vector2(x, y), tile), false)
		x += tile.x

func _centered(face: Font, text: String, y: float, font_size: int, colour: Color) -> void:
	var width := face.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(face, Vector2((size.x - width) * 0.5, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, colour)

# --- Pages ---------------------------------------------------------------------------------

func _page(name: String, width: float) -> VBoxContainer:
	var holder := Control.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(holder)
	_pages[name] = holder
	var column := MenuKit.centered_column(holder, width)
	# Keep the menu below the title.
	(column.get_parent().get_parent() as Control).offset_top = 150.0
	return column

func _build_main(sound: Callable) -> void:
	var column := _page("main", 380)
	_continue_button = MenuKit.button(column, "Continue", func() -> void: continue_requested.emit(), sound)
	_new_button = MenuKit.button(column, "New journey", _on_new_game, sound)
	MenuKit.button(column, "Chapters", func() -> void: show_page("chapters"), sound)
	MenuKit.button(column, "Settings", func() -> void: show_page("settings"), sound)
	MenuKit.button(column, "Controls", func() -> void: show_page("controls"), sound)
	MenuKit.button(column, "Quit", func() -> void: quit_requested.emit(), sound)

func _on_new_game() -> void:
	if save and save.in_progress and not _confirm_new:
		_confirm_new = true
		_new_button.text = "Start over? Press again to confirm"
		return
	new_game_requested.emit()

func _build_chapters(sound: Callable) -> void:
	var column := _page("chapters", 520)
	MenuKit.heading(column, "Chapters", 30)
	for i in LevelCatalog.count():
		var index := i
		_chapter_buttons.append(MenuKit.button(column, _chapter_label(i), func() -> void: _on_chapter(index), sound))
	MenuKit.note(column, "Each chapter starts with the gifts of water found before it.\nStarting one replaces the journey in progress.", 15, MenuKit.DIM)
	MenuKit.button(column, "Back", func() -> void: show_page("main"), sound)

static func _chapter_label(index: int) -> String:
	return "%d.  %s" % [index + 1, LevelCatalog.layout(index).title]

func _on_chapter(index: int) -> void:
	if save and save.in_progress and _pending_chapter != index:
		if _pending_chapter >= 0:
			_chapter_buttons[_pending_chapter].text = _chapter_label(_pending_chapter)
		_pending_chapter = index
		_chapter_buttons[index].text = "%s — replaces your journey, press again" % _chapter_label(index)
		return
	chapter_requested.emit(index)

func _build_settings(sound: Callable) -> void:
	var column := _page("settings", 520)
	MenuKit.heading(column, "Settings", 30)
	_settings = preload("res://scripts/platformer/ui/settings_panel.gd").new()
	_settings.sound = sound
	column.add_child(_settings)
	_settings.changed.connect(func(values: Dictionary) -> void: settings_changed.emit(values))
	MenuKit.button(column, "Back", func() -> void: show_page("main"), sound)

func _build_controls(sound: Callable) -> void:
	var column := _page("controls", 760)
	MenuKit.heading(column, "Controls", 30)
	MenuKit.controls_label(column)
	MenuKit.note(column, "The sword, dash and leap are gifts found along the way.", 15, MenuKit.DIM)
	MenuKit.button(column, "Back", func() -> void: show_page("main"), sound)

static func _first_focus(node: Node) -> Control:
	for child in node.get_children():
		if child is BaseButton and (child as Control).visible:
			return child
		if child is Range:
			return child
		var found := _first_focus(child)
		if found:
			return found
	return null
