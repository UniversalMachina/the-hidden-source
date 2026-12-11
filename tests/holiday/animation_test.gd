extends SceneTree
## Observable pose/state tests using real physics input; silent and headless.
var player
var world: Node2D
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func frames(count: int) -> void:
	for i in count:
		await physics_frame
		await process_frame

func check(condition: bool, message: String) -> void:
	checks += 1
	if condition:
		print("PASS: ", message)
	else:
		failures += 1
		printerr("FAIL: ", message)

func artwork() -> Sprite2D:
	return player.get_node("HeroArtwork") as Sprite2D

func reset_player() -> void:
	for action in ["move_left", "move_right", "jump", "dash", "attack"]:
		Input.action_release(action)
	player.enabled = true
	player.presentation_animation = ""
	player.victory = false
	player.checkpoint = Vector2(0, 600)
	player.respawn()
	player.invulnerability_remaining = 0.0
	player.attack_cooldown_remaining = 0.0
	await frames(12)

func measure_run(strength: float) -> Dictionary:
	await reset_player()
	Input.action_press("move_right", strength)
	await frames(30)
	var start: float = player.position.x
	var changes := 0
	var last_frame := artwork().frame
	for i in 120:
		await frames(1)
		if artwork().frame != last_frame:
			changes += 1
		last_frame = artwork().frame
	return {"distance": player.position.x - start, "changes": changes, "state": player.animation_state}

func attack_trace(strength: float) -> Array[int]:
	await reset_player()
	if strength > 0:
		Input.action_press("move_right", strength)
	await frames(60)
	Input.action_press("attack")
	var result: Array[int] = []
	for i in 12:
		await frames(1)
		result.append(artwork().frame)
		if i == 0:
			Input.action_release("attack")
	return result

func run_with_interruption(interrupted: bool) -> Dictionary:
	await reset_player()
	Input.action_press("move_right")
	for i in 60:
		if interrupted and i == 20:
			Input.action_press("attack")
		if i == 21:
			Input.action_release("attack")
		await frames(1)
	return {"x": player.position.x, "frame": artwork().frame, "state": player.animation_state}

