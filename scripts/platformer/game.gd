extends Node
## Root of the game: main menu, level loading in order, progress and stats, pause, fades between
## levels and the ending. States: menu | playing | transition | ending.

const LevelScript := preload("res://scripts/platformer/world/level.gd")
const TITLE := "The Hidden Source"   # working title
const FADE_TIME := 0.45

## Tests set these before adding the node to the tree.
var save_path := SaveData.DEFAULT_PATH

var save: SaveData
var audio: AudioDirector
var level: Node2D
var level_index := 0
var hud: Control
var main_menu: Control
var pause_menu: Control
var ending: Control
var state := "menu"
var fade := 0.0                 # 0 clear .. 1 black; drawn above every screen
var _ui_layer: CanvasLayer
var _fade_rect: ColorRect
var _level_husks_freed := 0     # committed to the journey stats at each checkpoint and when the level is finished
var _fade_target := 0.0
var _after_fade: Callable = Callable()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	InputSetup.ensure()
	RenderingServer.set_default_clear_color(Color("30212F"))
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_title(TITLE)
	save = SaveData.new(save_path)
	save.load_file(LevelCatalog.count())
	audio = AudioDirector.new()
	audio.name = "Audio"
	add_child(audio)
	audio.set_volumes(save.music_volume, save.effects_volume)
	_apply_fullscreen(save.fullscreen)
	_ui_layer = CanvasLayer.new()
	_ui_layer.layer = 10
	_ui_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_ui_layer)
	hud = preload("res://scripts/platformer/ui/hud.gd").new()
	hud.process_mode = Node.PROCESS_MODE_ALWAYS
	hud.show_controls = save.show_controls
	_ui_layer.add_child(hud)
	main_menu = preload("res://scripts/platformer/ui/main_menu.gd").new()
	_ui_layer.add_child(main_menu)
	main_menu.continue_requested.connect(continue_game)
	main_menu.new_game_requested.connect(new_game)
	main_menu.chapter_requested.connect(start_chapter)
	main_menu.quit_requested.connect(quit_game)
	main_menu.settings_changed.connect(_on_settings_changed)
	main_menu.ui_sound.connect(audio.play)
	var fade_layer := CanvasLayer.new()
	fade_layer.layer = 50
	add_child(fade_layer)
	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0.08, 0.04, 0.09, 1.0)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade_layer.add_child(_fade_rect)
	pause_menu = preload("res://scripts/platformer/ui/pause_menu.gd").new()
	_ui_layer.add_child(pause_menu)
	pause_menu.resume_requested.connect(_resume)
	# The world stays paused under the fade, so nothing happens before the cut.
	pause_menu.restart_requested.connect(func() -> void:
		pause_menu.close()
		_transition(func() -> void:
			get_tree().paused = false
			load_level(level_index, save.checkpoint)))
	pause_menu.main_menu_requested.connect(func() -> void:
		pause_menu.close()
		_transition(func() -> void:
			get_tree().paused = false
			open_main_menu()))
	pause_menu.quit_requested.connect(quit_game)
	pause_menu.settings_changed.connect(_on_settings_changed)
	pause_menu.ui_sound.connect(audio.play)
	open_main_menu()
	fade = 1.0
	_fade_target = 0.0

# --- Menu actions --------------------------------------------------------------------------

func open_main_menu() -> void:
	_clear_level()
	if ending:
		ending.queue_free()
		ending = null
	state = "menu"
	hud.visible = false
	main_menu.open(save)
	audio.play_music("title")

func continue_game() -> void:
	_leave_menu(func() -> void: load_level(save.level, save.checkpoint))

func new_game() -> void:
	save.reset_progress()
	save.save_file()
	_leave_menu(func() -> void: load_level(0, 0))

## Chapter select: a fresh journey from that chapter, with exactly the gifts found before it.
func start_chapter(index: int) -> void:
	save.reset_progress()
	save.abilities = LevelCatalog.abilities_before(index)
	_leave_menu(func() -> void: load_level(index, 0))

func quit_game() -> void:
	save.save_file()
	get_tree().paused = false
	get_tree().quit()

## The end screen stays up under the fade; load_level and open_main_menu free it.
func _leave_menu(then: Callable) -> void:
	_transition(func() -> void:
		main_menu.close()
		then.call())

# --- Levels --------------------------------------------------------------------------------

func load_level(index: int, checkpoint: int) -> void:
	if ending:
		ending.queue_free()
		ending = null
	main_menu.close()
	_clear_level()
	level_index = clampi(index, 0, LevelCatalog.count() - 1)
	var data := LevelCatalog.layout(level_index)
	# Abilities from earlier levels always count, even on an old or edited save.
	var owned: Array[String] = LevelCatalog.abilities_before(level_index)
	for ability in save.abilities:
		if not owned.has(ability):
			owned.append(ability)
	save.abilities = owned
	save.in_progress = true
	save.level = level_index
	save.checkpoint = clampi(checkpoint, 0, (data.checkpoints as Array).size() - 1)
	save.save_file()
	level = LevelScript.new()
	level.name = "Level"
	level.process_mode = Node.PROCESS_MODE_PAUSABLE
	level.setup(data, owned, save.checkpoint, audio)
	add_child(level)
	move_child(level, 0)
	level.checkpoint_reached.connect(func(i: int) -> void:
		# Husks freed so far count now: a reload from here keeps them freed (level.gd).
		save.husks_freed += _level_husks_freed
		_level_husks_freed = 0
		save.checkpoint = i
		save.save_file())
	level.ability_gained.connect(func(ability: String) -> void:
		save.grant(ability)
		hud.set_abilities(save.abilities)
		save.save_file())
	level.hint_requested.connect(hud.show_hint)
	level.objective_changed.connect(hud.set_objective)
	_level_husks_freed = 0
	level.husk_freed.connect(func() -> void: _level_husks_freed += 1)
	level.level_finished.connect(_on_level_finished)
	level.story_finished.connect(_on_story_finished)
	level.heroine.health_changed.connect(hud.set_health)
	level.heroine.respawned.connect(func() -> void: save.respawns += 1)
	level.heroine.died.connect(func() -> void: hud.show_hint("Out of water. Back to the last standing stone, drops refilled."))
	hud.visible = true
	hud.set_objective("")
	hud.set_abilities(owned)
	hud.set_health(level.heroine.health, level.heroine.MAX_HEALTH)
	if checkpoint == 0:
		hud.show_title(str(data.get("title", "")), str(data.get("subtitle", "")))
	state = "playing"

