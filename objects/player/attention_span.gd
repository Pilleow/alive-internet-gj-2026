extends CanvasLayer

@export_range(0.5, 5.0) var decay: float = 3.0

@onready var pbar = $ProgressBar

var target_value := 100.0

func _ready():
	target_value = AttentionSpan.value
	pbar.value = move_toward(pbar.value, target_value, 0.5)

func _physics_process(delta: float):
	AttentionSpan.substract(delta * decay)
	target_value = AttentionSpan.value
	pbar.value = move_toward(pbar.value, target_value, abs(pbar.value - target_value) / 10)
