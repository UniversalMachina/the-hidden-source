extends SceneTree
## Exact exposure/whole-image contract checks; visual pose quality is reviewed separately.
var prototype
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, message: String) -> void:
	checks += 1
	if condition:
		print("PASS: ", message)
	else:
		failures += 1
		printerr("FAIL: ", message)

func frames(count: int) -> void:
	for i in count:
		await physics_frame
		await process_frame

func action(name: String, pressed: bool) -> void:
	var event := InputEventAction.new()
	event.action = name
	event.pressed = pressed
	Input.parse_input_event(event)
	await frames(2)

func run() -> void:
	var source: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/references/rgsdev-character-prototype/gif_timing.json"))
	prototype = load("res://scenes/prototypes/reference_run_prototype.tscn").instantiate()
	root.add_child(prototype)
	await frames(2)
	prototype.set_physics_process(false)
	prototype.set_process(false)
	check(not prototype.contract.is_empty(), "V6 artwork contract loads from actual generated assets")
	if prototype.contract.is_empty():
		prototype.queue_free()
		await frames(2)
		quit(1)
		return
	var atlas: Texture2D = prototype.textures.get(str(prototype.contract.texture))
	check(atlas != null and atlas.get_size() == Vector2(1024, 512), "Whole-body atlas contains eight 256px cells in a 4x2 grid")
	check(prototype.frame_order == [0, 1, 2, 3, 4, 5, 6, 7] and int(source.frame_count) == 8, "Every reference pose is retained in original order")
	var timing_matches: bool = prototype.durations_ms.size() == source.durations_ms.size()
	for i in mini(prototype.durations_ms.size(), source.durations_ms.size()):
		timing_matches = timing_matches and prototype.durations_ms[i] == int(source.durations_ms[i]) and prototype.durations_ms[i] == 100
	check(timing_matches and prototype.cycle_ms == float(source.cycle_ms) and prototype.cycle_ms == 800.0, "Metadata preserves all eight 100ms source exposures and the 800ms cycle")
	check(prototype.feet_pivot == Vector2(128, 213) and prototype.display_scale == 1.0, "Whole-image pivot follows the source guide at unchanged display scale")
	check(prototype.GROUND_Y == 620.0 and prototype.HERO_BASELINE_Y == 625.0, "Hero baseline accounts for the terrain artwork's five-pixel top margin")
	check(prototype.get_child_count() == 0 and prototype.textures.size() == 6, "Standalone scene has no HUD, title, audio, or body-part nodes")
	var old_assets := false
	for path in prototype.textures:
		old_assets = old_assets or "/v4/" in str(path) or "/parts/" in str(path) or "/v5/" in str(path)
	check(not old_assets, "Only the new complete character atlas and environment textures are loaded")
	check(prototype.DRAW_ORDER == ["far", "middle", "near", "ground", "hero", "foreground"], "Hero is rendered once between ground and foreground")
	var script_source := FileAccess.get_file_as_string("res://scripts/prototypes/reference_run_prototype.gd")
	var hero_draw := script_source.substr(script_source.find("func _draw_hero("))
	check(hero_draw.count("draw_texture_rect_region(") == 1 and not "draw_texture_rect(" in hero_draw, "Hero drawing performs exactly one whole-cell texture draw")
	var cells_ok := true
	for i in 8:
		var rect: Rect2 = prototype.source_rect(i)
		cells_ok = cells_ok and rect.size == Vector2(256, 256) and rect.position == Vector2((i % 4) * 256, floori(float(i) / 4) * 256)
	check(cells_ok, "All eight source rectangles select complete, distinct atlas cells")
	var boundaries_ok := true
	for i in 8:
		boundaries_ok = boundaries_ok and prototype.frame_at_time_ms(i * 100.0) == i and prototype.frame_at_time_ms(i * 100.0 + 99.999) == i
	check(boundaries_ok and prototype.frame_at_time_ms(800) == 0 and prototype.frame_at_time_ms(1600) == 0, "Frame boundaries and repeated 800ms loop seams preserve exact source order")
	var exposure_counts: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0]
	for millisecond in 800:
		exposure_counts[prototype.frame_at_time_ms(float(millisecond))] += 1
	check(exposure_counts == [100, 100, 100, 100, 100, 100, 100, 100], "Every source drawing receives exactly 100 one-millisecond samples per loop")
	var render_rates_ok := true
	for render_rate in [30, 60, 120]:
		var counts: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0]
		for i in int(render_rate * 0.8):
			counts[prototype.frame_at_time_ms((float(i) + 0.5) * 1000.0 / render_rate)] += 1
		for count in counts:
			render_rates_ok = render_rates_ok and count == render_rate / 10
	check(render_rates_ok, "At30/60/120Hz every pose receives its complete100ms exposure without dropped drawings")
	prototype.reset_demo()
	var seen: Array[int] = []
	var root_error := 0.0
	for i in 48:
		prototype.advance_simulation(1.0 / 60.0, 1.0)
		var sample: Dictionary = prototype.sample_render(0.5)
		if not seen.has(int(sample.frame)):
			seen.append(int(sample.frame))
		for blend in [0.0, 0.25, 0.5, 0.75, 1.0]:
			root_error = maxf(root_error, absf(prototype.sample_render(blend).screen_x - 430.0))
	check(seen == [0, 1, 2, 3, 4, 5, 6, 7], "Actual fixed-step simulation exposes every reference drawing in order")
	check(absf(prototype.world_x - 200.0) < 0.001 and absf(prototype.animation_time_ms - 800.0) < 0.001 and prototype.frame_at_time_ms(prototype.animation_time_ms) == 0, "Cruise250px/s travels200px in the preserved800ms cycle")
	check(root_error < 0.0001, "Hero and camera share continuous interpolation without relative screen jitter")
	for i in 20:
		prototype.advance_simulation(1.0 / 60.0, 0.0)
	var stopped_x: float = prototype.world_x
	check(prototype.velocity_x == 0.0 and prototype.sample_render(1.0).frame == prototype.contact_frame, "Manual braking parks on the designated contact pose")
	for i in 30:
		prototype.advance_simulation(1.0 / 60.0, 0.0)
	check(prototype.world_x == stopped_x and prototype.animation_time_ms == 0.0, "Parked preview neither drifts nor advances the run clock")
	for i in 25:
		prototype.advance_simulation(1.0 / 60.0, -1.0)
	check(prototype.velocity_x == -250.0 and prototype.sample_render(1.0).facing == -1.0, "Manual reversal mirrors the entire drawing and reaches cruise speed")
	var seams_ok := true
	for edge in [-1536.0, 0.0, 1536.0]:
		seams_ok = seams_ok and absf(prototype.mirrored_coordinate(edge - 0.001, 1536) - prototype.mirrored_coordinate(edge + 0.001, 1536)) < 0.00001
	check(seams_ok and prototype.LAYER_RATIOS == {"far": 0.08, "middle": 0.24, "near": 0.52, "ground": 1.0, "foreground": 1.15}, "Parallax layers retain matching repeat edges and the agreed depth ratios")
	prototype.reset_demo()
	prototype.set_physics_process(true)
	await action("reference_left", true)
	check(prototype.manual_control, "Actual input dispatch takes control of the demonstration")
	await action("reference_left", false)
	await frames(30)
	check(prototype.velocity_x == 0.0, "Releasing actual manual input stops the preview")
	await action("reference_reset", true)
	await action("reference_reset", false)
	check(not prototype.manual_control and prototype.velocity_x == 250.0, "R restores sustained reference-timed running")
	print("REFERENCE_RUN_RESULT: ", checks, " checks, ", failures, " failures")
	prototype.queue_free()
	prototype = null
	await frames(3)
	quit(1 if failures else 0)
