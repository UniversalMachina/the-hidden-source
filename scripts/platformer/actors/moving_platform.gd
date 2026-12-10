extends AnimatableBody2D
## A one-way stone slab that travels a closed path on the physics tick. Physics interpolation
## smooths its drawing; the heroine rides it through CharacterBody2D platform velocity.

var size := Vector2(140, 26)
var points: Array[Vector2] = []   # world positions of the slab's top-left, visited in order
var period := 4.0                 # seconds for one full loop
var _time := 0.0
var _segment_lengths: Array[float] = []
var _total := 0.0
var _ledge: Texture2D   # terrain/<theme>/ledge.png, or null for the drawn placeholder

func setup(rect: Rect2, offsets: Array, loop_seconds: float, theme: String = "") -> void:
	_ledge = AssetLibrary.terrain_style(theme).ledge
	size = rect.size
	position = rect.position
	points = [rect.position]
	for offset in offsets:
		points.append(rect.position + Vector2(offset))
	period = maxf(0.5, loop_seconds)
	_total = 0.0
	_segment_lengths.clear()
	for i in points.size():
		var length := points[i].distance_to(points[(i + 1) % points.size()])
		_segment_lengths.append(length)
		_total += length

func _ready() -> void:
	collision_layer = PhysicsLayers.ONE_WAY
	collision_mask = 0
	sync_to_physics = true
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = size
	shape.shape = box
	shape.position = size * 0.5
	shape.one_way_collision = true
	shape.one_way_collision_margin = 8.0
	add_child(shape)
	z_index = 1

func position_at(seconds: float) -> Vector2:
	if points.size() < 2 or _total <= 0.0:
		return points[0] if not points.is_empty() else position
	var distance := fposmod(seconds / period, 1.0) * _total
	for i in points.size():
		if distance <= _segment_lengths[i]:
			# Ease at each stop so riders are not jolted.
			var t := distance / maxf(_segment_lengths[i], 0.001)
			t = t * t * (3.0 - 2.0 * t)
			return points[i].lerp(points[(i + 1) % points.size()], t)
		distance -= _segment_lengths[i]
	return points[0]

func _physics_process(delta: float) -> void:
	_time += delta
	position = position_at(_time)

func _draw() -> void:
	if _ledge:
		AssetLibrary.draw_strip(self, _ledge, Rect2(Vector2.ZERO, size + Vector2(0, 10)))
		return
	# TEMPORARY: carved slab with a lit lip, replaced by terrain/<theme>/ledge.png.
	draw_rect(Rect2(Vector2.ZERO, size + Vector2(0, 8)), Color("2A1A30"))
	draw_line(Vector2(0, 1), Vector2(size.x, 1), Color("E58A45"), 2.0)
	draw_line(Vector2(6, size.y * 0.6), Vector2(size.x - 6, size.y * 0.6), Color("4A2A40"), 2.0)
	draw_colored_polygon(PackedVector2Array([Vector2(10, size.y + 8), Vector2(size.x - 10, size.y + 8),
		Vector2(size.x * 0.5 + 18, size.y + 26), Vector2(size.x * 0.5 - 18, size.y + 26)]), Color("1E1426"))
