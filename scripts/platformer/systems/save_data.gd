class_name SaveData
extends RefCounted
## Versioned progress, journey stats and settings in one ConfigFile. Tests pass their own path.
## Every value is type-checked on load, so a hand-edited or damaged file falls back per field.

const VERSION := 1
const DEFAULT_PATH := "user://hidden_source_progress.cfg"
const ABILITIES := ["sword", "dash", "leap"]

var path := DEFAULT_PATH
# Progress
var in_progress := false   # a journey has been started and not finished (shows "Continue")
var level := 0
var checkpoint := 0
var abilities: Array[String] = []
var finished_once := false
# Journey stats (shown on the end screen)
var play_time := 0.0
var respawns := 0
var husks_freed := 0
# Settings
var music_volume := 0.0   # muted until turned up in Settings
var effects_volume := 0.0
var fullscreen := true    # the game opens fullscreen; F11 or Alt+Enter switches
var show_controls := true

func _init(file_path: String = DEFAULT_PATH) -> void:
	path = file_path

func load_file(level_count: int) -> void:
	var file := ConfigFile.new()
	if file.load(path) != OK or int(_number(file, "meta", "version", 0.0)) != VERSION:
		return
	level = clampi(int(_number(file, "progress", "level", 0.0)), 0, level_count - 1)
	checkpoint = maxi(0, int(_number(file, "progress", "checkpoint", 0.0)))
	abilities.clear()
	var stored: Variant = file.get_value("progress", "abilities", [])
	if stored is Array:
		for name in stored:
			if str(name) in ABILITIES and not abilities.has(str(name)):
				abilities.append(str(name))
	finished_once = _flag(file, "progress", "finished_once", false)
	# Saves written before the flag existed count as in progress if they had moved on.
	in_progress = _flag(file, "progress", "in_progress", level > 0 or checkpoint > 0)
	play_time = maxf(0.0, _number(file, "stats", "play_time", 0.0))
	respawns = maxi(0, int(_number(file, "stats", "respawns", 0.0)))
	husks_freed = maxi(0, int(_number(file, "stats", "husks_freed", 0.0)))
	music_volume = clampf(_number(file, "settings", "music_volume", music_volume), 0.0, 1.0)
	effects_volume = clampf(_number(file, "settings", "effects_volume", effects_volume), 0.0, 1.0)
	# Stored as "fullscreen_mode": saves from before fullscreen became the default (which wrote
	# "fullscreen") start fullscreen once, then keep the player's choice.
	fullscreen = _flag(file, "settings", "fullscreen_mode", true)
	show_controls = _flag(file, "settings", "show_controls", true)

func save_file() -> void:
	if path == "":
		return
	var file := ConfigFile.new()
	file.set_value("meta", "version", VERSION)
	file.set_value("progress", "in_progress", in_progress)
	file.set_value("progress", "level", level)
	file.set_value("progress", "checkpoint", checkpoint)
	file.set_value("progress", "abilities", abilities)
	file.set_value("progress", "finished_once", finished_once)
	file.set_value("stats", "play_time", snappedf(play_time, 0.1))
	file.set_value("stats", "respawns", respawns)
	file.set_value("stats", "husks_freed", husks_freed)
	file.set_value("settings", "music_volume", music_volume)
	file.set_value("settings", "effects_volume", effects_volume)
	file.set_value("settings", "fullscreen_mode", fullscreen)
	file.set_value("settings", "show_controls", show_controls)
	file.save(path)

func grant(ability: String) -> void:
	if ability in ABILITIES and not abilities.has(ability):
		abilities.append(ability)

## Back to the start of a new journey (settings and finished_once are kept).
func reset_progress() -> void:
	in_progress = false
	level = 0
	checkpoint = 0
	abilities.clear()
	play_time = 0.0
	respawns = 0
	husks_freed = 0

static func _number(file: ConfigFile, section: String, key: String, fallback: float) -> float:
	var value: Variant = file.get_value(section, key, fallback)
	if value is int or value is float:
		return float(value)
	if value is String and (value as String).is_valid_float():
		return (value as String).to_float()
	return fallback

static func _flag(file: ConfigFile, section: String, key: String, fallback: bool) -> bool:
	var value: Variant = file.get_value(section, key, fallback)
	if value is bool:
		return value
	if value is int:
		return value != 0
	if value is String:
		return (value as String).to_lower() in ["true", "1", "yes"]
	return fallback
