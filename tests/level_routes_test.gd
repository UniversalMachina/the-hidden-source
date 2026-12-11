extends SceneTree
## Structural checks and a scripted playthrough for every level in the catalog.
## Usage: ... --script tests/level_routes_test.gd [-- --level=N]   (N is 1-based)
## Each level's route lives in tests/routes/level_0N.gd as static func steps() -> Array.

const LevelScript := preload("res://scripts/platformer/world/level.gd")
const Autopilot := preload("res://tests/route_autopilot.gd")
const TIMEOUT := 240.0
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

func ground_below(level: Node, point: Vector2, max_drop: float) -> bool:
	var space: PhysicsDirectSpaceState2D = level.get_world_2d().direct_space_state
	var query := PhysicsRayQueryParameters2D.create(point + Vector2(0, -4), point + Vector2(0, max_drop))
	query.collision_mask = PhysicsLayers.SOLID | PhysicsLayers.ONE_WAY
	return not space.intersect_ray(query).is_empty()

## The highest surface at x is a solid's top that is not covered by water or thorns.
static func _floor_at(data: Dictionary, x: float) -> bool:
	var top := INF
	for r in data.get("solids", []) + data.get("one_way", []):
		var rect: Rect2 = r if r is Rect2 else r.rect
		if x >= rect.position.x and x <= rect.end.x:
			top = minf(top, rect.position.y)
	if top == INF:
		return false
	for key in ["water", "thorns"]:
		for r in data.get(key, []):
			var rect: Rect2 = r if r is Rect2 else r.rect
			if x >= rect.position.x and x <= rect.end.x and rect.position.y <= top + 4.0:
				return false
	return true

func structure(index: int, data: Dictionary, level: Node) -> void:
	var name := "L%d %s" % [index + 1, data.get("title", "?")]
	for key in ["id", "title", "theme", "bounds", "solids", "checkpoints", "goal", "kill_y"]:
		check(data.has(key), "%s: has '%s'" % [name, key])
	var bounds: Rect2 = data.bounds
	check(bounds.size.x >= 1280 and bounds.size.y >= 720, "%s: camera bounds at least one screen" % name)
	var grounded_points := true
	for p in data.checkpoints:
		grounded_points = grounded_points and ground_below(level, p, 6.0)
	for s in data.get("springs", []):
		grounded_points = grounded_points and ground_below(level, s.position, 6.0)
	check(grounded_points, "%s: checkpoints and springs stand on solid ground" % name)
	var spans_ok := true
	for e in data.get("enemies", []):
		spans_ok = spans_ok and e.min_x <= e.position.x and e.position.x <= e.max_x and ground_below(level, e.position, 6.0)
		spans_ok = spans_ok and ground_below(level, Vector2(e.min_x, e.position.y), 6.0) and ground_below(level, Vector2(e.max_x, e.position.y), 6.0)
	check(spans_ok, "%s: every enemy patrol span is on continuous ground at both ends" % name)
	var gates_ok := true
	for g in data.get("gates", []):
		var r: Rect2 = g.rect
		gates_ok = gates_ok and r.position.y <= bounds.position.y and not g.get("guards", []).is_empty()
		for i in g.get("guards", []):
			gates_ok = gates_ok and int(i) >= 0 and int(i) < data.get("enemies", []).size()
	check(gates_ok, "%s: gates reach the top of the level and name valid guardians" % name)
	check(ground_below(level, data.goal.position, 6.0), "%s: goal stands on ground" % name)
	var inside := true
	for p in data.checkpoints:
		inside = inside and bounds.has_point(p)
	inside = inside and bounds.has_point(data.goal.position)
	check(inside, "%s: checkpoints and goal inside camera bounds" % name)
	# Hints are read on the run-up: at least half of each hint zone is floor (solid, not water or thorns).
	var hints_ok := true
	for hint in data.get("hints", []):
		var standable := 0
		var samples := 0
		var x := float(hint.from)
		while x <= float(hint.to):
			samples += 1
			if _floor_at(data, x):
				standable += 1
			x += 10.0
		if standable * 2 < samples:
			hints_ok = false
			print("  hint over a gap: %s (%d of %d samples on floor)" % [hint.text, standable, samples])
	check(hints_ok, "%s: every hint zone is mostly floor, so it shows on the run-up" % name)
	check(float(data.kill_y) > bounds.end.y - 120.0 and float(data.kill_y) <= bounds.end.y + 200.0, "%s: kill line sits just below the visible bottom" % name)

func run() -> void:
	var only := -1
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--level="):
			only = int(argument.trim_prefix("--level=")) - 1
	var total_time := 0.0
	for index in LevelCatalog.count():
		if only >= 0 and index != only:
			continue
		var data := LevelCatalog.layout(index)
		var level := LevelScript.new()
		level.setup(data, LevelCatalog.abilities_before(index), 0)
		root.add_child(level)
		await physics_frame
		await physics_frame
		structure(index, data, level)
		var route_path := "res://tests/routes/level_%02d.gd" % (index + 1)
		if not ResourceLoader.exists(route_path):
			check(false, "L%d: route file %s exists" % [index + 1, route_path])
			level.queue_free()
			await process_frame
			continue
		var pilot := Autopilot.new(level, load(route_path).steps())
		var seconds := 0.0
		var hero: Node = level.heroine
		while not level.finishing and seconds < TIMEOUT and level.is_physics_processing():
			hero.scripted_input = pilot.step(1.0 / 60.0)
			await physics_frame
			seconds += 1.0 / 60.0
		var names: Array = level.events.map(func(e: Dictionary) -> String: return e.event)
		print("L%d ROUTE (%.1f s): %s" % [index + 1, seconds, ", ".join(pilot.log)])
		print("L%d EVENTS: %s" % [index + 1, str(level.events.map(func(e: Dictionary) -> String: return "%s:%s" % [e.event, e.detail]))])
		var goal_event := "restored" if str(data.goal.kind) == "source" else "exit"
		check(names.has(goal_event), "L%d: scripted route reaches the goal (%.1f s)" % [index + 1, seconds])
		check(not names.has("fell") and not names.has("thorns") and not names.has("respawn"), "L%d: route completes without falls, thorns or respawns" % [index + 1])
		var defeated := names.count("enemy_defeated")
		check(names.count("gate_open") == data.get("gates", []).size(), "L%d: every gate opened on the route (%d enemies defeated)" % [index + 1, defeated])
		var springs: Array = data.get("springs", [])
		check(names.count("ability") == springs.size(), "L%d: every spring collected" % [index + 1])
		check(names.count("checkpoint") >= data.checkpoints.size() - 1, "L%d: route lights every checkpoint" % [index + 1])
		total_time += seconds
		level.queue_free()
		await process_frame
	print("ROUTE_TOTAL_SECONDS: %.1f" % total_time)
	print("LEVEL_ROUTES_RESULT: ", checks, " checks, ", failures, " failures")
	quit(1 if failures else 0)
