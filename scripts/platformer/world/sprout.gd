extends Node2D
## A small water-fed sprout that grows where a husk fell once the source is restored.
## Art: props/sprout.png (bottom-centre pivot, about 64×96, grows from the ground), else a drawn
## TEMPORARY shape.

const GROW_TIME := 1.5
var _age := 0.0
var _texture: Texture2D

func _ready() -> void:
	z_index = 4
	_texture = AssetLibrary.prop_texture("sprout")

func _process(delta: float) -> void:
	_age = minf(_age + delta, 2.0)
	queue_redraw()

func _draw() -> void:
	var grow := smoothstep(0.0, GROW_TIME, _age)
	if _texture:
		var full := Vector2(_texture.get_size())
		var shown := Vector2(full.x * grow, full.y * grow)
		draw_texture_rect(_texture, Rect2(Vector2(-shown.x * 0.5, -shown.y), shown), false)
		return
	var stem := Vector2(0, -28.0 * grow)
	draw_line(Vector2.ZERO, stem, Color("3E7A5A"), 3.0, true)
	for side in [-1.0, 1.0]:
		var leaf := PackedVector2Array([stem, stem + Vector2(side * 14.0, -6.0) * grow, stem + Vector2(side * 6.0, 4.0) * grow])
		draw_colored_polygon(leaf, Color("5FBF8A"))
	draw_circle(stem, 3.0 * grow, Color("7FF0E2"))
