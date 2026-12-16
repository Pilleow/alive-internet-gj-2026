extends Control

@onready var _complete_button: Button = %CompleteButton
@onready var _fail_button: Button = %FailButton

func _ready() -> void:
	_complete_button.pressed.connect(Events.level_completed.emit)
	_fail_button.pressed.connect(Events.level_failed.emit)
	UiHelpers.setup_menu(self, _complete_button)
