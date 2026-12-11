extends SceneTree
## Game loop: boot/resume, level progression, saved checkpoints and abilities, pause, settings,
## ending and new game. Uses a throwaway save file; never touches the player's progress.

const SAVE := "user://test_game_flow.cfg"
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(value: bool, label: String) -> void:
	checks += 1
	if value:
		print("PASS: ", label)
	else:
		failures += 1
		printerr("FAIL: ", label)

func boot() -> Node:
	var game: Node = load("res://scenes/game.tscn").instantiate()
	game.save_path = SAVE
	root.add_child(game)
	await physics_frame
	await process_frame
	return game

func shutdown(game: Node) -> void:
	paused = false
	game.queue_free()
	await process_frame
	await process_frame

func wait_for(condition: Callable, limit: int = 600) -> bool:
	for i in limit:
		if condition.call():
			return true
		await process_frame
	return condition.call()

func press(action: String) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	await process_frame
	var release := InputEventAction.new()
	release.action = action
	release.pressed = false
	Input.parse_input_event(release)
	await process_frame

func run() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	check(ProjectSettings.get_setting("application/run/main_scene") == "res://scenes/game.tscn", "the project starts the platformer")
	check(LevelCatalog.count() == 5, "the catalog lists five levels")
	check(LevelCatalog.abilities_before(0).is_empty() and LevelCatalog.abilities_before(4).size() == 3, "abilities accumulate level by level: none at the start, all three by the finale")

	# Fresh start: the main menu, no Continue.
	var game := await boot()
	check(game.state == "menu" and game.main_menu.visible and game.level == null, "the game opens on the main menu")
	check(not game.main_menu._continue_button.visible, "no Continue on a fresh save")
	var view := game.get_viewport().get_visible_rect().size
	check(game.main_menu.size == view and game.hud.size == view and game.pause_menu.size == view, "menus and HUD fill the screen (menu %s, hud %s, view %s)" % [game.main_menu.size, game.hud.size, view])
	var pad_accept := InputMap.action_get_events("ui_accept").any(func(e: InputEvent) -> bool: return e is InputEventJoypadButton and e.button_index == JOY_BUTTON_A)
	var pad_cancel := InputMap.action_get_events("ui_cancel").any(func(e: InputEvent) -> bool: return e is InputEventJoypadButton and e.button_index == JOY_BUTTON_B)
	check(pad_accept and pad_cancel, "a controller can confirm (A) and go back (B) in menus")
	game.main_menu.new_game_requested.emit()
	check(await wait_for(func() -> bool: return game.state == "playing"), "New journey starts play")
	check(game.level_index == 0 and game.level.heroine.global_position == LevelCatalog.layout(0).checkpoints[0], "a new journey starts at level 1's spawn")
	check(game.hud.title_time > 0.0 and game.hud.title == LevelCatalog.layout(0).title, "the level title card shows on entry")
	check(game.hud.visible and game.hud.show_controls, "the HUD and its controls bar are on")
	check(not game.hud.abilities.has("sword"), "the controls bar lists no sword before the spring")
	game.level.checkpoint_reached.emit(2)
	var saved := SaveData.new(SAVE)
	saved.load_file(5)
	check(saved.checkpoint == 2 and saved.in_progress, "reaching a checkpoint saves it immediately")
	game.level.ability_gained.emit("sword")
	check(game.hud.abilities.has("sword"), "a new gift appears in the controls bar")
	game.level.level_finished.emit()
	check(await wait_for(func() -> bool: return game.level_index == 1 and game.state == "playing"), "finishing a level fades into the next one")
	saved.load_file(5)
	check(saved.level == 1 and saved.checkpoint == 0 and saved.abilities.has("sword"), "progress is saved on level change (level %d, abilities %s)" % [saved.level, str(saved.abilities)])
	check(game.level.heroine.has_sword and not game.level.heroine.has_dash, "level 2 starts with the sword only")
	game.level.checkpoint_reached.emit(1)
	await shutdown(game)

	# Relaunch: Continue resumes at the saved checkpoint.
	game = await boot()
	check(game.state == "menu" and game.main_menu._continue_button.visible, "relaunching shows the menu with Continue")
	game.main_menu.continue_requested.emit()
	check(await wait_for(func() -> bool: return game.state == "playing"), "Continue starts play")
	var expected: Vector2 = LevelCatalog.layout(1).checkpoints[1]
	check(game.level_index == 1 and game.level.heroine.global_position == expected, "Continue resumes at the saved level and checkpoint")
	check(game.hud.title_time == 0.0, "no title card when resuming mid-level")

	# Objective: a closed gate ahead names what to do.
	var gate: Node = game.level.gates[0]
	game.level.heroine.global_position = Vector2(gate.rect.position.x - 300.0, gate.rect.end.y - 2.0)
	for i in 3:
		await physics_frame
	check(game.hud.objective.begins_with("Defeat the thorn husks"), "near a closed gate the objective says to defeat its husks (%s)" % game.hud.objective)

	# Pause and settings.
	await press("pause")
	check(paused and game.pause_menu.visible, "pause stops the world and opens the menu")
	game.level.heroine.scripted_input = {"axis": 1.0}
	var hero_x: float = game.level.heroine.global_position.x
	for i in 10:
		await physics_frame
	check(game.level.heroine.global_position.x == hero_x, "nothing moves while paused, even with input held")
	game.level.heroine.scripted_input = {}
	game.pause_menu.settings_changed.emit({"music": 0.3, "effects": 0.0, "fullscreen": false, "show_controls": false})
	check(not game.hud.show_controls, "the controls bar can be turned off")
	await press("pause")
	check(not paused and not game.pause_menu.visible, "pause again resumes")
	saved.load_file(5)
	check(is_equal_approx(saved.music_volume, 0.3) and saved.effects_volume == 0.0 and not saved.show_controls, "settings persist")

	# Restart from checkpoint via the menu.
	game.pause_menu.restart_requested.emit()
	check(await wait_for(func() -> bool: return game.state == "playing" and game.fade < 0.05), "restart from checkpoint reloads the level")
	check(game.level.heroine.global_position == expected, "restart puts her back at the saved checkpoint")

	# Main menu from pause, then a chapter.
	await press("pause")
	game.pause_menu.main_menu_requested.emit()
	check(paused, "the world stays paused while the screen fades out")
	check(await wait_for(func() -> bool: return game.state == "menu" and game.main_menu.visible and not paused), "pause → Main menu returns to the title screen")
	game.main_menu.show_page("chapters")
	game.main_menu._on_chapter(2)
	check(game.state == "menu", "a chapter asks for confirmation while a journey is in progress")
	game.main_menu._on_chapter(2)
	check(await wait_for(func() -> bool: return game.state == "playing" and game.level_index == 2), "a chapter can be started from the menu")
	check(game.level.heroine.has_sword and game.level.heroine.has_dash and not game.level.heroine.has_leap, "chapter 3 starts with exactly the gifts found before it")

	# Closing the pause menu with a button that is also a game action (B = dash) does nothing in play.
	await press("pause")
	Input.action_press("dash")
	game._resume()
	for i in 4:
		await physics_frame
	check(not game.level.heroine.is_dashing(), "the button that closed the pause menu does not dash")
	Input.action_release("dash")
	await physics_frame

	# Alt-tab while playing pauses the game.
	game._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(paused and game.pause_menu.visible, "losing window focus pauses the game")
	game._resume()

	# Reloading from a later checkpoint keeps the husks before it freed and their gate open.
	game.load_level(3, 2)
	await physics_frame
	var behind: Node = game.level.enemies[1]
	check(not behind.is_alive() and game.level.enemies[3].is_alive() and game.level.gates[0].open,
		"from a checkpoint past a gate, its husks stay freed and the gate stays open")

	# Finale and the end screen.
	game.load_level(4, 0)
	await physics_frame
	game.save.play_time = 125.0
	game.save.husks_freed = 9
	game.level.finishing = true
	await press("pause")
	check(not paused, "pause is ignored during the finale")
	game.level.finishing = false
	game.level.story_finished.emit()
	check(game.state == "ending" and game.ending != null, "restoring the source starts the ending")
	game.level.story_finished.emit()
	game.level.level_finished.emit()
	check(game.state == "ending", "a second completion signal during the ending is ignored")
	saved.load_file(5)
	check(saved.finished_once and saved.level == 0 and saved.abilities.is_empty() and not saved.in_progress, "finishing the story marks it complete and resets progress")
	check(int(game.ending.stats.husks_freed) == 9 and absf(float(game.ending.stats.play_time) - 125.0) < 1.0, "the end screen receives the journey's stats")
	await press("jump")
	check(game.ending.screen_shown() and not game.ending.choices_ready(), "jump skips the closing lines; the choices wait for the fade-in")
	check(await wait_for(func() -> bool: return game.ending.choices_ready()), "the end screen's choices become available")
	check(game.ending.size == view, "the end screen fills the screen")
	game.ending.main_menu_requested.emit()
	check(await wait_for(func() -> bool: return game.state == "menu" and game.ending == null), "the end screen returns to the main menu")
	check(not game.main_menu._continue_button.visible, "after the ending there is nothing to continue")
	game.main_menu.new_game_requested.emit()
	check(await wait_for(func() -> bool: return game.level_index == 0 and game.state == "playing"), "a new journey begins again at level 1")
	await shutdown(game)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))

	print("GAME_FLOW_RESULT: ", checks, " checks, ", failures, " failures")
	quit(1 if failures else 0)
