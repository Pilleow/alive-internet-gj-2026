extends Label

var level
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Events.delivery_completed.connect(update_score)
	call_deferred("init")
	Events.map_updated.connect(_on_map_updated)
	
func init() -> void:
	level = get_tree().current_scene as Level
	text = "0/" + str(level.total_deliveryAreas)

func _on_map_updated():
	update_score_deff()

func update_score():
	call_deferred("update_score_deff")

func update_score_deff():
	if level:
		text = str(level.total_delivered) + "/" + str(level.total_deliveryAreas)
