extends RefCounted
## Route through tests/fixtures/test_arena.gd for the animation and presentation tests.

static func steps() -> Array:
	return [
		{"x": 870.0, "do": "jump"},
		{"x": 1280.0, "do": "jump"},
		{"x": 1960.0, "do": "jump_dash"},
		{"x": 3250.0, "do": "leap"},
		{"x": 3700.0, "do": "fight", "targets": [0, 1]},
		{"x": 5610.0, "do": "jump"},
		{"x": 7400.0, "do": "none"},
	]
