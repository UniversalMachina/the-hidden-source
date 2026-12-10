extends Node2D
## Layered parallax scenery in world space.
##
## Every layer's world position is set on the physics tick from the camera position that same
## tick: layer = camera_origin + screen_offset(camera). Physics interpolation then interpolates
## the camera and each layer linearly between the same two ticks, so on-screen motion is exactly
## -factor x camera at any render rate. Tiles are laid out once across the whole level, so
## nothing wraps or snaps at runtime.

const VIEW := Vector2(1280, 720)
const FOREGROUND_FACTOR := Vector2(1.25, 1.1)
const FOREGROUND_SCREEN_Y := 600.0

var layers: Array[Dictionary] = []      # resolved layer descriptions (see AssetLibrary)
var layer_nodes := {}                    # name -> Node2D holder
var foreground_nodes: Array[Node2D] = []
var reference_camera := Vector2(640, 420)

func build(theme: String, level_length: float, foreground_x: Array, camera_reference: Vector2) -> void:
	reference_camera = camera_reference
	layers = AssetLibrary.environment_layers(theme)
	for info in layers:
		var holder := Node2D.new()
		holder.name = str(info.name).capitalize()
		holder.z_index = int(info.z)
		add_child(holder)
		var texture: Texture2D = info.texture
		var size: Vector2 = info.size
		var factor: Vector2 = info.factor
		# Visible span in layer space covers camera travel x factor plus two screens of margin.
		var span := level_length * factor.x + VIEW.x * 3.0
		var count := int(ceil(span / size.x)) + 1
		var width := float(count) * size.x
		# Where a layer's painting is opaque at its top or bottom edge, extend that colour beyond
		# it, so climbing or dropping far never uncovers the clear colour.
		var edges := _edge_colours(texture)
		if edges.top.a > 0.98:
			_add_fill(holder, Rect2(-VIEW.x, -1200.0, width, 1204.0), edges.top)
		if edges.bottom.a > 0.98:
			_add_fill(holder, Rect2(-VIEW.x, size.y - 4.0, width, 1200.0), edges.bottom)
		for i in count:
			var tile := Sprite2D.new()
			tile.texture = texture
			tile.centered = false
			tile.scale = size / texture.get_size()
			tile.position = Vector2(float(i) * size.x - VIEW.x, 0.0)
			holder.add_child(tile)
		layer_nodes[info.name] = holder
	var sprites := AssetLibrary.foreground_sprites(theme)
	for i in foreground_x.size():
		var leaf: Node2D
		if sprites.is_empty():
			leaf = preload("res://scripts/platformer/world/foliage_placeholder.gd").new()
			leaf.set("seed_value", i)
		else:
			var choice: Dictionary = sprites[i % sprites.size()]
			var sprite := Sprite2D.new()
			sprite.texture = choice.texture
			sprite.centered = false
			leaf = sprite
		leaf.z_index = 40
		leaf.set_meta("base_x", float(foreground_x[i]))
		add_child(leaf)
		foreground_nodes.append(leaf)

static func _edge_colours(texture: Texture2D) -> Dictionary:
	var image := texture.get_image()
	if image == null:
		return {"top": Color.TRANSPARENT, "bottom": Color.TRANSPARENT}
	if image.is_compressed():
		image.decompress()
	return {"top": _row_colour(image, 0), "bottom": _row_colour(image, image.get_height() - 1)}

## The average colour of a row, with the row's lowest alpha (so a partly clear row never counts
## as opaque).
static func _row_colour(image: Image, y: int) -> Color:
	var sum := Color(0, 0, 0, 0)
	var lowest_alpha := 1.0
	var samples := 16
	for i in samples:
		var pixel := image.get_pixel(int((float(i) + 0.5) * image.get_width() / samples), y)
		sum += pixel
		lowest_alpha = minf(lowest_alpha, pixel.a)
	var average := sum / float(samples)
	return Color(average.r, average.g, average.b, lowest_alpha)

static func _add_fill(holder: Node2D, rect: Rect2, colour: Color) -> void:
	var fill := ColorRect.new()
	fill.color = Color(colour, 1.0)
	fill.position = rect.position
	fill.size = rect.size
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(fill)

func info(name: String) -> Dictionary:
	for layer in layers:
		if layer.name == name:
			return layer
	return {}

## Call on the physics tick, after the camera has moved, with the camera's screen centre.
func follow(camera_center: Vector2) -> void:
	var camera_origin := camera_center - VIEW * 0.5
	var lift := camera_origin.y - (reference_camera.y - VIEW.y * 0.5)
	for layer in layers:
		var factor: Vector2 = layer.factor
		var node: Node2D = layer_nodes[layer.name]
		node.position = camera_origin + Vector2(-camera_origin.x * factor.x, float(layer.top) - lift * factor.y)
	for leaf in foreground_nodes:
		var base_x: float = leaf.get_meta("base_x")
		# Screen x = base_x - camera_x * factor: the near layer outruns the platforms.
		leaf.position = camera_origin + Vector2(base_x - camera_origin.x * FOREGROUND_FACTOR.x, FOREGROUND_SCREEN_Y - lift * FOREGROUND_FACTOR.y)

func layer_screen_offset(name: String, camera_center: Vector2) -> Vector2:
	var node: Node2D = layer_nodes[name]
	return node.position - (camera_center - VIEW * 0.5)
