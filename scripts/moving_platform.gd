extends AnimatableBody2D

var base_rect := Rect2()
var travel := Vector2.ZERO
var period := 4.0
var phase := 0.0
var _collider: CollisionShape2D

func setup(rect: Rect2, movement: Vector2, cycle: float) -> void:
	base_rect = rect
	travel = movement
	period = maxf(cycle, 0.5)
	position = rect.position
	if is_node_ready():
		_update_shape()

func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	sync_to_physics = true
	_collider = CollisionShape2D.new()
	add_child(_collider)
	_update_shape()

func _update_shape() -> void:
	var shape := RectangleShape2D.new()
	shape.size = base_rect.size
	_collider.shape = shape
	_collider.position = base_rect.size * 0.5

func _physics_process(delta: float) -> void:
	phase = fmod(phase + delta, period)
	position = base_rect.position + travel * (0.5 - 0.5 * cos(phase / period * TAU))

func get_rect() -> Rect2:
	return Rect2(global_position, base_rect.size)
