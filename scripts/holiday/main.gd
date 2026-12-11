extends Node2D

const Levels = preload("res://data/levels.gd")
const Saves = preload("res://scripts/holiday/save_store.gd")
const Player = preload("res://scripts/holiday/player.gd")
const Enemy = preload("res://scripts/holiday/enemy.gd")
const Mover = preload("res://scripts/holiday/moving_platform.gd")
const Presentation = preload("res://scripts/holiday/presentation.gd")
const PlatformVisual = preload("res://scripts/holiday/platform_visual.gd")
const Sound = preload("res://scripts/holiday/audio.gd")

var world: Node2D
var player
var camera: Camera2D
var painter
var sound
var ui: CanvasLayer
var screen: Control
var hud: Control
var status_label: Label
var health_label: Label
var hint_label: Label
var chapter_label: Label
var data: Dictionary = {}
var progress: Dictionary
var settings: Dictionary
var pickups: Array[Dictionary] = []
var enemies: Array = []
var movers: Array = []
var mode := "title"
var level_index := 0
var toast_time := 0.0
var seen_messages: Dictionary = {}
var finale_time := 0.0
var total_time := 0.0
var heading_font: Font = preload("res://assets/fonts/CormorantGaramond.ttf")
var body_font: Font = preload("res://assets/fonts/Nunito.ttf")
var capture_mode := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_physics_priority = 100
	for argument in OS.get_cmdline_user_args():
		if argument == "--smoke" or argument.begins_with("--capture="):
			capture_mode = true
	configure_input()
	var legible_font = FontVariation.new()
	legible_font.base_font = body_font
	legible_font.variation_opentype = {"wght": 500.0}
	body_font = legible_font
	settings = Saves.read_settings()
	progress = Saves.read_progress(Levels.count())
	apply_display()
	sound = Sound.new()
	add_child(sound)
	sound.configure(settings)
	camera = Camera2D.new()
	camera.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	camera.process_physics_priority = 110
	camera.position = Vector2(640, 360)
	add_child(camera)
	ui = CanvasLayer.new()
	add_child(ui)
	continue_game()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			capture_mode = true
			capture_sequence(arg.trim_prefix("--capture="))
		if arg == "--smoke":
			call_deferred("smoke_test")

func configure_input() -> void:
	var keys = {"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT], "jump": [KEY_SPACE, KEY_W, KEY_UP], "dash": [KEY_SHIFT, KEY_K], "attack": [KEY_J, KEY_X], "interact": [KEY_E], "pause": [KEY_ESCAPE], "fullscreen": [KEY_F11]}
	for action in keys:
		if not InputMap.has_action(action):
			InputMap.add_action(action, 0.2)
		for key in keys[action]:
			var event = InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(action, event)
	var buttons = {"jump": [JOY_BUTTON_A], "attack": [JOY_BUTTON_X], "dash": [JOY_BUTTON_B, JOY_BUTTON_RIGHT_SHOULDER], "interact": [JOY_BUTTON_Y], "pause": [JOY_BUTTON_START], "move_left": [JOY_BUTTON_DPAD_LEFT], "move_right": [JOY_BUTTON_DPAD_RIGHT]}
	for action in buttons:
		for button in buttons[action]:
			var event = InputEventJoypadButton.new()
			event.button_index = button
			InputMap.action_add_event(action, event)
	for direction in [-1.0, 1.0]:
		var event = InputEventJoypadMotion.new()
		event.axis = JOY_AXIS_LEFT_X
		event.axis_value = direction
		InputMap.action_add_event("move_left" if direction < 0 else "move_right", event)

func apply_display() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if settings.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)

func clear_ui() -> void:
	for child in ui.get_children():
		ui.remove_child(child)
		child.queue_free()
	screen = Control.new()
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.add_child(screen)
	hud = null

func label_at(parent: Control, text: String, rect: Rect2, size: int = 22, heading: bool = false, color: Color = Color("f9e9c7")) -> Label:
	var label = Label.new()
	label.text = text
	label.position = rect.position
	label.size = rect.size
	label.add_theme_font_override("font", heading_font if heading else body_font)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label

func panel(parent: Control, rect: Rect2, alpha: float = 0.92) -> Panel:
	var node = Panel.new()
	node.position = rect.position
	node.size = rect.size
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.06, 0.11, alpha)
	style.border_color = Color("aa8651")
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	node.add_theme_stylebox_override("panel", style)
	parent.add_child(node)
	return node

