extends Node2D
## The end of a level. "exit": a stone arch where the stream continues; walking through it
## finishes the level. "source": the sacred split rock; restoring it ends the story.
## Slots prop_exit (clip: idle) and prop_source (clips: dry, restore, flowing), else drawn shapes.

var kind := "exit"
var active := false
var _time := 0.0
var _phase := 0.0
var _animator: Sprite2D

func setup(at: Vector2, goal_kind: String) -> void:
	position = at
	kind = goal_kind

func trigger_rect() -> Rect2:
	if kind == "source":
		return Rect2(global_position + Vector2(-100, -180), Vector2(200, 180))
	return Rect2(global_position + Vector2(-30, -600), Vector2(60, 600))

func _ready() -> void:
	z_index = -5 if kind == "source" else 2
	_animator = AssetLibrary.make_animator("prop_source" if kind == "source" else "prop_exit")
	if _animator:
		add_child(_animator)
		_animator.play_any(["dry"] if kind == "source" else ["idle"])

func activate() -> void:
	if active:
		return
	active = true
	_phase = 0.0
	if _animator:
		_animator.play_any(["restore", "flowing"], true)

func progress() -> float:
	return _phase

func _process(delta: float) -> void:
	_time += delta
	if active:
		_phase = minf(1.0, _phase + delta / 2.4)
	if _animator:
		_animator.advance(delta)
		if _animator.finished and _animator.current_clip == "restore":
			_animator.play_any(["flowing"])
	else:
		queue_redraw()

func _draw() -> void:
	if _animator:
		return
	if kind == "source":
		_draw_source()
	else:
		_draw_exit()

func _draw_exit() -> void:
	# Arch of two standing stones with a lintel; water light glows through.
	var stone := Color("231629")
	var rim := Color("C2552C")
	for side in [-1.0, 1.0]:
		var pillar := PackedVector2Array([Vector2(side * 70 - 18, 0), Vector2(side * 70 - 14, -170), Vector2(side * 70 + 14, -176), Vector2(side * 70 + 18, 0)])
		draw_colored_polygon(pillar, stone)
		draw_polyline(pillar, rim, 2.0, true)
	draw_rect(Rect2(-96, -196, 192, 26), stone)
	draw_line(Vector2(-96, -196), Vector2(96, -196), rim, 2.0)
	var glow := 0.6 + 0.4 * sin(_time * 2.0)
	draw_rect(Rect2(-52, -170, 104, 170), Color(0.45, 0.95, 0.9, 0.10 + 0.08 * glow))
	for i in 4:
		var t := fposmod(_time * 0.5 + float(i) / 4.0, 1.0)
		draw_circle(Vector2(-30 + i * 20, -20 - t * 140), 3.0 * (1.0 - t) + 1.0, Color(0.6, 1.0, 0.95, 0.7 * (1.0 - t)))

func _draw_source() -> void:
	var rock := Color("231629")
	var outline := PackedVector2Array([
		Vector2(-190, 0), Vector2(-170, -150), Vector2(-120, -260), Vector2(-40, -300), Vector2(-8, -230),
		Vector2(10, -232), Vector2(50, -310), Vector2(130, -270), Vector2(175, -160), Vector2(200, 0)])
	draw_colored_polygon(outline, rock)
	draw_polyline(outline, Color("C2552C"), 3.0, true)
	draw_line(Vector2(-8, -230), Vector2(0, 0), Color("120A16"), 10.0)
	if active:
		var flow := _phase
		var bottom := -230.0 + 230.0 * minf(1.0, flow * 1.6)
		draw_line(Vector2(0, -232), Vector2(0, bottom), Color("7FF0E2"), 8.0)
		draw_line(Vector2(-3, -232), Vector2(-3, bottom), Color("D6FFF8"), 2.0)
		var pool := clampf(flow * 1.6 - 0.6, 0.0, 1.0)
		if pool > 0.0:
			draw_rect(Rect2(-260 * pool, -10, 520 * pool, 10), Color("2BB3B1"))
			draw_line(Vector2(-260 * pool, -10), Vector2(260 * pool, -10), Color("A8FFF3"), 2.0)
		draw_circle(Vector2(0, -240), 60.0 * flow, Color(0.5, 1.0, 0.95, 0.15 * flow))
	else:
		var pulse := 0.5 + 0.5 * sin(_time * 2.0)
		draw_circle(Vector2(0, -238), 6.0 + pulse * 3.0, Color(0.5, 0.95, 0.9, 0.35 + 0.3 * pulse))
