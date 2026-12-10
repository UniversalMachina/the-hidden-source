extends Node2D
## Child of a moving platform, so painted terrain follows its interpolated transform.

var platform_size := Vector2.ZERO
var artwork: Texture2D

func setup(size: Vector2, theme: String) -> void:
	platform_size = size
	var key = "coast" if theme == "garden" else theme
	artwork = load("res://assets/art/v2/props/platform_" + key + ".png")
	queue_redraw()

func _draw() -> void:
	paint(self, Rect2(Vector2.ZERO, platform_size), artwork)

static func paint(canvas: CanvasItem, rect: Rect2, texture: Texture2D) -> void:
	if texture == null:
		return
	var x = rect.position.x
	while x < rect.end.x:
		var width = minf(256.0, rect.end.x - x)
		canvas.draw_texture_rect_region(texture, Rect2(x, rect.position.y, width, 128), Rect2(0, 0, width, 128))
		if rect.size.y > 128:
			canvas.draw_texture_rect_region(texture, Rect2(x, rect.position.y + 128, width, rect.size.y - 128), Rect2(0, 64, width, 64), Color("9ca9b3"))
		x += 256.0
