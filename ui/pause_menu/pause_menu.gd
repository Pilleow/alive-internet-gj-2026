extends Control
## pauza, siedzi w core/game.tscn, pokazuje ja Game.set_paused

@onready var _menu: Control = %Menu
@onready var _resume_button: Button = %ResumeButton
@onready var _restart_button: Button = %RestartButton
@onready var _settings_button: Button = %SettingsButton
@onready var _main_menu_button: Button = %MainMenuButton
@onready var _settings: SettingsMenu = %SettingsMenu


func _ready() -> void:
	visibility_changed.connect(_on_visibility_changed)
	_resume_button.pressed.connect(_resume)
	_restart_button.pressed.connect(Game.restart_level)
	_settings_button.pressed.connect(_open_settings)
	_main_menu_button.pressed.connect(Game.go_to_main_menu)
	_settings.closed.connect(_on_settings_closed)
	UiHelpers.setup_menu(self, _resume_button)


# B albo Esc wznawia, ustawienia lapia to wczesniej i same sie zamykaja
func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(InputActions.UI_CANCEL):
		get_viewport().set_input_as_handled()
		_resume()


func _resume() -> void:
	Audio.clear_music_low_pass()
	Game.set_paused(false)


func _open_settings() -> void:
	_menu.hide()
	_settings.open()


func _on_settings_closed() -> void:
	_menu.show()
	_settings_button.grab_focus()


func _on_visibility_changed() -> void:
	if not visible:
		return
	_settings.hide()
	_menu.show()
	_resume_button.grab_focus()
