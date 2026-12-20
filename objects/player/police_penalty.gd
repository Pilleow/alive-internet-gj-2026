extends CanvasLayer

var penalties := 0

@onready var stars = [
	$Star1,
	$Star2,
	$Star3
]

func _ready():
	hide()
	Events.police_penalizes_player.connect(_on_penalty)

func _on_penalty():
	show()
	penalties += 1
	for i in range(penalties):
		(stars[i] as AnimatedSprite2D).animation = "on"
	if penalties >= stars.size():
		Events.level_failed.emit(Events.FAIL_REASON.PENALTIES)
