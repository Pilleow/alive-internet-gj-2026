extends Label

@onready var level = get_tree().current_scene as Level

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Events.delivery_completed.connect(update_score)
	call_deferred("init")
	
func init() -> void:
	text = "0/" + str(level.total_deliveryAreas)
	
func update_score():
	call_deferred("update_score_deff")

func update_score_deff():
	text = str(level.total_delivered) + "/" + str(level.total_deliveryAreas)
