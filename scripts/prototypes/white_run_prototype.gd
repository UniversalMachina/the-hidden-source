extends "res://scripts/prototypes/reference_run_prototype.gd"
## Whole-body V7 study. I toggles approved interpolation without resetting phase.
@export var smooth_contract_path := ""
var smooth_contract: Dictionary = {}
var smoothing := false

func load_artwork() -> void:
	contract = JSON.parse_string(FileAccess.get_file_as_string("res://assets/art/v7/clean/animations.json"))
	cycle_ms = float(contract.cycle_ms)
	frame_order.assign([0, 1, 2, 3, 4, 5, 6, 7])
	durations_ms.assign([100, 100, 100, 100, 100, 100, 100, 100])
	for i in 8:
		exposure_ends_ms.append((i + 1) * 100.0)
	for path in [str(contract.texture), FAR_PATH, MID_PATH, PALM_PATH, FERN_PATH, GROUND_PATH]:
		textures[path] = load(path) if ResourceLoader.exists(path) else null
	if not smooth_contract_path.is_empty():
		smooth_contract = JSON.parse_string(FileAccess.get_file_as_string(smooth_contract_path))
		if smooth_contract.get("status", "") != "approved_visual_review":
			push_error("Interpolation has not passed visual review; using clean key drawings.")
			smooth_contract = {}
		else:
			textures[str(smooth_contract.texture)] = load(str(smooth_contract.texture))
			smoothing = true
	if not InputMap.has_action("white_toggle_smoothing"):
		InputMap.add_action("white_toggle_smoothing")
		var event := InputEventKey.new()
		event.physical_keycode = KEY_I
		InputMap.action_add_event("white_toggle_smoothing", event)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("white_toggle_smoothing"):
		toggle_smoothing()
	else:
		super._unhandled_input(event)

func toggle_smoothing() -> void:
	if not smooth_contract.is_empty():
		smoothing = not smoothing
		render_sample = sample_render(1.0)
		queue_redraw()

func frame_at_time_ms(elapsed_ms: float) -> int:
	# Keep fractional 60Hz exposures; rounding each duration to16ms would speed up the loop.
	var count := 48 if smoothing else 8
	return floori(fposmod(elapsed_ms + 0.0000001, cycle_ms) * count / cycle_ms)

func source_rect(frame: int) -> Rect2:
	var active_columns := 8 if smoothing else 4
	return Rect2(Vector2((frame % active_columns) * 256, (frame / active_columns) * 256), Vector2(256, 256))

func _draw_hero(sample: Dictionary) -> void:
	var active: Dictionary = smooth_contract if smoothing else contract
	var sheet: Texture2D = textures.get(str(active.texture))
	if sheet == null:
		return
	draw_set_transform(Vector2(sample.screen_x, HERO_BASELINE_Y), 0, Vector2(float(sample.facing), 1))
	draw_texture_rect_region(sheet, Rect2(-feet_pivot, frame_size), source_rect(int(sample.frame)))
	draw_set_transform(Vector2.ZERO)
