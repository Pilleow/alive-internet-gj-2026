extends Area2D

@onready var timer: Timer = $Timer
@onready var progressbar: ProgressBar = $ProgressBar
var car: Node2D = null
var active := false


func _ready() -> void:
	timer.timeout.connect(_on_timer_timeout)
	timer.wait_time = 0.5
	progressbar.max_value = timer.wait_time
	progressbar.value = 0.0
	progressbar.visible = false
	if active:
		show()
		$CollisionShape2D.disabled = false
	else:
		hide()
		$CollisionShape2D.disabled = true


func _physics_process(_delta: float) -> void:
	if car == null:
		return
	
	if car.velocity.length() < 50:
		if timer.is_stopped():
			timer.start()
		progressbar.value = timer.wait_time - timer.time_left
	else:
		timer.stop()
		progressbar.value = 0.0


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		car = body
		progressbar.value = 0.0
		progressbar.visible = true
		#print("Auto wjechalo")


func _on_body_exited(body: Node2D) -> void:
	if body == car:
		car = null
		timer.stop()
		progressbar.value = 0.0
		progressbar.visible = false


func _on_timer_timeout() -> void:
	queue_free()
	remove_from_group("deliveryArea")
	Events.delivery_completed.emit()
