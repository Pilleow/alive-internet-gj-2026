## zaslona przy zmianie sceny, Game wola cover() przed zmiana i reveal() po
## styl, czas i kolor ustawiasz w core/game.tscn na wezle UI/Transition
## nowy styl: wartosc w enum Style i galaz w cover() oraz reveal()
class_name SceneTransition
extends ColorRect

enum Style { FADE, WIPE }

@export var style: Style = Style.FADE
## czas w jedna strone, w sekundach
@export var duration: float = 0.25


func _ready() -> void:
	modulate.a = 0.0
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## zaslania ekran, w trakcie i po klikniecia nie przechodza do gry
func cover() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	match style:
		Style.FADE:
			position.x = 0.0
			await _animate("modulate:a", 0.0, 1.0)
		Style.WIPE:
			modulate.a = 1.0
			await _animate("position:x", -size.x, 0.0)


## odslania ekran
func reveal() -> void:
	match style:
		Style.FADE:
			await _animate("modulate:a", 1.0, 0.0)
		Style.WIPE:
			await _animate("position:x", 0.0, size.x)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _animate(property: NodePath, from: float, to: float) -> void:
	set_indexed(property, from)
	var tween := create_tween()
	tween.tween_property(self, property, to, duration)
	await tween.finished
