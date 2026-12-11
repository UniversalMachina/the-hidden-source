extends Control
## Pause menu: resume, restart from checkpoint, settings, controls, main menu, quit.
## Keyboard/controller/mouse navigable. Runs while the tree is paused.

signal resume_requested
signal restart_requested
signal main_menu_requested
signal quit_requested
signal settings_changed(settings: Dictionary)
## Menu feedback for the audio slots ui_move / ui_accept.
signal ui_sound(id: String)

var page := "main"
var _pages := {}
var _settings: VBoxContainer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = MenuKit.theme()
	visible = false
	var shade := ColorRect.new()
	shade.color = Color(0.06, 0.03, 0.08, 0.6)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var sound := func(id: String) -> void: ui_sound.emit(id)
	var main := MenuKit.card(MenuKit.page(self, _pages, "main"), 420, "Paused")
	MenuKit.button(main, "Resume", func() -> void: resume_requested.emit(), sound)
	MenuKit.button(main, "Restart from checkpoint", func() -> void: restart_requested.emit(), sound)
	MenuKit.button(main, "Settings", func() -> void: show_page("settings"), sound)
	MenuKit.button(main, "Controls", func() -> void: show_page("controls"), sound)
	MenuKit.button(main, "Main menu", func() -> void: main_menu_requested.emit(), sound)
	MenuKit.button(main, "Quit game", func() -> void: quit_requested.emit(), sound)
	main.add_child(MenuKit.gap(8))
	MenuKit.note(main, "Progress is saved at every standing stone.", 15, MenuKit.DIM)
	var settings := MenuKit.card(MenuKit.page(self, _pages, "settings"), 560, "Settings")
	_settings = preload("res://scripts/platformer/ui/settings_panel.gd").new()
	_settings.sound = sound
	settings.add_child(_settings)
	_settings.changed.connect(func(values: Dictionary) -> void: settings_changed.emit(values))
	settings.add_child(MenuKit.gap(8))
	MenuKit.button(settings, "Back", func() -> void: show_page("main"), sound)
	var controls := MenuKit.card(MenuKit.page(self, _pages, "controls"), 820, "Controls")
	MenuKit.controls_table(controls)
	controls.add_child(MenuKit.gap(10))
	MenuKit.button(controls, "Back", func() -> void: show_page("main"), sound)


func open(save: SaveData) -> void:
	_settings.show_values(save)
	visible = true
	show_page("main")

func close() -> void:
	visible = false

## Shows the saved settings again (after F11 switched fullscreen, say).
func refresh_settings(save: SaveData) -> void:
	_settings.show_values(save)

func show_page(name: String) -> void:
	page = name
	for key in _pages:
		(_pages[key] as Control).visible = key == name
	var first := MenuKit.first_focus(_pages[name])
	if first:
		first.grab_focus()

## Back out of a sub-page; returns false on the main page (the game then resumes).
func back() -> bool:
	if page != "main":
		show_page("main")
		return true
	return false
