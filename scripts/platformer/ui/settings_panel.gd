extends VBoxContainer
## Settings shared by the main menu and the pause menu: music and effects volume, fullscreen and
## the on-screen controls bar. Emits the whole set on any change; the game saves it.

signal changed(settings: Dictionary)

var sound: Callable = func(_id: String) -> void: pass
var _music: HSlider
var _effects: HSlider
var _fullscreen: Button
var _controls: Button

func _ready() -> void:
	add_theme_constant_override("separation", 2)
	_music = MenuKit.slider(self, "Music", 0.0, func(_v: float) -> void: _emit(), sound)
	_effects = MenuKit.slider(self, "Effects", 0.0, func(_v: float) -> void: _emit(), sound)
	_fullscreen = MenuKit.switch(self, "Fullscreen", true, func(_on: bool) -> void: _emit(), sound)
	_controls = MenuKit.switch(self, "Controls on screen", true, func(_on: bool) -> void: _emit(), sound)

func show_values(save: SaveData) -> void:
	_music.set_value_no_signal(save.music_volume)
	_effects.set_value_no_signal(save.effects_volume)
	MenuKit.sync_slider(_music)
	MenuKit.sync_slider(_effects)
	_fullscreen.set_pressed_no_signal(save.fullscreen)
	_controls.set_pressed_no_signal(save.show_controls)
	_fullscreen.queue_redraw()
	_controls.queue_redraw()

func values() -> Dictionary:
	return {"music": _music.value, "effects": _effects.value, "fullscreen": _fullscreen.button_pressed,
		"show_controls": _controls.button_pressed}

func _emit() -> void:
	changed.emit(values())
