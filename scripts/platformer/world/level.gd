extends Node2D
## Runtime for one authored level. Builds it from a data dictionary (data/levels/*.gd), owns
## triggers, the camera and parallax, and reports progress to the game. Runs after the actors on
## every physics tick (priority 10), so the camera and parallax always use this tick's positions.

signal checkpoint_reached(index: int)
signal ability_gained(ability: String)
signal hint_requested(text: String)
signal level_finished
signal story_finished
## What the player should do right now ("" for nothing); the HUD shows it at the top.
signal objective_changed(text: String)
signal husk_freed

const HeroineScript := preload("res://scripts/platformer/actors/heroine.gd")
const HuskScript := preload("res://scripts/platformer/actors/thorn_husk.gd")
const PlatformScript := preload("res://scripts/platformer/actors/moving_platform.gd")
const CheckpointScript := preload("res://scripts/platformer/world/checkpoint.gd")
const SpringScript := preload("res://scripts/platformer/world/ability_spring.gd")
const GateScript := preload("res://scripts/platformer/world/thorn_gate.gd")
const HazardScript := preload("res://scripts/platformer/world/thorn_hazard.gd")
const GoalScript := preload("res://scripts/platformer/world/level_goal.gd")
const PoolScript := preload("res://scripts/platformer/world/water_pool.gd")
const SproutScript := preload("res://scripts/platformer/world/sprout.gd")
const VIEW := Vector2(1280, 720)
const CAMERA_LIFT := 150.0
const LOOK_AHEAD := 80.0
const LOOK_AHEAD_RATE := 260.0     # px/s the look-ahead swings when she turns
const FOLLOW_X := 10.0             # exponential follow rates (1/s)
const FOLLOW_Y_GROUNDED := 6.0
const FOLLOW_Y_AIRBORNE := 3.0     # slower vertically in the air so jumps don't bob the view
const EXIT_WALK_TIME := 0.9
const EXIT_EDGE_MARGIN := 140.0
const GATE_PROMPT_RANGE := 760.0   # px before a closed gate where its objective appears
const GOAL_PROMPT_RANGE := 640.0
const GIFT_TIME := 1.8
const STORY_END_TIME := 5.2
## Ground offsets from the source where sprouts rise when it flows (plus where husks fell).
const SOURCE_SPROUTS := [-380.0, -300.0, -230.0, 230.0, 310.0, 390.0]
## Heroine/effect kinds that also have a sound slot of the same name.
const SOUND_KINDS := ["jump", "land", "footstep", "slash", "hit", "dash", "leap", "hurt", "respawn"]

var data: Dictionary = {}
var start_abilities: Array = []
var start_checkpoint := 0
var highest_checkpoint := 0   # checkpoints only move forward: no saving backwards, no heal farming
var audio: Node   # AudioDirector, optional

var heroine: CharacterBody2D
var camera: Camera2D
var backdrop: Node2D
var terrain: Node2D
var fx: Node2D
var enemies: Array[Node] = []
var springs: Array[Node] = []
var checkpoints: Array[Node] = []
var gates: Array[Node] = []
var hazards: Array[Node] = []
var pools: Array[Node] = []
var platforms: Array[Node] = []
var goal: Node2D
var camera_center := Vector2.ZERO
var look_ahead := 0.0
var finishing := false
var objective := ""
var finish_time := 0.0
var tick := 0
## Gameplay log for tests and the trace preview: [{tick, event, detail}].
var events: Array[Dictionary] = []

func setup(level_data: Dictionary, abilities: Array, checkpoint_index: int, audio_director: Node = null) -> void:
	data = level_data
	start_abilities = abilities.duplicate()
	start_checkpoint = checkpoint_index
	highest_checkpoint = checkpoint_index
	assert(str(level_data.goal.kind) in ["exit", "source"], "goal.kind must be 'exit' or 'source'")
	audio = audio_director

