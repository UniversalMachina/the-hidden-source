extends RefCounted
## Authored locations use the player's feet as origin. No procedural level generation.
## V2 static direction and headless checks accepted for provisional content production.
## Full native visual/playthrough acceptance remains deferred by the user's no-launch instruction.

static func count() -> int:
	return 3

static func get_level(index: int) -> Dictionary:
	match index:
		1: return _forest()
		2: return _chapel()
		_: return _coast()

static func _coast() -> Dictionary:
	return {
		"id": "libreville",
		"title": "Christmas in Libreville",
		"subtitle": "Bring a little light back to the coast.",
		"theme": "coast",
		"length": 22000.0,
		"spawn": Vector2(170, 610),
		"kill_y": 950.0,
		"required_stars": 10,
		"platforms": [
			# Promenade: a safe first jump and a chocolate trail.
			Rect2(-160, 610, 1240, 180),
			Rect2(470, 510, 230, 36), Rect2(790, 425, 260, 36),
			# First little channel: 160px, visible landing, no enemy.
			Rect2(1240, 610, 1100, 180),
			Rect2(1470, 510, 250, 36), Rect2(1830, 420, 280, 36),
			# The lantern court and broad checkpoint approach.
			Rect2(2340, 610, 1160, 180),
			Rect2(2680, 520, 240, 36), Rect2(3000, 430, 320, 36),
			# Rooftop garden: optional upper route above safe ground.
			Rect2(3680, 610, 1210, 180),
			Rect2(3820, 505, 260, 36), Rect2(4190, 400, 350, 36),
			Rect2(4660, 490, 230, 36),
			# A quiet overlook before the second checkpoint.
			Rect2(5090, 610, 1150, 180),
			Rect2(5360, 505, 280, 36), Rect2(5760, 420, 300, 36),
			# Last pair of easy rises; direct lower route remains available.
			Rect2(6240, 610, 1960, 180),
			Rect2(6500, 510, 260, 36), Rect2(6870, 420, 280, 36),
			Rect2(7270, 510, 250, 36),
			# Harbor terraces: low road and an increasingly high roofline.
			Rect2(8400, 610, 1500, 180),
			Rect2(8580, 505, 330, 36), Rect2(9000, 410, 360, 36), Rect2(9480, 500, 280, 36),
			Rect2(10100, 610, 1600, 180),
			Rect2(10320, 510, 300, 36), Rect2(10720, 410, 580, 36), Rect2(11400, 500, 240, 36),
			# A stepped headland with a safe lower recovery path.
			Rect2(11900, 610, 1500, 180),
			Rect2(12080, 500, 330, 36), Rect2(12520, 390, 340, 36), Rect2(12980, 490, 290, 36),
			Rect2(13600, 610, 1600, 180),
			Rect2(13780, 500, 300, 36), Rect2(14170, 390, 330, 36), Rect2(14590, 280, 380, 36),
			# Bougainvillea lane opens into the moonlit final promenade.
			Rect2(15400, 610, 1400, 180),
			Rect2(15620, 510, 340, 36), Rect2(16070, 420, 330, 36), Rect2(16520, 510, 200, 36),
			Rect2(17000, 610, 1600, 180),
			Rect2(17190, 505, 300, 36), Rect2(17600, 405, 650, 36), Rect2(18340, 510, 210, 36),
			Rect2(18800, 610, 1600, 180),
			Rect2(19030, 510, 380, 36), Rect2(19520, 410, 340, 36), Rect2(19970, 510, 300, 36),
			Rect2(20600, 610, 1400, 180),
			Rect2(20780, 500, 300, 36), Rect2(21180, 390, 300, 36), Rect2(21580, 280, 320, 36),
		],
		"moving_platforms": [],
		"stars": [
			Vector2(610, 465), Vector2(1370, 560),
			Vector2(1980, 375), Vector2(3140, 385),
			Vector2(4370, 355), Vector2(5510, 460),
			Vector2(7000, 375), Vector2(7700, 560),
			Vector2(11100, 365), Vector2(14750, 235),
			Vector2(18070, 360), Vector2(21730, 235),
		],
		"treats": [
			{"pos": Vector2(350, 565), "kind": "chocolate"},
			{"pos": Vector2(890, 380), "kind": "chocolate"},
			{"pos": Vector2(990, 380), "kind": "chocolate"},
			{"pos": Vector2(1580, 465), "kind": "chocolate"},
			{"pos": Vector2(2790, 475), "kind": "flower"},
			{"pos": Vector2(3950, 460), "kind": "chocolate"},
			{"pos": Vector2(4780, 445), "kind": "flower"},
			{"pos": Vector2(5860, 375), "kind": "chocolate"},
			{"pos": Vector2(5990, 375), "kind": "chocolate"},
			{"pos": Vector2(6620, 465), "kind": "flower"},
			{"pos": Vector2(7390, 465), "kind": "chocolate"},
			{"pos": Vector2(9190, 365), "kind": "flower"},
			{"pos": Vector2(12700, 345), "kind": "chocolate"},
			{"pos": Vector2(16230, 375), "kind": "flower"},
			{"pos": Vector2(19680, 365), "kind": "chocolate"},
		],
		"enemies": [
			{"pos": Vector2(2180, 610), "kind": "puff", "patrol": 90.0},
			{"pos": Vector2(4070, 610), "kind": "puff", "patrol": 95.0},
			{"pos": Vector2(5700, 610), "kind": "puff", "patrol": 110.0},
			{"pos": Vector2(6730, 610), "kind": "puff", "patrol": 100.0},
			{"pos": Vector2(9690, 610), "kind": "puff", "patrol": 90.0},
			{"pos": Vector2(11400, 610), "kind": "puff", "patrol": 110.0},
			{"pos": Vector2(13200, 610), "kind": "puff", "patrol": 90.0},
			{"pos": Vector2(16300, 610), "kind": "puff", "patrol": 110.0},
			{"pos": Vector2(20100, 610), "kind": "puff", "patrol": 100.0},
		],
		"checkpoints": [Vector2(2510, 610), Vector2(4500, 610), Vector2(6320, 610), Vector2(9100, 610), Vector2(12100, 610), Vector2(14900, 610), Vector2(17800, 610), Vector2(20750, 610)],
		"messages": [
			{"pos": Vector2(390, 610), "text": "Move: A / D   Jump: Space   Dash: Shift   Magic: J"},
			{"pos": Vector2(21900, 610), "text": "Ten stars light the way."},
		],
		"interactions": [],
		"lanterns": [],
		"exit": Vector2(21900, 610),
	}

