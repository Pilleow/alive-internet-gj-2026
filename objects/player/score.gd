extends Label

@onready var level = get_tree().current_scene as Level

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Events.score_updated.connect(update_score)
	call_deferred("init")
	
func init() -> void:
	text = "0"


func update_score():
	call_deferred("update_score_deff")

func update_score_deff():
	text = "Score: " + str(int(level.final_score))
