class_name AssetLibrary
extends RefCounted
## One place that knows where final assets go and what stands in until they arrive.
##
## Drop a finished asset into its slot under res://assets/game/ (see assets/game/ASSET_SLOTS.md)
## and it is used automatically on the next run; nothing else needs to change. Missing slots
## fall back to the temporary atlas, the generated temporary scenery (assets/art/temp/env/,
## painted by tools/art/paint_environments.py), or a drawn placeholder shape.

const ROOT := "res://assets/game/"
const TEMP_HEROINE := "res://assets/art/temp/heroine_timing/animations.json"
const TEMP_ENV := "res://assets/art/temp/env/"   # <theme>/far.png ... ledge.png, one set per theme

## Animated slots: id -> folder. Each folder holds animations.json + its atlas.
const ANIMATED := {
	"heroine": "heroine",
	"enemy_husk": "enemies/husk", "enemy_elder": "enemies/elder",
	"prop_checkpoint": "props/checkpoint", "prop_spring": "props/spring", "prop_gate": "props/gate",
	"prop_exit": "props/exit", "prop_source": "props/source",
	"fx_slash": "fx/slash", "fx_hit": "fx/hit", "fx_dash": "fx/dash", "fx_leap": "fx/leap",
	"fx_splash": "fx/splash", "fx_shimmer": "fx/shimmer",
}

## Clips a slot must provide before it replaces its stand-in. Optional clips fall back by name.
const REQUIRED_CLIPS := {
	"heroine": ["idle", "run", "jump", "fall", "attack"],
	"enemy_husk": ["patrol"], "enemy_elder": ["patrol"],
}

## Parallax layers, displayed at a fixed height whatever the file's resolution (a 2x master is
## scaled down); the width follows the file's shape, so a wider file repeats less often. top = screen y of the layer's top edge at the reference camera, where the ground
## (world y 600) sits at screen y 540. Scroll factor: on-screen motion = -factor x camera motion.
const LAYERS := [
	{"name": "far", "size": Vector2(1600, 960), "top": -200.0, "factor": Vector2(0.06, 0.04), "z": -30},
	{"name": "middle", "size": Vector2(1600, 800), "top": -60.0, "factor": Vector2(0.28, 0.14), "z": -20},
	{"name": "near", "size": Vector2(1600, 800), "top": -20.0, "factor": Vector2(0.55, 0.35), "z": -15},
]

## Per-theme colours for drawn details: the lit edge along platform tops, the dark side rims,
## the water in chasms (deep fill, surface band, ripple line), and the light on the characters
## (a gentle multiply on the heroine and husks so they sit in the scene's light).
const THEME_COLOURS := {
	"forest": {"lip": Color("F0904E"), "rim": Color("140C1C"), "water": [Color("1E2448"), Color("2E6E8E"), Color("8FE8E8")], "light": Color(1.0, 0.9, 0.88)},
	"falls": {"lip": Color("F6D08A"), "rim": Color("2A1A0E"), "water": [Color("1E3038"), Color("3E7A78"), Color("A8D8C8")], "light": Color(1.0, 0.97, 0.9)},
	"stone": {"lip": Color("F2AE84"), "rim": Color("1E1628"), "water": [Color("142E44"), Color("2A7A8E"), Color("9FE0E8")], "light": Color(0.96, 0.9, 0.96)},
	"hollow": {"lip": Color("E88AC8"), "rim": Color("0E040C"), "water": [Color("101E36"), Color("2A5E7A"), Color("8FC8F0")], "light": Color(0.9, 0.84, 0.95)},
	"source": {"lip": Color("AEE0FF"), "rim": Color("0C0820"), "water": [Color("0C2E48"), Color("1F9AA8"), Color("8FFFF0")], "light": Color(0.88, 0.91, 1.0)},
}

static func contract_path(id: String) -> String:
	if ANIMATED.has(id):
		var path: String = ROOT + str(ANIMATED[id]) + "/animations.json"
		if FileAccess.file_exists(path):
			return path
	if id == "heroine":
		return TEMP_HEROINE
	return ""

static func has_final(id: String) -> bool:
	return ANIMATED.has(id) and FileAccess.file_exists(ROOT + str(ANIMATED[id]) + "/animations.json")

## Returns a loaded drawing animator for the slot, or null when nothing usable is installed (the
## caller then draws its placeholder). A broken final heroine falls back to the temporary atlas.
static func make_animator(id: String) -> Sprite2D:
	var path := contract_path(id)
	if path == "":
		return null
	var animator := _load_animator(id, path)
	if animator == null and id == "heroine" and path != TEMP_HEROINE:
		push_warning("Final heroine art could not be used; falling back to the temporary atlas.")
		animator = _load_animator(id, TEMP_HEROINE)
	return animator

static func _load_animator(id: String, path: String) -> Sprite2D:
	var animator: Sprite2D = preload("res://scripts/platformer/actors/drawing_animator.gd").new()
	if not animator.load_contract(path):
		animator.free()
		return null
	var problems := contract_problems(id, animator)
	if not problems.is_empty():
		push_warning("%s: %s" % [path, "; ".join(problems)])
		animator.free()
		return null
	return animator

