extends Control
## pierwszy ekran gry, czeka na dowolny przycisk
## przegladarka daje dzwiek i pada dopiero po kliknieciu albo nacisnieciu

var time_spent := 0.0

func _process(d: float):
	time_spent += d
	if time_spent > 1.0:
		$Title.show()

func _input(event: InputEvent) -> void:
	if _is_any_press(event) and time_spent > 1.0:
		get_viewport().set_input_as_handled()
		Game.go_to_main_menu()


func _is_any_press(event: InputEvent) -> bool:
	if not event.is_pressed() or event.is_echo():
		return false
	return event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton
