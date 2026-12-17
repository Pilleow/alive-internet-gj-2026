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

@onready var total_deliveryAreas = get_tree().get_nodes_in_group("deliveryArea").size()
var total_delivered = 0

## wartosc w poziomie
@export var attention_span: float = 100
var max_attention_span := 100
var min_attention_span := 0

@export var car_hp: float = 100
var max_car_hp := 100
var min_car_hp := 0

func _ready():
	Events.delivery_completed.connect(increment_total_delivered)
	Events.car_damaged.connect(substract_car_hp)

func increment_total_delivered():
	total_delivered += 1 
	if total_delivered >= total_deliveryAreas:
		Game.go_to_next_level()
	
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
		Events.level_failed.emit()


# _notification, a nie _ready: skrypt poziomu z wlasnym _ready bez super()
# wylaczylby wtedy pauze i HUD; _notification godot wola w kazdej klasie
func _notification(what: int) -> void:
	if what == NOTIFICATION_READY:
		Game.start_level(self)
