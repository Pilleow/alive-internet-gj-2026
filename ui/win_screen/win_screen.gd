extends Control
## koniec gry, Game pokazuje go po ostatnim poziomie z listy

@export var music: AudioStream

@onready var _play_again_button: Button = %PlayAgainButton
@onready var _main_menu_button: Button = %MainMenuButton
@onready var _saving_overlay: Control = %SavingOverlay
@onready var _saving_label: Label = %SavingLabel
@onready var _spinner: Control = %Spinner
@onready var _high_score: CanvasItem = %HighScore
@onready var score := $Center/VBox/Final_score


func _ready() -> void:
	Game.ended = true
	_saving_overlay.hide()
	_high_score.hide()
	Audio.play_sfx(load("res://assets/sfx/win/3b.wav"), -15)
	_play_again_button.pressed.connect(Game.start_game)
	_main_menu_button.pressed.connect(Game.go_to_main_menu)
	Audio.play_music(music, 0)
	Audio.set_music_low_pass(Audio.menu_low_pass, 0)
	UiHelpers.setup_menu(self, _play_again_button)

	score.text = "Score: " + str(Score.value)

	# nowy rekord – nadpisujemy best score i pokazujemy napis (gra testowa sie nie liczy)
	if not Score.is_test and Score.value > Score.best_score:
		Score.best_score = Score.value
		_high_score.show()

	if Score.is_test:
		score.text += " (not submitted: test)"
		return

	_set_saving(true)
	var ok: bool = await submit_score(Score.value, Score.username)
	if not is_inside_tree():
		return

	# przy bledzie komunikat zostaje chwile na overlayu, potem znika
	if not ok:
		_spinner.hide()
		_saving_label.text = "Couldn't save score"
		await get_tree().create_timer(1.5).timeout
		if not is_inside_tree():
			return

	_set_saving(false)
	_play_again_button.grab_focus()


func submit_score(final_score: int, player_name: String) -> bool:
	var result := await Leadr.submit_score(Score.BOARD_ID, final_score, player_name)
	if not result.is_success:
		push_error("Failed to submit score: %s" % result.error.message)
		return false
	%Leaderboard.refresh()
	return true


func _set_saving(saving: bool) -> void:
	_saving_overlay.visible = saving
	# overlay blokuje mysz, a disabled blokuje klawiature i pada
	_play_again_button.disabled = saving
	_main_menu_button.disabled = saving
