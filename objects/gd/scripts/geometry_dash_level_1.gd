extends Node2D

signal level_completed

@export var map_speed := 400.0
@export var map_startpoint := 0.0
@export var canLeave = true
## Ile sekund po śmierci poziom się resetuje
@export var respawn_delay := 1.5
## Po ilu sekundach bez śmierci poziom jest ukończony
@export var level_duration := 15.0

@onready var plr = $PlayerGds
@onready var timer: Timer = $Timer
@onready var timer_lvl: Timer = $level_length
@onready var music: AudioStreamPlayer = $Music
@onready var end_marker = $End
@onready var start_marker = $Start

var highscore = 0.0
var score = 0.0

var plr_start_x := 0.0
var level_end := false


func _ready() -> void:
	if canLeave:
		Audio.stop_music(0.3)
	plr_start_x = plr.position.x   # pozycja gracza ustawiona w scenie
	timer.wait_time = respawn_delay
	timer.one_shot = true
	timer_lvl.wait_time = level_duration
	timer_lvl.one_shot = true
	_start_run()


func _start_run() -> void:
	$Score.hide()
	$Score/Score/Highscore.hide()
	$Score/AnimationPlayer.play("RESET")
	%ParallaxBack.autoscroll.x = -160
	%ParallaxFront.autoscroll.x = -800
	position.x = map_startpoint
	plr.position.x = plr_start_x
	plr.velocity.x = map_speed
	plr.dead = false              # setter w graczu przywraca y, obrót i sprite
	level_end = false
	music.play()
	timer_lvl.start()


func _physics_process(delta: float) -> void:
	if level_end:
		return

	if plr.dead:
		$Score.show()
		$Score/AnimationPlayer.play("show")
		var total_len = end_marker.global_position.x - start_marker.global_position.x
		var player_len = plr.global_position.x - start_marker.global_position.x
		score = ceili(clamp(player_len / total_len, 0, 1) * 100)
		if score > highscore:
			$Score/Score/Highscore.show()
			highscore = score
		$Score/Score/Score.text = "%d%%" % score
		music.stop()
		%ParallaxBack.autoscroll.x = 0
		%ParallaxFront.autoscroll.x = 0
		plr.velocity.x = 0.0
		if timer.is_stopped():
			timer_lvl.stop()
			timer.start()
		return

	AttentionSpan.add(10.0 * delta * (1 - timer_lvl.time_left/timer_lvl.wait_time))
	position.x -= map_speed * delta


# reset po śmierci
func _on_timer_timeout() -> void:
	_start_run()


func _input(e):
	if canLeave and e.is_action_pressed("pause"):
		Game.go_to_main_menu()


func _on_level_length_timeout() -> void:
	return
	level_end = true
	plr.velocity.x = 0.0
	level_completed.emit()
