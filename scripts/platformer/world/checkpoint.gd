extends Node2D
## Carved standing stone. Touching it lights it, sets the respawn point and refills health.
## Slot prop_checkpoint (clips: dormant, activate, lit) or a drawn TEMPORARY stone.

var index := 0
var active := false
var _time := 0.0
var _animator: Sprite2D

func setup(at: Vector2, checkpoint_index: int) -> void:
	position = at
	index = checkpoint_index

## Tall trigger column: it cannot be jumped or leapt over.
func trigger_rect() -> Rect2:
	return Rect2(global_position + Vector2(-34, -600), Vector2(68, 600))

func _ready() -> void:
	z_index = 3
	_animator = AssetLibrary.make_animator("prop_checkpoint")
	if _animator:
		add_child(_animator)
		_animator.play_any(["lit"] if active else ["dormant"])

func activate(silent: bool = false) -> void:
	if active:
		return
	active = true
	if _animator:
		_animator.play_any(["lit"] if silent else ["activate", "lit"], true)

func _process(delta: float) -> void:
	_time += delta
	if _animator:
		_animator.advance(delta)
		if _animator.finished and _animator.current_clip == "activate":
			_animator.play_any(["lit"])
	else:
		queue_redraw()

func _draw() -> void:
	if _animator:
		return
	var outline := PackedVector2Array([Vector2(-16, 0), Vector2(-12, -70), Vector2(0, -82), Vector2(12, -70), Vector2(16, 0)])
	draw_colored_polygon(outline, Color("2B1C33"))
	draw_polyline(outline, Color("7A3B3E"), 2.0, true)
	if active:
		var glow := 0.75 + 0.25 * sin(_time * 3.0)
		draw_circle(Vector2(0, -96), 16.0 * glow, Color(0.45, 0.95, 0.9, 0.25))
		draw_circle(Vector2(0, -96), 7.0, Color("8FF2E6"))
	else:
		draw_circle(Vector2(0, -96), 5.0, Color("5A3A44"))
