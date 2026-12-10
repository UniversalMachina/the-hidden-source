extends Node2D
## Static collision and painted faces for authored platforms.
## Tops use the theme's terrain slot (terrain/<theme>/top.png, else the generated temporary
## scenery), with the texture's walkable row placed exactly on each collision top.

const FACE := Color("1E1426")   # fill when a theme has no face texture

var solids: Array = []
var one_way: Array = []
var style: Dictionary = {}

func build(solid_rects: Array, one_way_rects: Array, theme: String) -> void:
	solids = solid_rects
	one_way = one_way_rects
	style = AssetLibrary.terrain_style(theme)
	for rect in solids:
		_add_body(rect, false)
	for rect in one_way:
		_add_body(rect, true)
	queue_redraw()

func _add_body(rect: Rect2, is_one_way: bool) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = PhysicsLayers.ONE_WAY if is_one_way else PhysicsLayers.SOLID
	body.collision_mask = 0
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = rect.size
	shape.shape = box
	shape.position = rect.get_center()
	shape.one_way_collision = is_one_way
	body.add_child(shape)
	add_child(body)

func _draw() -> void:
	for rect in solids:
		_draw_block(rect)
	for rect in one_way:
		_draw_ledge(rect)

func _draw_block(rect: Rect2) -> void:
	var face: Texture2D = style.face
	if face:
		draw_texture_rect(face, rect, true)
	else:
		draw_rect(rect, FACE)
	var top: Texture2D = style.top
	if top:
		var scale: float = style.scale
		var source_top: float = style.source_top
		var source_edge: float = style.source_edge
		var source_h := float(top.get_height()) - source_top
		var tile_w := float(top.get_width()) * scale
		var band_top := rect.position.y - (source_edge - source_top) * scale
		# Clip the band to the block, cropping source rows to match so short blocks are never squashed.
		var visible_h := minf(source_h * scale, rect.end.y - band_top)
		var x := rect.position.x
		var tile := 0
		while x < rect.end.x - 0.01:
			var width := minf(tile_w, rect.end.x - x)
			var src_w := width / scale
			# Offset each block's pattern by its x so neighbouring blocks never repeat in step.
			var src_x := fposmod(x * 0.37 + float(tile) * 611.0, maxf(1.0, float(top.get_width()) - src_w))
			draw_texture_rect_region(top, Rect2(x, band_top, width, visible_h), Rect2(src_x, source_top, src_w, visible_h / scale))
			x += width
			tile += 1
	var lip: Color = style.lip
	var rim: Color = style.rim
	draw_line(Vector2(rect.position.x, rect.position.y + 1), Vector2(rect.end.x, rect.position.y + 1), lip, 2.0)
	draw_line(rect.position + Vector2(1, 0), Vector2(rect.position.x + 1, rect.end.y), rim, 2.0)
	draw_line(Vector2(rect.end.x - 1, rect.position.y), rect.end - Vector2(1, 0), rim, 2.0)

func _draw_ledge(rect: Rect2) -> void:
	if style.ledge:
		# Ledge strip: top row is the walkable edge; it hangs 10 px below the collision slab.
		AssetLibrary.draw_strip(self, style.ledge, Rect2(rect.position, rect.size + Vector2(0, 10)), rect.position.x * 0.37)
		return
	# Drawn stand-in: a slab with a lit lip and a tapered underside, so it reads apart from rock.
	var body := Rect2(rect.position, Vector2(rect.size.x, rect.size.y + 10))
	draw_rect(body, Color("2A1A30"))
	draw_line(rect.position + Vector2(0, 1), Vector2(rect.end.x, rect.position.y + 1), style.lip, 2.0)
	draw_colored_polygon(PackedVector2Array([
		Vector2(rect.position.x + 8, body.end.y), Vector2(rect.end.x - 8, body.end.y),
		Vector2(rect.get_center().x + 24, body.end.y + 22), Vector2(rect.get_center().x - 24, body.end.y + 22)]), FACE)
