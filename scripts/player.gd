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
const ANIMATIONS := {
	"idle": {"frames": [0, 1], "fps": 3.0, "loop": true},
	"run": {"frames": [2, 3, 4, 5, 6, 7, 8, 9], "fps": 14.0, "loop": true},
	"jump": {"frames": [10], "fps": 1.0, "loop": false},
	"fall": {"frames": [11], "fps": 1.0, "loop": false},
	"land": {"frames": [12], "fps": 8.0, "loop": false},
	"double_jump": {"frames": [13], "fps": 1.0, "loop": false},
	"dash": {"frames": [14], "fps": 1.0, "loop": false},
	"attack": {"frames": [15, 16, 17], "fps": 15.0, "loop": false},
	"hurt": {"frames": [18], "fps": 1.0, "loop": false},
	"victory": {"frames": [19, 20, 21], "fps": 3.0, "loop": true}
}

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
var _animation_clock := 0.0
var _animation_rate := 1.0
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
	_sprite.position = Vector2(0, -40.8)
	_sprite.scale = Vector2.ONE * 0.51
	_sprite.hframes = 6
	_sprite.vframes = 4
	add_child(_sprite)
	refresh_artwork()
	if checkpoint == Vector2.ZERO:
		checkpoint = global_position

func refresh_artwork() -> void:
	if _sprite != null and ResourceLoader.exists("res://assets/art/v2/hero_sheet.png"):
		_sprite.texture = load("res://assets/art/v2/hero_sheet.png")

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
	if absf(axis) > 0.15 and dash_remaining <= 0.0:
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
	if not ANIMATIONS.has(state):
		return
	if animation_state != state:
		animation_state = state
		_animation_clock = 0.0

func _update_animation(delta: float) -> void:
	var state := "idle"
	if not enabled and ANIMATIONS.has(presentation_animation):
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
	elif land_pose_remaining > 0.0:
		state = "land"
	elif enabled and absf(velocity.x) > 35.0:
		state = "run"
	set_animation(state)
	# Ease cadence with speed while preserving the artist's poses and feet pivot.
	# Scripted finale movement has zero physics velocity, so it keeps normal cadence.
	var target_rate := clampf(absf(velocity.x) / RUN_SPEED, 0.55, 1.0) if state == "run" and enabled else 1.0
	_animation_rate = move_toward(_animation_rate, target_rate, delta * 5.0)
	_animation_clock += delta * _animation_rate
	if _sprite == null:
		return
	var animation: Dictionary = ANIMATIONS[animation_state]
	var frames: Array = animation.frames
	var frame_index := int(_animation_clock * float(animation.fps))
	if bool(animation.loop):
		frame_index %= frames.size()
	else:
		frame_index = mini(frame_index, frames.size() - 1)
	_sprite.frame = int(frames[frame_index])
	_sprite.flip_h = facing < 0.0
	_sprite.modulate.a = 0.48 if invulnerability_remaining > 0.0 and int(invulnerability_remaining * 14.0) % 2 == 0 else 1.0
