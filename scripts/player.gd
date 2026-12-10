extends CharacterBody2D

signal attack_requested(origin: Vector2, direction: float)
signal damaged
signal landed
signal effect_requested(kind: String, position: Vector2)

const RUN_SPEED := 350.0
const GROUND_ACCEL := 2400.0
const AIR_ACCEL := 1650.0
const GROUND_BRAKE := 2850.0
const GRAVITY := 1750.0
const FALL_GRAVITY := 2150.0
const JUMP_SPEED := 730.0
const SECOND_JUMP_SPEED := 650.0
const MAX_FALL_SPEED := 1000.0
const COYOTE_TIME := 0.12
const BUFFER_TIME := 0.14
const DASH_SPEED := 830.0
const DASH_DURATION := 0.16
const DASH_COOLDOWN := 0.42
const ATTACK_COOLDOWN := 0.30
const INVULNERABILITY := 1.35
const RUN_ENTER_SPEED := 28.0
const RUN_EXIT_SPEED := 14.0
const BASE_ANIMATION_CONTRACT := "res://assets/art/v2/animations.json"
const RUN_ANIMATION_CONTRACT := "res://assets/art/v3/animations.json"

var enabled := true
var facing := 1.0
var health := 3
var checkpoint := Vector2.ZERO
var kill_y := 950.0
var animation_state := "idle"
var jumps_used := 0
var dash_available := true
var coyote_remaining := 0.0
var jump_buffer_remaining := 0.0
var dash_remaining := 0.0
var dash_cooldown_remaining := 0.0
var invulnerability_remaining := 0.0
var attack_cooldown_remaining := 0.0
var attack_pose_remaining := 0.0
var hurt_pose_remaining := 0.0
var land_pose_remaining := 0.0
var double_pose_remaining := 0.0
var victory := false
## Allows a scripted, input-disabled sequence to keep its authored animation.
var presentation_animation := ""
var presentation_speed := RUN_SPEED
var animation_contract: Dictionary = {}
var animations: Dictionary = {}
var animation_contract_path := ""
var _animation_clock := 0.0
var _run_phase := 0.0
var _locomotion_running := false
var _last_animation_position := Vector2.ZERO
var _has_animation_position := false
var _animation_textures: Dictionary = {}
var _dash_direction := 1.0
var _trail_clock := 0.0
var _sprite: Sprite2D

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	floor_snap_length = 8.0
	platform_floor_layers = 1
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(28, 66)
	collider.shape = shape
	collider.position = Vector2(0, -33)
	add_child(collider)
	_sprite = Sprite2D.new()
	_sprite.name = "HeroArtwork"
	add_child(_sprite)
	refresh_artwork()
	if checkpoint == Vector2.ZERO:
		checkpoint = global_position

func refresh_artwork() -> void:
	animation_contract_path = RUN_ANIMATION_CONTRACT if FileAccess.file_exists(RUN_ANIMATION_CONTRACT) else BASE_ANIMATION_CONTRACT
	animation_contract = _read_animation_contract(animation_contract_path)
	animations = animation_contract.get("animations", {})
	_animation_textures.clear()
	_configure_sprite(animation_state)

func _read_animation_contract(path: String, depth: int = 0) -> Dictionary:
	if depth > 3 or not FileAccess.file_exists(path):
		push_error("Missing or circular animation contract: " + path)
		return {}
	var decoded = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not decoded is Dictionary:
		push_error("Invalid animation contract: " + path)
		return {}
	var result: Dictionary = {}
	if decoded.has("base"):
		result = _read_animation_contract(str(decoded.base), depth + 1)
	for key in decoded:
		if key == "animations":
			var merged: Dictionary = result.get("animations", {}).duplicate(true)
			for state in decoded.animations:
				var definition: Dictionary = merged.get(state, {}).duplicate(true)
				definition.merge(decoded.animations[state], true)
				merged[state] = definition
			result.animations = merged
		elif key != "base":
			result[key] = decoded[key]
	return result

func _configure_sprite(state: String) -> void:
	if _sprite == null or not animations.has(state):
		return
	var definition: Dictionary = animations[state]
	var texture_path := str(definition.get("texture", animation_contract.get("texture", "")))
	if not _animation_textures.has(texture_path):
		_animation_textures[texture_path] = load(texture_path) if ResourceLoader.exists(texture_path) else null
	_sprite.frame = 0
	_sprite.texture = _animation_textures[texture_path]
	_sprite.hframes = int(definition.get("columns", animation_contract.get("columns", 1)))
	_sprite.vframes = int(definition.get("rows", animation_contract.get("rows", 1)))
	var cell: Array = definition.get("frame_size", animation_contract.get("frame_size", [192, 192]))
	var pivot: Array = definition.get("feet_pivot", animation_contract.get("feet_pivot", [96, 176]))
	var display_scale := float(definition.get("display_scale", animation_contract.get("display_scale", 0.51)))
	_sprite.scale = Vector2.ONE * display_scale
	_sprite.position = (Vector2(float(cell[0]), float(cell[1])) * 0.5 - Vector2(float(pivot[0]), float(pivot[1]))) * display_scale

