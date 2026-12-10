extends Node2D
## Isolated, silent run/parallax study. A/D or arrows take control; R restarts demo.
## One interpolated sample drives character, gait and all scenery layers.

const VIEW_SIZE := Vector2(1280, 720)
const GROUND_Y := 620.0
const HERO_SCREEN_X := 430.0
const CRUISE_SPEED := 300.0
const ACCELERATION := 900.0
const BRAKING := 1200.0
const IDLE_THRESHOLD := 20.0
const DEMO_DURATION := 12.0
const CONTRACT_PATH := "res://assets/art/v4/animations.json"
const IDLE_PATH := "res://assets/art/v4/idle.png"
const FAR_PATH := "res://assets/art/v2/backgrounds/coast.png"
const MID_PATH := "res://assets/art/v2/backgrounds/coast_midground.png"
const PALM_PATH := "res://assets/art/v2/props/palm.png"
const FERN_PATH := "res://assets/art/v2/props/fern.png"
const GROUND_PATH := "res://assets/art/v2/props/platform_coast.png"
const PARTS_PATH := "res://assets/art/v4/parts/"
const PART_NAMES := ["head", "torso", "cape", "upper_arm", "forearm", "thigh", "shin", "boot", "collar"]
const BONE_ANCHORS := {
	"upper_arm": [Vector2(67, 25), Vector2(37, 304)],
	"forearm": [Vector2(46, 27), Vector2(42, 295)],
	"thigh": [Vector2(84, 32), Vector2(74, 313)],
	"shin": [Vector2(61, 30), Vector2(51, 232)],
	"torso": [Vector2(108, 15), Vector2(106, 292)]
}
const LAYER_RATIOS := {"far": 0.08, "middle": 0.24, "near": 0.52, "ground": 1.0, "foreground": 1.15}

var manual_control := false
var demo_time := 0.0
var world_x := 0.0
var velocity_x := 0.0
var previous_velocity_x := 0.0
var camera_x := -HERO_SCREEN_X
var gait_distance := 0.0
var facing := 1.0
var running := false
var previous_world_x := 0.0
var previous_camera_x := -HERO_SCREEN_X
var previous_gait_distance := 0.0
var stride := 240.0
var frame_count := 60
var columns := 10
var rows := 6
var frame_size := Vector2(256, 256)
var feet_pivot := Vector2(128, 224)
var display_scale := 1.0
var contract: Dictionary = {}
var textures: Dictionary = {}
var render_sample: Dictionary = {}
var _hero_transform := Transform2D.IDENTITY

func _ready() -> void:
	# This canvas draws manually interpolated state and must not be interpolated twice.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_configure_input()
	load_artwork()
	reset_demo()

func _configure_input() -> void:
	var bindings := {"prototype_left": [KEY_A, KEY_LEFT], "prototype_right": [KEY_D, KEY_RIGHT], "prototype_reset": [KEY_R]}
	for action in bindings:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key in bindings[action]:
			var event := InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(action, event)

func load_artwork() -> void:
	var decoded = JSON.parse_string(FileAccess.get_file_as_string(CONTRACT_PATH))
	if not decoded is Dictionary:
		push_error("Run prototype animation contract is missing or invalid.")
		return
	contract = decoded
	stride = float(contract.get("stride_px_per_cycle", 240.0))
	columns = int(contract.get("columns", 10))
	rows = int(contract.get("rows", 6))
	frame_count = contract.get("frames", []).size()
	var cell: Array = contract.get("frame_size", [256, 256])
	var pivot: Array = contract.get("feet_pivot", [128, 224])
	frame_size = Vector2(float(cell[0]), float(cell[1]))
	feet_pivot = Vector2(float(pivot[0]), float(pivot[1]))
	display_scale = float(contract.get("display_scale", 1.0))
	for path in [str(contract.get("texture", "")), IDLE_PATH, FAR_PATH, MID_PATH, PALM_PATH, FERN_PATH, GROUND_PATH]:
		textures[path] = load(path) if ResourceLoader.exists(path) else null
	for name in PART_NAMES:
		var path := PARTS_PATH + str(name) + ".png"
		textures[path] = load(path) if ResourceLoader.exists(path) else null

