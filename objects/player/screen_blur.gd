class_name ScreenBlur
extends CanvasLayer

@export var phone: Phone
@export var tablet: Tablet
@export var recover_speed := 8.0

@export_group("Blur")
@export var grace_time := 7.0
@export var ramp_time := 6.0
@export var max_blur := 4.0

@export_group("Darkness")
@export var max_darkness := 0.6
@export var darkness_ramp_time := 3.0

@export_group("Zoom")
@export var zoom_target := 1.0
@export_range(0.0, 1.0) var zoom_in_percent := 0.2
@export_range(0.0, 1.0) var zoom_out_percent := 0.9

@export_group("Device Scale")
## Maksymalne powiększenie (0.15 = +15%)
@export var device_max_scale := 0.15
## Po ilu sekundach zaczyna rosnąć
@export var device_scale_delay := 0.0
## Ile sekund trwa wzrost od 0 do max (smoothstep)
@export var device_scale_time := 5.0
## Dodatkowe wygładzenie (wyżej = szybciej nadąża)
@export var device_scale_smooth := 6.0

@export_subgroup("Phone")
## Puste = sam phone. Najlepiej dziecko, którego Phone sam nie animuje.
@export var phone_scale_target: Node
## Punkt na ekranie, który zostaje w miejscu
@export var phone_pivot := Vector2(1920, 1080)

@export_subgroup("Tablet")
## Puste = sam tablet.
@export var tablet_scale_target: Node
## Punkt na ekranie, który zostaje w miejscu
@export var tablet_pivot := Vector2(960, 540)

var phone_time := 0.0
var _extra_zoom := 0.0

var _camera: Camera2D
var _base_zoom := Vector2.ONE

var _phone_scaler := Scaler.new()
var _tablet_scaler := Scaler.new()

@onready var rect: ColorRect = $ColorRect


func _ready() -> void:
	# Wyższy priorytet = _process wykonuje się po Phone/Tablet
	process_priority = 100


func _process(delta: float) -> void:
	var phone_shown := phone.phone_state == Phone.STATES.SHOWN
	var tablet_shown := tablet.tablet_state == Tablet.STATES.SHOWN
	var shown := phone_shown or tablet_shown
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

	var amount := get_device_scale()
	_phone_scaler.init(phone_scale_target if phone_scale_target else phone)
	_tablet_scaler.init(tablet_scale_target if tablet_scale_target else tablet)
	_phone_scaler.apply(amount if phone_shown else 0.0, phone_pivot, device_scale_smooth, delta)
	_tablet_scaler.apply(amount if tablet_shown else 0.0, tablet_pivot, device_scale_smooth, delta)


func get_blur() -> float:
	var over_time := phone_time - grace_time
	if over_time <= 0.0:
		return 0.0
	return max_blur * (1.0 - exp(-over_time / ramp_time))


func get_darkness() -> float:
	return max_darkness * (1.0 - exp(-phone_time / darkness_ramp_time))


func get_device_scale() -> float:
	var t := smoothstep(device_scale_delay, device_scale_delay + device_scale_time, phone_time)
	return device_max_scale * t


func _update_zoom(shown: bool, delta: float) -> void:
	if _camera == null:
		_camera = get_viewport().get_camera_2d()
		if _camera == null:
			return
	var target := zoom_target if shown else 0.0
	var percent := zoom_in_percent if shown else zoom_out_percent
	# procent różnicy na sekundę, niezależnie od liczby klatek
	var t := 1.0 - pow(1.0 - percent, delta)
	_extra_zoom = lerpf(_extra_zoom, target, t)
	_camera.set("extra_zoom", _extra_zoom)


## Skaluje węzeł (Control / Node2D / CanvasLayer) względem punktu na ekranie.
class Scaler:
	var node: Node
	var base_scale := Vector2.ONE
	var last_offset := Vector2.ZERO
	var current := 0.0
	var _warned := false

	func init(n: Node) -> void:
		if node != null or n == null:
			return
		node = n
		base_scale = node.get("scale")
		if base_scale.is_zero_approx():
			base_scale = Vector2.ONE

	func apply(goal: float, pivot_screen: Vector2, smooth: float, delta: float) -> void:
		if node == null:
			return
		current = lerpf(current, goal, 1.0 - exp(-smooth * delta))
		var new_scale := base_scale * (1.0 + current)
		var factor := Vector2.ONE - new_scale / base_scale

		if node is CanvasLayer:
			var l := node as CanvasLayer
			var base_pos := l.offset - last_offset
			var d := (pivot_screen - base_pos).rotated(-l.rotation)
			var off := (d * factor).rotated(l.rotation)
			l.offset = base_pos + off
			l.scale = new_scale
			last_offset = off

		elif node is Control or node is Node2D:
			var ci := node as CanvasItem
			# Przelicz punkt z ekranu na przestrzeń rodzica
			var parent_to_screen := ci.get_global_transform_with_canvas() * ci.get_transform().affine_inverse()
			var pivot := parent_to_screen.affine_inverse() * pivot_screen

			var pos: Vector2 = node.get("position")
			var rot: float = node.get("rotation")
			var po := (node as Control).pivot_offset if node is Control else Vector2.ZERO

			var base_pos := pos - last_offset
			var d := (pivot - base_pos - po).rotated(-rot)
			var off := (d * factor).rotated(rot)
			node.set("position", base_pos + off)
			node.set("scale", new_scale)
			last_offset = off

		elif not _warned:
			_warned = true
			push_warning("ScreenBlur: nie umiem skalować węzła typu %s" % node.get_class())
