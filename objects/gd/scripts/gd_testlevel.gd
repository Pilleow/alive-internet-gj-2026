#w to wyjebane nic nie robi juz 

extends Node2D

@onready var spike = $spike
@onready var timer = $Timer

@export var spike_spawn_pos = 1500;

@export var min_spawn_time = 0.5;
@export var max_spawn_time = 2.5;

#distance betwenn spike like 2 spikes and 3 spikes :D
var spike_dist = 30 ; 

var rng = RandomNumberGenerator.new()

var rng_spike = RandomNumberGenerator.new()

var spike_conf = ["one", "two", "three",]
var weights = PackedFloat32Array([0.3, 0.6, 0.2])

func _ready() -> void:
	timer.wait_time = 1;
	timer.start()
	
func _spawn():
	
	
	if spike_conf[rng.rand_weighted(weights)] == "one":
		var spike2 = spike.duplicate();
		spike2.position.x = spike_spawn_pos;
		print("spike2.position.x: " ,spike.position.x)
		add_child(spike2);
		
	if spike_conf[rng.rand_weighted(weights)] == "two":
		var spike2 = spike.duplicate();
		var spike3 = spike.duplicate();
		
		spike2.position.x = spike_spawn_pos + spike_dist;
		print("spike2.position.x: " ,spike.position.x)
		add_child(spike2);
		add_child(spike3);
		
	if spike_conf[rng.rand_weighted(weights)] == "three":
		var spike2 = spike.duplicate();
		var spike3 = spike.duplicate();
		var spike4 = spike.duplicate();
		spike2.position.x = spike_spawn_pos + spike_dist;
		spike3.position.x = spike2.position.x + spike_dist;

		print("spike2.position.x: " ,spike.position.x)
		add_child(spike2);
		add_child(spike3);
		add_child(spike4);

	
	#
#func _physics_process(delta: float) -> void:
	
func _on_timer_timeout() -> void:
	
	timer.wait_time = rng.randf_range(min_spawn_time, max_spawn_time);
	_spawn();
	pass # Replace with function body.
