extends Node

var data: Dictionary = {}

const INPUT_KEYS := {
	"left": KEY_LEFT,
	"right": KEY_RIGHT,
	"up": KEY_UP,
	"down": KEY_DOWN,
	"jump": KEY_A,
	"action": KEY_S,
	"start": KEY_ENTER,
}


func _enter_tree() -> void:
	for action: String in INPUT_KEYS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		var event := InputEventKey.new()
		event.keycode = INPUT_KEYS[action]
		InputMap.action_add_event(action, event)


func _ready() -> void:
	reset()


func reset() -> void:
	data = {
		C.COIN_TOTAL: 0,
		C.SCORE: 0,
		C.LIVES: 3,
		C.TOP_SCORE: 0,
		C.CURRENT_TIME: 0,
		C.LEVEL_STATE: null,
		C.CAMERA_START_X: 0,
		C.MARIO_DEAD: false,
	}
