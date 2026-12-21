extends Area2D

@onready var timer: Timer = $Timer
@onready var progressbar: ProgressBar = $CanvasLayer/ProgressBar
var car: Node2D = null
@export var active := true
@export var sound := true


func _ready() -> void:
	if active:
		show()
		$CollisionShape2D.disabled = false
		$AudioStreamPlayer2D.stream = Audio.get_random_stream("res://assets/sfx/deliveries/thankYou/")
	else:
		queue_free()
		return
	$Box.hide()
	$Box.rotation_degrees = randi_range(0, 360)
	$Box.position.x += randi_range(-2, 2)
	$Box.position.y += randi_range(-2, 2)
	timer.timeout.connect(_on_timer_timeout)
	timer.wait_time = 0.5
	progressbar.max_value = timer.wait_time
	progressbar.value = 0.0
	progressbar.visible = false


func _physics_process(_delta: float) -> void:
	if car == null or not active:
		return
	
	if car.velocity.length() < 50:
		if timer.is_stopped():
			timer.start()
		progressbar.value = timer.wait_time - timer.time_left
	else:
		timer.stop()
		progressbar.value = 0.0


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and active:
		car = body
		progressbar.value = 0.0
		progressbar.visible = true


func _on_body_exited(body: Node2D) -> void:
	if body == car and active:
		car = null
		timer.stop()
		progressbar.value = 0.0
		progressbar.visible = false


func _on_timer_timeout() -> void:
	active = false
	$Zone.hide()
	$Box.show()
	$CanvasLayer/ProgressBar.hide()
	if not $Pedestrian.runover and sound:
		$AudioStreamPlayer2D.play()
	remove_from_group("deliveryArea")
	Events.delivery_completed.emit()
