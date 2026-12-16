extends Area2D

@export var speed = 500;

#func _physics_process(delta: float) -> void:
	#position.x -= speed*delta;
	#print("spike.x = ",position.x);
	
