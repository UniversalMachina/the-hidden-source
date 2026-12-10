extends RefCounted
## Level 2 — The Dry Falls. Introduces the water dash. Ground top y = 600.
## A full running jump reaches ≈230 px across, so the 160 px gap needs a jump and the 340 px
## chasms need jump + water dash. Ends with a two-husk encounter behind a thorn gate.

const GROUND := 600.0

static func layout() -> Dictionary:
	return {
		"id": "dry_falls",
		"title": "The Dry Falls",
		"subtitle": "Where the river used to sing.",
		"theme": "falls",
		"music": "falls",
		"kill_y": 900.0,
		"bounds": Rect2(-260, -200, 6740, 960),
		"solids": [
			Rect2(-800, -400, 560, 1500),     # left boundary rock
			Rect2(-260, GROUND, 1160, 500),   # start
			Rect2(1060, GROUND, 920, 500),    # after the small gap
			Rect2(1340, 520, 240, 80),        # step block
			Rect2(2280, GROUND, 940, 500),    # far side of the first dash chasm (300 px: the gentler first dash)
			Rect2(2560, 500, 200, 100),       # raised lip
			Rect2(3560, GROUND, 760, 500),    # far side of the second dash chasm
			Rect2(4320, 480, 1460, 620),      # arena plateau (step up 120)
			Rect2(5780, GROUND, 700, 500),    # exit ground
			Rect2(6480, -400, 500, 1500),     # right boundary rock
		],
		"one_way": [
			Rect2(520, 486, 200, 26),
			Rect2(4900, 360, 220, 26),
		],
		"water": [
			Rect2(900, 680, 160, 420),
			Rect2(1980, 680, 300, 420),
			Rect2(3220, 680, 340, 420),
		],
		"checkpoints": [
			Vector2(160, GROUND),
			Vector2(1830, GROUND),
			Vector2(2420, GROUND),
			Vector2(4420, 480),
		],
		"springs": [
			{"ability": "dash", "position": Vector2(1700, GROUND)},
		],
		"enemies": [
			{"position": Vector2(4900, 480), "min_x": 4700.0, "max_x": 5100.0},
			{"position": Vector2(5400, 480), "min_x": 5200.0, "max_x": 5600.0},
		],
		"gates": [
			{"rect": Rect2(5700, -400, 46, 880), "guards": [0, 1]},
		],
		"goal": {"kind": "exit", "position": Vector2(6200, GROUND)},
		# Objective hints: shown at the top while she is between from and to (x).
		"hints": [
			{"from": 1760.0, "to": 1980.0, "text": "Too wide to jump: jump, then Dash in mid-air"},
			{"from": 3060.0, "to": 3220.0, "text": "Jump, then Dash across"},
		],
		"foreground": [300.0, 1400.0, 2600.0, 3900.0, 5200.0, 6300.0],
	}
