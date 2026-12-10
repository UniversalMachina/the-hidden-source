extends Node2D
## Isolated silent V8 preview: three existing whole-body drawings, no interpolation.
const BASELINE := 620.0
const HERO_X := 430.0
const SPEED := 250.0
const RATES := {"far": 0.06, "middle": 0.25, "ground": 1.0}
const SIZES := {"far": Vector2(1280,720), "middle": Vector2(1536,768), "ground": Vector2(768,256)}
const DRAW_ORDER := ["far", "middle", "ground", "hero"]
@export var art_root := "res://assets/art/v8/"
var elapsed := 0.0
var metadata: Dictionary = {}
var frames: Array[Texture2D] = []
var layers: Dictionary = {}
var ground_top := BASELINE
var layer_sizes: Dictionary = SIZES.duplicate()
var background_fill := Color("B54B32")

func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	metadata = JSON.parse_string(FileAccess.get_file_as_string(art_root + "animations.json"))
	for path in metadata.rgba_frame_paths:
		frames.append(load(art_root + str(path)))
	for name in RATES:
		layers[name] = load(art_root + "environment/" + str(name) + ".png")
	var visible_ground_top := 264.0
	if FileAccess.file_exists(art_root + "environment/layout.json"):
		var layout: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(art_root + "environment/layout.json"))
		visible_ground_top = float(layout.get("ground_visible_top_px",264))
		background_fill = Color(str(layout.get("background_fill","#B54B32")))
		for name in layout.get("display_sizes",{}):
			var size: Array = layout.display_sizes[name]
			layer_sizes[name] = Vector2(float(size[0]),float(size[1]))
	ground_top -= visible_ground_top * layer_sizes.ground.y / float(layers.ground.get_height())
	queue_redraw()

static func pose_at_time(seconds: float) -> int:
	return int(floor(seconds * 12.0 + 0.0000001)) % 3

func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()

func _draw() -> void:
	if frames.size() != 3:
		return
	var distance := elapsed * SPEED
	draw_rect(Rect2(0,0,1280,720),background_fill)
	_draw_strip(layers.far,layer_sizes.far,0,distance*RATES.far)
	_draw_strip(layers.middle,layer_sizes.middle,BASELINE-layer_sizes.middle.y,distance*RATES.middle)
	_draw_strip(layers.ground,layer_sizes.ground,ground_top,distance)
	var scale: float = metadata.display_scale
	var pivot := Vector2(float(metadata.feet_pivot[0]),float(metadata.feet_pivot[1]))
	var cell := Vector2(float(metadata.cell_size[0]),float(metadata.cell_size[1]))
	draw_texture_rect(frames[pose_at_time(elapsed)],Rect2(Vector2(HERO_X,BASELINE)-pivot*scale,cell*scale),false)

func _draw_strip(texture: Texture2D,size: Vector2,y: float,offset: float) -> void:
	var first := floori(offset/size.x)-1
	for i in range(first,first+ceili(1280.0/size.x)+3):
		var x := float(i)*size.x-offset
		var mirrored := i%2 != 0
		draw_set_transform(Vector2(x+size.x if mirrored else x,y),0,Vector2(-1 if mirrored else 1,1))
		draw_texture_rect(texture,Rect2(Vector2.ZERO,size),false)
	draw_set_transform(Vector2.ZERO)
