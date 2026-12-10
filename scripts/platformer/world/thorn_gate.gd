extends Node2D
## A wall of drought thorns that dissolves once its guardians fall. Solid until then. Its
## collision continues invisibly far above the drawn rect, so no jump/leap chain can clear it
## whatever the level's bounds. Slot prop_gate (clips: solid, dissolve) or a drawn shape.

const HIDDEN_EXTENSION := 3000.0


var rect := Rect2()
var guardians: Array[Node] = []
var open := false
var _phase := 0.0
var _body: StaticBody2D
var _animator: Sprite2D

func setup(area: Rect2, guarded_by: Array[Node]) -> void:
	rect = area
	guardians = guarded_by

func _ready() -> void:
	z_index = 3
	_body = StaticBody2D.new()
	_body.collision_layer = PhysicsLayers.SOLID
	_body.collision_mask = 0
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	var solid := Rect2(rect.position - Vector2(0, HIDDEN_EXTENSION), rect.size + Vector2(0, HIDDEN_EXTENSION))
	box.size = solid.size
	shape.shape = box
	shape.position = solid.get_center()
	_body.add_child(shape)
	add_child(_body)
	_animator = AssetLibrary.make_animator("prop_gate")
	if _animator:
		_animator.position = Vector2(rect.get_center().x, rect.end.y)
		add_child(_animator)
		_animator.play_any(["solid"])

func guardians_left() -> int:
	var count := 0
	for guardian in guardians:
		if is_instance_valid(guardian) and guardian.is_alive():
			count += 1
	return count

func check_guardians() -> bool:
	if open:
		return false
	for guardian in guardians:
		if is_instance_valid(guardian) and guardian.is_alive():
			return false
	open_now()
	return true

func open_now() -> void:
	open = true
	_body.get_child(0).set_deferred("disabled", true)
	if _animator:
		_animator.play_any(["dissolve"], true)

func _process(delta: float) -> void:
	if open:
		_phase = minf(1.0, _phase + delta / 0.6)
	if _animator:
		_animator.advance(delta)
		_animator.visible = not (open and _animator.finished)
	if not open or _phase < 1.0:
		queue_redraw()

func _draw() -> void:
	if not open:
		_draw_guardian_pips()
	if _animator:
		return
	var alpha := 1.0 - _phase
	if alpha <= 0.0:
		return
	var thorn := Color(0.13, 0.07, 0.13, alpha)
	var rim := Color(0.76, 0.33, 0.17, alpha)
	var shrink := 1.0 - _phase * 0.6
	var count := int(rect.size.y / 28.0)
	for i in count:
		var y := rect.end.y - rect.size.y * (float(i) + 0.5) / float(count) * shrink
		var cx := rect.get_center().x + sin(float(i) * 2.1) * 8.0
		var pts := PackedVector2Array([Vector2(cx - 30, y + 14), Vector2(cx, y - 22), Vector2(cx + 30, y + 14)])
		draw_colored_polygon(pts, thorn)
		draw_polyline(pts, rim, 2.0, true)
	draw_rect(Rect2(rect.position.x + 14, rect.end.y - rect.size.y * shrink, rect.size.x - 28, rect.size.y * shrink), thorn)

## One light per guardian still standing, at head height on the gate.
func _draw_guardian_pips() -> void:
	var left := guardians_left()
	var total := guardians.size()
	var y := rect.end.y - 150.0
	for i in total:
		var center := Vector2(rect.get_center().x, y - float(i) * 22.0)
		var lit := i < left
		draw_circle(center, 7.0, Color(1.0, 0.66, 0.26, 0.95) if lit else Color(0.3, 0.2, 0.25, 0.7))
		if lit:
			draw_circle(center, 12.0, Color(1.0, 0.7, 0.3, 0.2))
