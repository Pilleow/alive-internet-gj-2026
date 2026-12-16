extends Node
## pamieta czym gracz ostatnio gral: pad albo klawiatura z mysza
## daje tekst lub ikone podpowiedzi, kursor-celownik i wibracje

signal device_changed(device: Device)

enum Device { KEYBOARD_MOUSE, GAMEPAD }

## galka musi sie wychylic tyle, zeby przelaczyc na pad
const STICK_SWITCH_THRESHOLD := 0.5
## tyle pikseli ekranu ruchu myszy zanim przelaczymy na klawiature
const MOUSE_SWITCH_DISTANCE := 24.0
# o tyle px/s licznik myszy maleje, wiec drgania stolu nie przelacza
const MOUSE_DISTANCE_DECAY := 60.0

## tekst podpowiedzi: akcja -> [klawiatura z mysza, pad]
## zmieniasz klawisz w input mapie, zmien tez tutaj
const HINT_TEXTS := {
	InputActions.MOVE_LEFT: ["WASD", "L Stick"],
	InputActions.MOVE_RIGHT: ["WASD", "L Stick"],
	InputActions.MOVE_UP: ["WASD", "L Stick"],
	InputActions.MOVE_DOWN: ["WASD", "L Stick"],
	InputActions.AIM_RIGHT: ["Mouse", "R Stick"],
	InputActions.JUMP: ["Space", "A"],
	InputActions.SHOOT: ["LMB", "RT"],
	InputActions.INTERACT: ["E", "X"],
	InputActions.PAUSE: ["Esc", "Start"],
	InputActions.UI_ACCEPT: ["Enter", "A"],
	InputActions.UI_CANCEL: ["Esc", "B"],
}

## opcjonalne ikony, jak jest ikona to ButtonHint pokazuje ja zamiast tekstu
@export var keyboard_icons: Dictionary[StringName, Texture2D] = {}
@export var gamepad_icons: Dictionary[StringName, Texture2D] = {}
## kursor w poziomach, srodek obrazka to punkt celowania
@export var crosshair: Texture2D

var device: Device = Device.KEYBOARD_MOUSE
## przelacznik z ustawien
var vibration_enabled: bool = true

var _mouse_distance: float = 0.0
var _crosshair_wanted: bool = false


func _ready() -> void:
	# menu pauzy tez musi wiedziec o zmianie urzadzenia
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	_mouse_distance = maxf(_mouse_distance - MOUSE_DISTANCE_DECAY * delta, 0.0)


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton and event.is_pressed():
		_set_device(Device.GAMEPAD)
	elif event is InputEventJoypadMotion:
		if absf((event as InputEventJoypadMotion).axis_value) > STICK_SWITCH_THRESHOLD:
			_set_device(Device.GAMEPAD)
	elif event is InputEventKey or event is InputEventMouseButton:
		if event.is_pressed():
			_set_device(Device.KEYBOARD_MOUSE)
	elif event is InputEventMouseMotion:
		# screen_relative, zeby prog nie zalezal od rozmiaru okna
		_mouse_distance += (event as InputEventMouseMotion).screen_relative.length()
		if _mouse_distance > MOUSE_SWITCH_DISTANCE:
			_set_device(Device.KEYBOARD_MOUSE)


## tekst dla aktualnego urzadzenia, brak wpisu = nazwa akcji
func get_hint_text(action: StringName) -> String:
	if not HINT_TEXTS.has(action):
		return String(action)
	var texts: Array = HINT_TEXTS[action]
	return texts[device]


## null gdy nikt nie wrzucil ikony dla tej akcji
func get_hint_icon(action: StringName) -> Texture2D:
	if device == Device.GAMEPAD:
		return gamepad_icons.get(action)
	return keyboard_icons.get(action)


## Game wlacza w poziomie, wylacza w menu
func use_crosshair(enabled: bool) -> void:
	_crosshair_wanted = enabled
	_apply_cursor()


## strength od 0 do 1, tylko gdy gra sie na padzie
func vibrate(strength: float, duration: float) -> void:
	if not vibration_enabled or device != Device.GAMEPAD:
		return
	for pad_id in Input.get_connected_joypads():
		Input.start_joy_vibration(pad_id, strength, strength, duration)


func _set_device(new_device: Device) -> void:
	_mouse_distance = 0.0
	if new_device == device:
		return
	device = new_device
	_apply_cursor()
	device_changed.emit(device)


# na padzie kursor tylko przeszkadza
func _apply_cursor() -> void:
	if device == Device.GAMEPAD:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		return
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if _crosshair_wanted and crosshair != null:
		Input.set_custom_mouse_cursor(crosshair, Input.CURSOR_ARROW, crosshair.get_size() / 2.0)
	else:
		Input.set_custom_mouse_cursor(null)
