class_name ScreenBlur
extends CanvasLayer

@export var phone: Phone
@export var recover_speed := 8.0

@export_group("Blur")
@export var grace_time := 7.0
@export var ramp_time := 6.0
@export var max_blur := 4.0

@export_group("Darkness")
@export var max_darkness := 0.6
@export var darkness_ramp_time := 3.0

@export_group("Zoom")
@export var zoom_in := 0.08
@export var zoom_speed := 4.0

var phone_time := 0.0

var _camera: Camera2D
var _base_zoom := Vector2.ONE

@onready var rect: ColorRect = $ColorRect


func _process(delta: float) -> void:
	var shown := phone.phone_state == Phone.STATES.SHOWN
	if shown:
		phone_time += delta
	else:
		phone_time = maxf(phone_time - delta * recover_speed, 0.0)

	var blur := get_blur()
	var dark := get_darkness()
	rect.visible = blur > 0.01 or dark > 0.01
	rect.material.set_shader_parameter("blur_amount", blur)
	rect.material.set_shader_parameter("darkness", dark)

	_update_zoom(shown, delta)


func get_blur() -> float:
	var over_time := phone_time - grace_time
	if over_time <= 0.0:
		return 0.0
	return max_blur * (1.0 - exp(-over_time / ramp_time))


func get_darkness() -> float:
	return max_darkness * (1.0 - exp(-phone_time / darkness_ramp_time))


func _update_zoom(shown: bool, delta: float) -> void:
	if _camera == null:
		_camera = get_viewport().get_camera_2d()
		if _camera == null:
			return
		_base_zoom = _camera.zoom
	var target := _base_zoom * (1.0 + zoom_in) if shown else _base_zoom
	_camera.zoom = _camera.zoom.lerp(target, 1.0 - exp(-zoom_speed * delta))