func reset_demo() -> void:
	manual_control = false
	demo_time = 0.0
	world_x = 0.0
	velocity_x = 0.0
	previous_velocity_x = 0.0
	camera_x = -HERO_SCREEN_X
	gait_distance = 0.0
	facing = 1.0
	running = false
	previous_world_x = world_x
	previous_camera_x = camera_x
	previous_gait_distance = gait_distance
	render_sample = sample_render(1.0)
	queue_redraw()

static func demo_axis(time: float) -> float:
	var t := fposmod(time, DEMO_DURATION)
	if t >= 0.6 and t < 6.4:
		return 1.0
	if t >= 7.1 and t < 10.8:
		return -1.0
	return 0.0

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("prototype_reset"):
		reset_demo()
	elif event.is_action_pressed("prototype_left") or event.is_action_pressed("prototype_right"):
		manual_control = true

func _physics_process(delta: float) -> void:
	var axis := Input.get_axis("prototype_left", "prototype_right") if manual_control else demo_axis(demo_time)
	advance_simulation(delta, axis)
	demo_time = fposmod(demo_time + delta, DEMO_DURATION)

func advance_simulation(delta: float, axis: float) -> void:
	previous_world_x = world_x
	previous_camera_x = camera_x
	previous_gait_distance = gait_distance
	previous_velocity_x = velocity_x
	var rate := BRAKING if is_zero_approx(axis) or velocity_x * axis < 0.0 else ACCELERATION
	velocity_x = move_toward(velocity_x, clampf(axis, -1.0, 1.0) * CRUISE_SPEED, rate * delta)
	world_x += velocity_x * delta
	camera_x = world_x - HERO_SCREEN_X
	running = absf(velocity_x) > IDLE_THRESHOLD
	if running:
		facing = signf(velocity_x)
	gait_distance += absf(world_x - previous_world_x)
	# Phase is continuous. Pose strength reaches a phase-independent idle at zero speed.

func sample_render(alpha: float) -> Dictionary:
	var blend := clampf(alpha, 0.0, 1.0)
	var x := lerpf(previous_world_x, world_x, blend)
	var camera := lerpf(previous_camera_x, camera_x, blend)
	var distance := lerpf(previous_gait_distance, gait_distance, blend)
	var velocity := lerpf(previous_velocity_x, velocity_x, blend)
	var phase := fposmod(distance / maxf(stride, 1.0), 1.0)
	var frame := mini(frame_count - 1, int(phase * frame_count)) if frame_count > 0 else 0
	var strength := smoothstep(0.0, 180.0, absf(velocity))
	var render_facing := signf(velocity) if absf(velocity) > 0.01 else facing
	return {"world_x": x, "camera_x": camera, "screen_x": x - camera, "distance": distance, "phase": phase, "frame": frame, "running": running, "facing": render_facing, "velocity": velocity, "strength": strength}

static func layer_offset(camera: float, ratio: float) -> float:
	return camera * ratio

static func mirrored_coordinate(position: float, width: float) -> float:
	var value := fposmod(position, width * 2.0)
	return value / width if value <= width else 2.0 - value / width

func _process(_delta: float) -> void:
	render_sample = sample_render(Engine.get_physics_interpolation_fraction())
	queue_redraw()

func _draw() -> void:
	if render_sample.is_empty():
		return
	var camera: float = render_sample.camera_x
	_draw_mirrored_strip(textures.get(FAR_PATH), Vector2(1536, 864), -72, camera * LAYER_RATIOS.far)
	_draw_mirrored_strip(textures.get(MID_PATH), Vector2(1536, 768), GROUND_Y - 768, camera * LAYER_RATIOS.middle)
	_draw_props(textures.get(PALM_PATH), Vector2(200, 300), 320, 1800, 60, camera * LAYER_RATIOS.near, Color(0.45, 0.65, 0.68, 0.62))
	draw_rect(Rect2(0, GROUND_Y + 5, VIEW_SIZE.x, VIEW_SIZE.y - GROUND_Y), Color("11222b"))
	_draw_mirrored_strip(textures.get(GROUND_PATH), Vector2(256, 128), GROUND_Y, camera)
	_draw_hero(render_sample)
	_draw_props(textures.get(FERN_PATH), Vector2(220, 165), 650, 850, 120, camera * LAYER_RATIOS.foreground, Color(0.42, 0.60, 0.59, 0.92))

