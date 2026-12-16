extends CanvasLayer

@export_range(0.5, 5.0) var decay: float = 3.0

@onready var pbar = $ProgressBar

func _ready():
	pbar.value = AttentionSpan.value

func _physics_process(delta: float):
	AttentionSpan.substract(delta * decay)
	pbar.value = AttentionSpan.value
