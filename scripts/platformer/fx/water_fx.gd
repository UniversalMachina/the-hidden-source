extends Node2D
## Water effects, kept separate from the heroine so one set of character drawings serves every
## ability. Each kind uses its fx_* asset slot (one-shot clip "play") when installed, otherwise
## a TEMPORARY drawn shape. Effects live in world space; some follow a node (the dash trail).

const LIFETIMES := {
	"slash": 0.22, "hit": 0.25, "dash": 0.30, "dash_end": 0.18, "leap": 0.45, "jump": 0.25,
	"land": 0.25, "footstep": 0.20, "hurt": 0.30, "vanish": 0.45, "respawn": 0.45,
	"spring": 0.9, "checkpoint": 0.8, "restore_touch": 0.6, "gift": 1.6,
}
## Effect kind -> asset slot.
const SLOTS := {
	"slash": "fx_slash", "hit": "fx_hit", "dash": "fx_dash", "leap": "fx_leap",
	"jump": "fx_splash", "land": "fx_splash", "footstep": "fx_splash", "dash_end": "fx_splash",
	"vanish": "fx_shimmer", "respawn": "fx_shimmer", "spring": "fx_shimmer", "checkpoint": "fx_shimmer",
	"restore_touch": "fx_shimmer",
}
const FOLLOWING := ["dash"]
const WATER := Color("7FF0E2")
const FOAM := Color("E8FFFB")

var effects: Array[Dictionary] = []
var follow_target: Node2D
var _installed := {}

func _ready() -> void:
	z_index = 20
	for kind in SLOTS:
		var slot: String = SLOTS[kind]
		if not _installed.has(slot):
			_installed[slot] = AssetLibrary.has_final(slot)

func spawn(kind: String, at: Vector2, direction: float) -> void:
	if not LIFETIMES.has(kind):
		return
	var effect := {"kind": kind, "position": at, "direction": direction, "age": 0.0, "life": float(LIFETIMES[kind])}
	if kind in FOLLOWING and follow_target:
		effect.offset = at - follow_target.global_position
	var slot: String = SLOTS.get(kind, "")
	if slot != "" and _installed.get(slot, false):
		var animator := AssetLibrary.make_animator(slot)
		if animator == null:
			_installed[slot] = false   # broken contract: keep the placeholder from now on
		else:
			animator.position = at
			animator.set_facing(direction)
			animator.play_any(["play"])
			add_child(animator)
			effect.animator = animator
			effect.life = maxf(effect.life, animator.clip_duration(animator.current_clip))
	effects.append(effect)

func _process(delta: float) -> void:
	for effect in effects:
		effect.age += delta
		if effect.has("offset") and follow_target and effect.age < 0.2:
			effect.position = follow_target.global_position + effect.offset
		if effect.has("animator"):
			var animator: Sprite2D = effect.animator
			animator.position = effect.position
			animator.advance(delta)
	for effect in effects:
		if effect.age >= effect.life and effect.has("animator"):
			effect.animator.queue_free()
	effects = effects.filter(func(e: Dictionary) -> bool: return e.age < e.life)
	queue_redraw()

func _draw() -> void:
	for effect in effects:
		if effect.has("animator"):
			continue
		_draw_placeholder(effect)

func _draw_placeholder(effect: Dictionary) -> void:
	if effect.age < 0.0:
		return
	var t: float = effect.age / effect.life
	var p: Vector2 = effect.position
	var d: float = effect.direction
	match str(effect.kind):
		"slash":
			# Crescent of water in front of the blade, brightest on impact, thinning out.
			var radius := 46.0 + 10.0 * t
			var start := -1.2 if d > 0.0 else PI - 1.2
			var points := PackedVector2Array()
			for i in 13:
				var a := start + 2.4 * float(i) / 12.0
				points.append(p + Vector2(cos(a), sin(a)) * radius - Vector2(d * 18.0, 0))
			draw_polyline(points, Color(WATER, 1.0 - t), 10.0 * (1.0 - t) + 2.0, true)
			draw_polyline(points, Color(FOAM, 0.9 * (1.0 - t)), 3.0, true)
		"hit":
			for i in 8:
				var a := TAU * float(i) / 8.0
				draw_line(p + Vector2(cos(a), sin(a)) * 10.0 * (1.0 + t * 3.0), p + Vector2(cos(a), sin(a)) * 24.0 * (1.0 + t * 2.0), Color(FOAM, 1.0 - t), 3.0, true)
		"dash":
			for i in 5:
				var y := p.y - 24.0 + float(i) * 12.0
				var length := 90.0 * (1.0 - t) + 20.0
				draw_line(Vector2(p.x - d * 10.0, y), Vector2(p.x - d * length, y), Color(WATER, 0.8 * (1.0 - t)), 4.0, true)
		"dash_end", "footstep", "jump", "land":
			var count := 6 if effect.kind == "land" else 4
			for i in count:
				var s := (float(i) / float(count - 1)) * 2.0 - 1.0
				var drop := p + Vector2(s * 26.0 * (0.5 + t), -18.0 * sin(t * PI) - 4.0)
				draw_circle(drop, 3.5 * (1.0 - t) + 1.0, Color(WATER, 0.85 * (1.0 - t)))
		"leap":
			var height := 150.0 * sin(minf(1.0, t * 1.6) * PI * 0.5)
			var width := 26.0 * (1.0 - t * 0.6)
			draw_rect(Rect2(p + Vector2(-width * 0.5, -height + 40.0), Vector2(width, height)), Color(WATER, 0.6 * (1.0 - t)))
			for i in 6:
				var a := -PI * 0.5 + (float(i) - 2.5) * 0.35
				draw_circle(p + Vector2(cos(a), sin(a)) * 60.0 * t + Vector2(0, 30), 4.0 * (1.0 - t) + 1.0, Color(FOAM, 1.0 - t))
		"hurt":
			draw_circle(p, 30.0 * (0.5 + t), Color(1.0, 0.55, 0.4, 0.4 * (1.0 - t)))
		"vanish", "respawn", "restore_touch":
			draw_arc(p, 20.0 + 50.0 * t, 0.0, TAU, 32, Color(WATER, 1.0 - t), 3.0, true)
		"spring", "checkpoint":
			draw_arc(p, 16.0 + 70.0 * t, 0.0, TAU, 32, Color(WATER, 0.9 * (1.0 - t)), 4.0, true)
			draw_circle(p, 30.0 * (1.0 - t), Color(WATER, 0.2 * (1.0 - t)))
		"gift":
			# One of the heroine's three gifts of water returning to the source.
			var target: Vector2 = effect.get("target", p)
			var pos := p.lerp(target, smoothstep(0.0, 1.0, t)) + Vector2(0, -sin(t * PI) * 80.0)
			draw_circle(pos, 9.0, Color(WATER, 1.0 - t * 0.5))
			draw_circle(pos, 18.0, Color(WATER, 0.2))

## The finale's gesture: each gift leaves her and flows into the rock.
func spawn_gift(from: Vector2, to: Vector2, delay: float) -> void:
	effects.append({"kind": "gift", "position": from, "target": to, "direction": 1.0, "age": -delay, "life": LIFETIMES.gift})
