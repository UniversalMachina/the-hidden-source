extends RefCounted
## Level 1 — Edge of the Forest. Grants the water sword. Ground top y = 600.
## Teaches, in order: running; a short hop onto a 40 px root step, then a full jump onto a
## 130 px stone where the sword spring waits; one-way branches as the only way over a 280 px
## outcrop; a 160 px water gap; a lone husk on open ground; a short thorn strip on flat ground;
## a second, slightly wider gap; and a pair of husks guarding a thorn gate before the exit.
## No dash or leap is needed anywhere (she does not have them yet).

const GROUND := 600.0

static func layout() -> Dictionary:
	return {
		"id": "forest_edge",
		"title": "Edge of the Forest",
		"subtitle": "The forest remembers water.",
		"theme": "forest",
		"music": "forest",
		"kill_y": 880.0,
		"bounds": Rect2(-260, -200, 6560, 960),
		"solids": [
			Rect2(-800, -400, 560, 1500),     # left boundary rock
			Rect2(-260, GROUND, 3260, 500),   # forest floor up to the first stream
			Rect2(520, 560, 260, 40),         # low root step (40 px): a tap (≈45 px) is enough
			Rect2(780, 430, 300, 170),        # spring stone, 130 px above the root: needs a full jump
			Rect2(2160, 320, 420, 280),       # mossy outcrop, 280 px: only the branches reach it
			Rect2(3160, GROUND, 1360, 500),   # open glade (lone husk, thorn strip)
			Rect2(4690, GROUND, 1610, 500),   # gate clearing and exit path
			Rect2(6300, -400, 500, 1500),     # right boundary rock
		],
		"one_way": [
			Rect2(1700, 500, 170, 26),        # low branch (100 px up)
			Rect2(1930, 400, 170, 26),        # high branch (100 px up), then 80 px onto the outcrop
			Rect2(5240, 470, 200, 26),        # branch over the clearing
		],
		"water": [
			Rect2(3000, 680, 160, 420),       # first stream, 160 px
			Rect2(4520, 680, 170, 420),       # second stream, 170 px
		],
		"thorns": [
			Rect2(4200, 576, 80, 24),         # one short strip with flat ground on both sides
		],
		"checkpoints": [
			Vector2(160, GROUND),
			Vector2(2760, GROUND),            # after the outcrop, before the stream and lone husk
			Vector2(4000, GROUND),            # after the lone husk, before the thorns
			Vector2(4850, GROUND),            # before the gate encounter
		],
		"springs": [
			{"ability": "sword", "position": Vector2(960, 430)},
		],
		"enemies": [
			{"position": Vector2(3680, GROUND), "min_x": 3460.0, "max_x": 3880.0},   # lone husk
			{"position": Vector2(5150, GROUND), "min_x": 5000.0, "max_x": 5320.0},   # gate pair
			{"position": Vector2(5520, GROUND), "min_x": 5360.0, "max_x": 5680.0},
		],
		"gates": [
			{"rect": Rect2(5760, -400, 46, 1000), "guards": [1, 2]},
		],
		"goal": {"kind": "exit", "position": Vector2(6080, GROUND)},
		# Objective hints: shown at the top while she is between from and to (x).
		"hints": [
			{"from": -260.0, "to": 470.0, "text": "Run with Move, and hold Jump to jump higher"},
			{"from": 470.0, "to": 700.0, "text": "A small tap of Jump is enough for the root step"},
			{"from": 700.0, "to": 900.0, "text": "The stone is taller: hold Jump for a full jump"},
			{"from": 1500.0, "to": 2160.0, "text": "Jump up through the thin branches. Down + Jump drops back through"},
			{"from": 2860.0, "to": 3000.0, "text": "Jump over the stream"},
			{"from": 3240.0, "to": 3460.0, "text": "A thorn husk. Its eye glows before it lunges: strike with the Sword, then step back"},
			{"from": 4060.0, "to": 4200.0, "text": "Thorns sting: jump over them"},
		],
		"foreground": [260.0, 1350.0, 2450.0, 3500.0, 4400.0, 5450.0, 6200.0],
	}
