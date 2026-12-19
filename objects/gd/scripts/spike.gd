extends Area2D

#player collide and dead:
signal player_cd(death: bool)

@export var speed = 500;

#func _physics_process(delta: float) -> void:
	#position.x -= speed*delta;
	#print("spike.x = ",position.x);

func _on_body_entered(body: Node2D) -> void:
	if body.name == "PlayerGds":
		#body.queue_free();
		body._player_death();
	pass # Replace with function body.
