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


# _notification, a nie _ready: skrypt poziomu z wlasnym _ready bez super()
# wylaczylby wtedy pauze i HUD; _notification godot wola w kazdej klasie
func _notification(what: int) -> void:
	if what == NOTIFICATION_READY:
		Game.start_level(self)
