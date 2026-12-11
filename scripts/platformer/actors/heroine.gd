extends CharacterBody2D
## The heroine: run, variable jump, water sword, water dash and water leap.
##
## Feet are the local origin. Movement, collision and hit windows run per physics tick in
## seconds. The drawing animator only receives a state name and the distance travelled, so the
## twelve-drawings-per-second art never changes how the body moves. The sword's hit window and
## cancel point are read from the animation contract so they always match the drawings.
##
## Techniques (variable jump, coyote time, input buffering, apex hang, single air dash) follow
## common platformer practice; see docs/platformer/CONTROLLER_REFERENCES.md. No code is copied.

signal health_changed(current: int, maximum: int)
## Visual/audio cue at a world position: jump, land, footstep, slash, hit, dash, dash_end, leap,
## hurt, vanish, respawn, restore_touch.
signal fx_requested(kind: String, position: Vector2, direction: float)
signal respawned
signal died

# Ground movement (px, px/s, px/s²).
const RUN_SPEED := 300.0
const GROUND_ACCEL := 2600.0
const GROUND_DECEL := 3200.0
const TURN_ACCEL := 4400.0
const AIR_ACCEL := 1900.0
const AIR_DECEL := 1100.0
# Jump: full hold ≈150 px apex, a tap ≈45 px.
const GRAVITY_UP := 1800.0
const GRAVITY_FALL := 2500.0
const APEX_HANG_SPEED := 70.0
const APEX_GRAVITY_SCALE := 0.55
const JUMP_VELOCITY := 735.0
const JUMP_CUT_VELOCITY := 360.0
const MAX_FALL_SPEED := 900.0
const FAST_FALL_SPEED := 1250.0     # holding down in the air
const FAST_FALL_GRAVITY_SCALE := 1.35
const DROP_THROUGH_TIME := 0.22     # one-way collision is ignored this long after down + jump
const COYOTE_TIME := 0.10
## Seconds a press is remembered. Buffers do not drain while a swing blocks the action.
const BUFFER_TIME := {"jump": 0.12, "attack": 0.15, "dash": 0.10, "leap": 0.10}
# Water dash: brief horizontal burst, one per airtime.
const DASH_SPEED := 950.0
const DASH_TIME := 0.20
const DASH_COOLDOWN := 0.30
# Water leap: fixed upward burst ≈310 px, one per airtime.
const LEAP_VELOCITY := 1060.0
# Combat and damage.
const PLANTED_SWING_SPEED := 0.35
const MAX_HEALTH := 3
const INVULNERABLE_TIME := 1.0
const HURT_STUN := 0.25
const RESPAWN_DELAY := 0.45
const HAZARD_RETURN_DELAY := 0.30
const KNOCKBACK := Vector2(240.0, -300.0)
const RUN_ENTER_SPEED := 24.0
const RUN_EXIT_SPEED := 10.0
const BODY_SIZE := Vector2(28, 72)
const SWORD_REACH := Vector2(78, 56)
const SWORD_CENTER := Vector2(44, -38)
const ACTIONS := ["jump", "attack", "dash", "leap"]
const EPSILON := 0.000001

var has_sword := false
var has_dash := false
var has_leap := false
var enabled := true
var facing := 1.0
var health := MAX_HEALTH
var checkpoint := Vector2.ZERO
var kill_y := 1000.0
## Optional deterministic input for tests and trace capture: {"axis":float, "jump":bool, ...}.
var scripted_input: Variant = null
var _ignore_ticks := 0        # after a menu closes: presses are ignored for these physics ticks
var _suppressed := {}         # actions still held from the menu: ignored until released

var grounded := false
var coyote_remaining := 0.0
var buffers := {"jump": 0.0, "attack": 0.0, "dash": 0.0, "leap": 0.0}
var jump_cut_allowed := false
var dash_remaining := 0.0
var dash_cooldown_remaining := 0.0
var dash_direction := 1.0
var air_dash_used := false
var leap_used := false
var leap_rising := false
var drop_remaining := 0.0
var attack_time := -1.0
var hurt_remaining := 0.0
var invulnerable_remaining := 0.0
var respawn_remaining := 0.0
var respawn_duration := RESPAWN_DELAY
var land_remaining := 0.0
var cinematic_clip := ""
var anim_state := "idle"
var running := false

