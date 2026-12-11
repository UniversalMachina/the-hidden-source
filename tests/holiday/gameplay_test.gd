extends SceneTree

var failures := 0
var checks := 0
var world: Node2D
var player
var attacks := 0
var effects: Array[String] = []

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + message)
	else:
		print("PASS: " + message)

func frames(number: int) -> void:
	for i in range(number):
		await physics_frame
		await process_frame

func release_inputs() -> void:
	for action in ["move_left", "move_right", "jump", "dash", "attack"]:
		Input.action_release(action)

func reset_player(at: Vector2 = Vector2(0, 600)) -> void:
	release_inputs()
	player.checkpoint = at
	player.respawn()
	player.invulnerability_remaining = 0.0
	await frames(4)

func jump_height(hold_frames: int) -> float:
	await reset_player()
	Input.action_press("jump")
	var top := 600.0
	for frame in range(60):
		if frame == hold_frames:
			Input.action_release("jump")
		await frames(1)
		top = minf(top, player.position.y)
	release_inputs()
	return 600.0 - top

func run() -> void:
	for action in ["move_left", "move_right", "jump", "dash", "attack"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	world = Node2D.new()
	root.add_child(world)
	var ground := StaticBody2D.new()
	ground.collision_layer = 1
	ground.collision_mask = 0
	var shape := RectangleShape2D.new()
	shape.size = Vector2(1800, 100)
	var collider := CollisionShape2D.new()
	collider.shape = shape
	collider.position = Vector2(300, 650)
	ground.add_child(collider)
	world.add_child(ground)
	player = load("res://scripts/holiday/player.gd").new()
	player.position = Vector2(0, 600)
	world.add_child(player)
	player.attack_requested.connect(func(_origin: Vector2, _direction: float): attacks += 1)
	player.effect_requested.connect(func(kind: String, _position: Vector2): effects.append(kind))
	await frames(8)
	check(player.is_on_floor(), "Player stands on collision-aligned feet")
	check(absf(player.position.y - 600.0) < 1.0, "Feet origin remains at ground top")
	Input.action_press("move_right")
	await frames(30)
	check(player.velocity.x > 340.0 and player.position.x > 130.0, "Run accelerates to 350 px/s and advances")
	Input.action_release("move_right")
	await frames(10)
	check(absf(player.velocity.x) < 0.1, "Ground braking stops within ten physics frames")
	var full_height := await jump_height(35)
	var short_height := await jump_height(3)
	print("MEASURE: full_jump=%.2f px short_jump=%.2f px" % [full_height, short_height])
	check(full_height > 140.0 and full_height < 165.0, "Held first jump reaches intended 150px arc")
	check(short_height < full_height * 0.7, "Early release produces a meaningfully shorter jump")
	await reset_player()
	Input.action_press("jump")
	await frames(20)
	Input.action_release("jump")
	await frames(1)
	Input.action_press("jump")
	await frames(1)
	check(player.jumps_used == 2 and player.velocity.y < -600.0, "Second press performs an aerial double jump")
	Input.action_release("jump")
	await frames(1)
	var before_third: float = player.velocity.y
	Input.action_press("jump")
	await frames(1)
	check(player.jumps_used == 2 and player.velocity.y > before_third, "A third airborne jump is rejected")
	await reset_player(Vector2(1190, 600))
	player.position.x = 1240.0
	await frames(3)
	Input.action_press("jump")
	await frames(1)
	check(player.jumps_used == 1 and player.velocity.y < -650.0, "Coyote jump uses first jump after walking off a ledge")
	await reset_player()
	player.position = Vector2(0, 570)
	player.velocity = Vector2(0, 300)
	await frames(2)
	player.jumps_used = 2
	player.coyote_remaining = 0.0
	Input.action_press("jump")
	await frames(7)
	check(player.velocity.y < -500.0, "Jump buffered immediately before landing fires after contact")
	await reset_player(Vector2(0, 100))
	var dash_start: float = player.position.x
	Input.action_press("dash")
	await frames(8)
	check(player.position.x - dash_start > 95.0, "Dash travels quickly and remains responsive")
	check(not player.dash_available, "Air dash is spent until grounded")
	Input.action_release("dash")
	await frames(20)
	Input.action_press("dash")
	await frames(1)
	check(player.dash_remaining <= 0.0, "A second dash is rejected before landing")
	await reset_player()
	Input.action_press("attack")
	await frames(1)
	check(attacks == 1 and effects.has("attack"), "Attack immediately emits origin, direction and visual effect")
	Input.action_release("attack")
	await frames(1)
	Input.action_press("attack")
	await frames(1)
	check(attacks == 1, "Attack cooldown prevents input spam")
	player.take_hit(-50)
	player.take_hit(-50)
	check(player.health == 2 and player.velocity.x > 0.0, "Damage applies knockback and blocks repeated contact")
	await frames(85)
	check(player.invulnerability_remaining <= 0.0, "Damage invulnerability expires")
	player.checkpoint = Vector2(80, 600)
	player.position = Vector2(200, 1000)
	await frames(1)
	check(player.position.distance_to(player.checkpoint) < 1.0 and player.health == 3, "Falling instantly restores checkpoint and full health")
	player.invulnerability_remaining = 0.0
	player.health = 1
	player.take_hit(0)
	check(player.health == 3 and player.position.distance_to(player.checkpoint) < 1.0, "Last health loss rapidly restores checkpoint")
	player.enabled = false
	var frozen_position: Vector2 = player.position
	Input.action_press("move_right")
	await frames(10)
	check(player.position == frozen_position, "Disabling player freezes gameplay input")
	player.presentation_animation = "run"
	await frames(2)
	check(player.animation_state == "run", "Disabled scripted motion preserves presentation animation override")
	player.presentation_animation = "victory"
	await frames(2)
	check(player.animation_state == "victory", "Disabled finale can switch to victory animation")
	player.presentation_animation = ""
	player.enabled = true
	release_inputs()
	var enemy = load("res://scripts/holiday/enemy.gd").new()
	enemy.setup("puff", Vector2(500, 600), 80.0)
	world.add_child(enemy)
	await frames(30)
	check(enemy.position.x > 500.0 and enemy.position.x < 580.1, "Ground creature remains within assigned patrol")
	check(enemy.take_hit() and not enemy.take_hit() and enemy.defeated, "Enemy defeat is idempotent and immediately prevents contact")
	await frames(20)
	check(not enemy.visible, "Defeated creature fades out")
	var platform = load("res://scripts/holiday/moving_platform.gd").new()
	platform.setup(Rect2(200, 470, 220, 30), Vector2(170, 0), 3.0)
	world.add_child(platform)
	await reset_player(Vector2(270, 470))
	var ride_start: float = player.position.x
	await frames(30)
	check(player.is_on_floor() and player.position.x > ride_start + 10.0, "Moving platform carries the grounded player")
	check(platform.get_rect().position == platform.global_position, "Moving platform exposes current collision-aligned render rect")
	platform.setup(Rect2(200, 470, 220, 30), Vector2.ZERO, 3.0)
	await reset_player(Vector2(270, 600))
	Input.action_press("jump")
	await frames(12)
	check(player.position.y < 510.0 and player.velocity.y < -300.0, "Elevated moving platform allows a jump through its underside")
	await frames(35)
	check(player.is_on_floor() and absf(player.position.y - 470.0) < 1.0, "Player lands on moving platform after jumping through it")
	Input.action_release("jump")
	platform.queue_free()
	ground.queue_free()
	await frames(2)
	for rect in [Rect2(-200, 600, 500, 100), Rect2(500, 600, 400, 100), Rect2(1010, 495, 350, 36)]:
		var body := StaticBody2D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		var rect_shape := RectangleShape2D.new()
		rect_shape.size = rect.size
		var rect_collider := CollisionShape2D.new()
		rect_collider.shape = rect_shape
		rect_collider.position = rect.get_center()
		body.add_child(rect_collider)
		world.add_child(body)
	await reset_player(Vector2(180, 600))
	Input.action_press("move_right")
	await frames(15)
	Input.action_press("jump")
	await frames(50)
	check(player.position.x > 500.0 and player.is_on_floor(), "Single held jump crosses a 200px coastal ground gap")
	release_inputs()
	await reset_player(Vector2(780, 600))
	Input.action_press("move_right")
	await frames(15)
	Input.action_press("jump")
	await frames(40)
	check(player.position.x > 1010.0 and absf(player.position.y - 495.0) < 1.0, "Single held jump reaches a 105px rise across a 110px gap")
	print("GAMEPLAY RESULT: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
