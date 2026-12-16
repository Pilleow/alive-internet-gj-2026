extends Control
## przyklad poziomu z samym rdzeniem: dwa przyciski udaja wygrana i przegrana
## w prawdziwej grze te sygnaly wysyla mechanika, np. wyjscie z poziomu albo smierc

@onready var _complete_button: Button = %CompleteButton
@onready var _fail_button: Button = %FailButton


func _ready() -> void:
	_complete_button.pressed.connect(Events.level_completed.emit)
	_fail_button.pressed.connect(Events.level_failed.emit)
	UiHelpers.setup_menu(self, _complete_button)
