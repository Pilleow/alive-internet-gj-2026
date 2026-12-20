extends Node2D

@export_group("Spawn")
@export_range(0.0, 1.0, 0.01) var keep_chance: float = 0.5

@export_group("Variation")
@export var position_variation: Vector2 = Vector2.ZERO
@export_range(0.0, 360.0, 1.0) var rotation_variation: float = 0.0


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = MapGenerator.get_seed(_position_key(global_position))

	if rng.randf() >= keep_chance:
		queue_free()
		return

	_apply_variation(rng)


func _apply_variation(rng: RandomNumberGenerator) -> void:
	var offset_x := rng.randf_range(-position_variation.x, position_variation.x)
	var offset_y := rng.randf_range(-position_variation.y, position_variation.y)
	var rot_deg := rng.randf_range(-rotation_variation / 2.0, rotation_variation / 2.0)

	global_position += Vector2(offset_x, offset_y)
	rotation += deg_to_rad(rot_deg)


func _position_key(pos: Vector2) -> String:
	return "%d_%d" % [roundi(pos.x), roundi(pos.y)]
