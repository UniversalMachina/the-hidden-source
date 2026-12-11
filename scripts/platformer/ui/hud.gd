extends Control
## Minimal UI: three water drops for health, the current objective, a brief hint, a level title
## card, an optional controls bar along the bottom and a full-screen fade.
## Slots: ui/drop_full.png, ui/drop_empty.png, ui/ability_<sword|dash|leap>.png (bar icons).

const HINT_TIME := 3.5
const TITLE_TIME := 3.2

var health := 3
var maximum := 3
var hint := ""
var hint_time := 0.0
var title := ""
var subtitle := ""
var title_time := 0.0
var objective := ""
var objective_alpha := 0.0
var show_controls := true
var using_pad := false          # last input came from a controller: show pad labels
var abilities: Array = []       # owned abilities: the bar only lists controls she has
var font: Font
var _ability_icons := {}
var _drop_full: Texture2D
var _drop_empty: Texture2D
var _loss_time := 0.0        # counts down after a drop is lost: the lost drop bursts, the row shakes
var _lost_index := -1

const LOSS_TIME := 0.7
const DROP_SPACING := 38.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	font = AssetLibrary.font()
	_drop_full = AssetLibrary.ui_texture("drop_full")
	_drop_empty = AssetLibrary.ui_texture("drop_empty")
	for ability in SaveData.ABILITIES:
		var icon := AssetLibrary.ui_texture("ability_" + ability)
		if icon:
			_ability_icons[ability] = icon

func set_objective(text: String) -> void:
	objective = text

func set_abilities(owned: Array) -> void:
	abilities = owned.duplicate()

func set_health(current: int, max_value: int) -> void:
	if current < health:
		_lost_index = current
		_loss_time = LOSS_TIME
	health = current
	maximum = max_value
	queue_redraw()

func show_hint(text: String) -> void:
	hint = text
	hint_time = HINT_TIME

func show_title(main: String, sub: String) -> void:
	title = main
	subtitle = sub
	title_time = TITLE_TIME

func _process(delta: float) -> void:
	if get_tree().paused:
		queue_redraw()   # settings changed in the pause menu show at once
		return           # but hints and the title card wait behind the pause menu
	hint_time = maxf(0.0, hint_time - delta)
	_loss_time = maxf(0.0, _loss_time - delta)
	title_time = maxf(0.0, title_time - delta)
	objective_alpha = move_toward(objective_alpha, 1.0 if objective != "" and title_time <= 0.0 else 0.0, delta * 3.0)
	queue_redraw()

static func envelope(remaining: float, total: float, fade_in: float, fade_out: float) -> float:
	return clampf((total - remaining) / fade_in, 0.0, 1.0) * clampf(remaining / fade_out, 0.0, 1.0)

func _draw() -> void:
	_draw_drops()
	if title_time > 0.0:
		var alpha := envelope(title_time, TITLE_TIME, 0.6, 0.9)
		_centered(title, 250.0, 40, Color(0.98, 0.92, 0.80, alpha))
		_centered(subtitle, 292.0, 20, Color(0.85, 1.0, 0.97, alpha * 0.85))
	if hint_time > 0.0:
		_centered(hint, 120.0, 22, Color(0.97, 0.9, 0.78, envelope(hint_time, HINT_TIME, 0.3, 0.5)))
	if objective_alpha > 0.0 and objective != "":
		_draw_pill(objective, Vector2(size.x * 0.5, 44.0), 19, Color(0.85, 1.0, 0.97, objective_alpha), objective_alpha)
	if show_controls:
		_draw_controls_bar()