# Attack timeline in seconds, derived from the animation contract at load.
var attack_active_start := 0.0
var attack_active_end := 0.0
var attack_cancel_time := 0.0
var attack_duration := 0.0

var animator: Sprite2D
var _struck: Array[Node] = []
var _attack_grounded := false
var _prev_held := {}
var _last_x := 0.0
var _respawn_target := Vector2.ZERO
var _safe_history: Array[Vector2] = []

func _ready() -> void:
	collision_layer = PhysicsLayers.HEROINE
	collision_mask = PhysicsLayers.SOLID | PhysicsLayers.ONE_WAY
	floor_snap_length = 10.0
	floor_max_angle = deg_to_rad(50.0)
	var collider := CollisionShape2D.new()
	collider.name = "Body"
	var shape := RectangleShape2D.new()
	shape.size = BODY_SIZE
	collider.shape = shape
	collider.position = Vector2(0, -BODY_SIZE.y * 0.5)
	add_child(collider)
	animator = AssetLibrary.make_animator("heroine")
	animator.name = "Drawing"
	add_child(animator)
	animator.animation_event.connect(_on_animation_event)
	_derive_attack_timeline()
	animator.play("idle")
	if checkpoint == Vector2.ZERO:
		checkpoint = global_position
	_last_x = global_position.x

func set_abilities(names: Array) -> void:
	has_sword = names.has("sword")
	has_dash = names.has("dash")
	has_leap = names.has("leap")

func grant(ability: String) -> void:
	set("has_" + ability, true)

func _derive_attack_timeline() -> void:
	var active: Array = animator.gameplay_value("attack", "active_frames", [1, 2])
	attack_active_start = animator.frame_start_time("attack", int(active[0]))
	attack_active_end = animator.frame_start_time("attack", int(active[active.size() - 1]) + 1)
	attack_cancel_time = animator.frame_start_time("attack", int(animator.gameplay_value("attack", "cancel_frame", 3)))
	attack_duration = animator.clip_duration("attack")

# --- Input ---------------------------------------------------------------------------------

func _read_input() -> Dictionary:
	var held := {}
	var pressed := {}
	var axis := 0.0
	if scripted_input is Dictionary:
		axis = clampf(float(scripted_input.get("axis", 0.0)), -1.0, 1.0)
		held.down = bool(scripted_input.get("down", false))
		for action in ACTIONS:
			held[action] = bool(scripted_input.get(action, false))
			pressed[action] = held[action] and not bool(_prev_held.get(action, false))
	else:
		axis = Input.get_axis("move_left", "move_right")
		held.down = InputMap.has_action("move_down") and Input.is_action_pressed("move_down")
		for action in ACTIONS:
			held[action] = InputMap.has_action(action) and Input.is_action_pressed(action)
			# just_pressed also catches a tap shorter than one physics tick.
			pressed[action] = InputMap.has_action(action) and (Input.is_action_just_pressed(action) or (held[action] and not bool(_prev_held.get(action, false))))
		_filter_menu_presses(held, pressed)
	_prev_held = held
	return {"axis": axis, "held": held, "pressed": pressed}

## Call when a menu closes: the button that closed it (B is also Dash, A is also Jump) must not
## act in the game. Buttons held now are ignored until released; new presses wait two ticks.
func ignore_menu_presses() -> void:
	_ignore_ticks = 2
	for action in ACTIONS:
		if InputMap.has_action(action) and Input.is_action_pressed(action):
			_suppressed[action] = true

