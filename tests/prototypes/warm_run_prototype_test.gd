extends SceneTree
var checks := 0
var failures := 0
func _initialize() -> void:
	call_deferred("run")
func check(value: bool,label: String) -> void:
	checks += 1
	if value:
		print("PASS: ",label)
	else:
		failures += 1
		printerr("FAIL: ",label)
func run() -> void:
	var scene_path := "res://scenes/prototypes/warm_run_prototype.tscn"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--scene="):
			scene_path = argument.trim_prefix("--scene=")
	var scene = load(scene_path).instantiate()
	root.add_child(scene)
	await process_frame
	scene.set_process(false)
	check(scene.frames.size()==3 and scene.layers.size()==3,"Only three existing heroine drawings and three environment layers load")
	check(scene.get_child_count()==0,"Scene contains no title, HUD, audio or rig nodes")
	check(scene.metadata.preview_reset_break_ms==0,"White reset interval is removed")
	check(scene.metadata.drawing_fps==12,"Drawing cadence remains twelve per second")
	var counts := [0,0,0]
	var order_ok := true
	for n in 480:
		var pose: int = scene.pose_at_time(float(n)/60)
		counts[pose] += 1
		order_ok = order_ok and pose==(n/5)%3
	check(counts==[160,160,160] and order_ok,"Eight seconds replay0,1,2 continuously with five output frames per drawing and no blank")
	check(scene.pose_at_time(0.25)==0 and scene.pose_at_time(8.0)==0,"Every quarter-second loop wraps directly to the first pose")
	check(scene.RATES=={"far":0.06,"middle":0.25,"ground":1.0},"Far, middle and terrain have distinct agreed parallax rates")
	check(scene.BASELINE==620 and scene.HERO_X==430,"Hero uses the agreed fixed screen pivot and baseline")
	check(scene.DRAW_ORDER==["far","middle","ground","hero"],"Hero is visible above the platform and background layers")
	var alpha_ok := true
	for texture in scene.frames:
		var image: Image = texture.get_image()
		alpha_ok = alpha_ok and image.get_pixel(0,0).a==0 and image.get_size()==Vector2i(727,727)
	check(alpha_ok,"All heroine images retain transparent727px cells")
	check(scene.metadata.rig==false and scene.metadata.frame_interpolation==false,"Presentation introduces no rig or interpolated pose")
	print("WARM_RUN_RESULT: ",checks," checks, ",failures," failures")
	scene.queue_free()
	await process_frame
	await process_frame
	quit(1 if failures else 0)
