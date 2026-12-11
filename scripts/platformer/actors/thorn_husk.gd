extends Node2D
## The one enemy family: drought-hardened thorn husks. They patrol an authored span, telegraph
## with a visible wind-up, lunge a short distance, then rest open to a counterattack.
## The "elder" variant guards the sacred rock: larger, tougher, and quicker below half health.
## Feet are the origin. Uses the enemy_husk / enemy_elder asset slot when installed, otherwise a
## drawn TEMPORARY shape.

signal defeated(husk: Node)
signal winding_up(husk: Node)

const VARIANTS := {
	"husk": {"health": 2, "size": Vector2(46, 52), "patrol": 70.0, "notice": Vector2(230, 70),
		"windup": 0.45, "lunge_time": 0.32, "lunge_speed": 300.0, "recover": 0.65, "stagger": 0.30,
		"knockback": 260.0, "poise": 1, "counter": false, "slot": "enemy_husk"},
	"elder": {"health": 6, "size": Vector2(96, 112), "patrol": 55.0, "notice": Vector2(420, 160),
		"windup": 0.70, "lunge_time": 0.45, "lunge_speed": 430.0, "recover": 0.95, "stagger": 0.22,
		"knockback": 120.0, "poise": 2, "counter": true, "slot": "enemy_elder", "enraged_windup": 0.50},
}
const DEATH_TIME := 0.45
## poise: hits needed to stagger it (the elder shrugs off every other hit, so it can't be
## stun-locked). counter: after a stagger it winds up at once instead of resting.
## State -> clip names tried in order on an installed asset.
const CLIPS := {"patrol": ["patrol", "idle"], "windup": ["windup"], "lunge": ["lunge"], "recover": ["recover", "idle"],
	"stagger": ["stagger", "hurt"], "dying": ["death"], "dead": ["death"]}

var variant := "husk"
var stats: Dictionary = VARIANTS.husk
var min_x := 0.0
var max_x := 0.0
var health := 2
var guardian := false   # holds a gate shut: shows a marker above its head
var _hits_since_stagger := 0
var direction := -1.0
var state := "patrol"
var state_time := 0.0
var target: Node2D
var _knock_velocity := 0.0
var _animator: Sprite2D

func setup(start: Vector2, span_min: float, span_max: float, kind: String = "husk") -> void:
	position = start
	min_x = minf(span_min, span_max)
	max_x = maxf(span_min, span_max)
	variant = kind if VARIANTS.has(kind) else "husk"
	stats = VARIANTS[variant]
	health = int(stats.health)

func _ready() -> void:
	add_to_group("sword_target")
	add_to_group("enemy")
	z_index = 2
	_animator = AssetLibrary.make_animator(str(stats.slot))
	if _animator:
		add_child(_animator)
		_animator.play_any(CLIPS.patrol)

## Already freed on an earlier visit (the level was rebuilt from a later checkpoint).
func free_silently() -> void:
	state = "dead"
	health = 0
	visible = false
	set_physics_process(false)

func is_alive() -> bool:
	return state != "dead" and state != "dying"

func hurtbox() -> Rect2:
	var size: Vector2 = stats.size
	return Rect2(global_position + Vector2(-size.x * 0.5, -size.y), size)

## Contact hurts only while it is moving or attacking; a resting or staggered husk is safe to touch.
func can_damage() -> bool:
	return state in ["patrol", "windup", "lunge"]

func take_sword_hit(from_x: float, _facing: float) -> bool:
	if not is_alive():
		return false
	health -= 1
	_hits_since_stagger += 1
	if health > 0 and _hits_since_stagger < int(stats.poise):
		return true   # absorbed: no stagger, current action continues
	_hits_since_stagger = 0
	_knock_velocity = signf(global_position.x - from_x) * float(stats.knockback)
	if _knock_velocity == 0.0:
		_knock_velocity = float(stats.knockback)
	if health <= 0:
		remove_from_group("sword_target")
		_set_state("dying")
		defeated.emit(self)
	else:
		_set_state("stagger")
	return true

func _set_state(next: String) -> void:
	state = next
	state_time = 0.0
	if _animator:
		_animator.play_any(CLIPS.get(next, ["idle"]), true)
	if next == "windup":
		winding_up.emit(self)

func windup_time() -> float:
	if variant == "elder" and float(health) <= float(stats.health) * 0.5:
		return float(stats.enraged_windup)
	return float(stats.windup)