func _draw_mirrored_strip(texture: Texture2D, size: Vector2, y: float, offset: float) -> void:
	if texture == null:
		return
	var first := floori(offset / size.x) - 1
	var count := ceili(VIEW_SIZE.x / size.x) + 3
	for i in range(first, first + count):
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
		var x := float(i) * period + origin - offset
		draw_texture_rect(texture, Rect2(Vector2(x, y), size), false, tint)

func _draw_hero(sample: Dictionary) -> void:
	var x_axis := Vector2(float(sample.facing) * display_scale, 0)
	var y_axis := Vector2(0, display_scale)
	_hero_transform = Transform2D(x_axis, y_axis, Vector2(sample.screen_x, GROUND_Y) - x_axis * feet_pivot.x - y_axis * feet_pivot.y)
	var phase: float = sample.phase
	var strength: float = sample.strength
	var pose := rig_pose(phase, strength)
	var hip: Vector2 = pose.hip
	var shoulder: Vector2 = pose.shoulder
	var squash: float = pose.squash
	var cyc := TAU * phase
	_draw_leg(hip, pose.far_foot, pose.far_angle * strength)
	_draw_arm(shoulder, cyc + PI, strength)
	var cape := _part("cape")
	if cape:
		_place(cape, Vector2(cape.get_width() * 0.88, cape.get_height() * 0.1), shoulder + Vector2(-4, -2), (73 + 5 * sin(cyc - 0.7) * strength) / cape.get_width(), (64 + 3 * cos(cyc - 0.8) * strength) / cape.get_height(), -0.12 + 0.08 * sin(cyc - 0.9) * strength)
	_draw_leg(hip, pose.near_foot, pose.near_angle * strength)
	_bone("torso", shoulder, hip, 34 * (1 + squash))
	var collar := _part("collar")
	if collar:
		_place(collar, Vector2(169, 59), shoulder + Vector2(0, 3), 25.0 / collar.get_width(), 10.0 / collar.get_height(), 0.08)
	var head := _part("head")
	if head:
		_place(head, Vector2(231, 301), shoulder + Vector2(1, -3), 66.0 / head.get_width() * (1 + squash * 0.25), 65.0 / head.get_height() * (1 - squash * 0.25), 0.02 * sin(cyc - 0.3) * strength)
	_draw_arm(shoulder, cyc, strength)
	draw_set_transform(Vector2.ZERO)

static func foot_path(phase: float) -> Dictionary:
	var p := fposmod(phase, 1.0)
	const CONTACT := 0.36
	const REACH := 240.0 * CONTACT / 2.0
	if p < CONTACT:
		return {"position": Vector2(REACH - 240.0 * p, 213.6), "angle": 0.0}
	var q := (p - CONTACT) / (1.0 - CONTACT)
	var m := -240.0 * (1.0 - CONTACT)
	var x := (2 * q * q * q - 3 * q * q + 1) * -REACH + (q * q * q - 2 * q * q + q) * m
	x += (-2 * q * q * q + 3 * q * q) * REACH + (q * q * q - q * q) * m
	return {"position": Vector2(x, 213.6 - 44.0 * pow(sin(PI * q), 2)), "angle": -0.5 * sin(TAU * q)}

