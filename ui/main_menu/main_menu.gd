extends Control
## menu glowne: play, settings, quit

@export var music: AudioStream

@onready var _menu: Control = %Menu
@onready var _leaderboard: Control = %Leaderboard
@onready var _play_button: Button = %PlayButton
@onready var _settings_button: Button = %SettingsButton
@onready var _tutorial_button: Button = %TutorialButton
@onready var _credits_button: Button = %CreditsButton
@onready var _quit_button: Button = %QuitButton
@onready var _settings: SettingsMenu = %SettingsMenu
@onready var _timer: Label = $HBoxContainer/Menu/Timer


func _ready() -> void:
	# w przegladarce quit nic nie robi, wiec go nie ma
	_quit_button.visible = not OS.has_feature("web")
	_play_button.pressed.connect(Game.start_game)
	_settings_button.pressed.connect(_open_settings)
	_tutorial_button.pressed.connect(_open_tutorial)
	_credits_button.pressed.connect(_open_credits)
	_quit_button.pressed.connect(get_tree().quit)
	_settings.closed.connect(_on_settings_closed)
	Audio.play_music(music)
	UiHelpers.setup_menu(self, _play_button)
	Audio.set_music_low_pass(Audio.menu_low_pass)
	update_next_map_timer()


func _open_tutorial():
	Game.first_play = false
	Game.change_scene(preload("res://objects/map/tutorial_level.tscn"))


func _open_credits():
	Game.change_scene(preload("res://ui/credits_screen/credits_screen.tscn"))


func update_next_map_timer():
	_timer.text = "Next map in: " + MapGenerator.get_time_left_text()
	get_tree().create_timer(1).timeout.connect(update_next_map_timer)


func _open_settings() -> void:
	_menu.hide()
	_leaderboard.hide()
	_settings.open()


func _on_settings_closed() -> void:
	_menu.show()
	_leaderboard.show()
	_settings_button.grab_focus()
