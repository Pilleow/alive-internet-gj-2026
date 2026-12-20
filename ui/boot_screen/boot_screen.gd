extends Control
## pierwszy ekran gry: splash i czekanie na dowolny przycisk
## przegladarka daje dzwiek i pada dopiero po kliknieciu albo nacisnieciu
## na desktopie od razu menu, bo tam nie trzeba odblokowywac dzwieku

@onready var _hint: Label = %Hint

var _started := false


func _ready() -> void:
	if not OS.has_feature("web"):
		get_tree().change_scene_to_packed.call_deferred(load("res://ui/main_menu/main_menu.tscn"))
		return
	# napis pulsuje, zeby bylo widac ze trzeba cos zrobic
	var tween := create_tween().set_loops()
	tween.tween_property(_hint, "modulate:a", 0.35, 0.8).set_trans(Tween.TRANS_SINE)
	tween.tween_property(_hint, "modulate:a", 1.0, 0.8).set_trans(Tween.TRANS_SINE)


func _input(event: InputEvent) -> void:
	if _started or not _is_any_press(event):
		return
	_started = true
	get_viewport().set_input_as_handled()
	Game.go_to_main_menu()


func _is_any_press(event: InputEvent) -> bool:
	if not event.is_pressed() or event.is_echo():
		return false
	return event is InputEventKey or event is InputEventMouseButton \
		or event is InputEventJoypadButton or event is InputEventScreenTouch
