extends RefCounted
## Plays a level from a list of route steps, only through the heroine's scripted input.
## A step moves in `dir` (default +1) until the feet pass `x`, then performs `do`:
##   "none"      just arrive
##   "jump"      full jump (hold 0.34 s)        "hop"        short jump (tap)
##   "dash"      dash now                        "jump_dash"  jump, dash once rising slows
##   "leap"      water leap                      "jump_leap"  jump, leap near the apex
##   "wait"      stand still for `seconds`       "fight"      defeat enemies listed in `targets`
##   "wait_until_platform"  stand until moving platform `platform` is within `tolerance` px of `at`
## Optional keys: "grounded": true (default for jump/hop/leap/dash starts), "axis" (move input
## while performing the action, default dir), "keep_moving": false to stop on arrival.

var level: Node
var hero: Node
var steps: Array = []
var index := 0
var phase := "move"
var timer := 0.0
var _held := {}
var _hold := {}
var _cooldown := 0.0
var log: Array[String] = []

func _init(target_level: Node, route: Array) -> void:
	level = target_level
	hero = level.heroine
	steps = route

func finished() -> bool:
	return index >= steps.size()

func _press(action: String, seconds: float) -> void:
	_held[action] = true
	_hold[action] = seconds

func step(delta: float) -> Dictionary:
	_cooldown = maxf(0.0, _cooldown - delta)
	for action in _hold.keys():
		_hold[action] -= delta
		if _hold[action] <= 0.0:
			_held[action] = false
			_hold.erase(action)
	var axis := 0.0
	if not finished() and not hero.is_respawning() and hero.enabled:
		axis = _run_step(delta)
	var input := {"axis": axis}
	for action in ["jump", "attack", "dash", "leap"]:
		input[action] = _held.get(action, false)
	return input

func _advance(note: String) -> void:
	log.append("%d:%s@%.0f,%.0f" % [index, note, hero.global_position.x, hero.global_position.y])
	index += 1
	phase = "move"
	timer = 0.0

func _run_step(delta: float) -> float:
	var s: Dictionary = steps[index]
	var dir := float(s.get("dir", 1.0))
	var x: float = hero.global_position.x
	var action := str(s.get("do", "none"))
	var axis := float(s.get("axis", dir))
	if phase == "move":
		var target := float(s.get("x", x))
		var arrived := (x >= target) if dir > 0.0 else (x <= target)
		var needs_ground := bool(s.get("grounded", action in ["jump", "hop", "leap", "jump_dash", "jump_leap"]))
		if not arrived or (needs_ground and not hero.grounded):
			return dir if not arrived else (dir if bool(s.get("keep_moving", true)) else 0.0)
		phase = "act"
		timer = 0.0
	timer += delta
	match action:
		"none":
			_advance("at")
			return dir if bool(s.get("keep_moving", true)) else 0.0
		"jump":
			_press("jump", float(s.get("hold", 0.34)))
			_advance("jump")
			return axis
		"hop":
			_press("jump", 0.06)
			_advance("hop")
			return axis
		"dash":
			_press("dash", 0.06)
			_advance("dash")
			return axis
		"leap":
			_press("leap", 0.06)
			_advance("leap")
			return axis
		"jump_dash":
			if timer <= delta * 1.01:
				_press("jump", 0.4)
			elif not hero.grounded and hero.velocity.y > float(s.get("dash_vy", -160.0)):
				_press("dash", 0.06)
				_advance("jump_dash")
			elif timer > 1.2:
				_advance("jump_dash_timeout")
			return axis
		"jump_leap":
			if timer <= delta * 1.01:
				_press("jump", 0.45)
			elif not hero.grounded and hero.velocity.y > float(s.get("leap_vy", -90.0)):
				_press("leap", 0.06)
				_advance("jump_leap")
			elif timer > 1.2:
				_advance("jump_leap_timeout")
			return axis
		"wait":
			if timer >= float(s.get("seconds", 0.5)):
				_advance("waited")
			return 0.0
		"wait_until_platform":
			var slab: Node = level.platforms[int(s.platform)]
			if slab.global_position.distance_to(Vector2(s.at)) <= float(s.get("tolerance", 12.0)):
				_advance("platform")
			elif timer > 20.0:
				_advance("platform_timeout")
			return 0.0
		"fight":
			return _fight(s, delta)
	_advance("unknown")
	return 0.0

func _fight(s: Dictionary, _delta: float) -> float:
	var targets: Array = s.get("targets", [])
	var living: Array[Node] = []
	for i in targets:
		var husk: Node = level.enemies[int(i)]
		if husk.is_alive():
			living.append(husk)
	if living.is_empty():
		_advance("fight_won")
		return 0.0
	if timer > float(s.get("timeout", 30.0)):
		_advance("fight_timeout")
		return 0.0
	var x: float = hero.global_position.x
	var nearest: Node = living[0]
	for husk in living:
		if absf(husk.global_position.x - x) < absf(nearest.global_position.x - x):
			nearest = husk
	var box: Rect2 = nearest.hurtbox()
	var direction := signf(box.get_center().x - x)
	var gap := maxf(0.0, maxf(box.position.x - x, x - box.end.x))
	if gap < 46.0:
		if _cooldown <= 0.0:
			_press("attack", 0.06)
			_cooldown = 0.42
		return direction * 0.1
	if nearest.state in ["windup", "lunge"]:
		return -direction * 0.7 if gap < 160.0 else 0.0
	return direction