static func rig_pose(phase: float, strength: float) -> Dictionary:
	var cyc := TAU * phase
	var bob := 4.0 * sin(2 * cyc - 0.4) * strength
	var squash := 0.045 * cos(2 * cyc - 0.6) * strength
	var hip := Vector2(128, 130 + 20 * strength + bob)
	var shoulder := hip + Vector2(9 * strength, -43 * (1 - squash))
	var near := foot_path(phase)
	var far := foot_path(phase + 0.5)
	var near_foot := Vector2(near.position.x * strength + hip.x + 5 * (1 - strength), 213.6 + (near.position.y - 213.6) * strength)
	var far_foot := Vector2(far.position.x * strength + hip.x - 5 * (1 - strength), 213.6 + (far.position.y - 213.6) * strength)
	return {"hip": hip, "shoulder": shoulder, "squash": squash, "near_foot": near_foot, "far_foot": far_foot, "near_angle": near.angle, "far_angle": far.angle}

static func knee_position(hip: Vector2, ankle: Vector2) -> Vector2:
	var delta := ankle - hip
	var distance := minf(delta.length(), 90.99)
	var unit := delta / maxf(delta.length(), 0.01)
	var along := (46.0 * 46.0 - 45.0 * 45.0 + distance * distance) / (2 * maxf(distance, 0.01))
	var height := sqrt(maxf(0.0, 46.0 * 46.0 - along * along))
	return hip + unit * along + Vector2(unit.y, -unit.x) * height

func _part(name: String) -> Texture2D:
	return textures.get(PARTS_PATH + name + ".png")

func _draw_leg(hip: Vector2, foot: Vector2, angle: float) -> void:
	var knee := knee_position(hip, foot)
	_bone("thigh", hip, knee, 19)
	_bone("shin", knee, foot, 14)
	var boot := _part("boot")
	if boot:
		_place(boot, Vector2(51, 34), foot, 28.0 / boot.get_width(), 15.0 / boot.get_height(), angle)

func _draw_arm(shoulder: Vector2, cycle: float, strength: float) -> void:
	var swing := -0.95 * cos(cycle) * strength
	var elbow := shoulder + Vector2(22 * sin(swing), 25 * cos(swing))
	var wrist := elbow + Vector2(26 * sin(swing + 1.35 * strength), 26 * cos(swing + 1.35 * strength))
	_bone("upper_arm", shoulder, elbow, 13)
	_bone("forearm", elbow, wrist, 12)

func _place(texture: Texture2D, source_anchor: Vector2, target_anchor: Vector2, sx: float, sy: float, angle: float) -> void:
	var matrix := Transform2D(Vector2(cos(angle), sin(angle)) * sx, Vector2(-sin(angle), cos(angle)) * sy, Vector2.ZERO)
	matrix.origin = target_anchor - matrix.basis_xform(source_anchor)
	draw_set_transform_matrix(_hero_transform * matrix)
	draw_texture(texture, Vector2.ZERO)

func _bone(name: String, start: Vector2, end: Vector2, width: float) -> void:
	var texture := _part(name)
	if texture == null:
		return
	var matrix := bone_transform(name, start, end, width, texture.get_width())
	draw_set_transform_matrix(_hero_transform * matrix)
	var region := Rect2(0, 0, texture.get_width(), 237 if name == "shin" else texture.get_height())
	draw_texture_rect_region(texture, region, region)

static func bone_transform(name: String, start: Vector2, end: Vector2, width: float, texture_width: float) -> Transform2D:
	var anchors: Array = BONE_ANCHORS[name]
	var source_delta: Vector2 = anchors[1] - anchors[0]
	var source_axis := source_delta.normalized()
	var target_delta := end - start
	var target_axis := target_delta.normalized()
	var source_basis := Transform2D(Vector2(source_axis.y, -source_axis.x), source_axis, Vector2.ZERO)
	var target_basis := Transform2D(Vector2(target_axis.y, -target_axis.x), target_axis, Vector2.ZERO)
	var scale_basis := Transform2D(Vector2(width / texture_width, 0), Vector2(0, target_delta.length() / source_delta.length()), Vector2.ZERO)
	var matrix := target_basis * scale_basis * source_basis.affine_inverse()
	matrix.origin = start - matrix.basis_xform(anchors[0])
	return matrix