func button(parent: Control, text: String, rect: Rect2, callback: Callable) -> Button:
	var node = Button.new()
	node.text = text
	node.position = rect.position
	node.size = rect.size
	node.add_theme_font_override("font", body_font)
	node.add_theme_font_size_override("font_size", 22)
	for state in ["normal", "hover", "pressed", "focus"]:
		var style = StyleBoxFlat.new()
		style.bg_color = Color("193737") if state == "normal" else Color("36534a")
		style.border_color = Color("b49966") if state == "normal" else Color("ffe0a0")
		style.set_border_width_all(1 if state == "normal" else 2)
		style.set_corner_radius_all(7)
		node.add_theme_stylebox_override(state, style)
	node.add_theme_color_override("font_color", Color("fff0cd"))
	node.pressed.connect(callback)
	parent.add_child(node)
	return node

func clear_world() -> void:
	if is_instance_valid(world):
		remove_child(world)
		world.queue_free()
	world = Node2D.new()
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(world)
	pickups.clear()
	enemies.clear()
	movers.clear()
	player = null
	painter = Presentation.new()
	painter.game = self
	painter.z_index = -10
	world.add_child(painter)

func show_title() -> void:
	continue_game()

func confirm_new() -> void:
	clear_ui()
	panel(screen, Rect2(340, 220, 600, 280))
	label_at(screen, "A fresh beginning?", Rect2(380, 245, 520, 60), 42, true)
	label_at(screen, "Your current journey will be replaced.", Rect2(380, 320, 520, 35), 21)
	button(screen, "Keep my journey", Rect2(380, 400, 245, 52), resume_game).grab_focus()
	button(screen, "Begin again", Rect2(655, 400, 245, 52), new_game)

func new_game() -> void:
	progress = {"level": 0, "checkpoint": -1, "collected": {}, "lanterns": {}, "finished": false}
	save_progress()
	start_level(0)

func continue_game() -> void:
	progress = Saves.read_progress(Levels.count())
	if progress.finished:
		show_finale()
	else:
		start_level(int(progress.level))

func start_level(index: int) -> void:
	get_tree().paused = false
	level_index = clampi(index, 0, Levels.count() - 1)
	mode = "play"
	data = Levels.get_level(level_index)
	clear_world()
	seen_messages.clear()
	for rect in data.platforms:
		var body = StaticBody2D.new()
		body.position = rect.position
		var collision = CollisionShape2D.new()
		var shape = RectangleShape2D.new()
		shape.size = rect.size
		collision.shape = shape
		collision.one_way_collision = rect.size.y < 80
		collision.one_way_collision_margin = 8.0
		collision.position = rect.size / 2.0
		body.add_child(collision)
		world.add_child(body)
	for item in data.moving_platforms:
		var mover = Mover.new()
		mover.setup(item.rect, item.travel, item.period)
		world.add_child(mover)
		var platform_art = PlatformVisual.new()
		platform_art.setup(item.rect.size, data.theme)
		mover.add_child(platform_art)
		movers.append(mover)
	for i in data.stars.size():
		pickups.append({"id": item_id("star", i), "pos": data.stars[i], "kind": "star"})
	for i in data.treats.size():
		pickups.append({"id": item_id("gift", i), "pos": data.treats[i].pos, "kind": data.treats[i].kind})
	for info in data.enemies:
		var enemy = Enemy.new()
		enemy.setup(info.kind, info.pos, info.patrol)
		world.add_child(enemy)
		enemies.append(enemy)
	player = Player.new()
	world.add_child(player)
	player.position = data.spawn
	if int(progress.level) == level_index and int(progress.checkpoint) >= 0 and int(progress.checkpoint) < data.checkpoints.size():
		player.position = data.checkpoints[int(progress.checkpoint)]
	player.checkpoint = player.position
	player.reset_physics_interpolation()
	player.attack_requested.connect(on_attack)
	player.damaged.connect(func(): sound.play("hurt"))
	player.landed.connect(func(): sound.play("land"))
	player.effect_requested.connect(on_effect)
	snap_camera_to_player()
	build_hud()
	toast_time = 0.0
	sound.theme(data.theme)
	progress.level = level_index
	save_progress()

func item_id(kind: String, index: int) -> String:
	return "%d_%s_%d" % [level_index, kind, index]