func _physics_process(delta: float) -> void:
	state_time += delta
	match state:
		"patrol":
			position.x += direction * float(stats.patrol) * delta
			if position.x <= min_x:
				position.x = min_x
				direction = 1.0
			elif position.x >= max_x:
				position.x = max_x
				direction = -1.0
			if _sees_target():
				_face_target()
				_set_state("windup")
		"windup":
			if state_time >= windup_time():
				_set_state("lunge")
		"lunge":
			position.x = clampf(position.x + direction * float(stats.lunge_speed) * delta, min_x, max_x)
			if state_time >= float(stats.lunge_time):
				_set_state("recover")
		"recover":
			if state_time >= float(stats.recover):
				# Turn to face her if she slipped behind while it rested.
				if _sees_target():
					_face_target()
				_set_state("patrol")
		"stagger", "dying":
			position.x = clampf(position.x + _knock_velocity * delta, min_x, max_x)
			_knock_velocity = move_toward(_knock_velocity, 0.0, 900.0 * delta)
			var limit := float(stats.stagger) if state == "stagger" else DEATH_TIME
			if state_time >= limit:
				if state == "stagger":
					if bool(stats.counter) and target:
						_face_target()
						_set_state("windup")
					else:
						_set_state("recover")
				else:
					_set_state("dead")
					visible = false
					set_physics_process(false)
	if _animator:
		_animator.set_facing(direction)
		_animator.advance(delta)
	if _animator == null or guardian:
		queue_redraw()

func _sees_target() -> bool:
	if target == null or not is_instance_valid(target):
		return false
	if target.has_method("is_respawning") and target.is_respawning():
		return false
	var notice: Vector2 = stats.notice
	var offset := target.global_position - global_position
	return absf(offset.x) < notice.x and absf(offset.y) < notice.y

func _draw() -> void:
	if guardian and is_alive():
		_draw_guardian_marker()
	if _animator:
		return
	# TEMPORARY placeholder: thorn mound, ochre eye, readable wind-up crouch and glow.
	var size: Vector2 = stats.size
	var squash := 1.0
	var lean := 0.0
	var alpha := 1.0
	var flash := false
	match state:
		"windup":
			squash = 0.82 - 0.06 * sin(state_time * 40.0)
			lean = -8.0 * direction * size.x / 46.0
		"lunge":
			squash = 1.08
			lean = 12.0 * direction * size.x / 46.0
		"recover":
			squash = 0.92
		"stagger":
			flash = int(state_time * 30.0) % 2 == 0
		"dying":
			alpha = 1.0 - state_time / DEATH_TIME
			squash = 1.0 - state_time
	var h := size.y * squash
	var w := size.x * (2.0 - squash) * 0.5
	var body := Color("1E1424") if not flash else Color("E9E2C8")
	body.a = alpha
	var rim := Color("C2552C") if variant == "husk" else Color("E07A3A")
	rim.a = alpha
	var points := PackedVector2Array([
		Vector2(-w - 4, 0), Vector2(-w, -h * 0.55), Vector2(-w * 0.55 + lean * 0.5, -h * 0.9),
		Vector2(lean, -h), Vector2(w * 0.55 + lean * 0.5, -h * 0.9), Vector2(w, -h * 0.55), Vector2(w + 4, 0)])
	draw_colored_polygon(points, body)
	draw_polyline(points, rim, 2.0, true)
	var spikes := 5 if variant == "husk" else 9
	for i in spikes:
		var x := -w + (2.0 * w) * (float(i) + 0.5) / float(spikes) + lean * 0.6
		var base_y := -h * (0.62 + 0.25 * sin(float(i) * 1.7))
		draw_line(Vector2(x, base_y), Vector2(x + 6.0 * signf(x + 0.01), base_y - 16.0 * size.y / 52.0), rim, 2.0, true)
	var eye := Color("F2A93B") if state != "windup" else Color("FFE08A")
	eye.a = alpha
	var eye_x := direction * w * 0.35 + lean
	var eye_w := 7.0 * size.x / 46.0
	draw_line(Vector2(eye_x - eye_w, -h * 0.62), Vector2(eye_x + eye_w, -h * 0.58), eye, 3.0, true)
	if state == "windup":
		draw_circle(Vector2(eye_x, -h * 0.6), (10.0 + 4.0 * sin(state_time * 30.0)) * size.x / 46.0, Color(1.0, 0.75, 0.3, 0.25))

## A small bobbing thorn-light above a gate guardian, so it is clear which husks hold the gate.
func _draw_guardian_marker() -> void:
	var size: Vector2 = stats.size
	var y := -size.y - 26.0 + sin(Time.get_ticks_msec() * 0.004) * 3.0
	var tip := PackedVector2Array([Vector2(-7, y - 9), Vector2(7, y - 9), Vector2(0, y + 3)])
	draw_colored_polygon(tip, Color(1.0, 0.66, 0.26, 0.95))
	draw_circle(Vector2(0, y - 4), 11.0, Color(1.0, 0.7, 0.3, 0.18))

## Turns toward her; when she is straight above, it keeps its heading (a zero would freeze it).
func _face_target() -> void:
	var dx := target.global_position.x - global_position.x
	if dx != 0.0:
		direction = signf(dx)
