extends Label

var level

func _ready() -> void:
	Events.delivery_completed.connect(update_score)
	call_deferred("init")
	Events.map_updated.connect(_on_map_updated)

func init() -> void:
	level = get_tree().current_scene as Level
	if level:
		text = "0/" + str(level.total_deliveryAreas)
	else:
		get_tree().create_timer(0.1).timeout.connect(init)

func _on_map_updated():
	update_score_deff()

func update_score():
	call_deferred("update_score_deff")

func update_score_deff():
	if level:
		Audio.play_random_sfx("res://assets/sfx/deliveries/numUpdate/", -10)
		text = str(level.total_delivered) + "/" + str(level.total_deliveryAreas)
