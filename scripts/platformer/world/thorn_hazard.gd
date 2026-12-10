extends Node2D
## A strip of dry thorns on the ground or a wall. Touching it costs a drop and returns the
## heroine to recent safe ground. Art: props/thorns.png (tiled, scaled to the strip height),
## else a drawn TEMPORARY shape.

var rect := Rect2()
var _texture: Texture2D

func setup(area: Rect2) -> void:
	rect = area
	z_index = 4
	_texture = AssetLibrary.prop_texture("thorns")

## Slightly inset so grazing the very tip of a thorn is forgiven.
func hurt_rect() -> Rect2:
	return rect.grow(-4.0)

func _draw() -> void:
	if _texture:
		AssetLibrary.draw_strip(self, _texture, rect, rect.position.x * 0.53)
		return
	draw_rect(Rect2(rect.position.x, rect.end.y - 8, rect.size.x, 8), Color("1A0F1E"))
	var count := maxi(1, int(rect.size.x / 18.0))
	var width := rect.size.x / float(count)
	for i in count:
		var x := rect.position.x + width * float(i)
		var tip := Vector2(x + width * 0.5 + sin(float(i) * 1.3) * 3.0, rect.position.y + absf(sin(float(i) * 2.7)) * rect.size.y * 0.35)
		var pts := PackedVector2Array([Vector2(x, rect.end.y), tip, Vector2(x + width, rect.end.y)])
		draw_colored_polygon(pts, Color("2A1626"))
		draw_line(Vector2(x + width * 0.5, rect.end.y - 4), tip, Color("C2552C"), 1.5, true)
