extends RefCounted
## Scripted route through Level 4 — The Thorn Hollow (see tests/route_autopilot.gd).

static func steps() -> Array:
	return [
		{"x": 520.0, "do": "jump"},                       # entry thorn strip
		{"x": 980.0, "do": "jump"},                       # first thorn pit
		{"x": 1400.0, "do": "jump"},                      # up onto the husk ledge
		{"x": 1640.0, "do": "fight", "targets": [0]},
		{"x": 2280.0, "do": "jump_dash"},                 # thorn field under the roof
		{"x": 2780.0, "do": "fight", "targets": [1, 2]},  # gate encounter 1
		# Slab 1: wait at the dock, step on, ride across, step off.
		{"x": 3770.0, "do": "wait_until_platform", "platform": 0, "at": Vector2(3796, 600), "tolerance": 3.0},
		{"x": 3880.0, "do": "wait_until_platform", "platform": 0, "at": Vector2(4194, 600), "tolerance": 3.0},
		# L-shaped slab: wait at its dock, ride across and up, step off onto the high ledge.
		{"x": 4520.0, "do": "wait_until_platform", "platform": 1, "at": Vector2(4556, 600), "tolerance": 3.0},
		{"x": 4640.0, "do": "wait_until_platform", "platform": 1, "at": Vector2(4856, 300), "tolerance": 6.0},
		{"x": 5100.0, "do": "fight", "targets": [3]},
		{"x": 5540.0, "do": "jump_dash"},                 # water chasm under the roof
		{"x": 6520.0, "do": "leap"},                      # 270 px cliff
		{"x": 6830.0, "do": "jump_leap"},                 # thorn shaft to the pillar
		{"x": 7620.0, "do": "fight", "targets": [4, 5, 6]},  # gate encounter 2
		{"x": 8560.0, "do": "none"},
	]
