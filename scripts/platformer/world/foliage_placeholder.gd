extends Node2D
## TEMPORARY foreground silhouette: a few dark fronds rising from the bottom edge.
## Replaced by env/<theme>/fg_N.png sprites when the art pass installs them.

var seed_value := 0

func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7919 + seed_value * 104729
	var colour := Color(0.09, 0.05, 0.10, 0.96)
	for i in 5 + rng.randi() % 3:
		var root := Vector2(rng.randf_range(0, 420), 200)
		var length := rng.randf_range(110, 190)
		var angle := rng.randf_range(-2.4, -0.7)
		var tip := root + Vector2(cos(angle), sin(angle)) * length
		var bend := (root + tip) * 0.5 + Vector2(rng.randf_range(-30, 30), rng.randf_range(-10, 20))
		var points := PackedVector2Array()
		var left := PackedVector2Array()
		var steps := 10
		for s in steps + 1:
			var t := float(s) / float(steps)
			var p := root.lerp(bend, t).lerp(bend.lerp(tip, t), t)
			var width := 16.0 * sin(t * PI) + 2.0
			var normal := (tip - root).normalized().orthogonal()
			points.append(p + normal * width)
			left.append(p - normal * width)
		left.reverse()
		points.append_array(left)
		draw_colored_polygon(points, colour)
	draw_rect(Rect2(-20, 196, 480, 120), colour)
