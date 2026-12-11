extends RefCounted

const SAVE_PATH = "user://progress.cfg"
const SETTINGS_PATH = "user://settings.cfg"
static var progress_path: String = SAVE_PATH
static var settings_path: String = SETTINGS_PATH

static func read_progress(level_count: int) -> Dictionary:
	var result = {"level": 0, "checkpoint": -1, "collected": {}, "lanterns": {}, "finished": false}
	var config = ConfigFile.new()
	if config.load(progress_path) != OK:
		return result
	if config.get_value("game", "version", 0) != 1:
		return result
	var level = config.get_value("game", "level", 0)
	if not (level is int) or level < 0 or level >= level_count:
		return result
	result.level = level
	var checkpoint = config.get_value("game", "checkpoint", -1)
	if checkpoint is int:
		result.checkpoint = clampi(checkpoint, -1, 20)
	for key in ["collected", "lanterns"]:
		var value = config.get_value("game", key, {})
		if value is Dictionary:
			for id in value:
				if id is String and id.length() < 60 and value[id] == true:
					result[key][id] = true
	result.finished = config.get_value("game", "finished", false) == true
	return result

static func write_progress(progress: Dictionary) -> Error:
	var config = ConfigFile.new()
	config.set_value("game", "version", 1)
	for key in ["level", "checkpoint", "collected", "lanterns", "finished"]:
		config.set_value("game", key, progress.get(key))
	var error = config.save(progress_path + ".tmp")
	if error != OK:
		return error
	return DirAccess.rename_absolute(progress_path + ".tmp", progress_path)

static func read_settings() -> Dictionary:
	var config = ConfigFile.new()
	var result = {"music": 0.0, "effects": 0.0, "fullscreen": false}
	if config.load(settings_path) == OK:
		for key in ["music", "effects"]:
			var value = config.get_value("settings", key, result[key])
			if value is float or value is int:
				result[key] = clampf(float(value), 0.0, 1.0)
		result.fullscreen = config.get_value("settings", "fullscreen", false) == true
	return result

static func write_settings(settings: Dictionary) -> Error:
	var config = ConfigFile.new()
	for key in settings:
		config.set_value("settings", key, settings[key])
	return config.save(settings_path)