func _physics_process(delta: float) -> void:
	if not enabled:
		velocity = Vector2.ZERO
		_update_animation(delta)
		return
	var was_grounded := is_on_floor()
	_tick_timers(delta)
	if was_grounded:
		coyote_remaining = COYOTE_TIME
		jumps_used = 0
		dash_available = true
	else:
		coyote_remaining = maxf(0.0, coyote_remaining - delta)
		if coyote_remaining <= 0.0 and jumps_used == 0:
			jumps_used = 1
	if Input.is_action_just_pressed("jump"):
		jump_buffer_remaining = BUFFER_TIME
	var axis := Input.get_axis("move_left", "move_right")
	# InputMap already applies the controller deadzone; a second large threshold
	# would let slow analog movement travel opposite the remembered attack facing.
	if absf(axis) > 0.01 and dash_remaining <= 0.0:
		facing = signf(axis)
	if Input.is_action_just_pressed("attack") and attack_cooldown_remaining <= 0.0:
		attack_cooldown_remaining = ATTACK_COOLDOWN
		attack_pose_remaining = 0.22
		attack_requested.emit(global_position + Vector2(facing * 25.0, -35.0), facing)
		effect_requested.emit("attack", global_position + Vector2(facing * 52.0, -35.0))
	if Input.is_action_just_pressed("dash") and dash_available and dash_cooldown_remaining <= 0.0 and hurt_pose_remaining <= 0.0:
		dash_remaining = DASH_DURATION
		dash_cooldown_remaining = DASH_COOLDOWN
		dash_available = false
		_dash_direction = facing
		effect_requested.emit("dash", global_position + Vector2(0, -30))
	if jump_buffer_remaining > 0.0 and dash_remaining <= 0.0:
		if was_grounded or coyote_remaining > 0.0:
			_jump(false)
		elif jumps_used < 2:
			_jump(true)
	if Input.is_action_just_released("jump") and velocity.y < -260.0:
		velocity.y *= 0.48
	if dash_remaining > 0.0:
		velocity = Vector2(_dash_direction * DASH_SPEED, 0)
		_trail_clock -= delta
		if _trail_clock <= 0.0:
			_trail_clock = 0.035
			effect_requested.emit("trail", global_position + Vector2(0, -28))
	else:
		if hurt_pose_remaining <= 0.12:
			var acceleration := GROUND_ACCEL if was_grounded else AIR_ACCEL
			if was_grounded and absf(axis) < 0.15:
				acceleration = GROUND_BRAKE
			velocity.x = move_toward(velocity.x, axis * RUN_SPEED, acceleration * delta)
		var gravity := FALL_GRAVITY if velocity.y >= 0.0 else GRAVITY
		velocity.y = minf(velocity.y + gravity * delta, MAX_FALL_SPEED)
	move_and_slide()
	if is_on_floor() and not was_grounded:
		land_pose_remaining = 0.10
		jumps_used = 0
		dash_available = true
		landed.emit()
		effect_requested.emit("land", global_position)
		# Buffered input survives a second-jump landing, firing on the next tick.
	if global_position.y > kill_y:
		respawn()
	_update_animation(delta)

func _tick_timers(delta: float) -> void:
	jump_buffer_remaining = maxf(0.0, jump_buffer_remaining - delta)
	dash_remaining = maxf(0.0, dash_remaining - delta)
	dash_cooldown_remaining = maxf(0.0, dash_cooldown_remaining - delta)
	invulnerability_remaining = maxf(0.0, invulnerability_remaining - delta)
	attack_cooldown_remaining = maxf(0.0, attack_cooldown_remaining - delta)
	attack_pose_remaining = maxf(0.0, attack_pose_remaining - delta)
	hurt_pose_remaining = maxf(0.0, hurt_pose_remaining - delta)
	land_pose_remaining = maxf(0.0, land_pose_remaining - delta)
	double_pose_remaining = maxf(0.0, double_pose_remaining - delta)