func _clear_level() -> void:
	if level:
		remove_child(level)
		level.queue_free()
		level = null

func _on_level_finished() -> void:
	if state != "playing":
		return
	var next := level_index + 1
	save.husks_freed += _level_husks_freed
	_level_husks_freed = 0
	save.level = mini(next, LevelCatalog.count() - 1)
	save.checkpoint = 0
	save.save_file()
	_transition(func() -> void: load_level(next, 0))

func _on_story_finished() -> void:
	if state != "playing":
		return
	state = "ending"
	save.husks_freed += _level_husks_freed
	_level_husks_freed = 0
	var stats := {"play_time": save.play_time, "respawns": save.respawns, "husks_freed": save.husks_freed}
	save.finished_once = true
	save.reset_progress()
	save.save_file()
	hud.set_objective("")
	hud.visible = false
	ending = preload("res://scripts/platformer/ui/ending.gd").new()
	ending.setup(stats)
	_ui_layer.add_child(ending)
	ending.new_game_requested.connect(new_game)
	ending.main_menu_requested.connect(func() -> void: _transition(open_main_menu))
	ending.ui_sound.connect(audio.play)

func _transition(then: Callable) -> void:
	state = "transition"
	_fade_target = 1.0
	_after_fade = then
	# No menu input while the screen fades out (e.g. Continue then Quit).
	get_viewport().gui_disable_input = true

# --- Frame ---------------------------------------------------------------------------------

func _process(delta: float) -> void:
	if state == "playing" and not get_tree().paused:
		save.play_time += delta
	var respawn_fade := 0.0
	if level and is_instance_valid(level) and level.heroine and level.heroine.is_respawning():
		respawn_fade = level.heroine.respawn_progress() * 0.85
	fade = move_toward(fade, _fade_target, delta / FADE_TIME)
	if _fade_target == 0.0:
		fade = maxf(fade, respawn_fade) if fade <= 0.85 else fade
	_fade_rect.color.a = fade
	_fade_rect.visible = fade > 0.001
	if _fade_target >= 1.0 and fade >= 1.0 and _after_fade.is_valid():
		var action := _after_fade
		_after_fade = Callable()
		action.call()
		_fade_target = 0.0
		get_viewport().gui_disable_input = false

func _input(event: InputEvent) -> void:
	# F11 or Alt+Enter: fullscreen on or off, anywhere.
	if event is InputEventKey and event.pressed and not event.echo \
			and (event.keycode == KEY_F11 or (event.keycode == KEY_ENTER and event.alt_pressed)):
		set_fullscreen(not save.fullscreen)
		get_viewport().set_input_as_handled()
		return
	# The controls bar follows the device in use.
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value) > 0.5):
		hud.using_pad = true
	elif event is InputEventKey or event is InputEventMouseButton:
		hud.using_pad = false

func _unhandled_input(event: InputEvent) -> void:
	# Controller B / Esc in the pause menu: back out of a sub-page, or resume.
	if get_tree().paused and pause_menu.visible and event.is_action_pressed("ui_cancel") and not event.is_action_pressed("pause"):
		if not pause_menu.back():
			_resume()
		get_viewport().set_input_as_handled()
		return
	if not event.is_action_pressed("pause"):
		return
	# No pausing during the exit walk or the finale: they finish on their own in a few seconds.
	if state == "playing" and not (level and level.finishing):
		if get_tree().paused:
			if not pause_menu.back():
				_resume()
		else:
			get_tree().paused = true
			pause_menu.open(save)
		get_viewport().set_input_as_handled()

## Pausing when the window loses focus (alt-tab), so nothing can hit her while she waits.
func _pause_if_playing() -> void:
	if state == "playing" and level and not level.finishing and not get_tree().paused:
		get_tree().paused = true
		pause_menu.open(save)

func _resume() -> void:
	pause_menu.close()
	get_tree().paused = false
	if level:
		level.heroine.ignore_menu_presses()

func _on_settings_changed(values: Dictionary) -> void:
	save.music_volume = float(values.music)
	save.effects_volume = float(values.effects)
	if bool(values.fullscreen) != save.fullscreen:
		_apply_fullscreen(bool(values.fullscreen))
	save.fullscreen = bool(values.fullscreen)
	save.show_controls = bool(values.show_controls)
	hud.show_controls = save.show_controls
	audio.set_volumes(save.music_volume, save.effects_volume)
	save.save_file()

func set_fullscreen(on: bool) -> void:
	save.fullscreen = on
	_apply_fullscreen(on)
	main_menu.refresh_settings(save)
	pause_menu.refresh_settings(save)
	save.save_file()

func _apply_fullscreen(on: bool) -> void:
	if DisplayServer.get_name() == "headless":
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_pause_if_playing()
	if what == NOTIFICATION_WM_CLOSE_REQUEST and save:
		save.save_file()