func _ready() -> void:
	process_physics_priority = 10
	InputSetup.ensure()
	var bounds: Rect2 = data.bounds
	var theme := str(data.get("theme", "forest"))
	backdrop = preload("res://scripts/platformer/world/parallax_backdrop.gd").new()
	backdrop.name = "Backdrop"
	add_child(backdrop)
	backdrop.build(theme, bounds.size.x, data.get("foreground", []), Vector2(640, 420))
	terrain = preload("res://scripts/platformer/world/terrain.gd").new()
	terrain.name = "Terrain"
	add_child(terrain)
	terrain.build(data.solids, data.get("one_way", []), theme)
	for area in data.get("water", []):
		var pool := PoolScript.new()
		pool.setup(area, theme)
		add_child(pool)
		pools.append(pool)
	for area in data.get("thorns", []):
		var hazard := HazardScript.new()
		hazard.setup(area)
		add_child(hazard)
		hazards.append(hazard)
	for entry in data.get("moving", []):
		var slab := PlatformScript.new()
		slab.setup(entry.rect, entry.get("path", []), float(entry.get("period", 4.0)), theme)
		add_child(slab)
		platforms.append(slab)
	goal = GoalScript.new()
	goal.name = "Goal"
	goal.setup(data.goal.position, str(data.goal.kind))
	add_child(goal)
	var checkpoint_list: Array = data.checkpoints
	for i in checkpoint_list.size():
		var stone := CheckpointScript.new()
		stone.setup(checkpoint_list[i], i)
		stone.active = i <= start_checkpoint
		add_child(stone)
		checkpoints.append(stone)
	for entry in data.get("springs", []):
		var spring := SpringScript.new()
		spring.setup(entry.position, entry.ability, start_abilities.has(entry.ability))
		add_child(spring)
		springs.append(spring)
	var spawn_index := clampi(start_checkpoint, 0, checkpoint_list.size() - 1)
	var spawn: Vector2 = checkpoint_list[spawn_index]
	heroine = HeroineScript.new()
	heroine.name = "Heroine"
	heroine.position = spawn
	heroine.kill_y = float(data.kill_y)
	heroine.z_index = 10
	var light: Color = AssetLibrary.theme_colours(theme).light
	heroine.modulate = light
	add_child(heroine)
	heroine.checkpoint = spawn
	heroine.set_abilities(start_abilities)
	for entry in data.get("enemies", []):
		var husk := HuskScript.new()
		husk.setup(entry.position, entry.min_x, entry.max_x, str(entry.get("kind", "husk")))
		husk.target = heroine
		husk.modulate = light
		husk.defeated.connect(_on_enemy_defeated)
		husk.winding_up.connect(func(_h: Node) -> void: _sound("enemy_windup"))
		add_child(husk)
		enemies.append(husk)
	for entry in data.get("gates", []):
		var guards: Array[Node] = []
		for index in entry.get("guards", []):
			guards.append(enemies[int(index)])
		var gate := GateScript.new()
		gate.setup(entry.rect, guards)
		for guard in guards:
			guard.guardian = true
		add_child(gate)
		gates.append(gate)
	_keep_earlier_progress()
	fx = preload("res://scripts/platformer/fx/water_fx.gd").new()
	fx.name = "WaterFX"
	fx.follow_target = heroine
	add_child(fx)
	heroine.fx_requested.connect(_on_fx)
	heroine.respawned.connect(func() -> void:
		_log("respawn", str(heroine.global_position))
		_snap_camera())
	camera = Camera2D.new()
	camera.name = "Camera"
	camera.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	camera.position_smoothing_enabled = false
	add_child(camera)
	camera.make_current()
	_snap_camera()
	if audio:
		audio.play_music(str(data.get("music", theme)))

func _physics_process(delta: float) -> void:
	tick += 1
	if finishing:
		_update_finish(delta)
	elif not heroine.is_respawning():
		_check_triggers()
	_update_objective()
	_update_camera(delta)

