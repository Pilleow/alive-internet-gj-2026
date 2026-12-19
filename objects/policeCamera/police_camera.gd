extends Node2D

var sees_player := false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func play_sound():
	$Shutter.play()

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		sees_player = true
		await get_tree().create_timer(0.1).timeout
		Events.camera_sees_player.emit()
		

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		sees_player = false
