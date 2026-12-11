extends SceneTree
## Focused headless prototype contract checks. These do not certify visual approval.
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

func send_action(action: String, pressed: bool) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = pressed
	Input.parse_input_event(event)
	await frames(2)

func run() -> void:
	prototype = load("res://scenes/prototypes/run_prototype.tscn").instantiate()
	root.add_child(prototype)
	await frames(2)
	prototype.set_physics_process(false)
	prototype.set_process(false)
	check(prototype.get_child_count() == 0, "Prototype has no HUD, title, audio player, or full-game scene dependencies")
	var atlas: Texture2D = prototype.textures.get(str(prototype.contract.texture))
	var idle: Texture2D = prototype.textures.get(prototype.IDLE_PATH)
	check(atlas != null and atlas.get_size() == Vector2(2560, 1536), "Run atlas is 60 uniform 256px cells in a 10x6 grid")
	check(idle != null and idle.get_size() == Vector2(256, 256), "Reference idle shares the same 256px canvas")
	check(prototype.frame_count == 60 and prototype.columns == 10 and prototype.rows == 6, "Runtime metadata matches the baked reference atlas")
	check(prototype.feet_pivot == Vector2(128, 224) and prototype.display_scale == 1.0, "Unit display scale preserves the authored 240px stride and fixed pivot")
	var parts_ready := true
	for name in prototype.PART_NAMES:
		parts_ready = parts_ready and prototype.textures.get(prototype.PARTS_PATH + name + ".png") != null
	check(parts_ready, "All nine original cutout textures are available to the continuous rig")
	var poses = JSON.parse_string(FileAccess.get_file_as_string("res://assets/art/v4/rig_poses.json"))
	var max_pose_error := 0.0
	for reference in poses:
		var pose: Dictionary = prototype.rig_pose(float(reference.phase), 1.0)
		for key in ["hip", "shoulder", "near_foot", "far_foot"]:
			var expected := Vector2(float(reference[key][0]), float(reference[key][1]))
			max_pose_error = maxf(max_pose_error, pose[key].distance_to(expected))
	print("MEASURE native/Python maximum pose error=", max_pose_error, " px")
	check(max_pose_error < 0.002, "Continuous Godot joint positions match the source rig's 60 reference poses")
	var loop_a: Dictionary = prototype.rig_pose(0.000001, 1.0)
	var loop_b: Dictionary = prototype.rig_pose(0.999999, 1.0)
	check(loop_a.near_foot.distance_to(loop_b.near_foot) < 0.002 and loop_a.far_foot.distance_to(loop_b.far_foot) < 0.002 and loop_a.hip.distance_to(loop_b.hip) < 0.002, "First/last phase seam is continuous for both feet and body")
	var idle_a: Dictionary = prototype.rig_pose(0.1, 0.0)
	var idle_b: Dictionary = prototype.rig_pose(0.7, 0.0)
	check(idle_a.hip == Vector2(128, 130) and idle_a.hip == idle_b.hip and idle_a.near_foot == idle_b.near_foot, "Zero-speed idle stands taller and is independent of hidden run phase")
	var phase := 0.05
	var start_foot: Vector2 = prototype.foot_path(phase).position
	var stance_error := 0.0
	for i in 12:
		var distance := float(i) * 5.0
		var foot: Vector2 = prototype.foot_path(phase + distance / 240.0).position
		stance_error = maxf(stance_error, absf(distance + foot.x - start_foot.x))
		stance_error = maxf(stance_error, absf(-distance - foot.x + start_foot.x))
	check(stance_error < 0.001, "Cruise stance foot stays fixed against ground travel in both facing directions")
	var knee: Vector2 = prototype.knee_position(loop_a.hip, loop_a.near_foot)
	var matrix: Transform2D = prototype.bone_transform("thigh", loop_a.hip, knee, 19, prototype.textures[prototype.PARTS_PATH + "thigh.png"].get_width())
	check((matrix * Vector2(84, 32)).distance_to(loop_a.hip) < 0.001 and (matrix * Vector2(74, 313)).distance_to(knee) < 0.001, "Native affine bone mapping preserves both named anatomical anchors")
	prototype.reset_demo()
	for i in 20:
		prototype.advance_simulation(1.0 / 60.0, 1.0)
	check(is_equal_approx(prototype.velocity_x, 300.0), "Acceleration reaches cruise smoothly in one third of a second")
	var start_distance: float = prototype.gait_distance
	var start_x: float = prototype.world_x
	for i in 48:
		prototype.advance_simulation(1.0 / 60.0, 1.0)
	check(absf(prototype.world_x - start_x - 240.0) < 0.001 and absf(prototype.gait_distance - start_distance - 240.0) < 0.001, "A 0.8-second cruise advances exactly one 240px gait cycle")
	var max_screen_error := 0.0
	for render_fps in [30, 60, 120]:
		for i in render_fps:
			var alpha := fposmod(float(i) * 60.0 / float(render_fps), 1.0)
			var sample: Dictionary = prototype.sample_render(alpha)
			max_screen_error = maxf(max_screen_error, absf(sample.screen_x - 430.0))
	check(max_screen_error < 0.0001, "30/60/120Hz interpolation samples keep camera and character on one stable root")
	prototype.previous_gait_distance = 239.0
	prototype.gait_distance = 244.0
	check(prototype.sample_render(0.1).frame == 59 and prototype.sample_render(0.5).frame == 0, "Interpolated phase crosses atlas seam forward without rewinding")
	for i in 15:
		prototype.advance_simulation(1.0 / 60.0, 0.0)
	check(is_zero_approx(prototype.velocity_x) and prototype.sample_render(1.0).strength == 0.0, "Braking reaches an upright idle without a frozen airborne pose")
	var stopped_distance: float = prototype.gait_distance
	for i in 30:
		prototype.advance_simulation(1.0 / 60.0, 0.0)
	check(prototype.gait_distance == stopped_distance, "Idle does not advance the underlying stride")
	prototype.advance_simulation(1.0 / 60.0, -1.0)
	var early_strength: float = prototype.sample_render(1.0).strength
	check(early_strength > 0 and early_strength < 0.03, "Restart blends continuous rig pose strength without hard-switching a full run pose")
	for i in 19:
		prototype.advance_simulation(1.0 / 60.0, -1.0)
	check(prototype.velocity_x == -300.0 and prototype.sample_render(1.0).facing == -1.0, "Reverse travel reaches the matching left-facing cruise")
	var layer_ok := true
	for ratio in prototype.LAYER_RATIOS.values():
		layer_ok = layer_ok and absf(prototype.layer_offset(130, ratio) - prototype.layer_offset(30, ratio) - 100 * ratio) < 0.0001
	check(layer_ok and prototype.LAYER_RATIOS.far < prototype.LAYER_RATIOS.middle and prototype.LAYER_RATIOS.middle < prototype.LAYER_RATIOS.near and prototype.LAYER_RATIOS.foreground > 1.0, "Parallax layers preserve their ordered camera-travel ratios")
	var wrap_ok := true
	for boundary in [-3072.0, -1536.0, 0.0, 1536.0, 3072.0]:
		wrap_ok = wrap_ok and absf(prototype.mirrored_coordinate(boundary - 0.001, 1536) - prototype.mirrored_coordinate(boundary + 0.001, 1536)) < 0.00001
	check(wrap_ok, "Mirrored background repeats meet at identical source edges in both directions")
	check(prototype.demo_axis(0.3) == 0 and prototype.demo_axis(2.0) == 1 and prototype.demo_axis(6.8) == 0 and prototype.demo_axis(8.0) == -1 and prototype.demo_axis(11.5) == 0, "Twelve-second demonstration contains cruise, stop, reverse and final idle")
	prototype.reset_demo()
	prototype.set_physics_process(true)
	await send_action("prototype_right", true)
	check(prototype.manual_control and prototype.velocity_x > 0, "Actual input dispatch takes control from automatic demonstration")
	await send_action("prototype_right", false)
	await frames(30)
	check(is_zero_approx(prototype.velocity_x), "Releasing manual input brakes to idle")
	await send_action("prototype_reset", true)
	await send_action("prototype_reset", false)
	check(not prototype.manual_control and absf(prototype.world_x) < 0.001, "R dispatch resets the demonstration and interpolation state")
	print("RUN_PROTOTYPE_RESULT: ", checks, " checks, ", failures, " failures")
	prototype.queue_free()
	prototype = null
	await frames(3)
	quit(1 if failures else 0)