func _filter_menu_presses(held: Dictionary, pressed: Dictionary) -> void:
	if _ignore_ticks > 0:
		_ignore_ticks -= 1
		for action in ACTIONS:
			pressed[action] = false
			if held[action]:
				_suppressed[action] = true
	for action in _suppressed.keys():
		if held[action]:
			held[action] = false
			pressed[action] = false
		else:
			_suppressed.erase(action)

# --- Simulation ----------------------------------------------------------------------------

func _physics_process(delta: float) -> void:
	var input := _read_input()
	if respawn_remaining > 0.0:
		_tick_respawn(delta)
		return
	_tick_timers(delta)
	_advance_attack_clock(delta)
	var was_grounded := is_on_floor()
	grounded = was_grounded
	if was_grounded:
		coyote_remaining = COYOTE_TIME
		air_dash_used = false
		leap_used = false
	else:
		coyote_remaining = maxf(0.0, coyote_remaining - delta)
	var controllable := enabled and hurt_remaining <= 0.0
	var axis: float = input.axis if controllable else 0.0
	var held: Dictionary = input.held if enabled else {}
	if controllable:
		for action in ACTIONS:
			if input.pressed[action]:
				buffers[action] = BUFFER_TIME[action]
	var attacking := attack_time >= 0.0
	var free := not attacking or attack_time + EPSILON >= attack_cancel_time
	if absf(axis) > 0.01 and dash_remaining <= 0.0 and free:
		facing = signf(axis)
	# Buffered presses wait (rather than fire) through hurt stun; they are cleared on damage.
	if controllable and dash_remaining <= 0.0 and free:
		if buffers.attack > 0.0 and has_sword:
			_start_attack(was_grounded)
		elif buffers.dash > 0.0 and has_dash and dash_cooldown_remaining <= 0.0 and (was_grounded or not air_dash_used):
			_start_dash(axis)
		elif buffers.leap > 0.0 and has_leap and not leap_used:
			_start_leap()
		if buffers.jump > 0.0 and dash_remaining <= 0.0 and was_grounded and held.get("down", false) and _on_one_way():
			_start_drop()
		elif buffers.jump > 0.0 and dash_remaining <= 0.0 and (was_grounded or coyote_remaining > 0.0):
			_start_jump()
	attacking = attack_time >= 0.0
	if dash_remaining > 0.0:
		velocity = Vector2(dash_direction * DASH_SPEED, 0.0)
	else:
		_horizontal(axis, was_grounded, attacking and _attack_grounded, delta)
		if jump_cut_allowed and velocity.y < -JUMP_CUT_VELOCITY and not held.get("jump", false):
			velocity.y = -JUMP_CUT_VELOCITY
			jump_cut_allowed = false
		var gravity := GRAVITY_UP if velocity.y < 0.0 else GRAVITY_FALL
		if absf(velocity.y) < APEX_HANG_SPEED and (held.get("jump", false) or leap_rising):
			gravity *= APEX_GRAVITY_SCALE
		var fast_fall: bool = held.get("down", false) and velocity.y > 0.0 and not was_grounded
		if fast_fall:
			gravity *= FAST_FALL_GRAVITY_SCALE
		velocity.y = minf(velocity.y + gravity * delta, FAST_FALL_SPEED if fast_fall else MAX_FALL_SPEED)
	move_and_slide()
	grounded = is_on_floor()
	if dash_remaining > 0.0:
		_tick_dash(delta)
	if velocity.y >= 0.0:
		jump_cut_allowed = false
		leap_rising = false
	if grounded and not was_grounded:
		land_remaining = animator.clip_duration("land")
		air_dash_used = false
		leap_used = false
		fx_requested.emit("land", global_position, facing)
	if grounded:
		_record_safe_ground()
	if attack_time >= 0.0:
		_resolve_sword_hits()
	if global_position.y > kill_y:
		fall_out()
	_animate(delta)