func star_count() -> int:
	var amount = 0
	for i in data.get("stars", []).size():
		if progress.collected.has(item_id("star", i)):
			amount += 1
	return amount

func build_hud() -> void:
	clear_ui()
	hud = screen
	# The world is the interface: a small status line, no panels or chapter titles.
	health_label = label_at(hud, "", Rect2(34, 24, 120, 32), 22)
	status_label = label_at(hud, "", Rect2(58, 57, 100, 28), 18)
	var star_icon = TextureRect.new()
	star_icon.texture = load("res://assets/art/v2/props/star.png")
	star_icon.position = Vector2(34, 60)
	star_icon.size = Vector2(18, 18)
	star_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	star_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hud.add_child(star_icon)
	hint_label = label_at(hud, "", Rect2(300, 654, 680, 34), 18)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	hint_label.add_theme_constant_override("shadow_offset_x", 1)
	hint_label.add_theme_constant_override("shadow_offset_y", 2)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("fullscreen"):
		settings.fullscreen = not settings.fullscreen
		apply_display()
		Saves.write_settings(settings)
	if event.is_action_pressed("pause"):
		if mode == "play":
			show_pause()
		elif mode == "pause":
			resume_game()
	if mode == "play" and event.is_action_pressed("interact"):
		interact()

func _physics_process(delta: float) -> void:
	total_time += delta
	if mode == "play" and is_instance_valid(player):
		var target = Vector2(clampf(player.position.x + player.velocity.x * 0.18, 640, float(data.length) - 640), 360)
		camera.position = camera.position.lerp(target, 1.0 - exp(-delta * 7.0))
		if player.position.y > float(data.get("kill_y", 950)):
			player.respawn()
			toast_time = 0.0
		for pickup in pickups:
			if not progress.collected.has(pickup.id) and player.position.distance_to(pickup.pos + Vector2(0, 35)) < 48:
				progress.collected[pickup.id] = true
				painter.burst(pickup.pos, Color("ffe8a2"), 16)
				sound.play("star" if pickup.kind == "star" else "gift")
				if pickup.kind == "star":
					pass
				save_progress()
		for i in data.checkpoints.size():
			var checkpoint_delta: Vector2 = player.position - data.checkpoints[i]
			if absf(checkpoint_delta.x) < 60 and checkpoint_delta.y >= -380 and checkpoint_delta.y <= 15 and int(progress.checkpoint) != i:
				progress.checkpoint = i
				player.checkpoint = data.checkpoints[i]
				player.health = 3
				sound.play("checkpoint")
				painter.burst(player.position - Vector2(0, 40), Color("9bdfc5"), 20)
				toast("Journey saved", 1.5)
				save_progress()
		for enemy in enemies:
			if is_instance_valid(enemy) and not enemy.defeated and (player.position - Vector2(0, 33)).distance_to(enemy.contact_center()) < enemy.contact_radius + 18:
				player.take_hit(enemy.position.x)
		toast_time = maxf(0.0, toast_time - delta)
		if toast_time <= 0:
			var text = ""
			if player.position.distance_to(data.exit) < 135:
				text = "E / Y  ·  continue" if star_count() >= int(data.required_stars) else "%d more stars" % (int(data.required_stars) - star_count())
			for pos in data.get("lanterns", []):
				if player.position.distance_to(pos) < 100:
					text = "E / Y · kindle this garden lantern"
			hint_label.text = text
		status_label.text = "%d / %d" % [star_count(), int(data.required_stars)]
		health_label.text = "● ".repeat(player.health) + "○ ".repeat(3 - player.health)
	elif mode == "finale":
		finale_time += delta
		if is_instance_valid(player):
			player.position.x = move_toward(player.position.x, 750, delta * 52)
			player.presentation_animation = "run" if player.position.x < 749 else "victory"
		if finale_time > 5.0 and screen.get_child_count() == 0:
			finale_message()
	if is_instance_valid(painter):
		painter.queue_redraw()

func gift_count() -> int:
	var amount = 0
	for key in progress.collected:
		if "_gift_" in str(key):
			amount += 1
	return amount