static func _forest() -> Dictionary:
	return {
		"id": "forest", "title": "The Forest of Stars",
		"subtitle": "Follow the light beneath the leaves.", "theme": "forest",
		"length": 24000.0, "spawn": Vector2(170, 610), "kill_y": 950.0, "required_stars": 10,
		"platforms": [
			# Fern gate: climb, descend, then take the first canopy fork.
			Rect2(-160, 610, 1610, 180), Rect2(420, 500, 330, 36), Rect2(850, 390, 370, 36),
			Rect2(1630, 610, 1470, 180), Rect2(1850, 500, 300, 36), Rect2(2250, 390, 320, 36), Rect2(2670, 280, 330, 36),
			Rect2(3300, 610, 1500, 180), Rect2(3530, 510, 340, 36), Rect2(3980, 410, 570, 36),
			# Blackwater overlook: moving ledges offer a second route above safe banks.
			Rect2(5000, 610, 1500, 180), Rect2(5220, 500, 320, 36), Rect2(5650, 390, 320, 36), Rect2(6080, 280, 310, 36),
			Rect2(6700, 610, 1500, 180), Rect2(6930, 500, 320, 36), Rect2(7370, 400, 380, 36), Rect2(7860, 500, 260, 36),
			Rect2(8400, 610, 1600, 180), Rect2(8620, 505, 330, 36), Rect2(9070, 395, 590, 36),
			# A fallen giant: broad top, narrow fern shelves and soft landings.
			Rect2(10200, 610, 1600, 180), Rect2(10420, 500, 300, 36), Rect2(10820, 390, 350, 36), Rect2(11280, 280, 390, 36),
			Rect2(12000, 610, 1600, 180), Rect2(12220, 505, 340, 36), Rect2(12680, 400, 640, 36),
			Rect2(13800, 610, 1600, 180), Rect2(14020, 500, 300, 36), Rect2(14420, 390, 300, 36), Rect2(14830, 280, 400, 36),
			# Waterfall curtain: alternating heights, a low flower alcove.
			Rect2(15600, 610, 1600, 180), Rect2(15830, 510, 360, 36), Rect2(16300, 410, 560, 36),
			Rect2(17400, 610, 1600, 180), Rect2(17630, 500, 320, 36), Rect2(18060, 390, 320, 36), Rect2(18490, 280, 330, 36),
			Rect2(19200, 610, 1600, 180), Rect2(19430, 510, 340, 36), Rect2(19880, 410, 600, 36),
			# The canopy opens onto a quiet path toward the village.
			Rect2(21000, 610, 1600, 180), Rect2(21220, 500, 320, 36), Rect2(21650, 390, 320, 36), Rect2(22080, 280, 350, 36),
			Rect2(22800, 610, 1200, 180), Rect2(23000, 505, 330, 36), Rect2(23440, 400, 350, 36),
		],
		"moving_platforms": [
			{"rect": Rect2(4650, 485, 200, 30), "travel": Vector2(160, -80), "period": 3.6},
			{"rect": Rect2(9750, 490, 190, 30), "travel": Vector2(150, 0), "period": 3.0},
			{"rect": Rect2(13390, 490, 200, 30), "travel": Vector2(160, -85), "period": 3.8},
			{"rect": Rect2(20570, 480, 190, 30), "travel": Vector2(160, 0), "period": 3.2},
		],
		"stars": [Vector2(1030, 345), Vector2(2830, 235), Vector2(4390, 365), Vector2(6230, 235), Vector2(9440, 350), Vector2(11480, 235), Vector2(13060, 355), Vector2(15040, 235), Vector2(16560, 365), Vector2(18650, 235), Vector2(22250, 235), Vector2(23610, 355)],
		"treats": [
			{"pos": Vector2(2000, 455), "kind": "flower"}, {"pos": Vector2(5410, 455), "kind": "flower"},
			{"pos": Vector2(7550, 355), "kind": "flower"}, {"pos": Vector2(8000, 455), "kind": "chocolate"},
			{"pos": Vector2(10990, 345), "kind": "flower"}, {"pos": Vector2(12820, 355), "kind": "chocolate"},
			{"pos": Vector2(14570, 345), "kind": "flower"}, {"pos": Vector2(16000, 465), "kind": "flower"},
			{"pos": Vector2(20180, 365), "kind": "flower"}, {"pos": Vector2(23200, 460), "kind": "chocolate"},
		],
		"enemies": [
			{"pos": Vector2(1300, 610), "kind": "puff", "patrol": 90.0},
			{"pos": Vector2(3900, 465), "kind": "moth", "patrol": 80.0},
			{"pos": Vector2(5900, 610), "kind": "puff", "patrol": 100.0},
			{"pos": Vector2(7800, 440), "kind": "moth", "patrol": 70.0},
			{"pos": Vector2(11000, 610), "kind": "puff", "patrol": 100.0},
			{"pos": Vector2(13100, 330), "kind": "moth", "patrol": 80.0},
			{"pos": Vector2(16700, 610), "kind": "puff", "patrol": 100.0},
			{"pos": Vector2(19350, 465), "kind": "moth", "patrol": 70.0},
			{"pos": Vector2(22400, 610), "kind": "puff", "patrol": 80.0},
		],
		"checkpoints": [Vector2(2900, 610), Vector2(6200, 610), Vector2(9200, 610), Vector2(12300, 610), Vector2(15300, 610), Vector2(18200, 610), Vector2(21400, 610)],
		"messages": [{"pos": Vector2(370, 610), "text": "Jump again in the air to reach the canopy."}],
		"interactions": [], "lanterns": [], "exit": Vector2(23900, 610),
	}

