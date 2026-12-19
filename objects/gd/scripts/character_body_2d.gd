extends CharacterBody2D

@export var gravity = 5000;

@onready var rect = $Sprite2D
@onready var cpp2D = $CPUParticles2D
@onready var sprite = $Sprite2D;
@onready var dead_sound = $AudioStreamPlayer2D;

var is_jumping = false;
var is_falling = false;

var jump_speed = 600;
var jump_high = 120;

var jump_dy = 0;

var rotation_speed = 8;

var dead = false;

func _ready() -> void:
	jump_high = sprite.texture.get_height();
	
	
func _player_death()->void:
	#cpp2D.emitting = true;
	dead = true;
	sprite.visible = false;
	cpp2D.restart()
	dead_sound.play(1.0);
	
	print("plsdasdasdad")
	
	pass
	
	
func _physics_process(delta: float) -> void:
			
	if is_jumping:
		velocity.y = -jump_speed;
		if position.y <= jump_dy:
			print("max position.y: ", position.y);
			is_jumping = false;
		
	else:
		if Input.is_action_pressed("jump") and is_on_floor() and not dead:
			is_jumping = true;
			jump_dy = position.y-jump_high;
		
			print("jumped : - ", jump_dy);
			print("position.y = ", position.y, "jump_high = ", jump_high);
		if is_on_floor():
			if fmod(rotation,(PI/2)) != 0:
				rotation = snapped(rotation, PI/2)
		
		if is_on_wall():
			dead = true; 
			cpp2D.restart()

		velocity.y = jump_speed*1.3;
		
	if not is_on_floor():
		rotation += rotation_speed*delta;
	move_and_slide()
	print(velocity.y) 
		

		
		

		
		
	
