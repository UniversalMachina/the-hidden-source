extends RefCounted
## Level 5 — The Sacred Rock. The finale: a climb to the summit where the source sleeps beneath
## the split rock. No springs; she arrives with sword, dash and leap. Lighter than the Thorn
## Hollow: three ability moments on the way up, a quiet rest on the summit, then the elder.
##
## Flow: two easy steps -> water chasm (jump + dash) -> 260 px cliff (leap) -> thorn shaft to the
## summit, 340 px higher (jump + leap) -> rest stone -> step up to the guardian's floor
## (checkpoint) -> elder and one husk on 1000+ px of flat stone, with two one-way ledges to escape
## onto -> the gate they guard -> the source on wide flat ground.

const GROUND := 600.0
const STEP1 := 490.0
const STEP2 := 380.0     # also the far side of the water chasm
const CLIFF := 120.0     # 260 above STEP2: leap
const REST := -220.0     # summit rest, 340 above the cliff: jump + leap (a leap alone reaches ~312)
const SUMMIT := -300.0   # guardian floor and the source
const PIT := 680.0       # thorn shaft floor
const TOP := -1000.0     # bounds top (room for a jump-leap on screen); the gate reaches it

static func layout() -> Dictionary:
	return {
		"id": "sacred_rock",
		"title": "The Sacred Rock",
		"subtitle": "Carry it home.",
		"theme": "source",
		"music": "source",
		"kill_y": 860.0,
		"bounds": Rect2(-260, TOP, 5660, 760.0 - TOP),
		"solids": [
			Rect2(-800, -1100, 560, 2300),        # left boundary rock
			Rect2(-260, GROUND, 1120, 500),       # foot of the climb
			Rect2(860, STEP1, 260, 610),          # step up 110
			Rect2(1120, STEP2, 280, 720),         # step up 110
			Rect2(1720, STEP2, 260, 720),         # far side of the water chasm
			Rect2(1980, CLIFF, 360, 980),         # leap cliff
			Rect2(2340, PIT, 140, 420),           # thorn shaft floor
			Rect2(2480, REST, 520, 1320),         # summit rest
			Rect2(3000, SUMMIT, 2400, 1400),      # guardian floor, gate and the source (step up 80)
			Rect2(5400, -1100, 500, 2300),        # right boundary rock
		],
		"one_way": [
			Rect2(3460, SUMMIT - 120, 200, 26),   # escape ledges above the arena (120 up)
			Rect2(3960, SUMMIT - 120, 200, 26),
		],
		"water": [
			Rect2(1400, 680, 320, 420),
		],
		"thorns": [
			Rect2(2340, PIT - 28, 140, 28),
		],
		"checkpoints": [
			Vector2(160, GROUND),
			Vector2(1800, STEP2),      # after the chasm, before the climb
			Vector2(2640, REST),       # quiet rest on the summit
			Vector2(3100, SUMMIT),     # right before the guardian (450 px outside its notice range)
		],
		"springs": [],
		"enemies": [
			{"position": Vector2(3800, SUMMIT), "min_x": 3550.0, "max_x": 4060.0, "kind": "elder"},
			{"position": Vector2(4220, SUMMIT), "min_x": 4130.0, "max_x": 4300.0},
		],
		"gates": [
			{"rect": Rect2(4350, TOP, 46, SUMMIT - TOP), "guards": [0, 1]},
		],
		"goal": {"kind": "source", "position": Vector2(4900, SUMMIT)},
		# Objective hints: shown at the top while she is between from and to (x).
		"hints": [
			{"from": 1420.0, "to": 1720.0, "text": "Jump, then Dash across the water"},
			{"from": 1820.0, "to": 1980.0, "text": "Leap up the cliff"},
			{"from": 2340.0, "to": 2480.0, "text": "Jump, then Leap near the top"},
			{"from": 3000.0, "to": 3560.0, "text": "The elder guards the source. It shrugs off every other blow: strike, then keep moving"},
		],
		"foreground": [250.0, 1250.0, 2200.0, 2800.0, 3300.0, 5300.0],
	}
