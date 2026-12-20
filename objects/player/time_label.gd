extends Label


var warning_time: float = 5.0
var show_decimals: bool = false

func _ready():
	$add.modulate.a = 0
	Events.time_left_incremented.connect(func(): $AnimationPlayer.play("time_add"))

func _process(_delta: float) -> void:
	var level := get_tree().get_first_node_in_group("level") as Level
	if not level:
		return

	var t := maxf(0.0, level.delivery_time_left)
	text = "%ds" % ceili(t)

	if t <= warning_time and not level.level_finished:
		modulate = Color("#FF4D4D")
	else:
		modulate = Color.WHITE