func on_attack(origin: Vector2, direction: float) -> void:
	sound.play("attack")
	painter.burst(origin + Vector2(direction * 54, -30), Color("ffe2ad"), 12)
	for enemy in enemies:
		if is_instance_valid(enemy) and not enemy.defeated:
			var offset = enemy.position - origin
			if absf(offset.x) < 130 and absf(offset.y) < 100 and offset.x * direction > -20:
				enemy.take_hit()
				painter.burst(enemy.position - Vector2(0, 25), Color("b9c7f2"), 16)

func snap_camera_to_player() -> void:
	if not is_instance_valid(player):
		return
	camera.position = Vector2(clampf(player.position.x, 640.0, float(data.get("length", 1280)) - 640.0), 360)
	camera.reset_physics_interpolation()
	camera.force_update_scroll()

func on_effect(kind: String, pos: Vector2) -> void:
	if kind == "respawn":
		snap_camera_to_player()
	if kind in ["jump", "dash"]:
		sound.play(kind)
	painter.burst(pos - Vector2(0, 12), Color("ffe1a0"), 7)

func interact() -> void:
	for i in data.get("lanterns", []).size():
		if player.position.distance_to(data.lanterns[i]) < 100:
			progress.lanterns[item_id("lantern", i)] = true
			sound.play("lantern")
			painter.burst(data.lanterns[i] - Vector2(0, 60), Color("fff0bf"), 24)
			toast("Faith. Hope. Love. Another lantern shines.", 2.6)
			save_progress()
	if player.position.distance_to(data.exit) < 135 and star_count() >= int(data.required_stars):
		for i in data.get("lanterns", []).size():
			if not progress.lanterns.has(item_id("lantern", i)):
				toast("Kindle the three garden lanterns to welcome the light.", 3.0)
				return
		sound.play("exit")
		progress.checkpoint = -1
		if level_index + 1 < Levels.count():
			start_level(level_index + 1)
		else:
			show_finale()

func toast(text: String, duration: float) -> void:
	toast_time = duration
	if is_instance_valid(hint_label):
		hint_label.text = text

func save_progress() -> void:
	if capture_mode:
		return
	if Saves.write_progress(progress) != OK and is_instance_valid(hint_label):
		toast("Your progress could not be saved. Please check free disk space.", 5)

func show_pause() -> void:
	mode = "pause"
	get_tree().paused = true
	clear_ui()
	panel(screen, Rect2(420, 135, 440, 460))
	label_at(screen, "Paused", Rect2(455, 158, 370, 70), 38, true)
	button(screen, "Continue", Rect2(470, 260, 340, 55), resume_game).grab_focus()
	button(screen, "Settings & controls", Rect2(470, 332, 340, 55), func(): show_settings(true))
	button(screen, "Restart journey", Rect2(470, 404, 340, 55), confirm_new)
	button(screen, "Save & quit", Rect2(470, 476, 340, 55), quit_game)

func resume_game() -> void:
	get_tree().paused = false
	mode = "play"
	build_hud()
	toast_time = 0

func show_settings(from_pause: bool) -> void:
	clear_ui()
	panel(screen, Rect2(260, 65, 760, 590))
	label_at(screen, "Settings", Rect2(310, 88, 660, 64), 45, true)
	var row = 185
	for key in ["music", "effects"]:
		label_at(screen, key.capitalize(), Rect2(310, row, 180, 40), 23)
		var slider = HSlider.new()
		slider.position = Vector2(500, row + 8)
		slider.size = Vector2(440, 30)
		slider.min_value = 0.0
		slider.max_value = 1.0
		slider.step = 0.05
		slider.value = settings[key]
		slider.value_changed.connect(func(value): settings[key] = value; sound.configure(settings); Saves.write_settings(settings))
		screen.add_child(slider)
		row += 65
	button(screen, "Toggle fullscreen  ·  F11", Rect2(310, 326, 660, 48), func(): settings.fullscreen = not settings.fullscreen; apply_display(); Saves.write_settings(settings))
	label_at(screen, "KEYBOARD\nA / D or arrows · move     Space · jump twice\nShift · dash    J · magic    E · interact    Esc · pause\n\nCONTROLLER\nStick / D-pad · move    A · jump    X · magic\nB / RB · dash    Y · interact    Start · pause", Rect2(310, 395, 660, 172), 18)
	button(screen, "Back", Rect2(310, 588, 660, 43), show_pause if from_pause else show_title).grab_focus()

