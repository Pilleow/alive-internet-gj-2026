class_name Car
extends CharacterBody2D

signal drift_started
signal drift_ended

const STOP_SPEED := 10.0

@export_group("Engine")
@export var max_speed := 700.0
@export var max_reverse_speed := 200.0
@export var engine_power := 400.0
@export var reverse_power := 300.0
@export var brake_power := 500.0
@export var handbrake_power := 250.0
@export var rolling_resistance := 50.0

@export_group("Steering")
@export var wheel_base := 52.0
@export var max_steer_angle := 28.0
@export var high_speed_steer_angle := 8.0
@export var steer_speed := 4.0
@export var max_turn_rate := 4.0

@export_group("Grip")
@export var grip := 12.0
@export var drift_grip := 1.8
@export var drift_recover_grip := 5.0
@export var handbrake_grip := 0.6
@export var slide_friction := 0.6
@export var drift_turn_boost := 1.3
@export var drift_start_angle := 16.0
@export var drift_end_angle := 6.0
@export var min_drift_speed := 150.0

@export_group("")
@export var tablet: Tablet

var steer_angle := 0.0
var is_drifting := false

@onready var input: CarInput = $CarInput


func _ready() -> void:
	show()
	motion_mode = MOTION_MODE_FLOATING


func _physics_process(delta: float) -> void:
	input.poll()
	_update_steering(delta)
	_apply_engine(delta)
	_apply_turning(delta)
	_update_drift_state()
	_apply_grip(delta)
	car_collision(delta)


func car_collision(delta: float) -> void:
	var collision := move_and_collide(velocity * delta)
	if not collision:
		return

	var normal := collision.get_normal()
	var projection := -velocity.dot(normal)
	
	if projection > 0.0:
		velocity = velocity.bounce(normal) * 0.5
		rotation += transform.x.cross(normal) * (projection / max_speed) * 0.6

		if projection > 50.0:
			var demage := 50.0 * (projection / max_speed)
			Events.car_damaged.emit(demage)


func get_forward_speed() -> float:
	return velocity.dot(transform.x)


func get_slip_angle() -> float:
	if velocity.length() < STOP_SPEED:
		return 0.0
	var side := clampf(absf(velocity.normalized().dot(transform.y)), 0.0, 1.0)
	return rad_to_deg(asin(side))


func _update_steering(delta: float) -> void:
	var speed_ratio := clampf(velocity.length() / max_speed, 0.0, 1.0)
	var limit := lerpf(max_steer_angle, high_speed_steer_angle, speed_ratio)
	if is_drifting:
		limit = max_steer_angle
	var target := deg_to_rad(limit) * input.steer
	steer_angle = move_toward(steer_angle, target, steer_speed * delta)


func _apply_engine(delta: float) -> void:
	var forward_speed := get_forward_speed()
	var drive := 0.0
	var brake := rolling_resistance
	
	if forward_speed > -STOP_SPEED:
		drive += input.throttle * engine_power * (1.0 - forward_speed / max_speed)
	else:
		brake += input.throttle * brake_power

	if forward_speed < STOP_SPEED:
		drive -= input.brake * reverse_power * (1.0 + forward_speed / max_reverse_speed)
	else:
		brake += input.brake * brake_power

	if tablet.tablet_state == Tablet.STATES.SHOWN:
		brake += handbrake_power
	if input.handbrake:
		brake += handbrake_power

	velocity += transform.x * drive * delta
	velocity = velocity.move_toward(Vector2.ZERO, brake * delta)


func _apply_turning(delta: float) -> void:
	var turn_rate := get_forward_speed() * tan(steer_angle) / wheel_base
	if is_drifting:
		turn_rate *= drift_turn_boost
	rotation += clampf(turn_rate, -max_turn_rate, max_turn_rate) * delta


func _update_drift_state() -> void:
	var was_drifting := is_drifting
	var slip := get_slip_angle()

	if velocity.length() < min_drift_speed:
		is_drifting = false
	elif input.handbrake or slip > drift_start_angle:
		is_drifting = true
	elif slip < drift_end_angle:
		is_drifting = false

	if is_drifting and not was_drifting:
		drift_started.emit()
	elif was_drifting and not is_drifting:
		drift_ended.emit()


func _apply_grip(delta: float) -> void:
	var speed := velocity.length()
	var heading := transform.x if get_forward_speed() >= 0.0 else -transform.x
	velocity = velocity.lerp(heading * speed, 1.0 - exp(-_get_traction() * delta))

	var side_speed := absf(velocity.dot(transform.y))
	velocity = velocity.move_toward(Vector2.ZERO, side_speed * slide_friction * delta)


func _get_traction() -> float:
	if input.handbrake:
		return handbrake_grip
	if is_drifting:
		return lerpf(drift_recover_grip, drift_grip, input.throttle)
	return grip
