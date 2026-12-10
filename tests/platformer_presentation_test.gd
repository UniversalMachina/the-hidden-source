extends SceneTree
## Parallax, camera and layering contract for The Dry Falls (headless; no pixels rendered).

const Autopilot := preload("res://tests/route_autopilot.gd")
const LevelScript := preload("res://scripts/platformer/world/level.gd")
const Arena := preload("res://tests/fixtures/test_arena.gd")
const ArenaRoute := preload("res://tests/fixtures/test_arena_route.gd")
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

func run() -> void:
	var level: Node = LevelScript.new()
	level.setup(Arena.layout(), ["sword", "dash", "leap"], 0)
	root.add_child(level)
	await physics_frame
	var hero: Node = level.heroine
	var backdrop: Node = level.backdrop
	check(level.camera.process_callback == Camera2D.CAMERA2D_PROCESS_PHYSICS and not level.camera.position_smoothing_enabled, "camera moves on physics ticks with no second smoothing layer")
	check(level.process_physics_priority > hero.process_physics_priority, "level (camera + parallax) updates after the heroine each tick")
	check(hero.z_index > level.terrain.z_index and hero.z_index > 0, "heroine draws above terrain and props")
	var far_z: int = backdrop.layer_nodes.far.z_index
	var mid_z: int = backdrop.layer_nodes.middle.z_index
	check(far_z < mid_z and mid_z < level.terrain.z_index, "far < middle < terrain draw order")

	# Screen-space layer motion is exactly -factor * camera travel, both axes.
	var pilot := Autopilot.new(level, ArenaRoute.steps())
	var start_center: Vector2 = level.camera_center
	var start_far: Vector2 = backdrop.layer_screen_offset("far", start_center)
	var start_mid: Vector2 = backdrop.layer_screen_offset("middle", start_center)
	var max_error := 0.0
	var coverage_ok := true
	var min_center := Vector2(1e9, 1e9)
	var max_center := Vector2(-1e9, -1e9)
	var max_step := 0.0
	var previous: Vector2 = level.camera_center
	var hero_on_screen := true
	var was_respawning := false
	for t in 1500:
		hero.scripted_input = pilot.step(1.0 / 60.0)
		await physics_frame
		var center: Vector2 = level.camera_center
		min_center = min_center.min(center)
		max_center = max_center.max(center)
		# A respawn deliberately snaps the camera on the tick she reappears.
		if not hero.is_respawning() and not was_respawning:
			max_step = maxf(max_step, center.distance_to(previous))
		was_respawning = hero.is_respawning()
		previous = center
		var travel := center - start_center
		for name in ["far", "middle"]:
			var factor: Vector2 = backdrop.info(name).factor
			var expected: Vector2 = (start_far if name == "far" else start_mid) - travel * factor
			max_error = maxf(max_error, backdrop.layer_screen_offset(name, center).distance_to(expected))
			# Tiles must cover the full view: holder screen x <= 0 and tiles reach past 1280.
			var holder: Node2D = backdrop.layer_nodes[name]
			var offset: Vector2 = backdrop.layer_screen_offset(name, center)
			var tiles := holder.get_children().filter(func(n: Node) -> bool: return n is Sprite2D)
			var first: Sprite2D = tiles.front()
			var last: Sprite2D = tiles.back()
			var size: Vector2 = backdrop.info(name).size
			if offset.x + first.position.x > 0.0 or offset.x + last.position.x + size.x < 1280.0:
				coverage_ok = false
			if offset.y > 0.5 or offset.y + size.y < 600.0:
				coverage_ok = false
		var screen: Vector2 = hero.global_position - (center - Vector2(640, 360))
		if screen.x < 120 or screen.x > 1160 or screen.y < 140 or screen.y > 700:
			hero_on_screen = false
	print("CAMERA_RANGE: ", min_center, " .. ", max_center, ", max step ", max_step)
	check(max_error < 0.01, "far/middle screen motion equals -factor x camera travel (max error %.4f px)" % max_error)
	check(coverage_ok, "parallax tiles cover the whole view over the full route: no gaps or runtime wrapping")
	check(hero_on_screen, "heroine stays well inside the frame throughout the route")
	check(max_step <= hero.DASH_SPEED / 60.0 + 0.5, "camera never moves faster than the heroine's fastest travel (%.1f px/tick; dash is 15.8): no snaps outside respawns" % max_step)
	var far_factor: Vector2 = backdrop.info("far").factor
	var mid_factor: Vector2 = backdrop.info("middle").factor
	check(far_factor.x < mid_factor.x and mid_factor.x < 1.0 and backdrop.FOREGROUND_FACTOR.x > 1.0, "distant layers scroll slower than the platforms, foreground faster")
	level.queue_free()
	await process_frame
	print("PLATFORMER_PRESENTATION_RESULT: ", checks, " checks, ", failures, " failures")
	quit(1 if failures else 0)