## Objective priority: a closed gate ahead > the goal nearby > an authored hint zone.
func _update_objective() -> void:
	var text := ""
	if not finishing:
		var x: float = heroine.global_position.x
		for gate in gates:
			var ahead: float = gate.rect.position.x - x
			if not gate.open and ahead > -40.0 and ahead < GATE_PROMPT_RANGE:
				var left: int = gate.guardians_left()
				text = "Defeat the thorn husks to open the gate — %d left" % left if left > 1 else "Defeat the last thorn husk to open the gate"
				break
		if text == "" and absf(goal.global_position.x - x) < GOAL_PROMPT_RANGE and not _gate_between(x, goal.global_position.x):
			text = "Walk into the stone arch to go on" if goal.kind == "exit" else "Reach the sacred rock"
		if text == "":
			for zone in data.get("hints", []):
				if x >= float(zone.from) and x <= float(zone.to):
					text = str(zone.text)
					break
	if text != objective:
		objective = text
		objective_changed.emit(text)

func _gate_between(a: float, b: float) -> bool:
	for gate in gates:
		var gx: float = gate.rect.get_center().x
		if not gate.open and gx > minf(a, b) and gx < maxf(a, b):
			return true
	return false

func _check_triggers() -> void:
	var body: Rect2 = heroine.body_rect()
	var feet: Vector2 = heroine.global_position
	for pool in pools:
		var area: Rect2 = pool.rect
		if feet.x > area.position.x and feet.x < area.end.x and feet.y > area.position.y + 12.0:
			_log("fell", str(feet.round()))
			fx.spawn("land", Vector2(feet.x, area.position.y), 1.0)
			heroine.fall_out()
			return
	for hazard in hazards:
		if body.intersects(hazard.hurt_rect()):
			_log("thorns", str(feet.round()))
			heroine.hazard_hit()
			return
	for spring in springs:
		if not spring.taken and body.intersects(spring.trigger_rect()):
			spring.take()
			heroine.grant(spring.ability)
			fx.spawn("spring", spring.global_position + Vector2(0, -40), 1.0)
			_sound("spring")
			hint_requested.emit(spring.hint())
			ability_gained.emit(spring.ability)
			_log("ability", spring.ability)
	for stone in checkpoints:
		if stone.index > highest_checkpoint and body.intersects(stone.trigger_rect()):
			highest_checkpoint = stone.index
			stone.activate()
			heroine.checkpoint = stone.global_position
			heroine.heal_full()
			fx.spawn("checkpoint", stone.global_position + Vector2(0, -96), 1.0)
			_sound("checkpoint")
			checkpoint_reached.emit(stone.index)
			_log("checkpoint", str(stone.index))
	for husk in enemies:
		if husk.is_alive() and husk.can_damage() and body.intersects(husk.hurtbox()):
			if heroine.take_damage(1, husk.global_position.x):
				_log("damaged", str(heroine.health))
	for gate in gates:
		if gate.check_guardians():
			fx.spawn("spring", gate.rect.get_center() + Vector2(0, gate.rect.size.y * 0.3), 1.0)
			_sound("gate_open")
			_log("gate_open", str(gates.find(gate)))
	if body.intersects(goal.trigger_rect()) and (goal.kind == "exit" or heroine.grounded):
		_begin_finish()

func _begin_finish() -> void:
	finishing = true
	finish_time = 0.0
	if goal.kind == "exit":
		_log("exit", "")
		_sound("level_exit")
		heroine.scripted_input = {"axis": 1.0 if goal.global_position.x >= heroine.global_position.x else -1.0}
		return
	_log("restored", "")
	heroine.velocity = Vector2.ZERO
	heroine.facing = 1.0 if goal.global_position.x >= heroine.global_position.x else -1.0
	heroine.play_cinematic("restore")
	# Her three gifts of water leave her and return to the source.
	var source_point := goal.global_position + Vector2(0, -235)
	for i in 3:
		fx.spawn_gift(heroine.global_position + Vector2(0, -50), source_point, 0.35 * float(i))
	heroine.set_abilities([])

