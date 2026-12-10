extends Node2D
## Reference-timed whole-body drawing study. A/D or arrows control motion; R restores steady demo.
## Each rendered heroine is exactly one complete source cell, with no blended poses.

const VIEW_SIZE := Vector2(1280, 720)
const GROUND_Y := 620.0
const HERO_BASELINE_Y := GROUND_Y + 5.0
const HERO_SCREEN_X := 430.0
const CRUISE_SPEED := 250.0
const ACCELERATION := 750.0
const BRAKING := 1000.0
const CONTRACT_PATH := "res://assets/art/v6/animations.json"
const FAR_PATH := "res://assets/art/v2/backgrounds/coast.png"
const MID_PATH := "res://assets/art/v2/backgrounds/coast_midground.png"
const PALM_PATH := "res://assets/art/v2/props/palm.png"
const FERN_PATH := "res://assets/art/v2/props/fern.png"
const GROUND_PATH := "res://assets/art/v2/props/platform_coast.png"
const DRAW_ORDER := ["far", "middle", "near", "ground", "hero", "foreground"]
const LAYER_RATIOS := {"far": 0.08, "middle": 0.24, "near": 0.52, "ground": 1.0, "foreground": 1.15}

var manual_control := false
var world_x := 0.0
var velocity_x := CRUISE_SPEED
var previous_velocity_x := CRUISE_SPEED
var camera_x := -HERO_SCREEN_X
var gait_distance := 0.0
var facing := 1.0
var previous_world_x := 0.0
var previous_camera_x := -HERO_SCREEN_X
var previous_gait_distance := 0.0
var animation_time_ms := 0.0
var previous_animation_time_ms := 0.0
var durations_ms: Array[int] = []
var exposure_ends_ms: Array[float] = []
var cycle_ms := 0.0
var stride := 200.0
var columns := 4
var rows := 2
var frame_size := Vector2(256, 256)
var feet_pivot := Vector2(128, 213)
var display_scale := 1.0
var frame_order: Array[int] = []
var contact_frame := 0
var contract: Dictionary = {}
var textures: Dictionary = {}
var render_sample: Dictionary = {}

func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_configure_input()
	load_artwork()
	reset_demo()

func _configure_input() -> void:
	var bindings := {"reference_left": [KEY_A, KEY_LEFT], "reference_right": [KEY_D, KEY_RIGHT], "reference_reset": [KEY_R]}
	for action in bindings:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key in bindings[action]:
			var event := InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(action, event)

func load_artwork() -> void:
	if not FileAccess.file_exists(CONTRACT_PATH):
		push_error("Reference-run artwork is not ready: " + CONTRACT_PATH)
		return
	var decoded = JSON.parse_string(FileAccess.get_file_as_string(CONTRACT_PATH))
	if not decoded is Dictionary:
		push_error("Reference-run animation contract is invalid.")
		return
	contract = decoded
	stride = float(contract.get("stride_px_per_cycle", 200.0))
	columns = int(contract.get("columns", 4))
	rows = int(contract.get("rows", 2))
	frame_order.clear()
	for frame in contract.get("frames", []):
		frame_order.append(int(frame))
	durations_ms.clear()
	exposure_ends_ms.clear()
	cycle_ms = 0.0
	for duration in contract.get("durations_ms", []):
		durations_ms.append(int(duration))
		cycle_ms += float(duration)
		exposure_ends_ms.append(cycle_ms)
	if durations_ms.size() != frame_order.size() or cycle_ms <= 0.0:
		push_error("Reference-run exposure durations must match every source frame.")
	var cell: Array = contract.get("frame_size", [256, 256])
	var pivot: Array = contract.get("feet_pivot", [128, 213])
	frame_size = Vector2(float(cell[0]), float(cell[1]))
	feet_pivot = Vector2(float(pivot[0]), float(pivot[1]))
	display_scale = float(contract.get("display_scale", 1.0))
	contact_frame = int(contract.get("contact_frame", 0))
	for path in [str(contract.get("texture", "")), FAR_PATH, MID_PATH, PALM_PATH, FERN_PATH, GROUND_PATH]:
		textures[path] = load(path) if ResourceLoader.exists(path) else null

func reset_demo() -> void:
	manual_control = false
	world_x = 0.0
	velocity_x = CRUISE_SPEED
	previous_velocity_x = CRUISE_SPEED
	camera_x = -HERO_SCREEN_X
	gait_distance = 0.0
	animation_time_ms = 0.0
	previous_animation_time_ms = 0.0
	facing = 1.0
	previous_world_x = world_x
	previous_camera_x = camera_x
	previous_gait_distance = gait_distance
	render_sample = sample_render(1.0)
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("reference_reset"):
		reset_demo()
	elif event.is_action_pressed("reference_left") or event.is_action_pressed("reference_right"):
		manual_control = true

func _physics_process(delta: float) -> void:
	advance_simulation(delta, Input.get_axis("reference_left", "reference_right") if manual_control else 1.0)