static func _chapel() -> Dictionary:
	return {
		"id": "chapel", "title": "The Chapel of Light",
		"subtitle": "One last path, and a garden full of light.", "theme": "chapel",
		"length": 23000.0, "spawn": Vector2(170, 610), "kill_y": 950.0, "required_stars": 10,
		"platforms": [
			# Village steps: progressively higher gardens, with broad landings.
			Rect2(-160, 610, 1660, 180), Rect2(430, 500, 320, 36), Rect2(850, 390, 450, 36),
			Rect2(1700, 610, 1500, 180), Rect2(1920, 500, 310, 36), Rect2(2330, 390, 310, 36), Rect2(2740, 280, 340, 36),
			Rect2(3400, 610, 1500, 180), Rect2(3620, 510, 350, 36), Rect2(4080, 410, 570, 36),
			Rect2(5100, 610, 1500, 180), Rect2(5310, 500, 320, 36), Rect2(5740, 390, 320, 36), Rect2(6170, 280, 320, 36),
			# Walled gardens: shorter shelves alternate with generous rests.
			Rect2(6800, 610, 1500, 180), Rect2(7010, 510, 350, 36), Rect2(7470, 410, 560, 36),
			Rect2(8500, 610, 1500, 180), Rect2(8720, 500, 310, 36), Rect2(9130, 390, 310, 36), Rect2(9540, 280, 340, 36),
			Rect2(10200, 610, 1500, 180), Rect2(10420, 510, 350, 36), Rect2(10880, 410, 570, 36),
			Rect2(11900, 610, 1500, 180), Rect2(12120, 500, 310, 36), Rect2(12530, 390, 310, 36), Rect2(12940, 280, 340, 36),
			# The chapel appears in the distance; creatures remain in the outer gardens.
			Rect2(13600, 610, 1500, 180), Rect2(13820, 510, 350, 36), Rect2(14280, 410, 570, 36),
			Rect2(15300, 610, 1500, 180), Rect2(15520, 500, 310, 36), Rect2(15930, 390, 310, 36), Rect2(16340, 280, 340, 36),
			Rect2(17000, 610, 1500, 180), Rect2(17220, 510, 350, 36), Rect2(17680, 410, 570, 36),
			Rect2(18700, 610, 1500, 180), Rect2(18920, 500, 310, 36), Rect2(19330, 390, 310, 36), Rect2(19740, 280, 340, 36),
			# Final non-combat garden: three readable lantern terraces and a safe descent.
			Rect2(20400, 610, 2600, 180), Rect2(20580, 500, 360, 36), Rect2(21050, 390, 370, 36), Rect2(21530, 280, 380, 36), Rect2(22030, 410, 370, 36),
		],
		"moving_platforms": [
			{"rect": Rect2(4730, 500, 190, 30), "travel": Vector2(160, 0), "period": 3.4},
			{"rect": Rect2(14920, 490, 190, 30), "travel": Vector2(160, -75), "period": 3.6},
		],
		"stars": [Vector2(1100, 345), Vector2(2910, 235), Vector2(4420, 365), Vector2(6330, 235), Vector2(7780, 365), Vector2(9710, 235), Vector2(11180, 365), Vector2(13110, 235), Vector2(14600, 365), Vector2(16510, 235), Vector2(20000, 235), Vector2(21720, 235)],
		"treats": [
			{"pos": Vector2(2080, 455), "kind": "chocolate"}, {"pos": Vector2(3780, 465), "kind": "flower"},
			{"pos": Vector2(5900, 345), "kind": "flower"}, {"pos": Vector2(8900, 455), "kind": "chocolate"},
			{"pos": Vector2(10600, 465), "kind": "flower"}, {"pos": Vector2(12700, 345), "kind": "flower"},
			{"pos": Vector2(16100, 345), "kind": "chocolate"}, {"pos": Vector2(17900, 365), "kind": "flower"},
			{"pos": Vector2(22220, 365), "kind": "flower"},
		],
		"enemies": [
			{"pos": Vector2(1400, 610), "kind": "puff", "patrol": 70.0},
			{"pos": Vector2(3700, 445), "kind": "moth", "patrol": 70.0},
			{"pos": Vector2(5800, 610), "kind": "puff", "patrol": 100.0},
			{"pos": Vector2(9400, 440), "kind": "moth", "patrol": 70.0},
			{"pos": Vector2(11300, 610), "kind": "puff", "patrol": 100.0},
			{"pos": Vector2(13900, 450), "kind": "moth", "patrol": 80.0},
		],
		"checkpoints": [Vector2(2900, 610), Vector2(6200, 610), Vector2(9200, 610), Vector2(12300, 610), Vector2(15600, 610), Vector2(18800, 610), Vector2(20500, 610)],
		"messages": [{"pos": Vector2(20500, 610), "text": "E: light each of the three garden lanterns."}],
		"interactions": [], "lanterns": [Vector2(20760, 500), Vector2(21230, 390), Vector2(21720, 280)],
		"exit": Vector2(22850, 610),
	}
