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
	pbar.max_value = max_val
	pbar.value = current
	
