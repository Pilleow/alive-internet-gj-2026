extends Control
## koniec gry, Game pokazuje go po ostatnim poziomie z listy

@export var music: AudioStream

@onready var _play_again_button: Button = %PlayAgainButton
@onready var _main_menu_button: Button = %MainMenuButton


func _ready() -> void:
	_play_again_button.pressed.connect(Game.start_game)
	_main_menu_button.pressed.connect(Game.go_to_main_menu)
	Audio.play_music(music)
	UiHelpers.setup_menu(self, _play_again_button)
