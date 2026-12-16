extends Node2D

@export var map_speed = 300;

@onready var plr = $PlayerGds;

func _ready() -> void:
	plr.velocity.x = -map_speed;

#func _physics_process(delta: float) -> void:
	#position.x -= map_speed*delta;
