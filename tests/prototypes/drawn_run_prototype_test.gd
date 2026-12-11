extends SceneTree
## Contract/playback checks only. Visual animation quality requires separate review.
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
	prototype = load("res://scenes/prototypes/drawn_run_prototype.tscn").instantiate()
	root.add_child(prototype)
	await frames(2)
	prototype.set_physics_process(false)
	prototype.set_process(false)
	check(not prototype.contract.is_empty(), "V5 animation contract loads")
	if prototype.contract.is_empty():
		prototype.queue_free()
		await frames(2)
		quit(1)
		return
	var atlas: Texture2D = prototype.textures.get(str(prototype.contract.texture))
	check(atlas != null and atlas.get_size() == Vector2(1024, 768), "Whole-body atlas is twelve 256px cells in a 4x3 grid")
	check(prototype.frame_order == [0, 1, 3, 4, 5, 6, 7, 8, 9, 10, 11], "Playback preserves the approved eleven-drawing order and omits rejected arm-phase cell2")
	check(prototype.feet_pivot == Vector2(128, 224) and prototype.display_scale == 1.0, "Whole-image pivot and scale follow the agreed contract")
	check(prototype.GROUND_Y == 620.0 and prototype.HERO_BASELINE_Y == 625.0, "Hero baseline includes the ground artwork's five-pixel transparent top margin")
	check(prototype.get_child_count() == 0 and prototype.textures.size() == 6, "Standalone scene has no title, HUD, audio, or body-part nodes")
	var old_assets := false
	for path in prototype.textures:
		old_assets = old_assets or "/v4/" in str(path) or "/parts/" in str(path)
	check(not old_assets, "No historical cutout or separate body-part texture is loaded")
	check(prototype.DRAW_ORDER == ["far", "middle", "near", "ground", "hero", "foreground"], "Hero is drawn after the ground and before the sparse foreground")
	var cells_ok := true
	for i in 12:
		var rect: Rect2 = prototype.source_rect(i)
		cells_ok = cells_ok and rect.size == Vector2(256, 256) and rect.position == Vector2((i % 4) * 256, (i / 4) * 256)
	check(cells_ok, "Every selected drawing uses its complete source cell without clipping neighboring cells")
	check(prototype.frame_at_distance(0) == 0 and prototype.frame_at_distance(209.99) == 11 and prototype.frame_at_distance(210.01) == 0, "Distance phase loops from final drawing to first in the correct order")
	prototype.reset_demo()
	var seen: Array[int] = []
	var skipped := false
	var last_frame := -1
	for i in 120:
		prototype.advance_simulation(1.0 / 60.0, 1.0)
		var current: int = prototype.sample_render(1.0).frame
		if not seen.has(current):
			seen.append(current)
		if current != last_frame and last_frame >= 0:
			var next_order_index: int = (prototype.frame_order.find(last_frame) + 1) % prototype.frame_order.size()
			skipped = skipped or current != int(prototype.frame_order[next_order_index])
		last_frame = current
	check(seen.size() == 11 and not seen.has(2) and not skipped, "Sixty-Hz playback visits every selected drawing in order without accidentally drawing cell2")
	check(absf(prototype.world_x - 630.0) < 0.001 and absf(prototype.gait_distance / 210.0 - 3.0) < 0.001, "Two seconds at315px/s produce three cycles, or16.5 selected drawings per second")
	var root_error := 0.0
	for render_rate in [30, 60, 120]:
		for i in render_rate:
			var sample: Dictionary = prototype.sample_render(fposmod(float(i) * 60.0 / render_rate, 1.0))
			root_error = maxf(root_error, absf(sample.screen_x - 430.0))
	check(root_error < 0.0001, "Camera and hero share one interpolation sample at30/60/120Hz sample points")
	for i in 15:
		prototype.advance_simulation(1.0 / 60.0, 0.0)
	var stopped_x: float = prototype.world_x
	check(prototype.velocity_x == 0.0 and prototype.sample_render(1.0).frame == prototype.contact_frame, "Manual stop parks on the designated contact drawing")
	for i in 30:
		prototype.advance_simulation(1.0 / 60.0, 0.0)
	check(prototype.world_x == stopped_x and prototype.sample_render(1.0).frame == prototype.contact_frame, "Stopped preview does not cycle or drift")
	for i in 20:
		prototype.advance_simulation(1.0 / 60.0, -1.0)
	check(prototype.velocity_x == -315.0 and prototype.sample_render(1.0).facing == -1.0, "Manual reverse uses whole-frame horizontal facing with responsive travel")
	var seams_ok := true
	for edge in [-1536.0, 0.0, 1536.0]:
		seams_ok = seams_ok and absf(prototype.mirrored_coordinate(edge - 0.001, 1536) - prototype.mirrored_coordinate(edge + 0.001, 1536)) < 0.00001
	check(seams_ok, "Parallax repeat boundaries meet on matching source edges")
	check(prototype.LAYER_RATIOS.far < prototype.LAYER_RATIOS.middle and prototype.LAYER_RATIOS.middle < prototype.LAYER_RATIOS.near and prototype.LAYER_RATIOS.foreground > 1.0, "Scenery retains ordered far-to-near parallax ratios")
	prototype.reset_demo()
	prototype.set_physics_process(true)
	await action("drawn_left", true)
	check(prototype.manual_control, "Actual input dispatch takes control of the standalone demonstration")
	await action("drawn_left", false)
	await frames(30)
	check(prototype.velocity_x == 0, "Releasing manual input stops the preview")
	await action("drawn_reset", true)
	await action("drawn_reset", false)
	check(not prototype.manual_control and prototype.velocity_x ==315, "R restores the sustained-run demonstration")
	print("DRAWN_RUN_RESULT: ", checks, " checks, ", failures, " failures")
	prototype.queue_free()
	prototype = null
	await frames(3)
	quit(1 if failures else 0)
