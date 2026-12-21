extends Node2D

var nearest_area = null

func _ready() -> void:
	if get_tree().current_scene.name == "TutorialLevel":
		queue_free()
	calc_nearest_area()
	Events.delivery_completed.connect(calc_nearest_area)
	Events.map_updated.connect(calc_nearest_area)


func _process(delta: float) -> void:
	if nearest_area:
		turn_toward(nearest_area.global_position, 5.0, delta)
		if nearest_area.global_position.distance_squared_to(global_position) < 50000:
			hide()
		else:
			show()


func turn_toward(target: Vector2, speed: float, delta: float) -> void:
	var target_angle := global_position.direction_to(target).angle()
	global_rotation = target_angle

func calc_nearest_area():
	var dsmin = INF
	for a in get_tree().get_nodes_in_group("deliveryArea"):
		var ds = (a as Node2D).global_position.distance_squared_to(global_position)
		if ds < dsmin:
			dsmin = ds
			nearest_area = a as Node2D
