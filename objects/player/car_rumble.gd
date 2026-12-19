class_name CarRumble
extends Node

@export var device := 0
@export var strength := 0.6

@onready var car := get_parent() as Car


func _physics_process(_delta: float) -> void:
	if car.is_drifting:
		var amount := clampf(car.get_slip_angle() / 60.0, 0.2, 1.0) * strength
		Input.start_joy_vibration(device, amount, amount * 0.5, 0.1)
