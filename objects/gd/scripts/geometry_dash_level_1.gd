extends Node2D

signal level_completed

@export var map_speed := 400.0
@export var map_startpoint := 0.0

## Ile sekund po śmierci poziom się resetuje
@export var respawn_delay := 1.5
## Po ilu sekundach bez śmierci poziom jest ukończony
@export var level_duration := 15.0

@onready var plr = $PlayerGds
@onready var timer: Timer = $Timer
@onready var timer_lvl: Timer = $level_length
@onready var music: AudioStreamPlayer = $Music

var plr_start_x := -500
var level_end := false

@export var music_ofset = plr_start_x/map_speed;


func _ready() -> void:
	plr_start_x = plr.position.x   # pozycja gracza ustawiona w scenie
	timer.wait_time = respawn_delay
	timer.one_shot = true
	timer_lvl.wait_time = level_duration
	timer_lvl.one_shot = true
	_start_run()


func _start_run() -> void:
	position.x = map_startpoint
	plr.position.x = plr_start_x
	plr.velocity.x = map_speed
	plr.dead = false              # setter w graczu przywraca y, obrót i sprite
	level_end = false
	music.play(music_ofset)
	timer_lvl.start()


func _physics_process(delta: float) -> void:
	if level_end:
		return

	if plr.dead:
		music.stop()
		plr.velocity.x = 0.0
		if timer.is_stopped():
			timer_lvl.stop()
			timer.start()
		return

	position.x -= map_speed * delta


# reset po śmierci
func _on_timer_timeout() -> void:
	_start_run()


func _on_level_length_timeout() -> void:
	level_end = true
	plr.velocity.x = 0.0
	level_completed.emit()