func show_finale() -> void:
	get_tree().paused = false
	mode = "finale"
	finale_time = 0
	data = {"theme": "garden", "platforms": [Rect2(-200, 610, 1700, 180)], "checkpoints": [], "stars": [], "length": 1280}
	clear_world()
	camera.position = Vector2(640, 360)
	player = Player.new()
	world.add_child(player)
	player.position = Vector2(500, 610)
	player.enabled = false
	player.presentation_speed = 52.0
	player.reset_physics_interpolation()
	camera.reset_physics_interpolation()
	clear_ui()
	# Let the garden reveal itself without a title card.
	sound.theme("garden")
	progress.finished = true
	save_progress()

func finale_message() -> void:
	panel(screen, Rect2(65, 160, 590, 465), 0.94)
	label_at(screen, "Gerly, happy anniversary.", Rect2(100, 183, 530, 60), 39, true)
	var message = label_at(screen, "Thank you for the love we share.\nMay God guide our steps and fill our life with grace.\n\nI am grateful for you, and excited for our marriage.\n\nWith all my love.", Rect2(100, 260, 515, 225), 20)
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.custom_minimum_size = Vector2.ZERO
	message.size = Vector2(515, 225)
	message.clip_text = true
	label_at(screen, "Faith, hope, charity… the greatest of these is charity.\n1 Corinthians 13:13 · KJV (excerpt)", Rect2(100, 506, 520, 52), 17, false, Color("d8bf87"))
	button(screen, "With love · Credits", Rect2(100, 568, 510, 42), show_credits).grab_focus()

func show_credits() -> void:
	get_tree().paused = false
	mode = "credits"
	clear_ui()
	panel(screen, Rect2(240, 65, 800, 590), 0.96)
	label_at(screen, "Made for Gerly", Rect2(295, 90, 690, 72), 54, true)
	var text = "LOVE LOVES: A HOLIDAY NIGHT\nAn original gift about courage, faith and coming home.\n\nDesign, programming and original music · Codex agents\nOriginal illustrated assets · OpenAI image generation\nEngine · Godot 4.5.1 (MIT)\nType · Cormorant Garamond & Nunito (SIL OFL)\n\nInspired by Gabon's coast and equatorial forests.\nFictional places, fantasy clothing and characters.\nScripture · 1 Corinthians 13:13, King James Version\n\nThank you for bringing a little light into this world."
	label_at(screen, text, Rect2(295, 184, 690, 350), 21)
	button(screen, "Play again", Rect2(295, 573, 330, 48), new_game).grab_focus()
	button(screen, "Quit", Rect2(655, 573, 330, 48), quit_game)

func quit_game() -> void:
	if mode in ["play", "pause", "finale"]:
		save_progress()
	get_tree().quit()

func capture_sequence(destination: String) -> void:
	await get_tree().process_frame
	DirAccess.make_dir_recursive_absolute(destination)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(destination.path_join("title.png"))
	for i in Levels.count():
		progress.checkpoint = -1
		start_level(i)
		player.position = Vector2(610, 510)
		player.enabled = false
		camera.position = Vector2(860, 360)
		player.reset_physics_interpolation()
		camera.reset_physics_interpolation()
		await get_tree().create_timer(0.3).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(destination.path_join("level_%d.png" % (i + 1)))
	show_finale()
	await get_tree().create_timer(6.0).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(destination.path_join("finale.png"))
	print("CAPTURE_COMPLETE: ", destination)
	get_tree().quit()

func smoke_test() -> void:
	capture_mode = true
	for i in Levels.count():
		progress.checkpoint = -1
		start_level(i)
		await get_tree().physics_frame
		if player == null or pickups.size() < 6 or data.platforms.size() < 10:
			push_error("SMOKE_FAIL: level construction")
			get_tree().quit(1)
			return
		print("SMOKE level ", i, " loaded; platforms=", data.platforms.size(), " pickups=", pickups.size())
	show_pause()
	if not get_tree().paused:
		push_error("SMOKE_FAIL: pause")
		get_tree().quit(1)
		return
	resume_game()
	if get_tree().paused:
		push_error("SMOKE_FAIL: resume")
		get_tree().quit(1)
		return
	show_finale()
	await get_tree().process_frame
	if not progress.finished:
		push_error("SMOKE_FAIL: ending")
		get_tree().quit(1)
		return
	show_credits()
	print("SMOKE_PASS: construction, pause/resume, finale, credits")
	get_tree().quit()
