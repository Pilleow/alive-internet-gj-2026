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

@export var near_miss_points := 10
@onready var nearMissArea: Area2D = $NearMissArea2D

var near_miss_started := false
var near_miss_awarded := false

@onready var stopArea: Area2D = $StopArea2D
@onready var collisionArea: Area2D = $RunOverArea2D
@onready var immediateStopArea: Area2D = $ImmediateStopArea2D
@onready var body1: ColorRect = $Body
@onready var body2: ColorRect = $Body2
@onready var hair1: ColorRect = $Hair
@onready var hair2: ColorRect = $Hair2
var speed := 60.0
var runover := false
var base_speed := 60.0
var a := 60.0
var direction := 0

func _ready() -> void:
	$AudioStreamPlayer2D.stream = Audio.get_random_stream("res://assets/sfx/dead/")
	base_speed = speed + (randf()-0.5)*30
	hair2.visible = false
	body2.visible = false
	if get_parent() == Path2D:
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
		Events.car_damaged.emit(randi_range(3,6))
		$AudioStreamPlayer2D.play()
		hair2.visible = true
		body2.visible = true
		hair1.visible = false
		body1.visible = false
		runover = true
	if not runover and not near_miss_awarded:
		if car_in_near_miss():
			near_miss_started = true
		elif near_miss_started:
			near_miss_awarded = true
			var level := get_tree().get_first_node_in_group("level") as Level
			if level:
				level.add_bonus_score(near_miss_points)
			show_near_miss_popup(level)

func show_near_miss_popup(target_parent: Node) -> void:
	var parent: Node = target_parent if target_parent else get_tree().current_scene
	if not parent:
		return

	var label := Label.new()
	label.text = "NEAR PASS\n+%d pts" % near_miss_points
	label.z_index = 100
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var settings := LabelSettings.new()
	settings.font_size = 10
	settings.font_color = Color("fbe400ff")
	settings.outline_size = 3
	settings.outline_color = Color.BLACK
	label.label_settings = settings

	parent.add_child(label)
	label.reset_size()
	label.global_position = global_position + Vector2(-label.size.x * 0.5, -24.0)

	var tween := label.create_tween().set_parallel(true)
	tween.tween_property(label, "position:y", label.position.y - 36.0, 1.0)\
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "modulate:a", 0.0, 0.65)\
		.set_delay(0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(label.queue_free)

func car_in_near_miss() -> bool:
	for body in nearMissArea.get_overlapping_bodies():
		if body.is_in_group("player"):
			return true
	return false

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