func _jump(second: bool) -> void:
	velocity.y = -SECOND_JUMP_SPEED if second else -JUMP_SPEED
	jumps_used = 2 if second else 1
	coyote_remaining = 0.0
	jump_buffer_remaining = 0.0
	land_pose_remaining = 0.0
	if second:
		double_pose_remaining = 0.18
		effect_requested.emit("double_jump", global_position)
	else:
		effect_requested.emit("jump", global_position)

func take_hit(from_x: float) -> void:
	if not enabled or invulnerability_remaining > 0.0 or dash_remaining > 0.0:
		return
	health -= 1
	invulnerability_remaining = INVULNERABILITY
	hurt_pose_remaining = 0.28
	var away := signf(global_position.x - from_x)
	if away == 0.0:
		away = -facing
	velocity = Vector2(away * 250.0, -280.0)
	damaged.emit()
	effect_requested.emit("hurt", global_position + Vector2(0, -35))
	if health <= 0:
		respawn()

func respawn() -> void:
	global_position = checkpoint
	reset_physics_interpolation()
	_last_animation_position = global_position
	_has_animation_position = true
	_run_phase = 0.0
	_locomotion_running = false
	velocity = Vector2.ZERO
	health = 3
	jumps_used = 0
	coyote_remaining = 0.0
	jump_buffer_remaining = 0.0
	dash_remaining = 0.0
	dash_cooldown_remaining = 0.0
	dash_available = true
	invulnerability_remaining = INVULNERABILITY
	hurt_pose_remaining = 0.0
	attack_pose_remaining = 0.0
	double_pose_remaining = 0.0
	effect_requested.emit("respawn", global_position + Vector2(0, -25))

func set_animation(state: String) -> void:
	if not animations.has(state):
		return
	if animation_state != state:
		animation_state = state
		_animation_clock = 0.0
		_configure_sprite(state)

func _update_animation(delta: float) -> void:
	var displacement := global_position.x - _last_animation_position.x if _has_animation_position else 0.0
	_last_animation_position = global_position
	_has_animation_position = true
	var horizontal_speed := absf(velocity.x)
	if enabled and is_on_floor():
		_locomotion_running = horizontal_speed > (RUN_EXIT_SPEED if _locomotion_running else RUN_ENTER_SPEED)
	else:
		_locomotion_running = false
	var stride := maxf(1.0, float(animations.get("run", {}).get("stride_px_per_cycle", 200.0)))
	if not enabled and presentation_animation == "run":
		# Scripted movement is still measured, so a paused cinematic never walks in place.
		_run_phase = fposmod(_run_phase + minf(absf(displacement), absf(presentation_speed) * delta) / stride, 1.0)
	elif enabled and is_on_floor() and _locomotion_running:
		# Subtract the platform carry distance: gait follows travel over its surface.
		var surface_distance := absf(displacement - get_platform_velocity().x * delta)
		_run_phase = fposmod(_run_phase + surface_distance / stride, 1.0)
	elif enabled and is_on_floor() and horizontal_speed < 0.5:
		_run_phase = 0.0
	var state := "idle"
	if not enabled and animations.has(presentation_animation):
		state = presentation_animation
	elif victory:
		state = "victory"
	elif hurt_pose_remaining > 0.0:
		state = "hurt"
	elif dash_remaining > 0.0:
		state = "dash"
	elif attack_pose_remaining > 0.0:
		state = "attack"
	elif double_pose_remaining > 0.0:
		state = "double_jump"
	elif enabled and not is_on_floor():
		state = "jump" if velocity.y < 0.0 else "fall"
	elif land_pose_remaining > 0.0 and not _locomotion_running:
		state = "land"
	elif _locomotion_running:
		state = "run"
	set_animation(state)
	# Timed poses never inherit a previous run's playback rate.
	_animation_clock += delta
	if _sprite == null or not animations.has(animation_state):
		return
	var animation: Dictionary = animations[animation_state]
	var frames: Array = animation.frames
	var frame_index := int(_run_phase * frames.size()) if animation_state == "run" else int(_animation_clock * float(animation.fps))
	if bool(animation.loop):
		frame_index %= frames.size()
	else:
		frame_index = mini(frame_index, frames.size() - 1)
	_sprite.frame = int(frames[frame_index])
	# Combat aim remains immediate; running art changes facing with actual travel.
	_sprite.flip_h = velocity.x < 0.0 if animation_state == "run" and enabled and horizontal_speed > 0.5 else facing < 0.0
	_sprite.modulate.a = 0.48 if invulnerability_remaining > 0.0 and int(invulnerability_remaining * 14.0) % 2 == 0 else 1.0
