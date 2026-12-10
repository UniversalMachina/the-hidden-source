extends Node2D
## Water in a chasm, coloured per theme. Touching the surface returns the heroine to her checkpoint.
## Art: props/water_surface.png, a seamless strip drawn 32 px tall along the top and scrolled
## slowly; the depth below stays a flat fill.

const SURFACE_HEIGHT := 32.0
const SURFACE_SCROLL := 18.0   # px/s

var rect := Rect2()
var _time := 0.0
var _surface: Texture2D
var _colours: Array = AssetLibrary.THEME_COLOURS.forest.water   # deep, surface band, ripple line

func setup(area: Rect2, theme: String = "forest") -> void:
	rect = area
	_colours = AssetLibrary.theme_colours(theme).water
	z_index = 5
	_surface = AssetLibrary.prop_texture("water_surface")

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

func _draw() -> void:
	var deep: Color = _colours[0]
	var mid: Color = _colours[1]
	var surface: Color = _colours[2]
	draw_rect(Rect2(rect.position + Vector2(0, 10), rect.size - Vector2(0, 10)), deep)
	if _surface:
		AssetLibrary.draw_strip(self, _surface, Rect2(rect.position, Vector2(rect.size.x, SURFACE_HEIGHT)), _time * SURFACE_SCROLL)
		return
	draw_rect(Rect2(rect.position, Vector2(rect.size.x, 16)), mid)
	var points := PackedVector2Array()
	var steps := int(rect.size.x / 12.0) + 1
	for i in steps + 1:
		var x := rect.position.x + rect.size.x * float(i) / float(steps)
		points.append(Vector2(x, rect.position.y + 2.0 + sin(_time * 2.4 + x * 0.05) * 2.0))
	draw_polyline(points, surface, 2.0, true)
