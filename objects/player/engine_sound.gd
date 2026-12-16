class_name EngineSound
extends AudioStreamPlayer

@export_group("Engine")
@export var idle_rpm := 800.0
@export var launch_rpm := 1800.0
@export var max_rpm := 3800.0
@export var cylinders := 4
@export var rpm_response := 8.0

@export_group("Gearbox")
@export var gear_speeds: Array[float] = [0.2, 0.38, 0.58, 0.8, 1.0]
@export var shift_up_at := 0.95
@export var shift_down_at := 0.55
@export var shift_time := 0.35

@export_group("Sound")
@export var mix_rate := 22050.0
@export var loudness := 0.5
@export var idle_cutoff := 350.0
@export var load_cutoff := 1400.0
@export var clatter := 0.35
@export var pulse_sharpness := 7.0

var rpm := 0.0
var gear := 0
var engine_load := 0.0

var _shift_timer := 0.0
var _playback: AudioStreamGeneratorPlayback
var _phase := 0.0
var _half_phase := 0.0
var _pulse_gain := 1.0
var _freq := 0.0
var _volume := 0.0
var _lowpass := 0.0
var _dc_in := 0.0
var _dc_out := 0.0

@onready var car := get_parent() as Car


func _ready() -> void:
	var generator := AudioStreamGenerator.new()
	generator.mix_rate = mix_rate
	generator.buffer_length = 0.1
	stream = generator
	play()
	_playback = get_stream_playback()
	rpm = idle_rpm
	_freq = _firing_frequency()


func _process(delta: float) -> void:
	_update_gearbox(delta)
	_update_rpm(delta)
	_fill_buffer()


func _update_gearbox(delta: float) -> void:
	if car.get_forward_speed() < -10.0:
		gear = 0
		return
	if _shift_timer > 0.0:
		_shift_timer -= delta
		return
	var speed_ratio := absf(car.get_forward_speed()) / car.max_speed
	if gear < gear_speeds.size() - 1 and speed_ratio > gear_speeds[gear] * shift_up_at:
		gear += 1
		_shift_timer = shift_time
	elif gear > 0 and speed_ratio < gear_speeds[gear - 1] * shift_down_at:
		gear -= 1


func _update_rpm(delta: float) -> void:
	var throttle := car.input.throttle
	if car.get_forward_speed() < 10.0:
		throttle = maxf(throttle, car.input.brake)
	if _shift_timer > 0.0:
		throttle = 0.0

	var gear_ratio := absf(car.get_forward_speed()) / (car.max_speed * gear_speeds[gear])
	var target := lerpf(idle_rpm, max_rpm, clampf(gear_ratio, 0.0, 1.0))
	target = maxf(target, lerpf(idle_rpm, launch_rpm, throttle))
	if car.is_drifting:
		target += 700.0 * throttle

	rpm = lerpf(rpm, target, 1.0 - exp(-rpm_response * delta))
	rpm = clampf(rpm, idle_rpm * 0.9, max_rpm)
	engine_load = lerpf(engine_load, throttle, 1.0 - exp(-10.0 * delta))


func _firing_frequency() -> float:
	return rpm / 60.0 * cylinders / 2.0


func _fill_buffer() -> void:
	var frames := _playback.get_frames_available()
	if frames == 0:
		return

	var rpm_ratio := (rpm - idle_rpm) / (max_rpm - idle_rpm)
	var target_freq := _firing_frequency()
	var target_volume := loudness * lerpf(0.35, 1.0, engine_load)
	var cutoff := lerpf(idle_cutoff, load_cutoff, engine_load) * lerpf(1.0, 1.6, rpm_ratio)
	var alpha := 1.0 - exp(-TAU * cutoff / mix_rate)
	var noise_amount := clatter * lerpf(0.4, 1.0, engine_load)

	var buffer := PackedVector2Array()
	buffer.resize(frames)
	for i in frames:
		_freq = lerpf(_freq, target_freq, 0.002)
		_volume = lerpf(_volume, target_volume, 0.002)

		_phase += _freq / mix_rate
		if _phase >= 1.0:
			_phase -= 1.0
			_pulse_gain = randf_range(0.75, 1.0)
		_half_phase += _freq * 0.5 / mix_rate
		if _half_phase >= 1.0:
			_half_phase -= 1.0

		var pulse := exp(-_phase * pulse_sharpness) * _pulse_gain
		var tone := sin(TAU * _phase) * 0.5 + sin(TAU * _phase * 2.0) * 0.25 + sin(TAU * _half_phase) * 0.3
		var noise := randf_range(-1.0, 1.0) * pulse * noise_amount
		var raw := pulse * 0.8 + tone * 0.4 + noise

		_lowpass += (raw - _lowpass) * alpha
		var sample := _lowpass - _dc_in + 0.995 * _dc_out
		_dc_in = _lowpass
		_dc_out = sample

		sample *= _volume
		buffer[i] = Vector2(sample, sample)

	_playback.push_buffer(buffer)
