extends SceneTree
## Asset slots: everything falls back to temporary art today, and a finished asset dropped into
## its slot is picked up with no code change. Installs a throwaway asset and removes it again.

const LevelScript := preload("res://scripts/platformer/world/level.gd")
const Arena := preload("res://tests/fixtures/test_arena.gd")
const TEST_SLOT := "res://assets/game/fx/hit/"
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

func _temp_animator() -> Sprite2D:
	var animator: Sprite2D = AssetLibrary.make_animator("heroine")
	animator.queue_free()
	return animator

func run() -> void:
	var missing := []
	for id in AssetLibrary.ANIMATED:
		if AssetLibrary.has_final(id):
			missing.append(id)
	print("INSTALLED_SLOTS: ", missing)
	check(AssetLibrary.contract_path("heroine") != "", "the heroine always has a contract (final slot or temporary atlas)")
	if not AssetLibrary.has_final("heroine"):
		check(AssetLibrary.contract_path("heroine") == AssetLibrary.TEMP_HEROINE, "without final art the heroine uses the temporary timing atlas")
	var far_paths := {}
	for theme in ["forest", "falls", "stone", "hollow", "source"]:
		var layers := AssetLibrary.environment_layers(theme)
		var ok := layers.size() == 3
		for layer in layers:
			ok = ok and layer.texture != null
		check(ok, "theme '%s' has far, middle and near parallax layers" % theme)
		if not layers.is_empty():
			far_paths[(layers[0].texture as Texture2D).resource_path] = theme
		var style := AssetLibrary.terrain_style(theme)
		check(style.top != null and style.face != null and style.ledge != null, "theme '%s' has terrain top, face and ledge textures" % theme)
		check(AssetLibrary.foreground_sprites(theme).size() >= 3, "theme '%s' has foreground silhouettes" % theme)
	check(far_paths.size() == 5, "each of the five themes has its own scenery (%d distinct far layers)" % far_paths.size())
	check(AssetLibrary.audio_stream("sfx", "jump") == null or AssetLibrary.audio_stream("sfx", "jump") is AudioStream, "empty audio slots return null instead of failing")

	if AssetLibrary.has_final("fx_hit"):
		# Real art is installed: never overwrite it. The install/remove check is skipped.
		print("ASSET_SLOTS_RESULT: ", checks, " checks, ", failures, " failures (fx_hit installed; swap check skipped)")
		quit(1 if failures else 0)
		return
	# Install a throwaway fx_hit asset that reuses the temporary atlas with one clip, "play".
	var contract: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(AssetLibrary.TEMP_HEROINE))
	contract.clips = {"play": {"loop": false, "frames": [{"cell": 0, "exposures": 1}, {"cell": 1, "exposures": 1}]}}
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(TEST_SLOT))
	var file := FileAccess.open(TEST_SLOT + "animations.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(contract))
	file.close()
	check(AssetLibrary.has_final("fx_hit"), "a contract placed in assets/game/fx/hit/ is detected")
	var animator := AssetLibrary.make_animator("fx_hit")
	check(animator != null and animator.has_clip("play"), "the installed slot loads as a drawing animator")
	if animator:
		animator.free()
	var level := LevelScript.new()
	level.setup(Arena.layout(), ["sword"], 0)
	root.add_child(level)
	await physics_frame
	level.fx.spawn("hit", Vector2(400, 500), 1.0)
	var uses_sprite := false
	for effect in level.fx.effects:
		uses_sprite = uses_sprite or effect.has("animator")
	check(uses_sprite, "the effect system draws the installed asset instead of the placeholder")
	level.fx.spawn("slash", Vector2(400, 500), 1.0)
	check(not level.fx.effects.back().has("animator"), "a kind without an installed asset keeps its placeholder")
	level.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SLOT + "animations.json"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SLOT))
	DirAccess.remove_absolute(ProjectSettings.globalize_path("res://assets/game/fx/"))
	check(not AssetLibrary.has_final("fx_hit"), "removing the asset returns to the placeholder")

	# Broken contracts never crash: a bad effect keeps its placeholder, a bad heroine uses the temp atlas.
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(TEST_SLOT))
	file = FileAccess.open(TEST_SLOT + "animations.json", FileAccess.WRITE)
	file.store_string("{ not json")
	file.close()
	level = LevelScript.new()
	level.setup(Arena.layout(), ["sword"], 0)
	root.add_child(level)
	await physics_frame
	level.fx.spawn("hit", Vector2(400, 500), 1.0)
	check(not level.fx.effects.back().has("animator"), "a broken effect contract falls back to the placeholder instead of crashing")
	level.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SLOT + "animations.json"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SLOT))
	DirAccess.remove_absolute(ProjectSettings.globalize_path("res://assets/game/fx/"))
	if not AssetLibrary.has_final("heroine"):
		var hero_slot := "res://assets/game/heroine/"
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(hero_slot))
		var partial: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(AssetLibrary.TEMP_HEROINE))
		(partial.clips as Dictionary).erase("attack")
		file = FileAccess.open(hero_slot + "animations.json", FileAccess.WRITE)
		file.store_string(JSON.stringify(partial))
		file.close()
		var hero_animator := AssetLibrary.make_animator("heroine")
		check(hero_animator != null and hero_animator.has_clip("attack"), "a final heroine missing required clips is rejected for the temporary atlas")
		if hero_animator:
			hero_animator.free()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(hero_slot + "animations.json"))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(hero_slot))
	check(AssetLibrary.contract_problems("heroine", _temp_animator()).is_empty(), "the active heroine contract provides every required clip and the sword timing")

	# Static strip slot: a thorns.png dropped into props/ replaces the drawn thorns.
	if AssetLibrary.prop_texture("thorns") == null:
		var image := Image.create(64, 24, false, Image.FORMAT_RGBA8)
		image.fill(Color(0.2, 0.1, 0.15, 1.0))
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/game/props/"))
		var thorn_path := "res://assets/game/props/thorns.png"
		image.save_png(ProjectSettings.globalize_path(thorn_path))
		# Not imported yet: the slot reads the PNG straight from disk.
		var hazard: Node2D = preload("res://scripts/platformer/world/thorn_hazard.gd").new()
		hazard.setup(Rect2(0, 576, 120, 24))
		root.add_child(hazard)
		await process_frame
		check(FileAccess.file_exists(thorn_path) and hazard.get("_texture") != null, "the thorn strip draws a texture supplied in its slot")
		hazard.queue_free()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(thorn_path))
		DirAccess.remove_absolute(ProjectSettings.globalize_path("res://assets/game/props/"))
	check(AssetLibrary.terrain_style("forest").has("ledge"), "terrain style exposes an optional ledge slot")
	print("ASSET_SLOTS_RESULT: ", checks, " checks, ", failures, " failures")
	quit(1 if failures else 0)