func advance_simulation(delta: float, axis: float) -> void:
	previous_world_x = world_x
	previous_camera_x = camera_x
	previous_gait_distance = gait_distance
	previous_velocity_x = velocity_x
	previous_animation_time_ms = animation_time_ms
	var rate := BRAKING if is_zero_approx(axis) or velocity_x * axis < 0.0 else ACCELERATION
	velocity_x = move_toward(velocity_x, clampf(axis, -1, 1) * CRUISE_SPEED, rate * delta)
	world_x += velocity_x * delta
	camera_x = world_x - HERO_SCREEN_X
	gait_distance += absf(world_x - previous_world_x)
	if absf(velocity_x) > 0.01:
		facing = signf(velocity_x)
		# Preserve the reference's exposure timing during motion, including manual input.
		animation_time_ms += delta * 1000.0
	elif absf(previous_velocity_x) > 0.01:
		# A parked contact drawing is a preview convention, not a claimed idle animation.
		gait_distance = 0.0
		previous_gait_distance = 0.0
		animation_time_ms = 0.0
		previous_animation_time_ms = 0.0

func frame_at_time_ms(elapsed_ms: float) -> int:
	if frame_order.is_empty() or cycle_ms <= 0.0:
		return contact_frame
	# A sub-microsecond tolerance prevents binary rounding from delaying a boundary.
	var local_ms := fposmod(elapsed_ms + 0.0000001, cycle_ms)
	for i in exposure_ends_ms.size():
		if local_ms < exposure_ends_ms[i]:
			return frame_order[i]
	return frame_order[0]

func source_rect(frame: int) -> Rect2:
	return Rect2(Vector2((frame % columns) * frame_size.x, floori(float(frame) / columns) * frame_size.y), frame_size)

func sample_render(alpha: float) -> Dictionary:
	var blend := clampf(alpha, 0.0, 1.0)
	var x := lerpf(previous_world_x, world_x, blend)
	var camera := lerpf(previous_camera_x, camera_x, blend)
	var distance := lerpf(previous_gait_distance, gait_distance, blend)
	var velocity := lerpf(previous_velocity_x, velocity_x, blend)
	var time_ms := lerpf(previous_animation_time_ms, animation_time_ms, blend)
	var frame := frame_at_time_ms(time_ms) if absf(velocity) > 0.01 else contact_frame
	return {"world_x": x, "camera_x": camera, "screen_x": x - camera, "distance": distance, "time_ms": time_ms, "frame": frame, "facing": signf(velocity) if absf(velocity) > 0.01 else facing, "velocity": velocity}

static func mirrored_coordinate(position: float, width: float) -> float:
	var value := fposmod(position, width * 2)
	return value / width if value <= width else 2 - value / width

func _process(_delta: float) -> void:
	render_sample = sample_render(Engine.get_physics_interpolation_fraction())
	queue_redraw()

func _draw() -> void:
	if render_sample.is_empty():
		return
	var camera: float = render_sample.camera_x
	for layer in DRAW_ORDER:
		match layer:
			"far": _draw_strip(textures.get(FAR_PATH), Vector2(1536, 864), -72, camera * LAYER_RATIOS.far)
			"middle": _draw_strip(textures.get(MID_PATH), Vector2(1536, 768), GROUND_Y - 768, camera * LAYER_RATIOS.middle)
			"near": _draw_props(textures.get(PALM_PATH), Vector2(200, 300), 320, 1800, 60, camera * LAYER_RATIOS.near, Color(0.45, 0.65, 0.68, 0.62))
			"ground":
				draw_rect(Rect2(0, GROUND_Y + 5, VIEW_SIZE.x, VIEW_SIZE.y - GROUND_Y), Color("11222b"))
				_draw_strip(textures.get(GROUND_PATH), Vector2(256, 128), GROUND_Y, camera)
			"hero": _draw_hero(render_sample)
			"foreground": _draw_props(textures.get(FERN_PATH), Vector2(220, 165), 650, 850, 120, camera * LAYER_RATIOS.foreground, Color(0.42, 0.60, 0.59, 0.92))

func _draw_strip(texture: Texture2D, size: Vector2, y: float, offset: float) -> void:
	if texture == null:
		return
	var first := floori(offset / size.x) - 1
	for i in range(first, first + ceili(VIEW_SIZE.x / size.x) + 3):
		var x := float(i) * size.x - offset
		var mirrored := i % 2 != 0
		draw_set_transform(Vector2(x + size.x if mirrored else x, y), 0, Vector2(-1 if mirrored else 1, 1))
		draw_texture_rect(texture, Rect2(Vector2.ZERO, size), false)
	draw_set_transform(Vector2.ZERO)

func _draw_props(texture: Texture2D, size: Vector2, y: float, period: float, origin: float, offset: float, tint: Color) -> void:
	if texture == null:
		return
	var first := floori((offset - origin) / period) - 1
	for i in range(first, first + ceili(VIEW_SIZE.x / period) + 3):
		draw_texture_rect(texture, Rect2(Vector2(float(i) * period + origin - offset, y), size), false, tint)

func _draw_hero(sample: Dictionary) -> void:
	var sheet: Texture2D = textures.get(str(contract.get("texture", "")))
	if sheet == null:
		return
	draw_set_transform(Vector2(sample.screen_x, HERO_BASELINE_Y), 0, Vector2(float(sample.facing) * display_scale, display_scale))
	draw_texture_rect_region(sheet, Rect2(-feet_pivot, frame_size), source_rect(int(sample.frame)))
	draw_set_transform(Vector2.ZERO)
