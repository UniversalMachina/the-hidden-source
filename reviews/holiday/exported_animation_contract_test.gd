extends SceneTree
## External audit harness: loads the exported game's scripts/assets from its PCK.
## Always run --headless --audio-driver Dummy. No save files are touched.

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(value: bool, message: String) -> void:
	checks += 1
	if value:
		print("PASS: ", message)
	else:
		failures += 1
		printerr("FAIL: ", message)

func run() -> void:
	check(FileAccess.file_exists("res://assets/art/v2/animations.json"), "base animation JSON is present in exported resources")
	check(FileAccess.file_exists("res://assets/art/v3/animations.json"), "refined animation JSON is present in exported resources")
	var player = load("res://scripts/holiday/player.gd").new()
	root.add_child(player)
	player.set_physics_process(false)
	check(player.animation_contract_path == "res://assets/art/v3/animations.json", "runtime selects the refined v3 contract")
	var sprite: Sprite2D = player.get_node("HeroArtwork")
	player.set_animation("run")
	var definition: Dictionary = player.animations.get("run", {})
	check(sprite.texture != null and "/assets/art/v3/" in sprite.texture.resource_path, "run state loads the refined v3 atlas from the package")
	var expected_columns := int(definition.get("columns", player.animation_contract.get("columns", 0)))
	var expected_rows := int(definition.get("rows", player.animation_contract.get("rows", 0)))
	var expected_cell: Array = definition.get("frame_size", player.animation_contract.get("frame_size", [0, 0]))
	check(sprite.hframes == expected_columns and sprite.vframes == expected_rows and expected_columns > 0 and expected_rows > 0, "run atlas grid matches its exported contract")
	var cell_matches := false
	if sprite.texture != null and expected_columns > 0 and expected_rows > 0:
		cell_matches = sprite.texture.get_width() == int(expected_cell[0]) * expected_columns and sprite.texture.get_height() == int(expected_cell[1]) * expected_rows
	check(cell_matches, "actual run texture dimensions match the declared uniform cells")
	var pivot: Array = definition.get("feet_pivot", player.animation_contract.get("feet_pivot", [0, 0]))
	var pivot_at: Vector2 = sprite.position + (Vector2(pivot[0], pivot[1]) - Vector2(expected_cell[0], expected_cell[1]) * 0.5) * sprite.scale
	check(pivot_at.length() < 0.001, "run feet pivot aligns with the player's physics origin")
	player.set_animation("idle")
	check(sprite.texture != null and sprite.texture.resource_path == "res://assets/art/v2/hero_sheet.png", "idle restores the established v2 atlas")
	player.set_animation("attack")
	check(sprite.texture != null and sprite.texture.resource_path == "res://assets/art/v2/hero_sheet.png", "attack restores the established v2 atlas")
	var valid_frames: bool = not player.animations.is_empty()
	for state in player.animations:
		var state_definition: Dictionary = player.animations[state]
		var columns := int(state_definition.get("columns", player.animation_contract.get("columns", 0)))
		var rows := int(state_definition.get("rows", player.animation_contract.get("rows", 0)))
		var frame_ids: Array = state_definition.get("frames", [])
		valid_frames = valid_frames and columns > 0 and rows > 0 and not frame_ids.is_empty()
		for frame in frame_ids:
			valid_frames = valid_frames and int(frame) >= 0 and int(frame) < columns * rows
	check(valid_frames, "every state's exported frame IDs remain inside its declared atlas")
	player.queue_free()
	await process_frame
	print("EXPORTED_ANIMATION_CONTRACT_RESULT: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
