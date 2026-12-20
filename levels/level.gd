## korzen kazdego poziomu, sam zglasza sie do Game przy starcie
## wlasna mechanika na korzeniu: extends Level
class_name Level
extends Node2D

## null = cisza
@export var music: AudioStream
## HUD nad gra w tym poziomie, null = bez HUD
@export var hud_scene: PackedScene
## kursor-celownik zamiast strzalki, dla gier z celowaniem mysza
@export var use_crosshair: bool = false

@onready var min_score: int = Score.min
@onready var max_score: int = Score.max
@export var time_left_animationplayer: AnimationPlayer

@export var delivery_time_limit: float = 45.0
var delivery_time_left: float = delivery_time_limit

var max_penalties := 3
var elapsed_time:= 0.0
var final_score:= 0.0
var level_finished := false

@onready var total_deliveryAreas = get_tree().get_nodes_in_group("deliveryArea").size()
var total_delivered = 0

## wartosc w poziomie
@export var attention_span: float = 100
var max_attention_span := 100
var min_attention_span := 0

@export var car_hp: float = 200
var max_car_hp := 200
var min_car_hp := 0

var bonus_score: int = 0

@export var time_to_10_percent: float = 375.0

func _ready():
	delivery_time_left = delivery_time_limit
	Game.shader.set_fisheye(true)
	Audio.clear_music_low_pass(1.0)
	Events.delivery_completed.connect(increment_total_delivered)
	Events.car_damaged.connect(substract_car_hp)
	MapGenerator.generate()
	Events.map_updated.emit()
	total_deliveryAreas = get_tree().get_nodes_in_group("deliveryArea").size()
	Score.value = Score.max
	if name == "TestLevel":
		Score.is_test = true

func _exit_tree() -> void:
	Game.shader.set_fisheye(false)
	pass



func increment_total_delivered():
	delivery_time_left = delivery_time_limit
	Events.time_left_incremented.emit()
	total_delivered += 1 
	if total_delivered >= total_deliveryAreas:
		final_score = calculate_score()
		Game.go_to_next_level()

func calculate_score() -> int:
	if not level_finished:
		var player := get_tree().get_first_node_in_group("player")
		var penalty_factor := 1.0
		#if player:
			#var police_penalty := player.find_child("PolicePenalty", true, false)
			#if police_penalty and max_penalties > 0:
				#var penalty = police_penalty.penalties
				#if penalty:
					#penalty_factor = clampf(1.0 - float(penalty) / float(max_penalties) / 3.0, 0.0, 1.0)
					
		var span := maxf(time_to_10_percent, 0.001)
		var factor := exp(-(log(10.0) / span) * maxf(elapsed_time, 0.0))
		var raw_score := min_score + (max_score - min_score) * factor
		final_score = clampi(roundi(raw_score * penalty_factor), min_score, max_score) + add_bonus_score()
		Events.score_updated.emit()
	Score.value = final_score
	return final_score

func add_bonus_score(points: int = 0) -> int:
	if not level_finished:
		bonus_score += points
	return bonus_score

func add_attention_span(v: float):
	attention_span = min(max_attention_span, max(min_attention_span, attention_span + v))

func substract_attention_span(v: float):
	attention_span = min(max_attention_span, max(min_attention_span, attention_span - v))

func set_attention_span(v: float):
	attention_span = min(max_attention_span, max(min_attention_span, v))

func substract_car_hp(v: float) -> void:
	car_hp = car_hp - v
	Events.car_hp_changed.emit(car_hp, max_car_hp)
	if car_hp < min_car_hp:
		car_hp = 0
		Events.level_failed.emit(Events.FAIL_REASON.DESTROYED)


# _notification, a nie _ready: skrypt poziomu z wlasnym _ready bez super()
# wylaczylby wtedy pauze i HUD; _notification godot wola w kazdej klasie
func _notification(what: int) -> void:
	if what == NOTIFICATION_READY:
		add_to_group("level")
		delivery_time_left = delivery_time_limit
		set_process(true)
		Game.start_level(self)
	elif what == NOTIFICATION_PROCESS and not level_finished:
		var delta := get_process_delta_time()
		calculate_score()
		elapsed_time += delta
		delivery_time_left = maxf(-1.0, delivery_time_left - delta)
		if delivery_time_left <= -1.0:
			level_finished = true
			Events.level_failed.emit(Events.FAIL_REASON.TIMEOUT)
