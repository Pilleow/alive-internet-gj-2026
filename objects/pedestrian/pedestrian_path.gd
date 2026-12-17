extends Path2D

@export var ped: PackedScene = load("res://objects/pedestrian/pedestrian.tscn")

func _ready() -> void:
	var n = curve.get_baked_length()/ 500.0
	for i in range(n):
		var p := ped.instantiate() as PathFollow2D
		add_child(p)
		p.progress_ratio = (float(i) + randf()) / n
