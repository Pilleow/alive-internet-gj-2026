extends CanvasLayer
## narzedzia dla nas: tylda overlay, F2 restart, F3 nastepny poziom, F4 god mode
## w eksporcie release nic nie reaguje

## gracz slucha i wylacza sobie obrazenia
signal god_mode_changed(enabled: bool)

## przezywa restart poziomu, gracz czyta to w _ready
var god_mode: bool = false

# linie od obiektow gry, czyszczone przy zmianie sceny
var _watched: Dictionary[String, String] = {}

@onready var _overlay: Label = $Overlay


func _ready() -> void:
	_overlay.hide()
	get_tree().scene_changed.connect(_on_scene_changed)
	# autoload zostaje w release, bo gracz czyta god_mode
	if not OS.is_debug_build():
		set_process(false)
		set_process_input(false)


func _process(_delta: float) -> void:
	if _overlay.visible:
		_overlay.text = _build_overlay_text()


# _input a nie _unhandled_input, zeby menu nie zjadlo skrotow
func _input(event: InputEvent) -> void:
	if event.is_action_pressed(InputActions.DEBUG_OVERLAY):
		_overlay.visible = not _overlay.visible
	elif event.is_action_pressed(InputActions.DEBUG_RESTART) and Game.is_in_level:
		Game.restart_level()
	elif event.is_action_pressed(InputActions.DEBUG_NEXT_LEVEL) and Game.is_in_level:
		Game.go_to_next_level()
	elif event.is_action_pressed(InputActions.DEBUG_GOD_MODE):
		_toggle_god_mode()


## dopisuje linie do overlayu, np. Debug.watch("player", "RUN, hp 3")
## wolaj co klatke z obiektu, ktory chcesz podgladac
func watch(label: String, value: String) -> void:
	_watched[label] = value


func _toggle_god_mode() -> void:
	god_mode = not god_mode
	god_mode_changed.emit(god_mode)


func _build_overlay_text() -> String:
	var lines := PackedStringArray()
	lines.append("FPS %d" % Engine.get_frames_per_second())
	lines.append("scene %s" % _current_scene_name())
	lines.append("god mode %s" % ("ON" if god_mode else "off"))
	lines.append("device %s" % InputHints.Device.keys()[InputHints.device])
	for label in _watched:
		lines.append("%s %s" % [label, _watched[label]])
	return "\n".join(lines)


func _current_scene_name() -> String:
	var scene := get_tree().current_scene
	if scene == null:
		return "-"
	return scene.name


func _on_scene_changed() -> void:
	_watched.clear()
