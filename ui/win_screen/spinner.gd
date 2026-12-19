extends Control
## krecacy sie luk, rozmiar bierze z custom_minimum_size

@export var color := Color(1, 1, 1, 0.9)
@export var thickness := 2.5
## radiany na sekunde
@export var speed := 7.0

var _angle := 0.0


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_angle = fmod(_angle + speed * delta, TAU)
	queue_redraw()


func _draw() -> void:
	var radius := minf(size.x, size.y) / 2.0 - thickness
	draw_arc(size / 2.0, radius, _angle, _angle + TAU * 0.75, 32, color, thickness, true)
