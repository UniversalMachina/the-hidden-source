extends SceneTree

var failures := 0
var checks := 0
var game

func _initialize() -> void:
	call_deferred("run")

func check(value: bool, message: String) -> void:
	checks += 1
	if value:
		print("PASS: ", message)
	else:
		failures += 1
		printerr("FAIL: ", message)

func frames(amount: int) -> void:
	for i in amount:
		await physics_frame
		await process_frame

func run() -> void:
	game = load("res://scenes/holiday/main.tscn").instantiate()
	game.capture_mode = true
	root.add_child(game)
	game.new_game()
	await frames(5)
	check(ProjectSettings.get_setting("physics/common/physics_interpolation", false), "project enables render interpolation between physics ticks")
	check(game.camera.process_callback == Camera2D.CAMERA2D_PROCESS_PHYSICS, "camera follows the physics timeline")
	check(game.process_physics_priority > game.player.process_physics_priority and game.camera.process_physics_priority > game.process_physics_priority, "player, follow target and camera update in order")
	var probe_path: String = get_script().resource_path.get_base_dir().path_join("interpolation_probe.gd")
	var probe = load(probe_path).new()
	game.player.add_child(probe)
	await frames(2)
	probe.resets = 0
	game.player.position = Vector2(9000, 610)
	game.player.checkpoint = Vector2(2510, 610)
	game.player.respawn()
	check(probe.resets > 0, "respawn resets interpolation through the player visual hierarchy")
	check(game.camera.position.distance_to(Vector2(2510, 360)) < 1, "respawn snaps follow camera instead of sweeping across the level")
	game.player.enabled = false
	game.player.position = Vector2(3100, 610)
	game.player.reset_physics_interpolation()
	var previous_x: float = game.camera.position.x
	var bounded = true
	for i in 20:
		await frames(1)
		var current_x: float = game.camera.position.x
		bounded = bounded and current_x >= previous_x and current_x <= 3100.0
		previous_x = current_x
	check(bounded and previous_x > 2900, "camera approaches a new target monotonically without overshoot")
	game.show_pause()
	var paused_camera: Vector2 = game.camera.position
	await frames(5)
	check(game.camera.position == paused_camera, "pause freezes camera movement")
	game.resume_game()
	game.progress.checkpoint = -1
	game.start_level(1)
	await frames(3)
	var mover = game.movers[0]
	var art: Node2D
	for child in mover.get_children():
		if child.get_script() == load("res://scripts/holiday/platform_visual.gd"):
			art = child
	check(art != null and art.position == Vector2.ZERO, "moving terrain artwork is attached at the physics body's origin")
	var follows = art != null
	for i in 15:
		await frames(1)
		follows = follows and art.global_position.distance_to(mover.global_position) < 0.001
	check(follows and art.physics_interpolation_mode != Node.PHYSICS_INTERPOLATION_MODE_OFF, "moving terrain shares its body's interpolated transform")
	game.show_finale()
	await frames(2)
	check(game.player.presentation_speed == 52.0, "cinematic stride receives actual travel speed")
	game.queue_free()
	game = null
	await frames(3)
	print("PRESENTATION_RESULT: ", checks, " checks, ", failures, " failures; configuration/lifecycle evidence, not rendered smoothness.")
	quit(1 if failures else 0)