func _horizontal(axis: float, on_floor: bool, planted: bool, delta: float) -> void:
	var target := axis * RUN_SPEED
	if planted and on_floor:
		target *= PLANTED_SWING_SPEED
	var rate: float
	if absf(axis) < 0.01:
		rate = GROUND_DECEL if on_floor else AIR_DECEL
	elif on_floor and signf(target) != signf(velocity.x) and absf(velocity.x) > 1.0:
		rate = TURN_ACCEL
	else:
		rate = GROUND_ACCEL if on_floor else AIR_ACCEL
	velocity.x = move_toward(velocity.x, target, rate * delta)

func _tick_timers(delta: float) -> void:
	# A swing in progress holds queued actions until its cancel point instead of dropping them.
	var holding := attack_time >= 0.0 and attack_time + EPSILON < attack_cancel_time
	for action in ACTIONS:
		if not holding or action == "attack":
			buffers[action] = maxf(0.0, buffers[action] - delta)
	dash_cooldown_remaining = maxf(0.0, dash_cooldown_remaining - delta)
	hurt_remaining = maxf(0.0, hurt_remaining - delta)
	invulnerable_remaining = maxf(0.0, invulnerable_remaining - delta)
	land_remaining = maxf(0.0, land_remaining - delta)
	if drop_remaining > 0.0:
		drop_remaining = maxf(0.0, drop_remaining - delta)
		if drop_remaining == 0.0:
			set_collision_mask_value(PhysicsLayers.ONE_WAY_NUMBER, true)

func _tick_dash(delta: float) -> void:
	if not grounded:
		air_dash_used = true  # a ground dash that runs off a ledge spends the air dash
	dash_remaining -= delta
	if is_on_wall():
		dash_remaining = 0.0  # no hovering against a wall
	if dash_remaining <= 0.0:
		dash_remaining = 0.0
		velocity.x = dash_direction * RUN_SPEED if not is_on_wall() else 0.0
		fx_requested.emit("dash_end", global_position + Vector2(0, -36), dash_direction)

## True when the floor she stands on is a one-way ledge or moving slab.
func _on_one_way() -> bool:
	for i in get_slide_collision_count():
		var collision := get_slide_collision(i)
		if collision.get_normal().y < -0.5:
			var body := collision.get_collider() as CollisionObject2D
			if body and body.collision_layer & PhysicsLayers.ONE_WAY:
				return true
	return false

## Down + jump on a one-way ledge: fall through it.
func _start_drop() -> void:
	buffers.jump = 0.0
	coyote_remaining = 0.0
	drop_remaining = DROP_THROUGH_TIME
	set_collision_mask_value(PhysicsLayers.ONE_WAY_NUMBER, false)
	position.y += 2.0
	velocity.y = maxf(velocity.y, 120.0)

func _start_jump() -> void:
	velocity.y = -JUMP_VELOCITY
	buffers.jump = 0.0
	coyote_remaining = 0.0
	jump_cut_allowed = true
	land_remaining = 0.0
	fx_requested.emit("jump", global_position, facing)

func _start_dash(axis: float) -> void:
	buffers.dash = 0.0
	dash_direction = signf(axis) if absf(axis) > 0.01 else facing
	facing = dash_direction
	dash_remaining = DASH_TIME
	dash_cooldown_remaining = DASH_TIME + DASH_COOLDOWN
	if not is_on_floor():
		air_dash_used = true
	attack_time = -1.0
	jump_cut_allowed = false
	velocity = Vector2(dash_direction * DASH_SPEED, 0.0)

func _start_leap() -> void:
	buffers.leap = 0.0
	buffers.jump = 0.0
	leap_used = true
	leap_rising = true
	jump_cut_allowed = false
	coyote_remaining = 0.0
	attack_time = -1.0
	velocity.y = -LEAP_VELOCITY

func _start_attack(on_floor: bool) -> void:
	buffers.attack = 0.0
	# The tick that starts the swing is time zero, as it is for the anticipation drawing; the
	# swing clock advances at the start of each following tick.
	attack_time = 0.0
	_attack_grounded = on_floor
	_struck.clear()
	animator.play("attack", true)

