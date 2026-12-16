## wspolne rzeczy dla ekranow menu
class_name UiHelpers


## wolaj w _ready ekranu: focus na start i hover myszy = focus
## jak focus zginie (klik w tlo), strzalka albo pad go oddaje
static func setup_menu(root: Control, first_focus: Control) -> void:
	_connect_hover(root)
	var keeper := FocusKeeper.new()
	keeper.first_focus = first_focus
	root.add_child(keeper)
	if first_focus.is_visible_in_tree():
		first_focus.grab_focus()


# kazdy klikalny element dostaje focus po najechaniu mysza
# dzieki temu pad, klawiatura i mysz pokazuja to samo podswietlenie
static func _connect_hover(node: Node) -> void:
	for child in node.get_children():
		var control := child as Control
		if control != null and control.focus_mode != Control.FOCUS_NONE:
			# menu w menu (np ustawienia w pauzie) podlaczylo juz swoje
			if not control.mouse_entered.is_connected(control.grab_focus):
				control.mouse_entered.connect(control.grab_focus)
		_connect_hover(child)


## dziecko ekranu menu, oddaje focus gdy nikt go nie ma
class FocusKeeper extends Node:
	var first_focus: Control

	func _unhandled_input(event: InputEvent) -> void:
		# schowane menu albo schowany przycisk, focus odda inne menu
		if not first_focus.is_visible_in_tree():
			return
		if get_viewport().gui_get_focus_owner() != null:
			return
		if _is_navigation(event):
			first_focus.grab_focus()
			get_viewport().set_input_as_handled()

	func _is_navigation(event: InputEvent) -> bool:
		return (event.is_action_pressed(InputActions.UI_UP)
			or event.is_action_pressed(InputActions.UI_DOWN)
			or event.is_action_pressed(InputActions.UI_LEFT)
			or event.is_action_pressed(InputActions.UI_RIGHT)
			or event.is_action_pressed(InputActions.UI_ACCEPT))
