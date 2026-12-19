extends Node2D

@export var map_speed = 400;
@export var map_startpoint = -1400;
@export var start_plr_posx = 150;


@onready var plr = $PlayerGds;
@onready var timer = $Timer;
@onready var timer_lvl = $level_length;

var timer_started = false;
var level_end = false;

func _ready() -> void:
	position.x = map_startpoint;
	plr.position.x = start_plr_posx - map_startpoint;

	plr.velocity.x = map_speed;
	timer.wait_time = 1.5;	
	timer_lvl.start();
	

func _set_time()->void:

	plr.velocity.x = 0;
	if not timer_started:
		timer.start()
		timer_started = true;


func _physics_process(delta: float) -> void:
	#reset the level when player is dead
	
	#if not level_end:
	if not plr.dead:
		position.x -= map_speed*delta;
	else:
		print("reset level")
		_set_time()
	print("map pos x", position.x)
	#else:
		#pass
		##--------here send signal ----
		#queue_free()


#reset level
func _on_timer_timeout() -> void:
	
	position.x = map_startpoint;
	plr.position.x = start_plr_posx - map_startpoint;
	plr.velocity.x = map_speed;

	plr.dead = false;
	plr.sprite.visible = true;
	timer_started = false;

	
	print("bigeger")
	pass # Replace with function body.


func _on_level_length_timeout() -> void:
	level_end = true;
	pass # Replace with function body.