func _advance_attack_clock(delta: float) -> void:
	if attack_time < 0.0:
		return
	attack_time += delta
	if attack_time + EPSILON >= attack_duration:
		attack_time = -1.0

func _resolve_sword_hits() -> void:
	if not is_attack_active():
		return
	var reach := sword_rect()
	for target in get_tree().get_nodes_in_group("sword_target"):
		if target in _struck or not target.has_method("hurtbox"):
			continue
		if reach.intersects(target.hurtbox()):
			_struck.append(target)
			if target.take_sword_hit(global_position.x, facing):
				fx_requested.emit("hit", target.hurtbox().get_center(), facing)

func sword_rect() -> Rect2:
	var center := global_position + Vector2(SWORD_CENTER.x * facing, SWORD_CENTER.y)
	return Rect2(center - SWORD_REACH * 0.5, SWORD_REACH)

func body_rect() -> Rect2:
	return Rect2(global_position + Vector2(-BODY_SIZE.x * 0.5, -BODY_SIZE.y), BODY_SIZE)

func is_attack_active() -> bool:
	# Same epsilon as the animator, so the window opens on the tick the impact drawing appears.
	return attack_time >= 0.0 and attack_time + EPSILON >= attack_active_start and attack_time + EPSILON < attack_active_end

func is_dashing() -> bool:
	return dash_remaining > 0.0

func is_respawning() -> bool:
	return respawn_remaining > 0.0

# --- Damage, hazards, respawn, cinematic ---------------------------------------------------

func take_damage(amount: int, from_x: float) -> bool:
	if invulnerable_remaining > 0.0 or respawn_remaining > 0.0 or not enabled:
		return false
	health = maxi(0, health - amount)
	health_changed.emit(health, MAX_HEALTH)
	fx_requested.emit("hurt", global_position + Vector2(0, -40), facing)
	if health <= 0:
		_begin_respawn(checkpoint, RESPAWN_DELAY)
		died.emit()
		return true
	invulnerable_remaining = INVULNERABLE_TIME
	hurt_remaining = HURT_STUN
	attack_time = -1.0
	dash_remaining = 0.0
	_clear_buffers()
	var away := signf(global_position.x - from_x)
	if away == 0.0:
		away = -facing
	velocity = Vector2(away * KNOCKBACK.x, KNOCKBACK.y)
	return true

## Thorns: always one drop (even during the blink after a hit, so touching them again is never
## free), then a quick return to recent safe ground, or to the checkpoint when the drops run out.
func hazard_hit() -> void:
	if respawn_remaining > 0.0 or not enabled:
		return
	health = maxi(0, health - 1)
	health_changed.emit(health, MAX_HEALTH)
	fx_requested.emit("hurt", global_position + Vector2(0, -40), facing)
	if health <= 0:
		_begin_respawn(checkpoint, RESPAWN_DELAY)
		died.emit()
	else:
		_begin_respawn(safe_position(), HAZARD_RETURN_DELAY)

## Water and pits: one drop and back to the checkpoint.
func fall_out() -> void:
	if respawn_remaining > 0.0:
		return
	health = maxi(0, health - 1)
	health_changed.emit(health, MAX_HEALTH)
	_begin_respawn(checkpoint, RESPAWN_DELAY)
	if health <= 0:
		died.emit()

func safe_position() -> Vector2:
	return _safe_history[0] if not _safe_history.is_empty() else checkpoint

func _record_safe_ground() -> void:
	# Only still, static ground counts; the oldest of ~0.25 s of samples is used, so a return
	# never lands on the edge she just slipped off.
	if get_platform_velocity().length() > 1.0:
		return
	var collision := get_last_slide_collision()
	if collision and collision.get_collider() is AnimatableBody2D:
		return
	_safe_history.append(global_position)
	if _safe_history.size() > 15:
		_safe_history.pop_front()

func _begin_respawn(target: Vector2, delay: float) -> void:
	respawn_remaining = delay
	respawn_duration = delay
	_respawn_target = target
	velocity = Vector2.ZERO
	attack_time = -1.0
	dash_remaining = 0.0
	_clear_buffers()
	fx_requested.emit("vanish", global_position + Vector2(0, -36), facing)

