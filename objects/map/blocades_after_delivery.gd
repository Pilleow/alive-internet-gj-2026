extends Node2D

@export var required_deliveries: int = 1
var _delivered: int = 0

func _ready() -> void:
	Events.delivery_completed.connect(on_delivery_completed)

func on_delivery_completed() -> void:
	_delivered += 1
	queue_free()
