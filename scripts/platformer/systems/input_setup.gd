class_name InputSetup
extends RefCounted
## Runtime input map for the platformer. Adds only actions that are missing.

const KEYS := {
	"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT], "move_down": [KEY_S, KEY_DOWN],
	"jump": [KEY_SPACE, KEY_Z, KEY_W, KEY_UP], "attack": [KEY_X, KEY_J],
	"dash": [KEY_C, KEY_SHIFT, KEY_K], "leap": [KEY_V, KEY_L],
	"pause": [KEY_ESCAPE, KEY_P],
}
const BUTTONS := {
	"jump": [JOY_BUTTON_A], "attack": [JOY_BUTTON_X], "dash": [JOY_BUTTON_B, JOY_BUTTON_RIGHT_SHOULDER],
	"leap": [JOY_BUTTON_Y, JOY_BUTTON_LEFT_SHOULDER], "pause": [JOY_BUTTON_START],
	"move_left": [JOY_BUTTON_DPAD_LEFT], "move_right": [JOY_BUTTON_DPAD_RIGHT], "move_down": [JOY_BUTTON_DPAD_DOWN],
}

## Every control, used by the on-screen bar and the controls table in the menus. "needs" names
## the ability that must be owned before the bar shows it; "bar": false keeps a row off the bar.
## "keys"/"pad" are the bar's short labels; "caps"/"pad_caps" are the table's key caps ("+" joins
## keys pressed together) and "tip"/"pad_tip" its dim notes.
const CONTROLS := [
	{"label": "Move", "keys": "A D / Arrows", "pad": "Stick", "caps": ["A", "D"], "tip": "or the arrow keys", "pad_caps": ["Left stick"], "pad_tip": "or d-pad"},
	{"label": "Jump", "keys": "Space", "pad": "A", "caps": ["Space"], "tip": "or Z, W, Up. Hold for height", "pad_caps": ["A"]},
	{"label": "Drop down", "keys": "Down + Space", "pad": "Down + A", "caps": ["S", "+", "Space"], "tip": "on a thin ledge. Hold S to fall faster", "pad_caps": ["Down", "+", "A"]},
	{"label": "Sword", "keys": "X", "pad": "X", "caps": ["X"], "tip": "or J", "pad_caps": ["X"], "needs": "sword"},
	{"label": "Dash", "keys": "C", "pad": "B", "caps": ["C"], "tip": "or Shift, K. Works in mid-air", "pad_caps": ["B"], "pad_tip": "or RB", "needs": "dash"},
	{"label": "Leap", "keys": "V", "pad": "Y", "caps": ["V"], "tip": "or L. A burst straight up", "pad_caps": ["Y"], "pad_tip": "or LB", "needs": "leap"},
	{"label": "Menu", "keys": "Esc", "pad": "Start", "caps": ["Esc"], "tip": "or P", "pad_caps": ["Start"]},
	{"label": "Fullscreen", "keys": "F11", "pad": "", "caps": ["F11"], "tip": "or Alt + Enter", "pad_caps": [], "pad_tip": "in Settings", "bar": false},
]

## Shown when a spring gives an ability.
const ABILITY_HINTS := {
	"sword": "You received the water sword — X  (controller: X)",
	"dash": "You received the water dash — C  (controller: B). Works in mid-air: jump, then dash.",
	"leap": "You received the water leap — V  (controller: Y). A burst straight up.",
}

const DOWN_DEADZONE := 0.6

static func ensure() -> void:
	for action in KEYS:
		if not InputMap.has_action(action):
			InputMap.add_action(action, 0.25)
		elif not InputMap.action_get_events(action).is_empty():
			continue
		for key in KEYS[action]:
			var event := InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(action, event)
		for button in BUTTONS.get(action, []):
			var pad := InputEventJoypadButton.new()
			pad.button_index = button
			InputMap.action_add_event(action, pad)
		if action in ["move_left", "move_right", "move_down"]:
			var stick := InputEventJoypadMotion.new()
			stick.axis = JOY_AXIS_LEFT_Y if action == "move_down" else JOY_AXIS_LEFT_X
			stick.axis_value = -1.0 if action == "move_left" else 1.0
			InputMap.action_add_event(action, stick)
	# Down needs a firm push, so a diagonal run or stick drift never drops or fast-falls her.
	InputMap.action_set_deadzone("move_down", DOWN_DEADZONE)
	# Menus: controller A confirms and B goes back (Godot's defaults are keyboard only).
	_add_pad_button("ui_accept", JOY_BUTTON_A)
	_add_pad_button("ui_cancel", JOY_BUTTON_B)

static func _add_pad_button(action: String, button: JoyButton) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for existing in InputMap.action_get_events(action):
		if existing is InputEventJoypadButton and (existing as InputEventJoypadButton).button_index == button:
			return
	var pad := InputEventJoypadButton.new()
	pad.button_index = button
	InputMap.action_add_event(action, pad)