func _tick_respawn(delta: float) -> void:
	respawn_remaining -= delta
	velocity = Vector2.ZERO
	if respawn_remaining <= 0.0:
		_finish_respawn()
	_animate(delta)

func _finish_respawn() -> void:
	respawn_remaining = 0.0
	global_position = _respawn_target
	reset_physics_interpolation()
	velocity = Vector2.ZERO
	if health <= 0:
		health = MAX_HEALTH
	health_changed.emit(health, MAX_HEALTH)
	invulnerable_remaining = INVULNERABLE_TIME
	hurt_remaining = 0.0
	air_dash_used = false
	leap_used = false
	drop_remaining = 0.0
	set_collision_mask_value(PhysicsLayers.ONE_WAY_NUMBER, true)
	_clear_buffers()
	_safe_history.clear()
	_last_x = global_position.x
	animator.play("idle", true)
	respawned.emit()
	fx_requested.emit("respawn", global_position + Vector2(0, -36), facing)

func heal_full() -> void:
	health = MAX_HEALTH
	health_changed.emit(health, MAX_HEALTH)

func play_cinematic(clip: String) -> void:
	enabled = false
	cinematic_clip = clip
	velocity.x = 0.0
	attack_time = -1.0
	dash_remaining = 0.0
	_clear_buffers()

## 0 when a respawn starts, 1 when she reappears (drives the screen fade).
func respawn_progress() -> float:
	return clampf(1.0 - respawn_remaining / maxf(respawn_duration, 0.001), 0.0, 1.0) if respawn_remaining > 0.0 else 0.0

func _clear_buffers() -> void:
	for action in ACTIONS:
		buffers[action] = 0.0

# --- Drawings ------------------------------------------------------------------------------

func _animate(delta: float) -> void:
	# Gait follows travel over the surface, not a moving platform's carry.
	var moved := global_position.x - _last_x - get_platform_velocity().x * delta
	_last_x = global_position.x
	var speed := absf(velocity.x)
	if grounded and enabled:
		running = speed > (RUN_EXIT_SPEED if running else RUN_ENTER_SPEED)
	else:
		running = false
	var state := "idle"
	if cinematic_clip != "":
		state = cinematic_clip
	elif respawn_remaining > 0.0 or hurt_remaining > 0.0:
		state = "hurt"
	elif dash_remaining > 0.0:
		state = "dash"
	elif attack_time >= 0.0:
		state = "attack"
	elif leap_rising and velocity.y < 0.0:
		state = "leap"
	elif not grounded:
		state = "jump" if velocity.y < 0.0 else "fall"
	elif running:
		state = "run"
	elif land_remaining > 0.0:
		state = "land"
	anim_state = state
	animator.set_facing(facing)
	animator.play(state)
	animator.advance(delta, moved if state == "run" else 0.0)
	var blink := invulnerable_remaining > 0.0 and int(invulnerable_remaining * 16.0) % 2 == 0
	# The hurt drawing shows briefly before she vanishes into the respawn.
	var vanished := respawn_remaining > 0.0 and respawn_remaining < respawn_duration - 0.12
	animator.modulate.a = 0.0 if vanished else (0.45 if blink else 1.0)

func _on_animation_event(event_name: String, _clip: String, _frame: int) -> void:
	match event_name:
		"sword_impact":
			fx_requested.emit("slash", global_position + Vector2(SWORD_CENTER.x * facing, SWORD_CENTER.y), facing)
		"dash_burst":
			fx_requested.emit("dash", global_position + Vector2(0, -36), facing)
		"leap_burst":
			fx_requested.emit("leap", global_position, facing)
		"footstep":
			fx_requested.emit("footstep", global_position, facing)
		"restore_touch":
			fx_requested.emit("restore_touch", global_position + Vector2(facing * 30, -20), facing)
