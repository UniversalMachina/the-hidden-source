extends Node2D

signal defeated_signal(position: Vector2)

var kind := "puff"
var origin := Vector2.ZERO
var patrol := 100.0
var defeated := false
var contact_radius := 32.0
var _clock := 0.0
var _fade := 0.0
var _sprite: Sprite2D

func setup(enemy_kind: String, start: Vector2, patrol_distance: float) -> void:
	kind = enemy_kind
	origin = start
	position = start
	patrol = maxf(patrol_distance, 0.0)
	contact_radius = 30.0 if kind == "moth" else 29.0
	if is_node_ready():
		_load_art()

func _ready() -> void:
	_sprite = Sprite2D.new()
	_sprite.name = "CreatureArtwork"
	add_child(_sprite)
	_load_art()

func _load_art() -> void:
	var filename := "enemy_moth.png" if kind == "moth" else "enemy_puff.png"
	var path := "res://assets/art/v2/props/" + filename
	# The first artwork remains available during the v2 asset handoff.
	if not ResourceLoader.exists(path):
		path = "res://assets/art/props/" + filename
	if ResourceLoader.exists(path):
		_sprite.texture = load(path)
		var height := float(_sprite.texture.get_height())
		_sprite.scale = Vector2.ONE * (58.0 / height)
	_sprite.position.y = -28.0 if kind != "moth" else 0.0

func _physics_process(delta: float) -> void:
	if defeated:
		_fade += delta
		modulate.a = maxf(0.0, 1.0 - _fade / 0.24)
		scale = Vector2.ONE * (1.0 + _fade * 0.7)
		if _fade >= 0.24:
			visible = false
			set_physics_process(false)
		return
	_clock += delta
	var old_x := position.x
	position.x = origin.x + sin(_clock * 0.85) * patrol
	if kind == "moth":
		position.y = origin.y + sin(_clock * 1.7) * 24.0
		_sprite.rotation = sin(_clock * 4.0) * 0.08
	else:
		_sprite.position.y = -28.0 - absf(sin(_clock * 4.0)) * 5.0
	_sprite.flip_h = position.x < old_x

func take_hit() -> bool:
	if defeated:
		return false
	defeated = true
	defeated_signal.emit(global_position)
	return true

func contact_center() -> Vector2:
	return global_position if kind == "moth" else global_position + Vector2(0, -25)
