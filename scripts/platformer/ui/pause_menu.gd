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
	var main := _page("main", 420)
	MenuKit.heading(main, "Paused")
	MenuKit.button(main, "Resume", func() -> void: resume_requested.emit(), sound)
	MenuKit.button(main, "Restart from checkpoint", func() -> void: restart_requested.emit(), sound)
	MenuKit.button(main, "Settings", func() -> void: show_page("settings"), sound)
	MenuKit.button(main, "Controls", func() -> void: show_page("controls"), sound)
	MenuKit.button(main, "Main menu", func() -> void: main_menu_requested.emit(), sound)
	MenuKit.button(main, "Quit game", func() -> void: quit_requested.emit(), sound)
	MenuKit.note(main, "Progress is saved at every checkpoint.", 15, MenuKit.DIM)
	var settings := _page("settings", 520)
	MenuKit.heading(settings, "Settings", 30)
	_settings = preload("res://scripts/platformer/ui/settings_panel.gd").new()
	_settings.sound = sound
	settings.add_child(_settings)
	_settings.changed.connect(func(values: Dictionary) -> void: settings_changed.emit(values))
	MenuKit.button(settings, "Back", func() -> void: show_page("main"), sound)
	var controls := _page("controls", 760)
	MenuKit.heading(controls, "Controls", 30)
	MenuKit.controls_label(controls)
	MenuKit.button(controls, "Back", func() -> void: show_page("main"), sound)

func _page(name: String, width: float) -> VBoxContainer:
	var holder := Control.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(holder)
	_pages[name] = holder
	return MenuKit.centered_column(holder, width)

func open(save: SaveData) -> void:
	_settings.show_values(save)
	visible = true
	show_page("main")

func close() -> void:
	visible = false

func show_page(name: String) -> void:
	page = name
	for key in _pages:
		(_pages[key] as Control).visible = key == name
	var first := _first_button(_pages[name])
	if first:
		first.grab_focus()

## Back out of a sub-page; returns false on the main page (the game then resumes).
func back() -> bool:
	if page != "main":
		show_page("main")
		return true
	return false

static func _first_button(node: Node) -> Control:
	for child in node.get_children():
		if child is BaseButton or child is Range:
			return child
		var found := _first_button(child)
		if found:
			return found
	return null
