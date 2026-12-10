extends RefCounted
## Scripted route through Level 2 — The Dry Falls (see tests/route_autopilot.gd).

static func steps() -> Array:
	return [
		{"x": 870.0, "do": "jump"},
		{"x": 1280.0, "do": "jump"},
		{"x": 1960.0, "do": "jump_dash"},
		{"x": 2500.0, "do": "jump"},
		{"x": 3200.0, "do": "jump_dash"},
		{"x": 4260.0, "do": "jump"},
		{"x": 4560.0, "do": "fight", "targets": [0, 1]},
		{"x": 6300.0, "do": "none"},
	]