func _grow_sprout(at: Vector2) -> void:
	var sprout := SproutScript.new()
	sprout.position = at
	add_child(sprout)

func _update_finish(delta: float) -> void:
	finish_time += delta
	if goal.kind == "exit":
		# Stop walking before the camera's clamped edge so she never leaves the frame.
		var bounds: Rect2 = data.bounds
		var x := heroine.global_position.x
		if x > bounds.end.x - EXIT_EDGE_MARGIN or x < bounds.position.x + EXIT_EDGE_MARGIN:
			heroine.scripted_input = {"axis": 0.0}
		if finish_time >= EXIT_WALK_TIME:
			finishing = false
			set_physics_process(false)
			level_finished.emit()
		return
	if finish_time >= GIFT_TIME and not goal.active:
		goal.activate()
		_sound("restore")
		for husk in enemies:
			if not husk.is_alive():
				_grow_sprout(husk.global_position)
		for offset in SOURCE_SPROUTS:
			_grow_sprout(goal.global_position + Vector2(offset, 0))
	if finish_time >= STORY_END_TIME:
		finishing = false
		set_physics_process(false)
		story_finished.emit()

func _on_fx(kind: String, at: Vector2, direction: float) -> void:
	fx.spawn(kind, at, direction)
	if kind in SOUND_KINDS:
		_sound(kind)

## Rebuilt from a later checkpoint (Continue, Restart, a lost drop's reload): husks that started
## before that checkpoint were already freed and stay freed, and gates they guarded stay open.
func _keep_earlier_progress() -> void:
	if start_checkpoint <= 0 or start_checkpoint >= data.checkpoints.size():
		return
	var line: float = data.checkpoints[start_checkpoint].x
	for husk in enemies:
		if husk.global_position.x < line:
			husk.free_silently()
	for gate in gates:
		if gate.guardians_left() == 0 and not gate.open:
			gate.open_now()

func _on_enemy_defeated(husk: Node) -> void:
	_sound("enemy_defeated")
	husk_freed.emit()
	_log("enemy_defeated", str(enemies.find(husk)))

func _sound(id: String) -> void:
	if audio:
		audio.play(id)

func _log(event_name: String, detail: String) -> void:
	events.append({"tick": tick, "event": event_name, "detail": detail})

func has_event(event_name: String) -> bool:
	return events.any(func(entry: Dictionary) -> bool: return entry.event == event_name)

# --- Camera --------------------------------------------------------------------------------

func _camera_target() -> Vector2:
	return heroine.global_position + Vector2(look_ahead, -CAMERA_LIFT)

func _clamp_center(center: Vector2) -> Vector2:
	var bounds: Rect2 = data.bounds
	return Vector2(
		clampf(center.x, bounds.position.x + VIEW.x * 0.5, bounds.end.x - VIEW.x * 0.5),
		clampf(center.y, bounds.position.y + VIEW.y * 0.5, bounds.end.y - VIEW.y * 0.5))

func _update_camera(delta: float) -> void:
	look_ahead = move_toward(look_ahead, heroine.facing * LOOK_AHEAD, LOOK_AHEAD_RATE * delta)
	var target := _camera_target()
	var follow_x := 1.0 - exp(-FOLLOW_X * delta)
	var follow_y := 1.0 - exp(-(FOLLOW_Y_GROUNDED if heroine.grounded else FOLLOW_Y_AIRBORNE) * delta)
	camera_center = _clamp_center(Vector2(lerpf(camera_center.x, target.x, follow_x), lerpf(camera_center.y, target.y, follow_y)))
	camera.position = camera_center
	backdrop.follow(camera_center)

func _snap_camera() -> void:
	look_ahead = heroine.facing * LOOK_AHEAD
	camera_center = _clamp_center(_camera_target())
	if camera:
		camera.position = camera_center
		camera.reset_physics_interpolation()
	if backdrop:
		backdrop.follow(camera_center)
		backdrop.reset_physics_interpolation()
		for child in backdrop.get_children():
			if child is CanvasItem:
				child.reset_physics_interpolation()
