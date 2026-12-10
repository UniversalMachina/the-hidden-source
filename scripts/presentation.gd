extends Node2D

var game
var textures: Dictionary = {}
var sparks: Array[Dictionary] = []
var elapsed := 0.0

func texture(path: String) -> Texture2D:
	if not textures.has(path):
		textures[path] = load(path) if ResourceLoader.exists(path) else null
	return textures[path]

func prop(name: String, rect: Rect2, tint: Color = Color.WHITE) -> void:
	var image = texture("res://assets/art/v2/props/" + name + ".png")
	if image:
		draw_texture_rect(image, rect, false, tint)

func burst(pos: Vector2, color: Color, count: int) -> void:
	for i in count:
		var angle = TAU * float(i) / float(count) + elapsed
		sparks.append({"pos": pos, "vel": Vector2(cos(angle), sin(angle)) * randf_range(25, 105), "life": 0.75, "color": color})

func _process(delta: float) -> void:
	elapsed += delta
	for i in range(sparks.size() - 1, -1, -1):
		sparks[i].life -= delta
		sparks[i].pos += sparks[i].vel * delta
		sparks[i].vel.y += delta * 75
		if sparks[i].life <= 0:
			sparks.remove_at(i)
	queue_redraw()

func _draw() -> void:
	if not is_instance_valid(game.camera):
		return
	var center: Vector2 = game.camera.position
	var left = center.x - 640.0
	var theme: String = game.data.get("theme", "coast")
	var background = texture("res://assets/art/v2/backgrounds/" + theme + ".png")
	if background == null:
		background = texture("res://assets/art/v2/backgrounds/coast.png")
	if background:
		var width = 1536.0
		var offset = fposmod(left * 0.08, width)
		for i in range(-1, 2):
			draw_texture_rect(background, Rect2(left - offset + i * width, -72, width, 864), false)
	var midground = texture("res://assets/art/v2/backgrounds/" + theme + "_midground.png")
	if midground:
		var width = 1536.0
		var offset = fposmod(left * 0.24, width)
		var height = width * float(midground.get_height()) / float(midground.get_width())
		for i in range(-1, 2):
			draw_texture_rect(midground, Rect2(left - offset + i * width, 690 - height, width, height), false)
	# Sparse atmospheric fireflies; no large glow veil over painted scenery.
	for i in 24:
		var px = left + fposmod(i * 211.7 - left * 0.24 + sin(elapsed * 0.21 + i) * 15, 1280)
		var py = 125 + fposmod(i * 71.3, 430) + sin(elapsed * 0.6 + i) * 12
		var alpha = 0.16 + 0.23 * (sin(elapsed + i * 2.1) * 0.5 + 0.5)
		draw_circle(Vector2(px, py), 1.5, Color(1.0, 0.87, 0.53, alpha))
	for rect in game.data.get("platforms", []):
		if rect.end.x > left - 100 and rect.position.x < left + 1380:
			draw_platform(rect, theme)
	for mover in game.movers:
		if is_instance_valid(mover):
			draw_platform(mover.get_rect(), theme)
	# Middle-ground vegetation is separate from the background painting.
	for i in range(0, int(game.data.get("length", 1280)) / 950 + 1):
		var px = i * 950.0 + 80.0
		if px > left - 380 and px < left + 1400:
			if i % 2 == 0:
				prop("palm", Rect2(px, 274, 224, 336), Color(0.62, 0.77, 0.78, 0.72))
	for i in game.data.get("checkpoints", []).size():
		var pos: Vector2 = game.data.checkpoints[i]
		prop("lantern", Rect2(pos - Vector2(32, 100), Vector2(64, 100)))
		if int(game.progress.checkpoint) == i:
			draw_arc(pos - Vector2(0, 61), 28, 0, TAU, 24, Color(1, 0.83, 0.43, 0.5), 2, true)
	for pickup in game.pickups:
		if game.progress.collected.has(pickup.id):
			continue
		var pos: Vector2 = pickup.pos + Vector2(0, sin(elapsed * 2.2 + pickup.pos.x) * 4)
		var size = 42 if pickup.kind == "star" else 34
		if pickup.kind == "star":
			draw_circle(pos, 28, Color(1, 0.8, 0.35, 0.1))
		prop(pickup.kind, Rect2(pos - Vector2.ONE * size / 2, Vector2.ONE * size))
	for i in game.data.get("lanterns", []).size():
		var pos: Vector2 = game.data.lanterns[i]
		var lit: bool = game.progress.lanterns.has(game.item_id("lantern", i))
		prop("lantern", Rect2(pos - Vector2(32, 110), Vector2(64, 110)), Color.WHITE if lit else Color(0.42, 0.5, 0.64))
	if game.data.has("exit"):
		var exit: Vector2 = game.data.exit
		prop("lantern", Rect2(exit - Vector2(42, 145), Vector2(84, 145)))
		prop("star", Rect2(exit - Vector2(27, 190), Vector2(54, 54)))
	if game.mode == "finale":
		var fiance = texture("res://assets/art/v2/props/fiance.png")
		if fiance:
			draw_texture_rect(fiance, Rect2(869, 514, -60, 96), false)
		for i in 9:
			var pos = Vector2(760 + cos(i * 0.35 + 3.3) * 210, 480 + sin(i * 0.35 + 3.3) * 180)
			if game.finale_time > i * 0.35:
				prop("star", Rect2(pos, Vector2(30, 30)))
	for spark in sparks:
		var color: Color = spark.color
		color.a = minf(1.0, spark.life * 1.5)
		draw_circle(spark.pos, 2.5 * spark.life + 1.0, color)
	# Foreground is sparse and remains below the collision edge.
	for i in range(0, int(game.data.get("length", 1280)) / 690 + 1):
		var px = i * 690.0 - left * 0.04
		if px > left - 250 and px < left + 1450:
			prop("fern", Rect2(px, 655, 230, 172), Color(0.55, 0.71, 0.69, 0.9))

func draw_platform(rect: Rect2, theme: String) -> void:
	var key = "platform_" + ("coast" if theme == "garden" else theme)
	var image = texture("res://assets/art/v2/props/" + key + ".png")
	if image == null:
		return
	var x = rect.position.x
	while x < rect.end.x:
		var width = minf(256, rect.end.x - x)
		var depth = 128.0
		# Repeat at native scale; trim last tile instead of stretching texture.
		draw_texture_rect_region(image, Rect2(x, rect.position.y, width, depth), Rect2(0, 0, width, depth))
		if rect.size.y > 128:
			draw_texture_rect_region(image, Rect2(x, rect.position.y + 128, width, rect.size.y - 128), Rect2(0, 64, width, 64), Color("9ca9b3"))
		x += 256
