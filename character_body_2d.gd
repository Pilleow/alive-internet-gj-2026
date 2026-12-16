extends CharacterBody2D

@export var gravity = 5000;

@onready var rect = $Sprite2D

var is_jumping = false;
var is_falling = false;

var jump_speed = 600;
var jump_high = 100;

var jump_dy = 0;

var rotation_speed = 8;


	
func _physics_process(delta: float) -> void:
			
	if is_jumping:
		velocity.y = -jump_speed;
		if position.y <= jump_dy:
			print("max position.y: ", position.y);
			is_jumping = false;
		
	else:
		if Input.is_action_just_pressed("jump") and is_on_floor():
			is_jumping = true;
			jump_dy = position.y-jump_high;
		
			print("jumped : - ", jump_dy);
			print("position.y = ", position.y, "jump_high = ", jump_high);
		if is_on_floor():
			if rotation != PI and rotation != 0:
				rotation = 0;
		velocity.y = jump_speed;
		
	if not is_on_floor():
		rotation += rotation_speed*delta;
	move_and_slide()
	print(velocity.y) 
		

		
		

		
		
	
