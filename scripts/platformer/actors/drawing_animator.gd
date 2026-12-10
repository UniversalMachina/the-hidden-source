extends Sprite2D
## Exposure-based player for whole-body drawings.
##
## Drawings change on whole 1/12 s exposures counted from clip entry; entering a clip shows its
## first drawing immediately so input stays responsive. Distance clips (run) sample travelled
## distance on that same 12 Hz grid, so foot motion follows ground speed without ever exceeding
## twelve drawings per second. The owner calls advance() once per physics tick; nothing here
## moves the body, so collision and movement never depend on drawing changes.

signal drawing_changed(clip: String, frame_index: int)
signal animation_event(event_name: String, clip: String, frame_index: int)

const EPSILON := 0.000001

var contract: Dictionary = {}
var clips: Dictionary = {}
var drawing_rate := 12.0
var cell_size := Vector2(320, 320)
var pivot := Vector2(160, 264)
var display_scale := 1.0
var current_clip := ""
var frame_index := 0
var finished := false
var facing := 1.0
## Diagnostic: how many drawing changes happened since load (tests use this for cadence).
var drawing_changes := 0

var _clip_time := 0.0
var _slot := 0
var _distance := 0.0
var _frame_starts: PackedInt32Array = PackedInt32Array()
var _total_exposures := 1
var _entered := false

func load_contract(path: String) -> bool:
	if not FileAccess.file_exists(path):
		push_error("Missing animation contract: " + path)
		return false
	var decoded: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not decoded is Dictionary:
		push_error("Invalid animation contract: " + path)
		return false
	contract = decoded
	clips = contract.get("clips", {})
	drawing_rate = float(contract.get("drawing_rate", 12))
	var cell: Array = contract.get("cell_size", [320, 320])
	cell_size = Vector2(float(cell[0]), float(cell[1]))
	var pivot_values: Array = contract.get("pivot", [cell_size.x * 0.5, cell_size.y])
	pivot = Vector2(float(pivot_values[0]), float(pivot_values[1]))
	display_scale = float(contract.get("display_scale", 1.0))
	texture = _load_atlas(str(contract.get("atlas", "")), path.get_base_dir())
	if texture != null:
		hframes = int(contract.get("columns", 1))
		vframes = maxi(1, int(round(float(texture.get_height()) / cell_size.y)))
	centered = false
	scale = Vector2.ONE * display_scale
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	current_clip = ""
	return texture != null

## The atlas may be a res:// path or relative to the contract's folder. A PNG that Godot has not
## imported yet (copied in without opening the editor) is read straight from disk.
static func _load_atlas(atlas_path: String, folder: String) -> Texture2D:
	if atlas_path == "":
		return null
	if not atlas_path.begins_with("res://"):
		atlas_path = folder.path_join(atlas_path)
	if ResourceLoader.exists(atlas_path):
		return load(atlas_path)
	if FileAccess.file_exists(atlas_path):
		var image := Image.load_from_file(ProjectSettings.globalize_path(atlas_path))
		if image:
			return ImageTexture.create_from_image(image)
	push_error("Animation atlas not found: " + atlas_path)
	return null

func has_clip(clip: String) -> bool:
	return clips.has(clip)

## Exposure counts per frame for a clip.
func exposures(clip: String) -> PackedInt32Array:
	var result := PackedInt32Array()
	for frame in clips.get(clip, {}).get("frames", []):
		result.append(maxi(1, int(frame.get("exposures", 1))))
	return result

func clip_duration(clip: String) -> float:
	var total := 0
	for value in exposures(clip):
		total += value
	return float(total) / drawing_rate

## Seconds from clip entry until the given frame is first shown.
func frame_start_time(clip: String, index: int) -> float:
	var counts := exposures(clip)
	var total := 0
	for i in mini(index, counts.size()):
		total += counts[i]
	return float(total) / drawing_rate

func event_time(clip: String, event_name: String) -> float:
	for event in clips.get(clip, {}).get("events", []):
		if str(event.get("name", "")) == event_name:
			return frame_start_time(clip, int(event.get("frame", 0)))
	return -1.0

func gameplay_value(clip: String, key: String, fallback: Variant) -> Variant:
	return clips.get(clip, {}).get("gameplay", {}).get(key, fallback)

func play(clip: String, restart: bool = false) -> void:
	if not clips.has(clip):
		return
	if clip == current_clip and not restart:
		return
	current_clip = clip
	_clip_time = 0.0
	_slot = 0
	_distance = 0.0
	finished = false
	_frame_starts = PackedInt32Array()
	var start := 0
	for count in exposures(clip):
		_frame_starts.append(start)
		start += count
	_total_exposures = maxi(1, start)
	_entered = true
	_show(0, true)

## delta: physics step. distance: surface distance travelled this tick (distance clips only).
func advance(delta: float, distance: float = 0.0) -> void:
	if current_clip == "":
		return
	# The tick a clip is entered is its time zero: the first drawing gets full exposures.
	if _entered:
		_entered = false
		if str(clips[current_clip].get("mode", "time")) == "distance":
			_distance += absf(distance)
		return
	_clip_time += delta
	var clip: Dictionary = clips[current_clip]
	var frame_total: int = _frame_starts.size()
	if str(clip.get("mode", "time")) == "distance":
		_distance += absf(distance)
		var slot := int(floor(_clip_time * drawing_rate + EPSILON))
		if slot != _slot:
			_slot = slot
			var per_drawing := float(clip.get("stride_px", 200.0)) / float(frame_total)
			var target := int(floor(_distance / per_drawing + 0.001)) % frame_total
			# Above cruise speed a drawing can be skipped; its events (footsteps) still fire.
			var skipped := posmod(target - frame_index, frame_total) - 1
			for i in range(1, skipped + 1):
				_emit_events((frame_index + i) % frame_total)
			_show(target, false)
		return
	var slot := int(floor(_clip_time * drawing_rate + EPSILON))
	if slot == _slot:
		return
	_slot = slot
	var loop := bool(clip.get("loop", false))
	var exposure_slot := slot
	if loop:
		exposure_slot = slot % _total_exposures
	elif slot >= _total_exposures:
		finished = true
		return
	var index := 0
	for i in frame_total:
		if exposure_slot >= _frame_starts[i]:
			index = i
	if index != frame_index or (loop and exposure_slot == 0 and slot > 0):
		_show(index, false)

func set_facing(direction: float) -> void:
	if direction == 0.0:
		return
	facing = signf(direction)
	_apply_offset()

func _show(index: int, entering: bool) -> void:
	var changed := entering or index != frame_index
	frame_index = index
	var frames: Array = clips[current_clip].get("frames", [])
	if frames.is_empty():
		return
	frame = int(frames[index].get("cell", 0))
	_apply_offset()
	if changed:
		drawing_changes += 1
		drawing_changed.emit(current_clip, index)
		_emit_events(index)

func _emit_events(index: int) -> void:
	for event in clips[current_clip].get("events", []):
		if int(event.get("frame", -1)) == index:
			animation_event.emit(str(event.get("name", "")), current_clip, index)

func _apply_offset() -> void:
	flip_h = facing < 0.0
	# Mirror about the pivot, not the cell centre, so a flip never shifts the feet.
	offset = Vector2(-(cell_size.x - pivot.x) if flip_h else -pivot.x, -pivot.y)

## Plays the first clip of `names` that the installed contract defines; returns it or "".
func play_any(names: Array, restart: bool = false) -> String:
	for name in names:
		if clips.has(str(name)):
			play(str(name), restart)
			return str(name)
	return ""
