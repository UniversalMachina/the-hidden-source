extends RefCounted
## Scripted route through Level 3 — Stone Giants (see tests/route_autopilot.gd).

static func steps() -> Array:
	return [
		{"x": 960.0, "do": "leap"},                                   # 260 px cliff (spring at 620)
		{"x": 1200.0, "do": "fight", "targets": [0]},                 # husk on the knee
		{"x": 2270.0, "do": "jump_leap"},                             # 400 px wall out of the basin
		{"x": 2985.0, "do": "jump_dash"},                             # 340 px chasm under the brow
		{"x": 3500.0, "do": "wait", "seconds": 0.2, "keep_moving": false},
		{"x": 3500.0, "do": "wait_until_platform", "platform": 0, "at": Vector2(3560, 200), "tolerance": 14.0},
		{"x": 3530.0, "do": "hop"},                                   # onto the lift
		{"x": 3620.0, "do": "wait", "seconds": 0.2, "keep_moving": false},
		{"x": 3620.0, "do": "wait_until_platform", "platform": 0, "at": Vector2(3560, -400), "tolerance": 6.0},
		{"x": 3850.0, "do": "fight", "targets": [1]},                 # husk on the face
		{"x": 4360.0, "do": "leap"},                                  # onto the crown
		{"x": 5840.0, "do": "wait", "seconds": 0.2, "keep_moving": false},   # down the shoulders
		{"x": 5840.0, "do": "wait_until_platform", "platform": 1, "at": Vector2(5900, 300), "tolerance": 10.0},
		{"x": 5980.0, "do": "wait", "seconds": 0.1, "keep_moving": false},   # board the ferry
		{"x": 5980.0, "do": "wait_until_platform", "platform": 1, "at": Vector2(6540, 300), "tolerance": 6.0},
		{"x": 6900.0, "do": "fight", "targets": [2, 3, 4]},
		{"x": 7900.0, "do": "none"},
	]
