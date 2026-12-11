extends SceneTree
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	print("PASS: " if ok else "FAIL: ", label)
	if not ok:
		failures += 1

func run() -> void:
	var p = load("res://scenes/prototypes/white_run_prototype.tscn").instantiate()
	root.add_child(p)
	p.set_process(false)
	p.set_physics_process(false)
	check(p.cycle_ms == 800.0 and p.contract.frames.size() == 8, "Clean source preserves eight keys and800ms cycle")
	check(p.get_child_count() == 0, "No audio, HUD or rig nodes")
	var original_mode: bool = p.smoothing
	for smooth in [false, true]:
		p.smoothing = smooth
		var count: int = 48 if smooth else 8
		var correct := true
		for i in count:
			correct = correct and p.frame_at_time_ms(i*800.0/count) == i
			correct = correct and p.frame_at_time_ms((i+1)*800.0/count-0.001) == i
			var cell: Rect2 = p.source_rect(i)
			var cols: int = 8 if smooth else 4
			correct = correct and cell.position == Vector2((i%cols)*256, floori(float(i)/cols)*256)
		check(correct, "Every exposure boundary and atlas cell is exact, smoothing=" + str(smooth))
		check(p.frame_at_time_ms(800) == 0 and p.frame_at_time_ms(800000) == 0, "Loop has no accumulated duration drift, smoothing="+str(smooth))
		var keys_correct := true
		for i in 8:
			keys_correct = keys_correct and p.frame_at_time_ms(i*100) == (i*6 if smooth else i)
		check(keys_correct, "All original keys occur at100ms boundaries, smoothing="+str(smooth))
	p.smoothing = true
	var seen := {}
	for i in 48:
		seen[p.frame_at_time_ms(i*1000.0/60.0)] = true
	check(seen.size() == 48, "60Hz exposes48distinct samples per800ms without duplicate indexing")
	p.smoothing = original_mode
	if not p.smooth_contract.is_empty():
		check(p.smooth_contract.status == "approved_visual_review", "Only reviewed candidate selected")
		p.advance_simulation(0.237, 1)
		var time_before: float = p.animation_time_ms
		var world_before: float = p.world_x
		p.toggle_smoothing()
		check(p.animation_time_ms == time_before and p.world_x == world_before, "Comparison toggle preserves phase and world position")
		p.toggle_smoothing()
		var atlas: Texture2D = p.textures[str(p.smooth_contract.texture)]
		check(atlas.get_size() == Vector2(2048, 1536), "Interpolated atlas loads48complete cells")
	else:
		p.toggle_smoothing()
		check(not p.smoothing, "Unapproved interpolation is unavailable in prototype")
	p.reset_demo()
	var relative_error := 0.0
	for i in 48:
		p.advance_simulation(1.0/60.0, 1)
		for fraction in [0.0, 0.25, 0.5, 0.75, 1.0]:
			relative_error = maxf(relative_error, absf(p.sample_render(fraction).screen_x-430))
	check(relative_error < 0.0001, "Camera and heroine remain aligned across render interpolation fractions")
	check(absf(p.animation_time_ms-800) < 0.001 and absf(p.world_x-200) < 0.001, "Cruise preserves800ms loop and200px chosen stride")
	print("WHITE_RUN_RESULT: ", checks, " checks, ", failures, " failures")
	p.queue_free()
	await process_frame
	quit(1 if failures else 0)
