extends SceneTree
## Records a deterministic 60 Hz trace of a level's scripted route for the silent preview
## renderer (tools/art/render_source_level_preview.py). Positions, chosen drawings, camera,
## parallax and effects come from the real headless engine; the renderer only draws them.
## Usage: ... --script tests/record_platformer_trace.gd -- --level=N   (1-based; default 2)
## Output: build/source-level-preview/trace_level_N.json

const LevelScript := preload("res://scripts/platformer/world/level.gd")
const Autopilot := preload("res://tests/route_autopilot.gd")
const AFTER_GOAL_TICKS := 240

func _initialize() -> void:
	call_deferred("run")

func v(p: Vector2) -> Array:
	return [snappedf(p.x, 0.01), snappedf(p.y, 0.01)]

func r(rect: Rect2) -> Array:
	return [rect.position.x, rect.position.y, rect.size.x, rect.size.y]

func c(colour: Color) -> Array:
	return [snappedf(colour.r, 0.001), snappedf(colour.g, 0.001), snappedf(colour.b, 0.001), snappedf(colour.a, 0.001)]

func run() -> void:
	var number := 2
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--level="):
			number = int(argument.trim_prefix("--level="))
	var index := number - 1
	var data := LevelCatalog.layout(index)
	var level := LevelScript.new()
	level.setup(data, LevelCatalog.abilities_before(index), 0)
	root.add_child(level)
	await physics_frame
	var hero: Node = level.heroine
	var pilot := Autopilot.new(level, load("res://tests/routes/level_%02d.gd" % number).steps())
	var layers := []
	for layer in level.backdrop.layers:
		var holder: Node2D = level.backdrop.layer_nodes[layer.name]
		var tiles := []
		for tile in holder.get_children():
			if tile is Sprite2D:
				tiles.append({"x": tile.position.x, "flip": tile.flip_h})
		layers.append({"name": layer.name, "size": v(layer.size), "tiles": tiles, "z": layer.z,
			"texture": (layer.texture as Texture2D).resource_path.trim_prefix("res://"), "modulate": c(Color.WHITE)})
	var terrain_style: Dictionary = level.terrain.style
	var static_data := {
		"level": number, "title": data.title, "theme": data.theme,
		"solids": data.solids.map(r), "one_way": data.get("one_way", []).map(r), "water": data.get("water", []).map(r),
		"thorns": data.get("thorns", []).map(r),
		"platform_sizes": level.platforms.map(func(p: Node) -> Array: return v(p.size)),
		"checkpoints": data.checkpoints.map(v), "springs": data.get("springs", []).map(func(s: Dictionary) -> Array: return v(s.position)),
		"gates": level.gates.map(func(g: Node) -> Array: return r(g.rect)),
		"goal": {"kind": data.goal.kind, "position": v(data.goal.position)},
		"enemy_kinds": level.enemies.map(func(e: Node) -> String: return e.variant),
		"enemy_sizes": level.enemies.map(func(e: Node) -> Array: return v(e.stats.size)),
		"layers": layers,
		"terrain": {"texture": (terrain_style.top as Texture2D).resource_path.trim_prefix("res://"), "source_top": terrain_style.source_top,
			"source_edge": terrain_style.source_edge, "scale": terrain_style.scale, "tint": c(Color.WHITE)},
		"foreground_kind": "placeholder" if AssetLibrary.foreground_sprites(str(data.theme)).is_empty() else "sprite",
		"contract": AssetLibrary.contract_path("heroine").trim_prefix("res://"),
	}
	var frames := []
	var after := 0
	var completed := false
	while after < AFTER_GOAL_TICKS and frames.size() < 60 * 300:
		hero.scripted_input = pilot.step(1.0 / 60.0)
		await physics_frame
		if level.finishing or not level.is_physics_processing():
			completed = true
		if completed:
			after += 1
		var animator: Sprite2D = hero.animator
		var enemies := []
		for husk in level.enemies:
			enemies.append({"p": v(husk.global_position), "state": husk.state, "t": snappedf(husk.state_time, 0.001), "dir": husk.direction, "visible": husk.visible})
		var fx := []
		for e in level.fx.effects:
			if e.age >= 0.0:
				var entry := {"kind": e.kind, "p": v(e.position), "dir": e.direction, "t": snappedf(e.age / e.life, 0.001)}
				if e.has("target"):
					entry.target = v(e.target)
				fx.append(entry)
		frames.append({
			"tick": level.tick,
			"hero": {"p": v(hero.global_position), "cell": animator.frame, "flip": animator.flip_h, "alpha": animator.modulate.a, "clip": animator.current_clip, "frame": animator.frame_index},
			"camera": v(level.camera_center),
			"layers": level.backdrop.layers.map(func(l: Dictionary) -> Array: return v(level.backdrop.layer_nodes[l.name].position)),
			"leaves": level.backdrop.foreground_nodes.map(func(n: Node2D) -> Array: return v(n.position)),
			"platforms": level.platforms.map(func(p: Node) -> Array: return v(p.global_position)),
			"enemies": enemies,
			"fx": fx,
			"springs": level.springs.map(func(s: Node) -> bool: return s.taken),
			"checkpoints": level.checkpoints.map(func(s: Node) -> bool: return s.active),
			"gates": level.gates.map(func(g: Node) -> float: return snappedf(g._phase if g.open else 0.0, 0.001)),
			"goal": snappedf(level.goal.progress() if level.goal.active else 0.0, 0.001),
			"health": hero.health,
		})
	var out := "res://build/source-level-preview/trace_level_%d.json" % number
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/source-level-preview"))
	var file := FileAccess.open(out, FileAccess.WRITE)
	file.store_string(JSON.stringify({"fps": 60, "static": static_data, "events": level.events, "frames": frames}))
	file.close()
	print("TRACE: level ", number, ", ", frames.size(), " ticks, completed=", completed, " -> ", out)
	quit(0)
