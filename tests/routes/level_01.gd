extends RefCounted
## Scripted route through Level 1 — Edge of the Forest (see tests/route_autopilot.gd).

static func steps() -> Array:
	return [
		{"x": 470.0, "do": "hop"},           # 40 px root step: a tap is enough
		{"x": 700.0, "do": "jump"},          # 130 px spring stone: full jump (sword spring)
		{"x": 1630.0, "do": "jump"},         # up through the low branch
		{"x": 1830.0, "do": "jump"},         # up through the high branch
		{"x": 2060.0, "do": "jump"},         # onto the outcrop
		{"x": 2970.0, "do": "jump"},         # first stream
		{"x": 3250.0, "do": "fight", "targets": [0]},
		{"x": 4110.0, "do": "jump"},         # thorn strip
		{"x": 4490.0, "do": "jump"},         # second stream
		{"x": 4900.0, "do": "fight", "targets": [1, 2]},
		{"x": 6150.0, "do": "none"},
	]