## What a loaded contract is missing for its slot (empty when usable).
static func contract_problems(id: String, animator: Sprite2D) -> PackedStringArray:
	var problems := PackedStringArray()
	for clip in REQUIRED_CLIPS.get(id, []):
		if not animator.has_clip(clip):
			problems.append("missing clip '%s'" % clip)
	if id == "heroine" and animator.has_clip("attack"):
		if (animator.gameplay_value("attack", "active_frames", []) as Array).size() < 2:
			problems.append("attack needs gameplay.active_frames [first, last]")
	return problems

## Imported texture at ROOT + relative; a PNG copied in but not yet imported is read from disk
## (works when running from the project folder; exported builds need the editor import first).
static func texture_or_null(relative: String) -> Texture2D:
	var path := ROOT + relative
	if ResourceLoader.exists(path):
		return load(path)
	if FileAccess.file_exists(path):
		var image := Image.load_from_file(ProjectSettings.globalize_path(path))
		if image:
			return ImageTexture.create_from_image(image)
	return null

## A theme's scenery file: the final art under env/ or terrain/ when installed, else the
## generated temporary scenery for that theme, else null.
static func scenery_texture(folder: String, theme: String, file: String) -> Texture2D:
	var final := texture_or_null("%s/%s/%s" % [folder, theme, file])
	if final:
		return final
	var temp := TEMP_ENV + "%s/%s" % [theme, file]
	return load(temp) if ResourceLoader.exists(temp) else null

static func theme_colours(theme: String) -> Dictionary:
	return THEME_COLOURS.get(theme, THEME_COLOURS.forest)

## Parallax layers for a theme (env/<theme>/far.png, middle.png, near.png); a layer with no
## file is left out.
static func environment_layers(theme: String) -> Array[Dictionary]:
	var layers: Array[Dictionary] = []
	for spec in LAYERS:
		var texture := scenery_texture("env", theme, "%s.png" % spec.name)
		if texture:
			var layer: Dictionary = spec.duplicate()
			layer.texture = texture
			var height: float = spec.size.y
			layer.size = Vector2(height * texture.get_width() / texture.get_height(), height)
			layers.append(layer)
	return layers

## Foreground silhouettes env/<theme>/fg_1.png..fg_4.png; empty means use the drawn placeholder.
static func foreground_sprites(theme: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for i in range(1, 5):
		var texture := scenery_texture("env", theme, "fg_%d.png" % i)
		if texture:
			result.append({"texture": texture})
	return result

## Terrain: terrain/<theme>/top.png (row 36 is the walkable edge), face.png and ledge.png.
static func terrain_style(theme: String) -> Dictionary:
	var colours := theme_colours(theme)
	return {"top": scenery_texture("terrain", theme, "top.png"), "source_top": 0.0, "source_edge": 36.0, "scale": 1.0,
		"face": scenery_texture("terrain", theme, "face.png"), "ledge": scenery_texture("terrain", theme, "ledge.png"),
		"lip": colours.lip, "rim": colours.rim}

## Draws a horizontally tiling strip texture into rect, scaled to the rect's height.
static func draw_strip(canvas: CanvasItem, texture: Texture2D, rect: Rect2, scroll: float = 0.0, tint: Color = Color.WHITE) -> void:
	var scale := rect.size.y / float(texture.get_height())
	var tile_w := float(texture.get_width()) * scale
	var x := rect.position.x - fposmod(scroll, tile_w)
	while x < rect.end.x - 0.01:
		var left := maxf(x, rect.position.x)
		var right := minf(x + tile_w, rect.end.x)
		var src := Rect2((left - x) / scale, 0.0, (right - left) / scale, float(texture.get_height()))
		canvas.draw_texture_rect_region(texture, Rect2(left, rect.position.y, right - left, rect.size.y), src, tint)
		x += tile_w

## Static prop/hazard art: props/<name>.png (thorns, water_surface, sprout). Null = drawn placeholder.
static func prop_texture(name: String) -> Texture2D:
	return texture_or_null("props/%s.png" % name)

## UI fonts: ui/font.ttf|.otf (body) and ui/title_font.ttf|.otf (titles), else the bundled fonts.
static func font(title: bool = false) -> Font:
	var stem := "ui/title_font" if title else "ui/font"
	for extension in ["ttf", "otf"]:
		var path := ROOT + "%s.%s" % [stem, extension]
		if ResourceLoader.exists(path):
			return load(path)
	var bundled := "res://assets/fonts/CormorantGaramond.ttf" if title else "res://assets/fonts/Nunito.ttf"
	return load(bundled) if ResourceLoader.exists(bundled) else ThemeDB.fallback_font

## Credits lines from assets/game/credits.txt (edit it when final art and audio arrive).
static func credits() -> PackedStringArray:
	var path := ROOT + "credits.txt"
	if not FileAccess.file_exists(path):
		return PackedStringArray()
	return FileAccess.get_file_as_string(path).strip_edges(false, true).split("\n")

static func ui_texture(name: String) -> Texture2D:
	return texture_or_null("ui/%s.png" % name)

## Audio slot: audio/sfx/<id>.ogg|.wav or audio/music/<id>.ogg. Missing files are silent.
static func audio_stream(kind: String, id: String) -> AudioStream:
	for extension in ["ogg", "wav", "mp3"]:
		var path := ROOT + "audio/%s/%s.%s" % [kind, id, extension]
		if ResourceLoader.exists(path):
			return load(path)
	return null
