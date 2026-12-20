extends Control
## przegrana, siedzi w core/game.tscn, pokazuje ja Game po Events.level_failed

@onready var _retry_button: Button = %RetryButton
@onready var _main_menu_button: Button = %MainMenuButton

func set_reason(reason: Events.FAIL_REASON):
	match reason:
		Events.FAIL_REASON.PENALTIES:
			%Title.text = "You got arrested for scrolling!"
			$police.play()
		Events.FAIL_REASON.TIMEOUT:
			%Title.text = "You didn't deliver in time!"
			$timeout.play()
		Events.FAIL_REASON.DESTROYED:
			%Title.text = "You broke the car!"
			$crash.play()

func _ready() -> void:
	visibility_changed.connect(_on_visibility_changed)
	_retry_button.pressed.connect(Game.restart_level)
	_main_menu_button.pressed.connect(Game.go_to_main_menu)
	UiHelpers.setup_menu(self, _retry_button)


func _on_visibility_changed() -> void:
	if visible:
		Audio.set_music_low_pass(Audio.menu_low_pass)
		_retry_button.grab_focus()
