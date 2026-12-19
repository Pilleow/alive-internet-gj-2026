extends CanvasLayer

@onready var pbar = $ProgressBar

var target_value := 100.0

func _ready():
	hide()
	pbar.max_value = 100
	pbar.min_value = 0
	pbar.value = 100
	Events.car_hp_changed.connect(_on_car_hp_changed)

func _on_car_hp_changed(current: float, max_val: float) -> void:
	show()
	var d = abs(pbar.value - current)
	pbar.max_value = max_val
	pbar.value = current
	if d > 15:
		Audio.play_sfx(load("res://assets/sfx/hit/crashBig.wav"), -3 + clamp(d/5.0, 0, 12))
	else:
		Audio.play_sfx(load("res://assets/sfx/hit/crashSmall.wav"), -3 + clamp(d/5.0, 0, 12))
