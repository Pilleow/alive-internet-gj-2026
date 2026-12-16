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

## wartosc w poziomie
@export var attention_span: float = 100
var max_attention_span := 100
var min_attention_span := 0

func add_attention_span(v: float):
	attention_span = min(max_attention_span, max(min_attention_span, attention_span + v))

func substract_attention_span(v: float):
	attention_span = min(max_attention_span, max(min_attention_span, attention_span - v))

func set_attention_span(v: float):
	attention_span = min(max_attention_span, max(min_attention_span, v))


# _notification, a nie _ready: skrypt poziomu z wlasnym _ready bez super()
# wylaczylby wtedy pauze i HUD; _notification godot wola w kazdej klasie
func _notification(what: int) -> void:
	if what == NOTIFICATION_READY:
		Game.start_level(self)
