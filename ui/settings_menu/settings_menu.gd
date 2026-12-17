## glosnosc, fullscreen, wibracje; panel wstawiony w menu glownym i w pauzie
## nic nie zapisujemy, po wlaczeniu gry wszystko wraca do domyslnych
class_name SettingsMenu
extends PanelContainer

## Back albo B, panel juz sie schowal, rodzic oddaje focus
signal closed

@onready var _master_slider: HSlider = %MasterSlider
@onready var _music_slider: HSlider = %MusicSlider
@onready var _sfx_slider: HSlider = %SfxSlider
@onready var _fullscreen_check: CheckButton = %FullscreenCheck
@onready var _vibration_check: CheckButton = %VibrationCheck
@onready var _back_button: Button = %BackButton
@onready var _un_box: LineEdit = %UsernameBox


func _ready() -> void:
	_master_slider.value_changed.connect(_on_volume_changed.bind(Audio.BUS_MASTER))
	_music_slider.value_changed.connect(_on_volume_changed.bind(Audio.BUS_MUSIC))
	_sfx_slider.value_changed.connect(_on_volume_changed.bind(Audio.BUS_SFX))
	_fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	_vibration_check.toggled.connect(_on_vibration_toggled)
	_un_box.text_changed.connect(_on_un_changed)
	_back_button.pressed.connect(close)
	# gra osadzona w zakladce Game edytora nie umie w fullscreen
	if Engine.is_embedded_in_editor():
		_fullscreen_check.disabled = true
		_fullscreen_check.tooltip_text = "Fullscreen works in a separate window or in the exported game"
	UiHelpers.setup_menu(self, _master_slider)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(InputActions.UI_CANCEL):
		get_viewport().set_input_as_handled()
		close()


## pokazuje panel z aktualnymi wartosciami
func open() -> void:
	_master_slider.set_value_no_signal(Audio.get_bus_volume(Audio.BUS_MASTER))
	_music_slider.set_value_no_signal(Audio.get_bus_volume(Audio.BUS_MUSIC))
	_sfx_slider.set_value_no_signal(Audio.get_bus_volume(Audio.BUS_SFX))
	_fullscreen_check.set_pressed_no_signal(_is_fullscreen())
	_vibration_check.set_pressed_no_signal(InputHints.vibration_enabled)
	_un_box.text = Score.username
	show()
	_master_slider.grab_focus()


func close() -> void:
	hide()
	closed.emit()


func _is_fullscreen() -> bool:
	return DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN


func _on_un_changed(new_un: String):
	if new_un.length() > 5:
		Score._save_username(new_un)
		Score.username = new_un
		print(new_un)


func _on_volume_changed(value: float, bus: StringName) -> void:
	Audio.set_bus_volume(bus, value)


# na webie dziala, bo klik w przycisk to gest uzytkownika
func _on_fullscreen_toggled(enabled: bool) -> void:
	if enabled:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)


func _on_vibration_toggled(enabled: bool) -> void:
	InputHints.vibration_enabled = enabled
	InputHints.vibrate(0.5, 0.2)
