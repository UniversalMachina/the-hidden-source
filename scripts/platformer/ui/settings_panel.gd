extends VBoxContainer
## Settings shared by the main menu and the pause menu: music and effects volume, fullscreen and
## the on-screen controls bar. Emits the whole set on any change; the game saves it.

signal changed(settings: Dictionary)

var sound: Callable = func(_id: String) -> void: pass
var _music: HSlider
var _effects: HSlider
var _fullscreen: CheckBox
var _controls: CheckBox

func _ready() -> void:
	add_theme_constant_override("separation", 6)
	_music = MenuKit.slider(self, "Music", 0.8, func(_v: float) -> void: _emit(), sound)
	_effects = MenuKit.slider(self, "Effects", 0.8, func(_v: float) -> void: _emit(), sound)
	_fullscreen = MenuKit.toggle(self, "Fullscreen", false, func(_on: bool) -> void: _emit(), sound)
	_controls = MenuKit.toggle(self, "Show controls on screen", true, func(_on: bool) -> void: _emit(), sound)

func show_values(save: SaveData) -> void:
	_music.set_value_no_signal(save.music_volume)
	_effects.set_value_no_signal(save.effects_volume)
	_fullscreen.set_pressed_no_signal(save.fullscreen)
	_controls.set_pressed_no_signal(save.show_controls)

func first_control() -> Control:
	return _music

func values() -> Dictionary:
	return {"music": _music.value, "effects": _effects.value, "fullscreen": _fullscreen.button_pressed,
		"show_controls": _controls.button_pressed}

func _emit() -> void:
	changed.emit(values())
