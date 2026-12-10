extends SceneTree

const Saves = preload("res://scripts/save_store.gd")
const Levels = preload("res://data/levels.gd")
var game
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, name: String) -> void:
	checks += 1
	if condition:
		print("PASS: ", name)
	else:
		failures += 1
		push_error("FAIL: " + name)

func frames(amount: int = 3) -> void:
	for i in amount:
		await physics_frame
		await process_frame

func run() -> void:
	# Dedicated filenames isolate QA writes from all recipient progress/settings.
	Saves.progress_path = "user://qa_integration_progress.cfg"
	Saves.settings_path = "user://qa_integration_settings.cfg"
	for path in [Saves.progress_path, Saves.settings_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await frames()
	check(game.mode == "play", "launch enters platformer directly")
	check(game.settings.music == 0.0 and game.settings.effects == 0.0, "new installation defaults silent")
	check(not game.sound.music_player.playing, "muted music stream never starts")
	check(game.hud.get_child_count() == 4, "minimal HUD contains only indicators and contextual prompt")
	game.new_game()
	await frames()
	check(game.star_count() == 0, "new game clears stars")
	game.player.position = game.data.stars[0] + Vector2(0, 35)
	await frames()
	check(game.star_count() == 1, "actual pickup overlap collects star")
	await frames()
	check(game.star_count() == 1, "pickup cannot be counted twice")
	check(Saves.read_progress(Levels.count()).collected.size() == 1, "pickup persists to disk")
	game.player.position = game.data.checkpoints[0]
	await frames()
	check(game.progress.checkpoint == 0, "actual checkpoint overlap activates checkpoint")
	game.progress.checkpoint = -1
	game.player.position = game.data.checkpoints[0] - Vector2(0, 220)
	await frames()
	check(game.progress.checkpoint == 0 and game.player.checkpoint == game.data.checkpoints[0], "upper route activates safe ground checkpoint below")
	game.player.position.y = 1100
	await frames()
	check(game.player.position.distance_to(game.data.checkpoints[0]) < 5, "fall restores checkpoint")
	check(game.star_count() == 1, "fall retains collected stars")
	game.player.position = game.data.exit
	await frames()
	game.interact()
	check(game.mode == "play", "exit stays closed below star requirement")
	game.player.position = game.data.checkpoints[0]
	game.continue_game()
	await frames()
	check(game.player.position.distance_to(game.data.checkpoints[0]) < 5 and game.star_count() == 1, "continue restores checkpoint and star")
	var enemy = game.enemies[0]
	game.on_attack(enemy.position - Vector2(50, 0), 1.0)
	check(enemy.defeated, "attack range resolves enemy defeat")
	game.show_pause()
	var paused_position: Vector2 = game.player.position
	await frames()
	check(paused and game.player.position == paused_position, "pause freezes gameplay")
	game.resume_game()
	check(not paused and game.mode == "play", "resume returns control")
	for index in Levels.count():
		game.progress.checkpoint = -1
		game.start_level(index)
		await frames()
		for i in game.data.required_stars:
			game.progress.collected[game.item_id("star", i)] = true
		for i in game.data.get("lanterns", []).size():
			game.player.position = game.data.lanterns[i]
			game.interact()
		game.player.position = game.data.exit
		game.interact()
		check(game.mode == "finale" if index == Levels.count()-1 else game.level_index == index + 1, "scripted progression transition %d" % index)
	check(game.progress.finished, "ending flag persisted")
	game.show_credits()
	var replay: Button
	for child in game.screen.get_children():
		if child is Button and child.text == "Play again":
			replay = child
	check(replay != null, "completed journey has replay action")
	if replay:
		replay.pressed.emit()
		await frames()
		check(game.mode == "play" and not game.progress.finished and game.star_count() == 0, "replay starts clean journey")
	var file = FileAccess.open(Saves.progress_path, FileAccess.WRITE)
	file.store_string("broken data")
	file.close()
	check(Saves.read_progress(Levels.count()).level == 0, "corrupt save recovers safely")
	var invalid = ConfigFile.new()
	invalid.set_value("game", "version", 1)
	invalid.set_value("game", "level", 999)
	invalid.save(Saves.progress_path)
	check(Saves.read_progress(Levels.count()).level == 0, "out of range save rejected")
	var example = {"level": 0, "checkpoint": -1, "collected": {}, "lanterns": {}, "finished": false}
	check(Saves.write_progress(example) == OK and Saves.write_progress(example) == OK, "atomic repeated save replacement succeeds on Windows")
	Saves.write_settings({"music": 0.0, "effects": 0.0, "fullscreen": false})
	check(Saves.read_settings().music == 0.0, "muted settings persist")
	game.queue_free()
	game = null
	await frames()
	for path in [Saves.progress_path, Saves.settings_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	print("INTEGRATION: ", checks, " checks, ", failures, " failures. Teleported interactions are integration checks, not a full playthrough.")
	quit(1 if failures > 0 else 0)
