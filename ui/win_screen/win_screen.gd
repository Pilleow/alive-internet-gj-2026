extends Control
## koniec gry, Game pokazuje go po ostatnim poziomie z listy

@export var music: AudioStream

@onready var _play_again_button: Button = %PlayAgainButton
@onready var _main_menu_button: Button = %MainMenuButton
@onready var score := $Center/VBox/Final_score


func _ready() -> void:
	Game.ended = true
	
	score.text = "Score: " + str(Score.value)
	if not Score.is_test:
		print("_____________")
		print(Score.username)
		submit_score(Score.value, Score.username)
	else:
		score.text += " (not submitted: test)"
	
	_play_again_button.pressed.connect(Game.start_game)
	_main_menu_button.pressed.connect(Game.go_to_main_menu)
	Audio.play_music(music)
	UiHelpers.setup_menu(self, _play_again_button)


func submit_score(final_score: int, player_name: String) -> void:
	var board_id := Score.BOARD_ID
	var result := await Leadr.submit_score(board_id, final_score, player_name)
	if not result.is_success:
		push_error("Failed to submit score: %s" % result.error.message)
