extends RefCounted
## Level 3 — Stone Giants. Grants the water leap. Ground top y = 600; the level climbs to y -660.
## Teach: the leap spring sits on safe ground before one clean 260 px cliff (a full jump is
## 150 px). Test: a husk on the plateau, then a 400 px wall out of a dry basin (jump, then leap
## near the apex). Combine: a 340 px chasm under a low stone brow (the brow stops a leap from
## gaining height, so it needs jump + dash), a vertical lift up the giant's face, a second leap
## onto its crown, a staircase of shoulders down to a horizontal ferry over an 800 px pool, and a
## three-husk encounter behind a thorn gate before the exit.

const GROUND := 600.0
const TOP := -1260.0

static func layout() -> Dictionary:
	return {
		"id": "stone_giants",
		"title": "Stone Giants",
		"subtitle": "They have waited a long time.",
		"theme": "stone",
		"music": "stone",
		"kill_y": 880.0,
		"bounds": Rect2(-260, TOP, 8260, 760.0 - TOP),
		"solids": [
			Rect2(-800, -1100, 560, 2200),     # left boundary rock
			Rect2(-260, GROUND, 1260, 500),    # start: spring ground
			Rect2(1000, 340, 900, 760),        # first giant's knee: 260 px leap cliff
			Rect2(1900, GROUND, 450, 500),     # dry basin
			Rect2(2350, 200, 650, 900),        # 400 px wall: jump, then leap
			Rect2(2900, -1100, 520, 1040),     # overhanging stone brow above the chasm (underside y -60)
			Rect2(3340, 200, 220, 900),        # landing ledge beyond the dash chasm
			Rect2(3700, -400, 700, 1500),      # the giant's face, reached by the lift
			Rect2(4400, -660, 400, 1760),      # the crown: 260 px leap from the face
			Rect2(4800, -420, 240, 1520),      # shoulders stepping down (240 px each)
			Rect2(5040, -180, 240, 1280),
			Rect2(5280, 60, 240, 1040),
			Rect2(5520, 300, 380, 800),        # ferry landing
			Rect2(6700, 300, 1300, 800),       # far shore: encounter and exit
			Rect2(8000, -1100, 500, 2200),     # right boundary rock
		],
		"water": [
			Rect2(3000, 680, 340, 420),        # dash chasm
			Rect2(3560, 680, 140, 420),        # lift shaft
			Rect2(5900, 400, 800, 700),        # the ferry pool, too wide for any jump
		],
		"moving": [
			# Lift: flush with the landing ledge at the bottom, flush with the giant's face at the top.
			{"rect": Rect2(3560, 200, 140, 26), "path": [Vector2(0, -600)], "period": 9.0},
			# Ferry: from the landing to the far shore and back.
			{"rect": Rect2(5900, 300, 160, 26), "path": [Vector2(640, 0)], "period": 10.0},
		],
		"checkpoints": [
			Vector2(160, GROUND),
			Vector2(1120, 340),                # top of the first leap cliff
			Vector2(2480, 200),                # top of the jump-leap wall
			Vector2(3450, 200),                # lift landing, so a fall in the shaft doesn't repeat the chasm
			Vector2(3780, -400),               # top of the lift
			Vector2(5640, 300),                # ferry dock
			Vector2(6820, 300),                # off the ferry, before the encounter
		],
		"springs": [
			{"ability": "leap", "position": Vector2(620, GROUND)},
		],
		"enemies": [
			{"position": Vector2(1560, 340), "min_x": 1400.0, "max_x": 1780.0},     # on the knee
			{"position": Vector2(4200, -400), "min_x": 4040.0, "max_x": 4340.0},    # on the face
			{"position": Vector2(7080, 300), "min_x": 6960.0, "max_x": 7240.0},     # gate trio
			{"position": Vector2(7320, 300), "min_x": 7200.0, "max_x": 7460.0},
			{"position": Vector2(7540, 300), "min_x": 7420.0, "max_x": 7620.0},
		],
		"gates": [
			{"rect": Rect2(7680, TOP, 46, 300.0 - TOP), "guards": [2, 3, 4]},
		],
		"goal": {"kind": "exit", "position": Vector2(7860, 300)},
		# Objective hints: shown at the top while she is between from and to (x).
		"hints": [
			{"from": 700.0, "to": 1000.0, "text": "Too high to jump: Leap is a burst straight up"},
			{"from": 2080.0, "to": 2350.0, "text": "Jump first, then Leap near the top of the jump"},
			{"from": 2700.0, "to": 3000.0, "text": "The low stone stops a leap: jump and Dash across"},
			{"from": 3460.0, "to": 3560.0, "text": "Step onto the moving stone and ride it up"},
			{"from": 5560.0, "to": 5900.0, "text": "Wait for the ferry stone and ride it across"},
		],
		"foreground": [300.0, 1500.0, 2700.0, 4100.0, 5400.0, 6900.0, 7800.0],
	}
