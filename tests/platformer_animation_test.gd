extends SceneTree
## Animation contract, exposure timing, pivots, events, transparency and movement independence.

const AnimatorScript := preload("res://scripts/platformer/actors/drawing_animator.gd")
const Autopilot := preload("res://tests/route_autopilot.gd")
const LevelScript := preload("res://scripts/platformer/world/level.gd")
const Arena := preload("res://tests/fixtures/test_arena.gd")
const ArenaRoute := preload("res://tests/fixtures/test_arena_route.gd")
const CONTRACT := "res://assets/art/temp/heroine_timing/animations.json"
const REQUIRED := ["idle", "run", "jump", "fall", "land", "attack", "dash", "leap", "hurt", "restore"]
const DT := 1.0 / 60.0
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

func make_animator() -> Sprite2D:
	var animator: Sprite2D = AnimatorScript.new()
	animator.load_contract(CONTRACT)
	return animator

func run() -> void:
	var animator := make_animator()
	var contract: Dictionary = animator.contract
	check(animator.texture != null, "atlas loads")
	check(int(contract.drawing_rate) == 12, "contract targets 12 drawings per second")
	check(str(contract.status).begins_with("TEMPORARY"), "stand-in art is explicitly marked temporary")
	var missing := REQUIRED.filter(func(c: String) -> bool: return not animator.has_clip(c))
	check(missing.is_empty(), "all controller clips exist (missing %s)" % str(missing))

	# --- Atlas geometry and frame references ---
	var image: Image = animator.texture.get_image()
	var cell: Vector2 = animator.cell_size
	var columns := int(contract.columns)
	check(image.get_width() % int(cell.x) == 0 and image.get_height() % int(cell.y) == 0, "atlas is an exact grid of shared %dx%d cells" % [cell.x, cell.y])
	var cell_count := columns * int(image.get_height() / cell.y)
	var refs_ok := true
	var events_ok := true
	for name in animator.clips:
		var clip: Dictionary = animator.clips[name]
		var frames: Array = clip.frames
		for frame in frames:
			refs_ok = refs_ok and int(frame.cell) < cell_count and int(frame.exposures) >= 1
		for event in clip.get("events", []):
			events_ok = events_ok and int(event.frame) >= 0 and int(event.frame) < frames.size()
	check(refs_ok, "every frame references an atlas cell and has at least one exposure")
	check(events_ok, "every animation event names a frame inside its clip")
	var attack_frames: Array = animator.clips.attack.frames
	var active: Array = animator.gameplay_value("attack", "active_frames", [])
	check(animator.event_time("attack", "sword_impact") > 0.0 and int(active[0]) == 1, "attack has an anticipation drawing before the impact event")
	check(int(animator.gameplay_value("attack", "cancel_frame", 0)) < attack_frames.size(), "attack recovery has a cancel frame inside the clip")

	# --- Pivots: grounded drawings stand on the pivot row ---
	var pivot_y := int(animator.pivot.y)
	var airborne := {"run": [3, 7]}  # source flight drawings
	var worst := 0
	var bad: Array[String] = []
	for name in ["idle", "run", "attack", "land", "hurt"]:
		var frames: Array = animator.clips[name].frames
		for i in frames.size():
			if i in airborne.get(name, []):
				continue
			var index := int(frames[i].cell)
			var origin := Vector2i((index % columns) * int(cell.x), (index / columns) * int(cell.y))
			var lowest := -1
			for y in range(int(cell.y) - 1, -1, -1):
				for x in int(cell.x):
					if image.get_pixel(origin.x + x, origin.y + y).a > 0.5:
						lowest = y
						break
				if lowest >= 0:
					break
			var error := absi(lowest - pivot_y)
			worst = maxi(worst, error)
			if error > 3:
				bad.append("%s[%d]=%d" % [name, i, lowest])
	check(bad.is_empty(), "grounded drawings meet the pivot row within 3 px (worst %d) %s" % [worst, str(bad)])

	# --- Transparency: no white fringe anywhere ---
	var white_edges := 0
	var white_hidden := 0
	for y in image.get_height():
		for x in image.get_width():
			var c := image.get_pixel(x, y)
			if c.r > 0.96 and c.g > 0.96 and c.b > 0.96:
				if c.a > 0.0:
					white_edges += 1
				else:
					white_hidden += 1
	check(white_edges == 0, "no visible near-white pixels (%d)" % white_edges)
	check(white_hidden == 0, "transparent texels carry no white RGB that filtering could bleed (%d)" % white_hidden)

	# --- Flip mirrors about the pivot ---
	animator.play("idle")
	animator.set_facing(1.0)
	var right_offset: Vector2 = animator.offset
	animator.set_facing(-1.0)
	var left_offset: Vector2 = animator.offset
	check(is_equal_approx(right_offset.x, -animator.pivot.x) and is_equal_approx(left_offset.x, -(cell.x - animator.pivot.x)) and right_offset.y == left_offset.y, "flipped drawing keeps the pivot on the feet")

	# --- Timed clips change only on whole exposures ---
	animator.set_facing(1.0)
	animator.play("idle", true)
	animator.advance(DT)  # entry tick
	var change_ticks: Array[int] = []
	var last: int = animator.frame_index
	for t in range(1, 121):
		animator.advance(DT)
		if animator.frame_index != last:
			change_ticks.append(t)
			last = animator.frame_index
	check(change_ticks == [15, 30, 45, 60, 75, 90, 105, 120], "idle holds each drawing 3 exposures (15 ticks) and loops cleanly %s" % str(change_ticks))

	# --- Distance clip: run cadence follows speed, capped at 12/s ---
	for speed in [300.0, 150.0, 0.0, 450.0]:
		animator.play("idle", true)
		animator.play("run", true)
		animator.advance(DT, speed * DT)
		var changes := 0
		var sequence_ok := true
		var previous: int = animator.frame_index
		var min_gap := 1000
		var since := 0
		for t in 240:
			animator.advance(DT, speed * DT)
			since += 1
			if animator.frame_index != previous:
				changes += 1
				min_gap = mini(min_gap, since)
				since = 0
				if speed == 300.0:
					sequence_ok = sequence_ok and animator.frame_index == (previous + 1) % 8
				previous = animator.frame_index
		var per_second := changes / 4.0
		if speed == 300.0:
			check(per_second == 12.0 and sequence_ok, "cruise run (300 px/s) shows 12 drawings/s in order 0..7 with an even 7→0 seam")
		elif speed == 150.0:
			check(per_second == 6.0, "half-speed run slows to 6 drawings/s (%.1f)" % per_second)
		elif speed == 0.0:
			check(changes == 0, "no gait drawing changes without travel")
		else:
			check(per_second <= 12.0 and min_gap >= 5, "faster travel never exceeds 12 drawings/s (%.1f, min gap %d ticks)" % [per_second, min_gap])
	check(is_equal_approx(float(animator.clips.run.stride_px) / 8.0 * 12.0, 300.0), "run stride contract (200 px / 8 drawings) equals 300 px/s at 12 drawings/s (actual foot travel in final drawings still needs measuring)")

	# --- Footstep events on contact drawings ---
	var steps: Array[int] = []
	animator.animation_event.connect(func(name: String, _c: String, frame: int) -> void:
		if name == "footstep":
			steps.append(frame))
	animator.play("idle", true)
	animator.play("run", true)
	for t in 80:
		animator.advance(DT, 5.0)
	check(steps.size() >= 4 and steps.slice(0, 4) == [0, 4, 0, 4], "footstep events alternate on contact drawings 0 and 4 %s" % str(steps.slice(0, 4)))
	animator.free()

	# --- In-game cadence and movement independence on the real route ---
	var level_a: Node = LevelScript.new()
	level_a.setup(Arena.layout(), ["sword", "dash", "leap"], 0)
	root.add_child(level_a)
	await physics_frame
	var hero: Node = level_a.heroine
	var pilot := Autopilot.new(level_a, ArenaRoute.steps())
	var positions_a: Array[Vector2] = []
	var change_log: Array[Dictionary] = []
	hero.animator.drawing_changed.connect(func(clip: String, frame: int) -> void:
		change_log.append({"tick": level_a.tick, "clip": clip, "frame": frame}))
	for t in 900:
		hero.scripted_input = pilot.step(DT)
		await physics_frame
		positions_a.append(hero.global_position)
	var within_clip_fast := 0
	var clip_entries := 0
	var max_window := 0
	for i in change_log.size():
		if i > 0 and change_log[i].clip == change_log[i - 1].clip and change_log[i].tick - change_log[i - 1].tick < 5:
			within_clip_fast += 1
		if i > 0 and change_log[i].clip != change_log[i - 1].clip:
			clip_entries += 1
		var count := 0
		for j in range(i, change_log.size()):
			if change_log[j].tick - change_log[i].tick >= 60:
				break
			count += 1
		max_window = maxi(max_window, count)
	print("CADENCE: ", change_log.size(), " drawing changes in 15 s, ", clip_entries, " clip entries, busiest second ", max_window)
	check(within_clip_fast == 0, "on the real route, drawings within a clip never change faster than 1/12 s")
	check(max_window <= 15, "busiest second of play shows at most 15 drawings (12 + state entries): %d" % max_window)
	level_a.queue_free()
	await process_frame

	var level_b: Node = LevelScript.new()
	level_b.setup(Arena.layout(), ["sword", "dash", "leap"], 0)
	root.add_child(level_b)
	await physics_frame
	var hero_b: Node = level_b.heroine
	hero_b.animator.drawing_rate = 24.0  # a different drawing cadence must not move the body
	var pilot_b := Autopilot.new(level_b, ArenaRoute.steps())
	var identical := true
	var first_diff := -1
	for t in 600:  # movement, dash gap and leap (before the sword timeline)
		hero_b.scripted_input = pilot_b.step(DT)
		await physics_frame
		if hero_b.global_position.distance_to(positions_a[t]) > 0.001:
			identical = false
			if first_diff < 0:
				first_diff = t
	check(identical, "run, jump, dash and leap movement is identical at 12 and 24 drawings/s (first diff tick %d); sword timing deliberately follows the contract" % first_diff)
	level_b.queue_free()
	await process_frame

	print("PLATFORMER_ANIMATION_RESULT: ", checks, " checks, ", failures, " failures")
	quit(1 if failures else 0)