func run() -> void:
	for action in ["move_left", "move_right", "jump", "dash", "attack"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	world = Node2D.new()
	root.add_child(world)
	var ground := StaticBody2D.new()
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(20000, 100)
	collider.shape = shape
	collider.position = Vector2(0, 650)
	ground.add_child(collider)
	world.add_child(ground)
	player = load("res://scripts/holiday/player.gd").new()
	player.position = Vector2(0, 600)
	world.add_child(player)
	await frames(12)
	var slow := await measure_run(0.2)
	var full := await measure_run(1.0)
	print("MEASURE slow=", slow, " full=", full)
	check(slow.state == "run" and full.state == "run", "Both analog slow motion and full-speed motion use the run state")
	check(absf(float(slow.changes) / float(full.changes) - float(slow.distance) / float(full.distance)) < 0.055, "Run pose cadence follows distance at slow and full speed")
	check(int(full.changes) >= 27 and int(full.changes) <= 29, "Full-speed cycle retains approximately 14 authored poses per second")
	await reset_player()
	Input.action_press("move_right", 0.12)
	await frames(8)
	var stayed_running := true
	for i in 30:
		Input.action_press("move_right", 0.09 if i % 2 == 0 else 0.12)
		await frames(1)
		stayed_running = stayed_running and player.animation_state == "run"
	check(stayed_running, "Small analog speed fluctuations do not flicker between idle and run")
	Input.action_release("move_right")
	await frames(12)
	check(player.animation_state == "idle" and absf(player.velocity.x) < 0.01, "Stopping returns to idle without continuing a run cycle")
	Input.action_press("move_right")
	await frames(1)
	check(artwork().frame == int(player.animations.run.frames[0]), "A fresh run starts from the authored contact pose after a full stop")
	var active_definition: Dictionary = player.animations.run
	var expected_texture := str(active_definition.get("texture", player.animation_contract.texture))
	var expected_contract := "res://assets/art/v3/animations.json" if FileAccess.file_exists("res://assets/art/v3/animations.json") else "res://assets/art/v2/animations.json"
	print("ANIMATION_CONTRACT path=", player.animation_contract_path, " texture=", artwork().texture.resource_path, " grid=", artwork().hframes, "x", artwork().vframes)
	check(player.animation_contract_path == expected_contract and artwork().texture != null and artwork().texture.resource_path == expected_texture, "Runtime run texture matches the authoritative animation contract")
	check(artwork().hframes == int(active_definition.get("columns", player.animation_contract.columns)) and artwork().vframes == int(active_definition.get("rows", player.animation_contract.rows)), "Runtime atlas grid follows the selected animation contract")
	var idle_attack := await attack_trace(0.0)
	var slow_attack := await attack_trace(0.2)
	print("MEASURE idle_attack=", idle_attack, " slow_attack=", slow_attack)
	check(idle_attack == slow_attack, "Attack pose timing is independent of preceding slow-run cadence")
	check(idle_attack.has(15) and idle_attack.has(16) and idle_attack.has(17), "All three authored attack poses appear within the attack window")
	var uninterrupted := await run_with_interruption(false)
	var interrupted := await run_with_interruption(true)
	print("MEASURE uninterrupted=", uninterrupted, " interrupted=", interrupted)
	check(absf(uninterrupted.x - interrupted.x) < 0.01, "Animation-only interruption leaves measured movement unchanged")
	check(uninterrupted.frame == interrupted.frame and interrupted.state == "run", "Brief attack preserves the underlying run stride phase")
	await reset_player()
	Input.action_press("move_right")
	await frames(25)
	Input.action_release("move_right")
	Input.action_press("move_left")
	await frames(1)
	check(player.facing < 0 and player.velocity.x > 0 and not artwork().flip_h, "Reversal keeps attack facing responsive while run art follows current travel")
	await frames(12)
	check(player.velocity.x < 0 and artwork().flip_h, "Run art turns when actual travel reverses")
	Input.action_release("move_left")
	await frames(12)
	Input.action_press("move_right", 0.12)
	await frames(8)
	check(player.velocity.x > 0 and player.facing > 0 and not artwork().flip_h, "Low analog input updates combat facing consistently with visible travel")
	await reset_player()
	Input.action_press("move_right")
	await frames(20)
	Input.action_press("jump")
	await frames(20)
	Input.action_release("jump")
	var moving_landing_state := "not_landed"
	for i in 90:
		await frames(1)
		if player.is_on_floor():
			moving_landing_state = player.animation_state
			break
	check(moving_landing_state == "run", "A moving landing resumes gait immediately instead of sliding in a planted pose")
	await reset_player()
	Input.action_press("jump")
	await frames(20)
	Input.action_release("jump")
	var still_landing_state := "not_landed"
	for i in 90:
		await frames(1)
		if player.is_on_floor():
			still_landing_state = player.animation_state
			break
	check(still_landing_state == "land", "A stationary landing retains its authored landing pose")
	await reset_player()
	var wall := StaticBody2D.new()
	var wall_collider := CollisionShape2D.new()
	var wall_shape := RectangleShape2D.new()
	wall_shape.size = Vector2(100, 240)
	wall_collider.shape = wall_shape
	wall_collider.position = Vector2(550, 480)
	wall.add_child(wall_collider)
	world.add_child(wall)
	Input.action_press("move_right")
	await frames(110)
	var blocked_x: float = player.position.x
	var wall_idle := true
	for i in 30:
		await frames(1)
		wall_idle = wall_idle and player.animation_state == "idle"
	check(wall_idle and absf(player.position.x - blocked_x) < 0.1, "Holding input against a solid wall stays idle without cycling a stationary gait")
	wall.queue_free()
	await frames(2)
	await reset_player()
	var mover = load("res://scripts/holiday/moving_platform.gd").new()
	mover.setup(Rect2(200, 470, 220, 30), Vector2(160, 0), 3.0)
	world.add_child(mover)
	player.checkpoint = Vector2(270, 470)
	player.respawn()
	await frames(12)
	var rider_start: float = player.position.x
	var rider_idle := true
	for i in 50:
		await frames(1)
		rider_idle = rider_idle and player.animation_state == "idle"
	check(rider_idle and player.position.x > rider_start + 40 and player.is_on_floor(), "A stationary moving-platform rider stays idle while the platform carries her")
	mover.queue_free()
	await frames(2)
	await reset_player()
	player.enabled = false
	player.presentation_animation = "run"
	player.presentation_speed = 52.0
	await frames(2)
	var static_frame := artwork().frame
	await frames(60)
	check(artwork().frame == static_frame, "Disabled run override does not walk in place without displacement")
	var cinematic_changes := 0
	var last_frame := artwork().frame
	for i in 60:
		player.position.x += 52.0 / 60.0
		await frames(1)
		if artwork().frame != last_frame:
			cinematic_changes += 1
		last_frame = artwork().frame
	check(cinematic_changes >= 1 and cinematic_changes <= 3, "Slow cinematic motion uses displacement-matched cadence")
	player.presentation_animation = "victory"
	await frames(22)
	check(player.animation_state == "victory" and artwork().frame in [19, 20, 21], "Cinematic victory remains a timed authored animation")
	var foot := artwork().position + Vector2(0, 80) * artwork().scale
	check(foot.length() < 0.001, "Authored feet pivot remains aligned with the physics origin")
	print("ANIMATION_RESULT: ", checks, " checks, ", failures, " failures")
	world.queue_free()
	player = null
	await frames(3)
	quit(1 if failures else 0)
