extends SceneTree
## Input-only authored-route traversal; no teleport after normal spawn.
## Use --headless --audio-driver Dummy --fixed-fps 60. Not a human timing study.

var game
var ticks := 0
var failures := 0
var wall_started := 0
var respawns := 0
var level_respawns := 0

func _initialize() -> void:
	call_deferred("run")

func level_limit() -> int:
	return 3

func frames(count: int) -> void:
	for i in range(count):
		await physics_frame
		await process_frame
		ticks += 1

func check(condition: bool, message: String) -> void:
	if condition:
		print("PASS: " + message)
	else:
		failures += 1
		printerr("FAIL: " + message)

func release_controls() -> void:
	for action in ["move_left", "move_right", "jump", "dash", "attack", "interact"]:
		Input.action_release(action)

func drive_to(target_x: float, timeout_frames: int = 500) -> bool:
	Input.action_release("move_left")
	Input.action_press("move_right")
	for i in range(timeout_frames):
		if not is_instance_valid(game.player) or game.mode != "play":
			return false
		if game.player.position.x >= target_x:
			Input.action_release("move_right")
			await frames(10)
			return true
		if i % 22 == 0:
			Input.action_press("attack")
		elif i % 22 == 1:
			Input.action_release("attack")
		await frames(1)
	Input.action_release("move_right")
	printerr("ROUTE_TIMEOUT target=", target_x, " actual=", game.player.position, " floor=", game.player.is_on_floor())
	return false

func leap_to(launch_x: float, landing_x: float) -> bool:
	if not await drive_to(launch_x):
		return false
	for i in range(90):
		if game.player.is_on_floor():
			break
		await frames(1)
	Input.action_release("jump")
	await frames(1)
	Input.action_press("move_right")
	await frames(7)
	Input.action_press("jump")
	if not await drive_to(landing_x):
		return false
	Input.action_release("jump")
	await frames(18)
	return true

func interact_input() -> void:
	var event := InputEventAction.new()
	event.action = "interact"
	event.pressed = true
	Input.parse_input_event(event)
	await frames(2)
	event = InputEventAction.new()
	event.action = "interact"
	event.pressed = false
	Input.parse_input_event(event)
	await frames(2)

func traverse_level() -> bool:
	var grounds: Array[Rect2] = []
	for rect: Rect2 in game.data.platforms:
		if rect.size.y >= 80:
			grounds.append(rect)
	grounds.sort_custom(func(a: Rect2, b: Rect2): return a.position.x < b.position.x)
	var visited := 0
	for ground_index in grounds.size():
		var ground: Rect2 = grounds[ground_index]
		var upper: Array[Rect2] = []
		for rect: Rect2 in game.data.platforms:
			if rect.size.y < 80 and rect.position.x >= ground.position.x and rect.end.x <= ground.end.x:
				upper.append(rect)
		upper.sort_custom(func(a: Rect2, b: Rect2): return a.position.x < b.position.x)
		var support: Rect2 = ground
		for star: Vector2 in game.data.stars:
			if star.x >= ground.position.x and star.x <= ground.end.x and star.y > ground.position.y - 70:
				if upper.is_empty() or star.x < upper[0].position.x:
					if not await drive_to(star.x):
						return false
		for rect in upper:
			var launch_x := minf(rect.position.x - 100.0, support.end.x - 70.0)
			var target_x := rect.get_center().x
			for star: Vector2 in game.data.stars:
				if star.x >= rect.position.x and star.x <= rect.end.x and absf(star.y + 45.0 - rect.position.y) < 12:
					target_x = maxf(target_x, star.x)
			for lantern: Vector2 in game.data.get("lanterns", []):
				if rect.has_point(lantern + Vector2(0, 1)):
					target_x = maxf(target_x, lantern.x)
			if not await leap_to(launch_x, target_x):
				return false
			visited += 1
			if absf(game.player.position.y - rect.position.y) > 8:
				printerr("MISSED_PLATFORM expected=", rect, " actual=", game.player.position, " level=", game.level_index)
				return false
			for lantern: Vector2 in game.data.get("lanterns", []):
				if game.player.position.distance_to(lantern) < 100:
					await interact_input()
			support = rect
		for star: Vector2 in game.data.stars:
			if star.x >= game.player.position.x and star.x <= ground.end.x and star.y > ground.position.y - 70:
				if not await drive_to(star.x):
					return false
		if ground_index + 1 < grounds.size():
			var next_ground: Rect2 = grounds[ground_index + 1]
			if next_ground.position.x > ground.end.x + 1:
				if not await leap_to(ground.end.x - 95, next_ground.position.x + 75):
					return false
			elif not await drive_to(next_ground.position.x + 75):
				return false
		print("ROUTE level=", game.level_index, " segment=", ground_index, " pos=", game.player.position, " stars=", game.star_count(), " health=", game.player.health)
	print("PLATFORMS_VISITED level=", game.level_index, " count=", visited)
	if not await drive_to(game.data.exit.x):
		return false
	# The coastal final terrace ends directly above the exit. Let the real fall finish.
	for i in range(120):
		if game.player.is_on_floor() and game.player.position.distance_to(game.data.exit) < 100:
			return true
		await frames(1)
	printerr("EXIT_NOT_GROUNDED level=", game.level_index, " pos=", game.player.position)
	return false

func cleanup_and_quit() -> void:
	release_controls()
	if is_instance_valid(game):
		game.queue_free()
	game = null
	await frames(3)
	quit(1 if failures else 0)

func run() -> void:
	wall_started = Time.get_ticks_msec()
	game = load("res://scenes/holiday/main.tscn").instantiate()
	game.capture_mode = true
	root.add_child(game)
	await frames(2)
	game.new_game()
	for level in level_limit():
		level_respawns = 0
		game.player.effect_requested.connect(func(kind: String, _pos: Vector2):
			if kind == "respawn":
				respawns += 1
				level_respawns += 1)
		await frames(10)
		var started_tick := ticks
		var reached := await traverse_level()
		check(reached, "Actual input reaches level %d exit through authored upper platforms" % level)
		if not reached:
			print("ALL_LEVELS_RESULT: FAIL at level=", level, " tick=", ticks, " respawns=", respawns)
			await cleanup_and_quit()
			return
		check(game.star_count() >= int(game.data.required_stars), "Level %d naturally collected enough stars" % level)
		if level == 2:
			var lit := 0
			for i in game.data.lanterns.size():
				if game.progress.lanterns.has(game.item_id("lantern", i)):
					lit += 1
			check(lit == 3, "Actual E input lights all three chapel lanterns")
		print("LEVEL_MEASURE index=", level, " simulation_seconds=", (ticks - started_tick) / 60.0, " stars=", game.star_count(), " respawns=", level_respawns, " checkpoint=", game.progress.checkpoint)
		await interact_input()
		check(game.mode == "finale" if level == 2 else game.level_index == level + 1, "Actual E input advances level %d" % level)
		if failures:
			await cleanup_and_quit()
			return
	print("ALL_LEVELS_RESULT: PASS simulation_seconds=", ticks / 60.0, " wall_seconds=", (Time.get_ticks_msec() - wall_started) / 1000.0, " respawns=", respawns)
	await cleanup_and_quit()
