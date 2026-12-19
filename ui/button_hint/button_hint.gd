extends HBoxContainer
## podpowiedz przycisku typu "[X] Talk", sama sie zmienia pad <-> klawiatura
## jak w InputHints jest ikona dla akcji, pokazuje ikone zamiast [X]

## nazwa akcji z input mapy, np interact albo jump
@export var action: StringName = InputActions.INTERACT
## pusty = sam przycisk bez opisu
@export var text: String = "Interact"

@onready var _icon: TextureRect = $Icon
@onready var _key_label: Label = $KeyLabel
@onready var _text_label: Label = $TextLabel


func _ready() -> void:
	InputHints.device_changed.connect(_on_device_changed)
	refresh()


## wolaj jak zmienisz action albo text z kodu
func refresh() -> void:
	var icon: Texture2D = InputHints.get_hint_icon(action)
	_icon.texture = icon
	_icon.visible = icon != null
	_key_label.visible = icon == null
	_key_label.text = "[%s]" % InputHints.get_hint_text(action)
	_text_label.text = text
	_text_label.visible = not text.is_empty()


func _on_device_changed(_device: InputHints.Device) -> void:
	refresh()
