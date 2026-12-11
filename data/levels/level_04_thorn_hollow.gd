extends RefCounted
## Level 4 — The Thorn Hollow. The hardest level: every gift at once. No springs; she enters with
## sword, dash and leap. Ground top y = 600; thorn-pit floors sit at y = 680 with thorns on top.
##
## Flow (teach -> test -> combine):
##   entry thorn strip (jump) -> thorn pit (jump) -> husk on a raised ledge
##   -> thorn field under a low rock roof (jump + dash; the roof stops a leap from replacing it)
##   -> gate encounter 1 (two husks)
##   -> slab over thorns under a roof (ride) -> L-shaped slab that carries her up to a high ledge
##   -> husk on the high ledge -> chasm with water under a roof (jump + dash)
##   -> rest on the ground -> 270 px cliff (leap) -> thorn shaft to a 350 px pillar (jump + leap)
##   -> step down to the last plateau -> gate encounter 2 (three husks) -> exit arch.

const GROUND := 600.0
const PIT := 680.0       # thorn-pit floor
const THORN := 28.0      # thorn strip height
const HIGH := 340.0      # high ledge after the L-shaped slab
const CLIFF := 330.0     # top of the leap cliff (270 above ground)
const PILLAR := -20.0    # top of the jump + leap pillar (350 above the cliff)
const STEP := 170.0
const PLATEAU := 340.0   # final arena plateau
const TOP := -560.0      # bounds top (room for a jump-leap on screen); gates reach it

static func layout() -> Dictionary:
	return {
		"id": "thorn_hollow",
		"title": "The Thorn Hollow",
		"subtitle": "Hold on to what you were given.",
		"theme": "hollow",
		"music": "hollow",
		"kill_y": 860.0,
		"bounds": Rect2(-260, TOP, 8860, 760.0 - TOP),
		"solids": [
			Rect2(-800, -900, 560, 2000),            # left boundary rock
			Rect2(-260, GROUND, 1260, 500),          # entry
			Rect2(1000, PIT, 180, 420),              # first thorn pit floor
			Rect2(1180, GROUND, 340, 500),           # landing
			Rect2(1520, 480, 540, 620),              # raised husk ledge (step up 120)
			Rect2(2060, GROUND, 240, 500),           # drop-down before the thorn field
			Rect2(2300, PIT, 320, 420),              # thorn field floor (dash)
			Rect2(2320, -900, 280, 1250),            # low roof over the dash field (bottom y 350)
			Rect2(2620, GROUND, 1180, 500),          # arena 1 and the dock beyond its gate
			Rect2(3800, PIT, 530, 420),              # thorn field under slab 1
			Rect2(3820, -900, 490, 1250),            # low roof over slab 1 (bottom y 350)
			Rect2(4330, GROUND, 230, 500),           # ledge between the slabs
			Rect2(4560, PIT, 432, 420),              # thorn field under the L-shaped slab
			Rect2(4992, HIGH, 568, 760),             # high ledge (husk)
			Rect2(5580, -900, 280, 990),             # roof over the water chasm (bottom y 90)
			Rect2(5880, HIGH, 240, 760),             # far side of the chasm
			Rect2(6120, 470, 200, 630),              # step down
			Rect2(6320, GROUND, 240, 500),           # rest ground before the cliff
			Rect2(6560, CLIFF, 300, 770),            # leap cliff
			Rect2(6860, PIT, 140, 420),              # thorn shaft floor
			Rect2(7000, PILLAR, 260, 1120),          # jump + leap pillar
			Rect2(7260, STEP, 200, 930),             # step down
			Rect2(7460, PLATEAU, 1140, 760),         # final arena plateau and exit
			Rect2(8600, -900, 500, 2000),            # right boundary rock
		],
		"one_way": [],
		"water": [
			Rect2(5560, 680, 320, 420),              # chasm under the second dash
		],
		"thorns": [
			Rect2(560, GROUND - 22, 100, 22),        # entry strip: jump it
			Rect2(1000, PIT - THORN, 180, THORN),    # first pit
			Rect2(2300, PIT - THORN, 320, THORN),    # dash field
			Rect2(3800, PIT - THORN, 530, THORN),    # under slab 1
			Rect2(4560, PIT - THORN, 432, THORN),    # under the L-shaped slab
			Rect2(6860, PIT - THORN, 140, THORN),    # bottom of the shaft
		],
		"moving": [
			# Slab 1 docks flush with both ledges (4 px overlap) and crosses 530 px of thorns.
			{"rect": Rect2(3796, GROUND, 140, 26), "path": [Vector2(398, 0)], "period": 6.0},
			# L-shaped slab: across the thorns, up past the high ledge (40 px above it), and back.
			{"rect": Rect2(4556, GROUND, 140, 26), "path": [Vector2(300, 0), Vector2(300, -300), Vector2(300, 0)], "period": 10.0},
		],
		"checkpoints": [
			Vector2(160, GROUND),
			Vector2(2720, GROUND),     # after the dash field, before gate encounter 1
			Vector2(3660, GROUND),     # beyond gate 1, before the slabs
			Vector2(5060, HIGH),       # off the L-shaped slab, before the husk and chasm
			Vector2(6400, GROUND),     # rest before the climb
			Vector2(7540, PLATEAU),    # before gate encounter 2
		],
		"springs": [],
		"enemies": [
			{"position": Vector2(1900, 480), "min_x": 1780.0, "max_x": 2000.0},
			{"position": Vector2(3100, GROUND), "min_x": 3000.0, "max_x": 3220.0},
			{"position": Vector2(3400, GROUND), "min_x": 3300.0, "max_x": 3470.0},
			{"position": Vector2(5350, HIGH), "min_x": 5260.0, "max_x": 5480.0},
			{"position": Vector2(7850, PLATEAU), "min_x": 7760.0, "max_x": 7940.0},
			{"position": Vector2(8060, PLATEAU), "min_x": 8000.0, "max_x": 8160.0},
			{"position": Vector2(8260, PLATEAU), "min_x": 8220.0, "max_x": 8330.0},
		],
		"gates": [
			{"rect": Rect2(3520, TOP, 46, GROUND - TOP), "guards": [1, 2]},
			{"rect": Rect2(8380, TOP, 46, PLATEAU - TOP), "guards": [4, 5, 6]},
		],
		"goal": {"kind": "exit", "position": Vector2(8500, PLATEAU)},
		# Objective hints: shown at the top while she is between from and to (x).
		"hints": [
			{"from": -260.0, "to": 540.0, "text": "Every gift at once now. Thorns cost a drop: take care"},
			{"from": 3640.0, "to": 3800.0, "text": "Ride the stone over the thorns"},
			{"from": 6380.0, "to": 6560.0, "text": "Leap up the cliff"},
			{"from": 6700.0, "to": 6860.0, "text": "Jump, then Leap near the top"},
		],
		"foreground": [300.0, 1300.0, 2700.0, 3700.0, 4450.0, 6000.0, 6450.0, 7700.0, 8550.0],
	}