## Health: a row of water drops at the top left. A lost drop bursts and the row shakes.
func _draw_drops() -> void:
	var loss := _loss_time / LOSS_TIME   # 1 right after a loss, 0 when settled
	var shake := Vector2(sin(loss * 40.0) * 5.0 * loss, 0.0)
	draw_rect(Rect2(Vector2(16, 14) + shake, Vector2(DROP_SPACING * maximum + 10.0, 46)), Color(0.08, 0.04, 0.09, 0.45))
	for i in maximum:
		var center := Vector2(40 + i * DROP_SPACING, 37) + shake
		var full := i < health
		var scale := 1.0
		if i == _lost_index and loss > 0.0:
			scale = 1.0 + loss * 0.8
			draw_circle(center, 22.0 * (1.0 - loss) + 6.0, Color(1.0, 0.45, 0.4, 0.5 * loss))
		var icon := _drop_full if full else _drop_empty
		if icon:
			draw_texture_rect(icon, Rect2(center - Vector2(18, 18) * scale, Vector2(36, 36) * scale), false)
			continue
		var r := 1.45 * scale
		var shape := PackedVector2Array([center + Vector2(0, -13) * r, center + Vector2(8, -1) * r, center + Vector2(6, 7) * r,
			center + Vector2(0, 10) * r, center + Vector2(-6, 7) * r, center + Vector2(-8, -1) * r])
		var lost_tint := Color(1.0, 0.45, 0.4, 0.9) if i == _lost_index and loss > 0.0 else Color(0.2, 0.12, 0.2, 0.75)
		draw_colored_polygon(shape, Color("7FF0E2") if full else lost_tint)
		var ring := shape.duplicate()
		ring.append(shape[0])
		draw_polyline(ring, Color(0.95, 0.85, 0.7, 0.7), 2.0, true)

## Text centred on a soft dark pill.
func _draw_pill(text: String, center: Vector2, font_size: int, colour: Color, alpha: float) -> void:
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var box := Rect2(center.x - width * 0.5 - 18.0, center.y - font_size * 0.95, width + 36.0, font_size * 1.6)
	draw_rect(box, Color(0.08, 0.04, 0.09, 0.62 * alpha))
	draw_string(font, Vector2(center.x - width * 0.5, center.y + font_size * 0.18), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, colour)

## One row along the bottom: "Space Jump · X Sword · …", only for controls she can use.
func _draw_controls_bar() -> void:
	var entries: Array[Dictionary] = []
	for row in InputSetup.CONTROLS:
		var needs := str(row.get("needs", ""))
		if row.get("bar", true) and (needs == "" or abilities.has(needs)):
			entries.append(row)
	var font_size := 15
	var gap := 26.0
	var widths: Array[float] = []
	var total := 0.0
	for row in entries:
		var key := str(row.pad if using_pad else row.keys)
		var icon_w := 22.0 if _ability_icons.has(str(row.get("needs", ""))) else 0.0
		var w := icon_w + font.get_string_size(key + "  " + str(row.label), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		widths.append(w)
		total += w
	total += gap * float(maxi(0, entries.size() - 1))
	var y := size.y - 22.0
	draw_rect(Rect2((size.x - total) * 0.5 - 16.0, y - 19.0, total + 32.0, 28.0), Color(0.08, 0.04, 0.09, 0.5))
	var x := (size.x - total) * 0.5
	for i in entries.size():
		var row: Dictionary = entries[i]
		var needs := str(row.get("needs", ""))
		if _ability_icons.has(needs):
			draw_texture_rect(_ability_icons[needs], Rect2(x, y - 15.0, 18.0, 18.0), false)
			x += 22.0
		var key := str(row.pad if using_pad else row.keys)
		draw_string(font, Vector2(x, y), key, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(0.5, 0.94, 0.89, 0.95))
		var key_w := font.get_string_size(key + "  ", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		draw_string(font, Vector2(x + key_w, y), str(row.label), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(0.97, 0.9, 0.78, 0.85))
		x += widths[i] - (22.0 if _ability_icons.has(needs) else 0.0) + gap

func _centered(text: String, y: float, font_size: int, colour: Color) -> void:
	if text == "":
		return
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(font, Vector2((size.x - width) * 0.5, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, colour)
