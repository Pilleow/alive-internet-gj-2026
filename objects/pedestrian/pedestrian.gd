extends PathFollow2D

@onready var stopArea: Area2D = $StopArea2D
@onready var collisionArea: Area2D = $RunOverArea2D
@onready var body1: ColorRect = $Body
@onready var body2: ColorRect = $Body2
@onready var hair1: ColorRect = $Hair
@onready var hair2: ColorRect = $Hair2
@onready var blood: ColorRect = $Blood
var speed := 60.0
var runover := false

func _ready() -> void:
	$AudioStreamPlayer2D.stream = Audio.get_random_stream("res://assets/sfx/dead/")
	speed = speed + (randf()-0.5)*20
	hair2.visible = false
	body2.visible = false
	progress_ratio = randf()
	

func _physics_process(delta: float) -> void:
	if not car_in_front() and not runover:
		progress += delta*speed
	if collision() and not runover:
		Events.car_damaged.emit(randi_range(5,15))
		$AudioStreamPlayer2D.play()
		hair2.visible = true
		body2.visible = true
		hair1.visible = false
		body1.visible = false
		runover = true
		

func car_in_front() -> bool:
	for body in stopArea.get_overlapping_bodies():
		if body.is_in_group("player"):
			return true
	return false

func collision() -> bool:
	for body in collisionArea.get_overlapping_bodies():
		if body.is_in_group("player"):
			return true
	return false
