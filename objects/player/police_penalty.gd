extends CanvasLayer

var penalties := 0

@onready var stars = [
	$Star1,
	$Star2,
	$Star3
]

func _ready():
	Events.police_penalizes_player.connect(_on_penalty)

func _on_penalty():
	penalties += 1
	for i in range(penalties):
		(stars[i] as AnimatedSprite2D).animation = "on"
	if penalties >= stars.size():
		Events.level_failed.emit()
