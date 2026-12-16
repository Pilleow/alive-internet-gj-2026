class_name CarInput
extends Node

@export var deadzone := 0.15

var throttle := 0.0
var brake := 0.0
var steer := 0.0
var handbrake := false


func _ready() -> void:
	_add_axis("accelerate", JOY_AXIS_TRIGGER_RIGHT, 1.0, KEY_W)
	_add_axis("reverse", JOY_AXIS_TRIGGER_LEFT, 1.0, KEY_S)
	_add_axis("steer_left", JOY_AXIS_LEFT_X, -1.0, KEY_A)
	_add_axis("steer_right", JOY_AXIS_LEFT_X, 1.0, KEY_D)
	_add_button("handbrake", JOY_BUTTON_A, KEY_SPACE)


func poll() -> void:
	throttle = Input.get_action_strength("accelerate")
	brake = Input.get_action_strength("reverse")
	steer = Input.get_axis("steer_left", "steer_right")
	handbrake = Input.is_action_pressed("handbrake")


func _add_axis(action: StringName, axis: JoyAxis, direction: float, key: Key) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action, deadzone)
	var joy := InputEventJoypadMotion.new()
	joy.device = -1
	joy.axis = axis
	joy.axis_value = direction
	InputMap.action_add_event(action, joy)
	InputMap.action_add_event(action, _key_event(key))


func _add_button(action: StringName, button: JoyButton, key: Key) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action, deadzone)
	var joy := InputEventJoypadButton.new()
	joy.device = -1
	joy.button_index = button
	InputMap.action_add_event(action, joy)
	InputMap.action_add_event(action, _key_event(key))


func _key_event(key: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.device = -1
	event.physical_keycode = key
	return event
