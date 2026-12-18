extends PathFollow2D

const SHIRT_COLORS: Array[String] = [
	"#F2EFE9", # złamana biel / krem
	"#E5D4B3", # jasny beż / piaskowy
	"#E3C25A", # jasna musztarda
	"#9EC278", # jasna oliwka / pistacja
	"#6DB89C", # jasna mięta / szałwia
	"#6CA6DF", # sprany jasny błękit
	"#9F8AD9", # przygaszona lawenda
	"#DB7B97", # sprany róż
	"#E07865", # jasny koralowy
]

@onready var stopArea: Area2D = $StopArea2D
@onready var collisionArea: Area2D = $RunOverArea2D
@onready var immediateStopArea: Area2D = $ImmediateStopArea2D
@onready var body1: ColorRect = $Body
@onready var body2: ColorRect = $Body2
@onready var hair1: ColorRect = $Hair
@onready var hair2: ColorRect = $Hair2
@onready var blood: ColorRect = $Blood
var speed := 60.0
var runover := false
var base_speed := 60
var a := 60
var direction := 0

func _ready() -> void:
	$AudioStreamPlayer2D.stream = Audio.get_random_stream("res://assets/sfx/dead/")
	base_speed = speed + (randf()-0.5)*30
	hair2.visible = false
	body2.visible = false
	progress_ratio = randf()
	
	direction = -1 if randf() < 0.5 else 1
	scale.x *= direction
	
	var shirt_color := Color(SHIRT_COLORS.pick_random())
	body1.color = shirt_color
	body2.color = shirt_color
	

func _physics_process(delta: float) -> void:
	if runover:
		return
		
	progress += delta * speed * direction
	if immediateStop():
		speed = 0
	else:
		if car_in_front() and speed > 0:
			speed -= a*delta
			if speed<0:
				speed = 0
		if not car_in_front() and speed < base_speed:
			speed += a*delta
			if speed > base_speed:
				speed = base_speed
	if collision() and not runover:
		Events.car_damaged.emit(randi_range(5,10))
		$AudioStreamPlayer2D.play()
		hair2.visible = true
		body2.visible = true
		hair1.visible = false
		body1.visible = false
		runover = true
		

func immediateStop() -> bool:
	for body in immediateStopArea.get_overlapping_bodies():
		if body.is_in_group("player"):
			return true
	return false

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
