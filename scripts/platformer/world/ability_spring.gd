extends Node2D
## A small spring shrine that gives one gift of water: sword, dash or leap.
## Slot prop_spring (clips: dormant, taken) or a drawn TEMPORARY basin.

var ability := "dash"
var taken := false
var _time := 0.0
var _animator: Sprite2D

func setup(at: Vector2, ability_name: String, already_owned: bool) -> void:
	position = at
	ability = ability_name
	taken = already_owned

func hint() -> String:
	return InputSetup.ABILITY_HINTS.get(ability, ability)

func trigger_rect() -> Rect2:
	return Rect2(global_position + Vector2(-40, -600), Vector2(80, 600))

func _ready() -> void:
	z_index = 3
	_animator = AssetLibrary.make_animator("prop_spring")
	if _animator:
		add_child(_animator)
		_animator.play_any(["taken"] if taken else ["dormant"])

func take() -> void:
	if taken:
		return
	taken = true
	if _animator:
		_animator.play_any(["taken"], true)

func _process(delta: float) -> void:
	_time += delta
	if _animator:
		_animator.advance(delta)
	else:
		queue_redraw()

func _draw() -> void:
	if _animator:
		return
	draw_colored_polygon(PackedVector2Array([Vector2(-36, 0), Vector2(-28, -22), Vector2(28, -22), Vector2(36, 0)]), Color("2B1C33"))
	draw_line(Vector2(-28, -22), Vector2(28, -22), Color("E58A45"), 2.0)
	if taken:
		draw_line(Vector2(-22, -24), Vector2(22, -24), Color("3A8E93"), 3.0)
		return
	var pulse := 0.5 + 0.5 * sin(_time * 3.4)
	draw_line(Vector2(-22, -24), Vector2(22, -24), Color("7FF0E2"), 3.0)
	for i in 3:
		var t := fposmod(_time * 0.8 + float(i) / 3.0, 1.0)
		var x := (float(i) - 1.0) * 10.0
		draw_circle(Vector2(x, -26.0 - t * 54.0), 4.0 * (1.0 - t) + 1.0, Color(0.55, 0.98, 0.92, 0.85 * (1.0 - t)))
	draw_circle(Vector2(0, -40), 22.0 + pulse * 6.0, Color(0.4, 0.95, 0.9, 0.12))
