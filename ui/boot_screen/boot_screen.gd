extends Control
## pierwszy ekran gry, czeka na dowolny przycisk
## przegladarka daje dzwiek i pada dopiero po kliknieciu albo nacisnieciu


func _ready():
	if not OS.has_feature("web"):
		get_tree().change_scene_to_packed(load("res://ui/main_menu/main_menu.tscn"))
		await get_tree().scene_changed


func _input(event: InputEvent) -> void:
	if _is_any_press(event):
		get_viewport().set_input_as_handled()
		Game.go_to_main_menu()


func _is_any_press(event: InputEvent) -> bool:
	if not event.is_pressed() or event.is_echo():
		return false
	return event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton
