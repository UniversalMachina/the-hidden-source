extends SceneTree
## Headless controller, ability, encounter and level-route checks for The Dry Falls.
## Uses scripted input on the real level and real physics; no window or audio.

const LevelScript := preload("res://scripts/platformer/world/level.gd")
const Arena := preload("res://tests/fixtures/test_arena.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(value: bool, label: String) -> void:
	checks += 1
	if value:
		print("PASS: ", label)
	else:
		failures += 1
		printerr("FAIL: ", label)

func fresh() -> Node:
	var level: Node = LevelScript.new()
	level.setup(Arena.layout(), ["sword", "dash", "leap"], 0)
	root.add_child(level)
	await physics_frame
	await physics_frame
	return level

func done(level: Node) -> void:
	level.queue_free()
	await process_frame

func place(level: Node, at: Vector2) -> void:
	var hero: Node = level.heroine
	hero.global_position = at
	hero.velocity = Vector2.ZERO
	hero.reset_physics_interpolation()
	hero.scripted_input = {"axis": 0.0}
	for i in 6:
		await physics_frame

func ticks(level: Node, count: int, input: Dictionary) -> void:
	level.heroine.scripted_input = input
	for i in count:
		await physics_frame

## Returns apex height (px above start) for a jump held for hold_ticks.
func jump_apex(level: Node, hold_ticks: int) -> float:
	await place(level, Vector2(300, 600))
	var hero: Node = level.heroine
	var start_y: float = hero.global_position.y
	var best := 0.0
	for i in 90:
		hero.scripted_input = {"axis": 0.0, "jump": i < hold_ticks}
		await physics_frame
		best = maxf(best, start_y - hero.global_position.y)
	return best

func run() -> void:
	var level: Node = await fresh()
	var hero: Node = level.heroine
	check(Engine.physics_ticks_per_second == 60 and ProjectSettings.get_setting("physics/common/physics_interpolation"), "60 Hz fixed physics with render interpolation enabled")

	# --- Run speed and responsiveness ---
	await place(level, Vector2(200, 600))
	var t := 0
	while hero.velocity.x < hero.RUN_SPEED - 0.5 and t < 60:
		await ticks(level, 1, {"axis": 1.0})
		t += 1
	check(t <= 8, "reaches full run speed within 8 ticks (%d)" % t)
	await ticks(level, 30, {"axis": 1.0})
	var x0: float = hero.global_position.x
	await ticks(level, 60, {"axis": 1.0})
	check(absf(hero.global_position.x - x0 - hero.RUN_SPEED) < 2.0, "cruise covers 300 px per second on flat ground")
	t = 0
	while absf(hero.velocity.x) > 0.5 and t < 60:
		await ticks(level, 1, {"axis": 0.0})
		t += 1
	check(t <= 7, "stops within 7 ticks of release (%d)" % t)
	await ticks(level, 30, {"axis": 1.0})
	t = 0
	while hero.velocity.x > -hero.RUN_SPEED + 0.5 and t < 60:
		await ticks(level, 1, {"axis": -1.0})
		t += 1
	check(t <= 12 and hero.facing < 0.0, "full reversal within 12 ticks and facing flips (%d)" % t)

	# --- Variable jump ---
	var full := await jump_apex(level, 40)
	var tap := await jump_apex(level, 1)
	check(full > 140.0 and full < 165.0, "held jump apex is about 150 px (%.1f)" % full)
	check(tap > 30.0 and tap < 70.0, "tapped jump apex is clearly lower (%.1f)" % tap)

	# --- Coyote time: jump 4 ticks after running off the ledge at x=900 ---
	await place(level, Vector2(820, 600))
	var left_ground := -1
	for i in 60:
		hero.scripted_input = {"axis": 1.0, "jump": left_ground >= 0 and i - left_ground == 4}
		await physics_frame
		if left_ground < 0 and not hero.grounded:
			left_ground = i
		if left_ground >= 0 and i - left_ground == 4:
			break
	await physics_frame
	check(hero.velocity.y < -600.0, "coyote time allows a jump 4 ticks after leaving the edge")
	await ticks(level, 60, {"axis": 1.0})

	# --- Coyote expires ---
	await place(level, Vector2(820, 600))
	left_ground = -1
	var jumped_late := false
	for i in 60:
		var press: bool = left_ground >= 0 and i - left_ground == 9
		hero.scripted_input = {"axis": 1.0, "jump": press}
		await physics_frame
		if left_ground < 0 and not hero.grounded:
			left_ground = i
		if press:
			await physics_frame
			jumped_late = hero.velocity.y < -600.0
			break
	check(not jumped_late, "no ground jump 9 ticks (0.15 s) after leaving the edge")
	await ticks(level, 80, {"axis": 0.0})

	# --- Jump buffer: press about 4 ticks before landing ---
	await place(level, Vector2(300, 600))
	await ticks(level, 1, {"axis": 0.0, "jump": true})
	await ticks(level, 1, {"axis": 0.0, "jump": false})
	var guard := 0
	while not (hero.velocity.y > 0.0 and hero.global_position.y > 600.0 - hero.velocity.y * 4.0 / 60.0) and guard < 120:
		await ticks(level, 1, {"axis": 0.0, "jump": false})
		guard += 1
	check(not hero.grounded, "buffer test presses while still airborne")
	await ticks(level, 1, {"axis": 0.0, "jump": true})
	var jumped_again := false
	for i in 10:
		await ticks(level, 1, {"axis": 0.0, "jump": true})
		if hero.velocity.y < -600.0:
			jumped_again = true
			break
	check(jumped_again, "jump pressed shortly before landing is buffered into a jump")
	await ticks(level, 80, {"axis": 0.0})

	# --- Gap 2 requires the water dash ---
	await place(level, Vector2(1880, 600))
	hero.has_dash = false
	for i in 120:
		var x: float = hero.global_position.x
		hero.scripted_input = {"axis": 1.0, "jump": x > 1955.0 and i < 200 and hero.velocity.y <= 0.0 and not hero.grounded or (hero.grounded and x > 1955.0)}
		await physics_frame
		if hero.is_respawning() or hero.global_position.x > 2330.0:
			break
	check(hero.is_respawning() or hero.global_position.x < 2320.0, "the 340 px gap cannot be cleared by a full running jump")
	await ticks(level, 40, {"axis": 0.0})
	hero.has_dash = true
	await place(level, Vector2(1880, 600))
	var dashed := false
	var phase := 0
	for i in 150:
		var x: float = hero.global_position.x
		var input := {"axis": 1.0}
		if phase == 0 and hero.grounded and x > 1955.0:
			phase = 1
		if phase >= 1 and phase < 3:
			input.jump = true
		if phase == 1 and not hero.grounded and hero.velocity.y > -160.0:
			input.dash = true
			dashed = true
			phase = 3
		hero.scripted_input = input
		await physics_frame
		if hero.grounded and x > 2330.0:
			break
	check(dashed and hero.grounded and hero.global_position.x > 2320.0 and not hero.is_respawning(), "jump + water dash crosses the 340 px gap (landed x %.0f)" % hero.global_position.x)
	await place(level, Vector2(2400, 600))
	await ticks(level, 40, {"axis": 0.0})
	await ticks(level, 1, {"axis": 1.0, "dash": true})
	var dash_start: float = hero.global_position.x
	await ticks(level, 12, {"axis": 1.0})
	check(absf(hero.global_position.y - 600.0) < 0.5 and hero.global_position.x - dash_start > 170.0, "dash is a flat horizontal burst (%.0f px in 0.2 s)" % (hero.global_position.x - dash_start))
	await ticks(level, 40, {"axis": 0.0})
	await ticks(level, 1, {"axis": 1.0, "jump": true})
	await ticks(level, 6, {"axis": 1.0, "jump": true})
	await ticks(level, 1, {"axis": 1.0, "jump": true, "dash": true})
	check(hero.is_dashing() and hero.air_dash_used, "air dash starts while airborne")
	await ticks(level, 14, {"axis": 1.0, "jump": true})
	hero.dash_cooldown_remaining = 0.0  # isolate the per-airtime rule from the cooldown
	check(not hero.grounded and not hero.is_dashing(), "still airborne for the second dash attempt")
	await ticks(level, 1, {"axis": 1.0, "jump": true, "dash": false})
	await ticks(level, 1, {"axis": 1.0, "jump": true, "dash": true})
	check(not hero.is_dashing(), "only one air dash per airtime")
	await ticks(level, 90, {"axis": 0.0})

	# --- Cliff requires the water leap ---
	await place(level, Vector2(3200, 600))
	hero.has_leap = false
	await ticks(level, 1, {"axis": 1.0, "jump": true})
	await ticks(level, 70, {"axis": 1.0, "jump": true})
	check(hero.global_position.y > 590.0 and hero.global_position.x < 3320.0, "the 270 px cliff cannot be climbed with a full jump")
	hero.has_leap = true
	await place(level, Vector2(3250, 600))
	await ticks(level, 1, {"axis": 0.0, "leap": true})
	var apex_y: float = hero.global_position.y
	for i in 60:
		hero.scripted_input = {"axis": 1.0 if hero.velocity.y > -200.0 else 0.0}
		await physics_frame
		apex_y = minf(apex_y, hero.global_position.y)
	check(600.0 - apex_y > 290.0, "water leap rises about 310 px (%.0f)" % (600.0 - apex_y))
	check(hero.grounded and absf(hero.global_position.y - 330.0) < 1.0, "water leap reaches the cliff top")

	# --- Sword: timeline, events and enemy defeat ---
	hero.has_sword = true
	var husk: Node = level.enemies[0]
	husk.set_physics_process(false)
	husk.global_position = Vector2(3700, 330)
	await place(level, Vector2(3640, 330))
	var impact_events: Array[int] = []
	var tick_count := [0]
	var on_event := func(name: String, _clip: String, _frame: int) -> void:
		if name == "sword_impact":
			impact_events.append(tick_count[0])
	hero.animator.animation_event.connect(on_event)
	var first_active := -1
	var hit_tick := -1
	var start_health: int = husk.health
	for i in 40:
		tick_count[0] = i
		hero.scripted_input = {"axis": 0.0, "attack": i == 0}
		await physics_frame
		if first_active < 0 and hero.is_attack_active():
			first_active = i
		if hit_tick < 0 and husk.health < start_health:
			hit_tick = i
	hero.animator.animation_event.disconnect(on_event)
	check(impact_events == [5], "sword_impact fires when the impact drawing appears, 5 ticks (1/12 s) after the anticipation drawing (%s)" % str(impact_events))
	check(first_active == 5 and hit_tick == 5, "hit window opens on the same tick as the impact drawing (active %d, hit %d)" % [first_active, hit_tick])
	check(husk.health == start_health - 1, "one swing deals exactly one hit")
	husk.set_physics_process(true)
	await ticks(level, 30, {"axis": 0.0})
	hero.scripted_input = {"axis": 0.0, "attack": false}
	await physics_frame
	husk.global_position = Vector2(3700, 330)
	husk.set_physics_process(false)
	await ticks(level, 1, {"axis": 0.0, "attack": true})
	await ticks(level, 30, {"axis": 0.0, "attack": false})
	check(not husk.is_alive(), "two sword hits defeat a thorn husk")
	husk.set_physics_process(true)

	# --- Damage, knockback, invulnerability and respawn ---
	var other: Node = level.enemies[1]
	hero.checkpoint = Vector2(3560, 330)
	await place(level, Vector2(4300, 330))
	hero.invulnerable_remaining = 0.0
	other.global_position = Vector2(4310, 330)
	other.state = "patrol"
	var before: int = hero.health
	await ticks(level, 2, {"axis": 0.0})
	check(hero.health == before - 1 and hero.invulnerable_remaining > 0.5, "contact costs one drop and grants invulnerability")
	await ticks(level, 10, {"axis": 0.0})
	check(hero.health == before - 1, "no repeated damage during invulnerability")
	hero.health = 1
	hero.invulnerable_remaining = 0.0
	other.global_position = hero.global_position
	await ticks(level, 2, {"axis": 0.0})
	check(hero.is_respawning(), "losing the last drop starts a quick respawn")
	await ticks(level, 30, {"axis": 0.0})
	check(not hero.is_respawning() and hero.global_position.distance_to(Vector2(3560, 330)) < 2.0 and hero.health == hero.MAX_HEALTH, "respawn returns to the checkpoint with full health within 0.5 s")
	await done(level)

	# --- The thorn gate cannot be jumped or leapt over ---
	level = await fresh()
	hero = level.heroine
	await place(level, Vector2(4680, 330))
	await ticks(level, 1, {"axis": 1.0, "jump": true})
	await ticks(level, 12, {"axis": 1.0, "jump": true})
	await ticks(level, 1, {"axis": 1.0, "jump": true, "leap": true})
	await ticks(level, 90, {"axis": 1.0})
	check(hero.global_position.x < 4760.0, "jump + leap cannot cross the closed thorn gate (x %.0f)" % hero.global_position.x)
	await done(level)

	# --- A second swing restarts the drawings: its impact drawing, event and hit line up again ---
	level = await fresh()
	hero = level.heroine
	var target: Node = level.enemies[0]
	target.set_physics_process(false)
	target.global_position = Vector2(3700, 330)
	target.health = 5
	await place(level, Vector2(3640, 330))
	var swing_events: Array[int] = []
	var swing_tick := [0]
	hero.animator.animation_event.connect(func(name: String, _c: String, _f: int) -> void:
		if name == "sword_impact":
			swing_events.append(swing_tick[0]))
	var hits: Array[int] = []
	var last_health: int = target.health
	for i in 50:
		swing_tick[0] = i
		# First press at tick 0; second press exactly on the cancel tick (15).
		hero.scripted_input = {"axis": 0.0, "attack": i == 0 or i == 15}
		await physics_frame
		if target.health < last_health:
			hits.append(i)
			last_health = target.health
	check(swing_events == [5, 20] and hits == [5, 20], "re-swing on the cancel tick shows a fresh impact drawing with its hit (events %s, hits %s)" % [str(swing_events), str(hits)])
	await done(level)

	# --- Jump pressed early in a swing is held until the cancel point, not dropped ---
	level = await fresh()
	hero = level.heroine
	await place(level, Vector2(2600, 600))
	await ticks(level, 1, {"axis": 0.0, "attack": true})
	await ticks(level, 1, {"axis": 0.0, "attack": false, "jump": true})
	var jumped_at := -1
	for i in 30:
		hero.scripted_input = {"axis": 0.0, "jump": true}
		await physics_frame
		if jumped_at < 0 and hero.velocity.y < -600.0:
			jumped_at = i
	check(jumped_at >= 10 and jumped_at <= 14, "jump buffered during a swing fires at the cancel point (tick %d)" % jumped_at)
	await done(level)

	# --- Ground dash off a ledge spends the air dash; dash into a wall stops at once ---
	level = await fresh()
	hero = level.heroine
	await place(level, Vector2(1860, 600))
	await ticks(level, 1, {"axis": 1.0, "dash": true})
	await ticks(level, 14, {"axis": 1.0})
	check(not hero.grounded and hero.air_dash_used, "a ground dash that leaves the ledge uses up the air dash")
	await ticks(level, 120, {"axis": 0.0})
	await place(level, Vector2(3260, 600))
	await ticks(level, 1, {"axis": 1.0, "dash": true})
	await ticks(level, 3, {"axis": 1.0})
	check(not hero.is_dashing(), "dashing into the cliff wall ends the dash instead of hovering")
	await done(level)

	# --- Thorns: one drop, then back to recent safe ground ---
	level = await fresh()
	hero = level.heroine
	await place(level, Vector2(5560, 600))
	await ticks(level, 20, {"axis": 0.0})
	var health_before: int = hero.health
	var reached := false
	for i in 120:
		hero.scripted_input = {"axis": 1.0}
		await physics_frame
		if hero.is_respawning():
			reached = true
			break
	await ticks(level, 30, {"axis": 0.0})
	check(reached and hero.health == health_before - 1 and hero.global_position.x < 5700.0 and hero.grounded, "thorns cost a drop and return her to safe ground before them (x %.0f)" % hero.global_position.x)
	await done(level)

	# --- Moving slab carries her; run drawings follow surface travel, not the carry ---
	level = await fresh()
	hero = level.heroine
	var slab: Node = level.platforms[0]
	await place(level, slab.global_position + Vector2(70, -2))
	var start_x: float = hero.global_position.x
	var changes_before: int = hero.animator.drawing_changes
	await ticks(level, 60, {"axis": 0.0})
	check(hero.grounded and absf(hero.global_position.x - start_x) > 50.0, "standing on the moving slab carries her (%.0f px)" % (hero.global_position.x - start_x))
	check(hero.anim_state == "idle", "riding still shows idle, not a run (state %s)" % hero.anim_state)
	await done(level)

	# --- Presses buffered just before a hit do not fire during the hurt stun ---
	level = await fresh()
	hero = level.heroine
	await place(level, Vector2(2600, 600))
	hero.invulnerable_remaining = 0.0
	await ticks(level, 1, {"axis": 0.0, "jump": true})
	hero.take_damage(1, 2650.0)
	var jumped_in_stun := false
	for i in 14:
		hero.scripted_input = {"axis": 0.0}
		await physics_frame
		if hero.hurt_remaining > 0.0 and hero.velocity.y < -500.0:
			jumped_in_stun = true
	check(not jumped_in_stun and hero.attack_time < 0.0, "a jump pressed just before a hit is cleared, not fired during the stun")
	hero.play_cinematic("restore")
	await ticks(level, 1, {"axis": 1.0, "jump": true, "attack": true})
	await ticks(level, 10, {"axis": 1.0})
	check(absf(hero.velocity.x) < 1.0 and hero.attack_time < 0.0, "no input acts during a cinematic")
	await done(level)

	# --- The elder absorbs every other hit and counters, so it cannot be stun-locked ---
	level = await fresh()
	var elder: Node2D = load("res://scripts/platformer/actors/thorn_husk.gd").new()
	elder.setup(Vector2(6000, 600), 5900.0, 6400.0, "elder")
	root.add_child(elder)
	await physics_frame
	var states: Array[String] = []
	for hit in 3:
		elder.take_sword_hit(5900.0, 1.0)
		states.append(elder.state)
	check(states == ["patrol", "stagger", "stagger"], "the elder shrugs off a first hit without staggering (%s)" % str(states))
	elder.target = level.heroine
	elder.state = "patrol"
	elder.take_sword_hit(5900.0, 1.0)
	elder.take_sword_hit(5900.0, 1.0)
	var countered := false
	for i in 40:
		await physics_frame
		countered = countered or elder.state == "windup"
	check(countered, "after a stagger the elder winds up at once instead of resting")
	elder.queue_free()
	await done(level)

	# --- Down + jump drops through a one-way ledge; plain jump does not; solid ground never ---
	level = await fresh()
	hero = level.heroine
	await place(level, Vector2(620, 484))
	await ticks(level, 6, {"axis": 0.0})
	check(hero.grounded and absf(hero.global_position.y - 486.0) < 2.0, "she stands on the one-way ledge")
	await ticks(level, 1, {"axis": 0.0, "down": true, "jump": true})
	await ticks(level, 40, {"axis": 0.0})
	check(hero.grounded and absf(hero.global_position.y - 600.0) < 2.0, "down + jump drops her through the ledge to the ground (y %.0f)" % hero.global_position.y)
	await ticks(level, 1, {"axis": 0.0, "down": true, "jump": true})
	await ticks(level, 30, {"axis": 0.0})
	check(hero.grounded and absf(hero.global_position.y - 600.0) < 2.0, "down + jump on solid ground does nothing harmful (no fall through the floor)")
	await place(level, Vector2(620, 484))
	await ticks(level, 6, {"axis": 0.0})
	await ticks(level, 1, {"axis": 0.0, "jump": true})
	await ticks(level, 60, {"axis": 0.0, "jump": true})
	check(hero.grounded and absf(hero.global_position.y - 486.0) < 2.0, "a plain jump lands back on the ledge")
	# Fast fall: holding down while falling from the same height lands sooner.
	var land_ticks := []
	for down in [false, true]:
		await place(level, Vector2(1500, 200))
		var fall_ticks := 0
		while not hero.grounded and fall_ticks < 120:
			hero.scripted_input = {"axis": 0.0, "down": down}
			await physics_frame
			fall_ticks += 1
		land_ticks.append(fall_ticks)
	check(land_ticks[1] < land_ticks[0], "holding down falls faster (%d vs %d ticks)" % [land_ticks[1], land_ticks[0]])
	await done(level)

	# --- Thorns always cost a drop, even during the blink after a hit ---
	level = await fresh()
	hero = level.heroine
	await place(level, Vector2(300, 598))
	hero.invulnerable_remaining = 0.8
	var drops_before: int = hero.health
	hero.hazard_hit()
	check(hero.health == drops_before - 1, "thorns cost a drop even while she is blinking (%d -> %d)" % [drops_before, hero.health])
	await done(level)

	# --- Checkpoints only move forward ---
	level = await fresh()
	hero = level.heroine
	await place(level, Vector2(2450, 600))
	await ticks(level, 2, {"axis": 0.0})
	var reached_at: Vector2 = hero.checkpoint
	await place(level, Vector2(1830, 600))
	await ticks(level, 2, {"axis": 0.0})
	check(reached_at.x == 2450.0 and hero.checkpoint == reached_at and level.highest_checkpoint == 2, "walking back past an earlier checkpoint keeps the later one")
	await done(level)

	# --- Falling into water respawns at the last checkpoint ---
	level = await fresh()
	hero = level.heroine
	await place(level, Vector2(960, 560))
	await ticks(level, 60, {"axis": 0.0})
	check(level.has_event("fell") and hero.global_position.distance_to(Vector2(160, 600)) < 2.0, "falling into the first chasm returns to the start checkpoint")
	await done(level)

	# --- Exit: walking into the arch finishes the level ---
	level = await fresh()
	hero = level.heroine
	var finished := [false]
	level.level_finished.connect(func() -> void: finished[0] = true)
	await place(level, Vector2(7300, 600))
	for i in 120:
		hero.scripted_input = {"axis": 1.0}
		await physics_frame
	check(finished[0] and level.has_event("exit"), "the exit arch finishes the level")
	await done(level)

	print("PLATFORMER_CONTROLLER_RESULT: ", checks, " checks, ", failures, " failures")
	quit(1 if failures else 0)
