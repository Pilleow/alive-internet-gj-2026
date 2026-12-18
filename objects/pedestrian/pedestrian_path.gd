extends Path2D

@export var ped: PackedScene = load("res://objects/pedestrian/pedestrian.tscn")
@export_range(100.0, 1200.0) var frequency := 500.0

func _ready() -> void:

	var n = curve.get_baked_length()/ frequency
	for i in range(n):
		print(i)
		var p := ped.instantiate() as PathFollow2D
		add_child(p)
		p.progress_ratio = (float(i) + randf()) / n
