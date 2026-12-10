extends RefCounted
## Fixed geometry for controller, animation and presentation tests, independent of the
## authored levels: 160 px jump gap, 340 px dash chasm, 270 px leap cliff, two husks behind a
## gate, a thorn strip, a moving slab and an exit. Ground top y = 600.

const GROUND := 600.0

static func layout() -> Dictionary:
	return {
		"id": "test_arena", "title": "Test arena", "subtitle": "", "theme": "falls", "music": "",
		"kill_y": 900.0,
		"bounds": Rect2(-260, -400, 8000, 1160),
		"solids": [
			Rect2(-800, -400, 560, 1500),
			Rect2(-260, GROUND, 1160, 500),
			Rect2(1060, GROUND, 920, 500),
			Rect2(1340, 520, 240, 80),
			Rect2(2320, GROUND, 1000, 500),
			Rect2(3320, 330, 1600, 770),
			Rect2(4920, 460, 400, 640),
			Rect2(5320, GROUND, 2400, 500),
			Rect2(7720, -400, 500, 1500),
		],
		"one_way": [Rect2(520, 486, 200, 26), Rect2(4060, 222, 220, 26)],
		"water": [Rect2(900, 680, 160, 420), Rect2(1980, 680, 340, 420)],
		"thorns": [Rect2(5700, 576, 120, 24)],
		"moving": [{"rect": Rect2(6300, 520, 140, 26), "path": [Vector2(400, 0)], "period": 4.0}],
		"checkpoints": [Vector2(160, GROUND), Vector2(1830, GROUND), Vector2(2450, GROUND), Vector2(3560, 330), Vector2(5500, GROUND)],
		"springs": [],
		"enemies": [
			{"position": Vector2(3980, 330), "min_x": 3820.0, "max_x": 4160.0},
			{"position": Vector2(4420, 330), "min_x": 4260.0, "max_x": 4640.0},
		],
		"gates": [{"rect": Rect2(4760, -400, 46, 730), "guards": [0, 1]}],
		"goal": {"kind": "exit", "position": Vector2(7400, GROUND)},
		"foreground": [300.0, 1400.0, 2600.0, 3900.0, 5200.0, 6300.0],
	}
