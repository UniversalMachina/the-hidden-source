extends SceneTree

const Saves = preload("res://scripts/holiday/save_store.gd")
const Levels = preload("res://data/levels.gd")
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("run")

func check(value: bool, label: String) -> void:
	checks += 1
	if not value:
		failures += 1
		printerr("FAIL: " + label)
	else:
		print("PASS: " + label)

func frames(count: int) -> void:
	for i in count:
		await physics_frame
		await process_frame

func run() -> void:
	Saves.progress_path = "user://qa_reviewer_progress.cfg"
	Saves.settings_path = "user://qa_reviewer_settings.cfg"
	for path in [Saves.progress_path, Saves.settings_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	var game = load("res://scenes/holiday/main.tscn").instantiate()
	root.add_child(game)
	await frames(5)
	var event = InputEventKey.new()
	event.physical_keycode = KEY_D
	event.pressed = true
	var start_x: float = game.player.position.x
	Input.parse_input_event(event)
	await frames(15)
	check(game.player.position.x > start_x + 40, "physical-key event maps D to movement")
	event = InputEventKey.new()
	event.physical_keycode = KEY_D
	event.pressed = false
	Input.parse_input_event(event)
	await frames(10)
	var moth = load("res://scripts/holiday/enemy.gd").new()
	moth.setup("moth", game.player.position - Vector2(0, 33), 0)
	game.world.add_child(moth)
	moth.set_physics_process(false)
	game.enemies.append(moth)
	game.player.invulnerability_remaining = 0.0
	await frames(2)
	check(game.player.health == 2, "moth body-center contact applies damage")
	game.show_finale()
	await frames(4)
	check(game.player.animation_state == "run", "disabled cinematic walking animation survives physics")
	game.player.position.x = 750
	await frames(4)
	check(game.player.animation_state == "victory", "cinematic arrival maintains victory animation")
	check(Saves.read_progress(Levels.count()).finished, "finished flag really persists to disk")
	game.queue_free()
	game = null
	await frames(3)
	game = load("res://scenes/holiday/main.tscn").instantiate()
	root.add_child(game)
	await frames(3)
	check(game.mode == "finale", "finished-save relaunch resumes ending")
	game.show_credits()
	var replay: Button
	for child in game.screen.get_children():
		if child is Button and child.text == "Play again":
			replay = child
	var replay_found := replay != null
	if replay_found:
		replay.pressed.emit()
		await frames(3)
	check(replay_found and game.mode == "play" and not Saves.read_progress(Levels.count()).finished, "relaunch replay clears saved ending and returns to play")
	game.queue_free()
	game = null
	await frames(3)
	for path in [Saves.progress_path, Saves.settings_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	print("REVIEWER REGRESSION: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
