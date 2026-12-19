extends CanvasLayer

@export_range(0.5, 5.0) var decay: float = 6.0

@onready var pbar = $ProgressBar
@onready var cue = $cue

var target_value := 100.0

func _ready():
	cue.hide()
	AttentionSpan.set_max()
	target_value = AttentionSpan.value
	pbar.value = move_toward(pbar.value, target_value, 0.5)
	Events.phone_hide.connect(_on_hide)

func _physics_process(delta: float):
	AttentionSpan.substract(delta * decay)
	target_value = AttentionSpan.value
	pbar.value = move_toward(pbar.value, target_value, abs(pbar.value - target_value) / 10)
	var perc = pbar.value / pbar.max_value
	if perc < .3:
		cue.modulate.a = clamp((0.3 - perc) / 0.1, 0.0, 1.0)
		cue.visible = int(Time.get_ticks_msec()/500.0) % 2

func _on_hide():
	cue.text = "[Q] TABLET"
	cue.position = Vector2(0, 165)
