extends RefCounted
## Scripted route through Level 5 — The Sacred Rock (see tests/route_autopilot.gd).

static func steps() -> Array:
	return [
		{"x": 780.0, "do": "jump"},                       # step up
		{"x": 1040.0, "do": "jump"},                      # step up
		{"x": 1380.0, "do": "jump_dash"},                 # water chasm
		{"x": 1940.0, "do": "leap"},                      # 260 px cliff
		{"x": 2310.0, "do": "jump_leap"},                 # thorn shaft to the summit
		{"x": 2920.0, "do": "jump"},                      # step up to the guardian floor
		{"x": 3150.0, "do": "fight", "targets": [0, 1], "timeout": 45.0},  # elder, then the husk
		{"x": 4900.0, "do": "none"},                      # the source
	]
